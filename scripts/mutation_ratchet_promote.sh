#!/usr/bin/env bash
# mutation_ratchet_promote.sh — the promotion state machine of the mutation ratchet.
#
# `.github/workflows/mutation-ratchet.yaml` sweeps one measured batch out of
# `mutation-scope-exempt.txt` and promotes it behind a PR. Two things about that
# handoff cannot live in a workflow `run:` block and be trusted:
#
#   * the stand-down record — a batch whose PR GitHub Actions is forbidden to
#     open is filed as an issue, and an issue nobody closes stalls the ratchet
#     forever while every run stays green. The gate below reconciles the record
#     against the PRs for the branch, so the wait cannot outlive its purpose;
#   * the denial fallback — it only runs where a repository denies PR creation,
#     so no normal CI run ever exercises it. The gate that pins it is
#     `test/release/mutation_ratchet_promote_test.dart`, whose fixture `gh`
#     rejects any flag real gh does not define.
#
# Two subcommands, one per workflow step:
#
#   gate     Decide whether this run should stand down, and APPEND `blocked=` to
#            `$GITHUB_OUTPUT` (the sweep step reads it). Automatic runs only —
#            a `workflow_dispatch` is a person asking for a batch now.
#   promote  Commit the sweep's promotion, force-push `RATCHET_BRANCH`, open or
#            refresh the promotion PR, and — when GitHub denies the create —
#            file (or comment on) ONE record carrying the compare link. Exit 1
#            for every failure that is not that denial.
#
# The denial is matched by its exact text: a wording change must turn the
# fallback back into a red run rather than quietly swallow a real failure.
#
# The record carries its own label, `mutation-promotion`, created without
# `--force` (a shared label is never rewritten, and an existing one keeps the
# colour and description humans gave it). The label — not a title search — is
# the gate key: `gh issue list --search` is term-AND with stemming, so a future
# issue whose title happens to contain every promotion term would block the
# ratchet without anyone intending it.
#
# Closing the record is the reconciliation that keeps the stand-down from
# becoming permanent. The record's body carries the batch it was filed for
#
#   <!-- mutation-ratchet batch=<sha> -->
#
# and the gate closes it the moment that batch has a pull request — open,
# merged or closed alike, matched on `headRefOid` so a PR from an earlier batch
# (same branch, older tip) cannot close a record filed for a later one. An open
# PR for the branch closes it too: the record's whole job is "get a PR open".
#
# Usage:
#   scripts/mutation_ratchet_promote.sh gate [--repo <owner/name>] [--branch <name>]
#                                             [--label <name>]
#   scripts/mutation_ratchet_promote.sh promote [--repo <owner/name>] [--branch <name>]
#                                                [--base <branch>] [--label <name>]
#                                                [--budget <n>] [--max-files <n>]
#
# Exit codes: 0 = ran, 1 = a failure the job must report, 2 = usage.
set -euo pipefail

REPO="${GITHUB_REPOSITORY:-}"
BRANCH="${RATCHET_BRANCH:-mutation-ratchet/auto}"
BASE="master"
LABEL="mutation-promotion"
BUDGET="${BUDGET:-60}"
MAX_FILES="${MAX_FILES:-3}"

COMMAND="${1:-}"
if [ $# -gt 0 ]; then shift; fi

while [ $# -gt 0 ]; do
    case "$1" in
        --repo) REPO="$2"; shift 2 ;;
        --branch) BRANCH="$2"; shift 2 ;;
        --base) BASE="$2"; shift 2 ;;
        --label) LABEL="$2"; shift 2 ;;
        --budget) BUDGET="$2"; shift 2 ;;
        --max-files) MAX_FILES="$2"; shift 2 ;;
        *)
            echo "mutation_ratchet_promote: unknown argument: $1" >&2
            exit 2
            ;;
    esac
done

case "$COMMAND" in
    gate|promote) ;;
    *)
        echo "mutation_ratchet_promote: expected 'gate' or 'promote'" >&2
        exit 2
        ;;
esac

if [ -z "$REPO" ]; then
    echo "mutation_ratchet_promote: --repo (or GITHUB_REPOSITORY) is required" >&2
    exit 2
fi

command -v gh >/dev/null || {
    echo "mutation_ratchet_promote: gh is required" >&2
    exit 2
}

# One directory for every file this script hands to gh: removed on every exit
# path, and unique per run (a fixed `/tmp` name is a collision on a host running
# several agents). The trap names a global because a trap body runs after the
# function that set a `local` has returned, where `set -u` would make it fatal.
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

log() { echo "mutation_ratchet_promote: $*"; }

server() { echo "${GITHUB_SERVER_URL:-https://github.com}"; }

# The open PR that a promotion of `BRANCH` is waiting on, or empty.
open_pr() {
    gh pr list --repo "$REPO" --head "$BRANCH" --state open \
        --json number --jq '.[0].number // empty'
}

# Every PR ever opened from `BRANCH`, as `<number> <state> <headRefOid>`, one
# per line. The sha is what tells this batch's PR from an earlier one's.
prs_for_branch() {
    gh pr list --repo "$REPO" --head "$BRANCH" --state all --limit 100 \
        --json number,state,headRefOid \
        --jq '.[] | "\(.number) \(.state) \(.headRefOid)"'
}

# The open stand-down record, as `<number>\t<body>`, or empty. Keyed by the
# dedicated label, so no unrelated issue can block the ratchet by wording.
#
# `.[]` and not `.[0]`: real gh renders `.[0] | "\(.number) \(.body)"` on an
# empty list as `null null`, which parses as a record numbered "null" and
# blocked the sweep forever. `.[]` over an empty array prints nothing.
#
# The body's newlines collapse to spaces so every record stays one line: the
# batch marker below is then found wherever in the body it sits, and a record a
# human edited cannot split into a second, phantom row.
record() {
    gh issue list --repo "$REPO" --label "$LABEL" --state open \
        --json number,body --jq '.[] | "\(.number)\t\(.body | gsub("\n"; " "))"' \
        | head -1
}

# The batch sha a record's body names, or empty for a record filed before the
# marker existed (or edited by a human).
record_batch() {
    printf '%s' "$1" | grep -o 'mutation-ratchet batch=[0-9a-f]*' \
        | head -1 | cut -d= -f2 || true
}

# Refresh the `<!-- mutation-ratchet batch=<sha> -->` marker in an existing
# stand-down record's body to the batch being promoted now, writing the result
# to `$3`. `gate` reconciles on the marker the BODY carries — a comment leaves
# the previous batch's marker in place and the ratchet stalls against the new
# promotion — so only the marker sha is replaced here, and the rest of the body
# (a human's edits included) survives. A record with no marker (filed before
# the marker existed) gets it prepended, so the first marker the gate reads
# names the current batch.
refresh_record_marker() {
    local number="$1" new_batch="$2" out="$3" body updated
    local re='mutation-ratchet batch=[0-9a-f]+'
    body="$(gh issue view "$number" --repo "$REPO" --json body --jq .body)" || return 1
    if [[ "$body" =~ $re ]]; then
        updated="$(printf '%s\n' "$body" \
            | sed -E "s/(mutation-ratchet batch=)[0-9a-f]+/\1${new_batch}/g")"
    else
        updated="$(printf '<!-- mutation-ratchet batch=%s -->\n%s' "$new_batch" "$body")"
    fi
    printf '%s\n' "$updated" > "$out"
    gh issue edit "$number" --repo "$REPO" --body-file "$out"
}

close_record() {
    local number="$1" why="$2"
    gh issue close "$number" --repo "$REPO" --reason completed \
        --comment "$why — closing the stand-down record."
    log "closed stand-down record #$number: $why"
}

gate() {
    local line number body batch open_pr_number="" matched_pr="" matched_state=""
    line="$(record)"
    number=""
    body=""
    if [ -n "$line" ]; then
        # The body may itself contain tabs/newlines; the number is the first
        # field, everything after the first tab is the body.
        number="${line%%$'\t'*}"
        body="${line#*$'\t'}"
    fi
    batch=""
    if [ -n "$number" ]; then
        batch="$(record_batch "$body")"
        # A record filed before the batch marker existed (or one a human
        # stripped it from) is reconciled against the branch's current tip: the
        # batch it waits for is the one pushed there, so a PR at that sha is its
        # PR. `gh api` answers 404 for a branch that no longer exists — no PR
        # can ever appear for it, so the record is satisfied and stale.
        if [ -z "$batch" ]; then
            batch="$(gh api "repos/$REPO/branches/$BRANCH" --jq '.commit.sha' 2>/dev/null || true)"
            if [ -z "$batch" ]; then
                close_record "$number" "branch \`$BRANCH\` no longer exists"
                number=""
            fi
        fi
    fi

    # Both facts in hand, so the reconciliation costs nothing extra: the record
    # exists to hold the sweep until its batch has a PR. Without this pass, the
    # run after the PR opens finds both an open PR and the record, stands down,
    # and keeps standing down after the merge — green, silent, forever.
    local pr_number pr_state sha
    while read -r pr_number pr_state sha; do
        [ -z "${pr_number:-}" ] && continue
        if [ "$pr_state" = "OPEN" ]; then
            open_pr_number="$pr_number"
        fi
        if [ -n "$batch" ] && [ "$sha" = "$batch" ]; then
            matched_pr="$pr_number"
            matched_state="$pr_state"
        fi
    done <<< "$(prs_for_branch)"

    if [ -n "$matched_pr" ] && [ -n "$number" ]; then
        close_record "$number" "promotion PR #$matched_pr was $matched_state"
        number=""
    fi

    local blocked=""
    if [ -n "$number" ]; then
        blocked="$number"
    elif [ -n "$open_pr_number" ]; then
        blocked="$open_pr_number"
    fi

    if [ -n "${GITHUB_OUTPUT:-}" ]; then
        echo "blocked=$blocked" >> "$GITHUB_OUTPUT"
    fi
    if [ -n "$open_pr_number" ]; then
        log "promotion PR #$open_pr_number is open — nothing to do until it is merged"
    elif [ -n "$number" ]; then
        log "stand-down record #$number is waiting for its PR — nothing to do until it is opened"
    else
        log "no promotion under review — the sweep may run"
    fi
}

promote() {
    # An empty batch is not a promotion: the sweep lowers the budget in the same
    # commit, so a clean tree means the backlog is already at its floor.
    if git diff --quiet; then
        log 'nothing to promote — the backlog is at its floor'
        exit 0
    fi

    local commit_msg="$WORK_DIR/commit-msg.txt"
    local pr_body="$WORK_DIR/pr-body.txt"
    local issue_body="$WORK_DIR/issue.md"

    git config user.name 'zuraffa-review[bot]'
    git config user.email '326983185+zuraffa-review[bot]@users.noreply.github.com'
    git switch -c "$BRANCH" 2>/dev/null || git switch "$BRANCH"
    local files
    files="$(git diff --name-only | tr '\n' ' ')"

    {
        echo 'chore(mutation): ratchet the backlog down by one measured batch'
        echo
        echo "Promoted by zmutation_gate ratchet (budget $BUDGET mutants,"
        echo "$MAX_FILES files). Every promoted file is now graded by the sweep,"
        echo 'and mutationBacklogBudget was lowered to the new entry count in the'
        echo 'same commit, so the backlog cannot grow back.'
        echo
        echo "Touched: $files"
        echo
        echo 'Generated by Mistral Vibe.'
        echo 'Co-Authored-By: Mistral Vibe <vibe@mistral.ai>'
    } > "$commit_msg"

    {
        echo 'Automated by .github/workflows/mutation-ratchet.yaml.'
        echo
        echo 'Every file in this diff moved from `mutation-scope-exempt.txt`'
        echo 'into `mutation-scope.xml`, and `mutationBacklogBudget` in'
        echo '`test/release/mutation_scope_inventory_test.dart` was lowered to'
        echo 'the new count — the budget is a ceiling, so it only ever goes down.'
        echo
        echo 'The batch was swept clean before this PR was opened: zero survivors'
        echo 'across the promoted files.'
        echo
        echo "Touched: $files"
    } > "$pr_body"

    # Stage tracked changes only. The sweep empties and rewrites
    # `mutation-out/`, so an untracked report swept in by `git add -A` would
    # commit scratch output as a coverage claim (and ship it in the published
    # archive, whose `.pubignore` mirrors `.gitignore`). The promotion only
    # ever edits tracked manifests, so `-u` is exactly its diff.
    git add -u
    git commit -F "$commit_msg"
    local batch
    batch="$(git rev-parse HEAD)"
    # A force-push is safe here because `gate` stands the job down while a
    # promotion PR is open: this branch is only ever rewritten between batches.
    git push -f origin "$BRANCH"

    local pr
    pr="$(open_pr)"
    if [ -n "$pr" ]; then
        gh pr comment "$pr" --repo "$REPO" \
            --body "Ratchet batch refreshed: budget $BUDGET mutants, $MAX_FILES files. $files"
        exit 0
    fi

    # A repository can forbid Actions from creating pull requests, and the
    # workflow token cannot change that setting. The batch is already pushed, so
    # hand a human the one-click compare link instead of going red: only that
    # denial is handled this way, any other create failure stays fatal.
    local out
    if out="$(gh pr create --repo "$REPO" --base "$BASE" --head "$BRANCH" \
            --title 'chore(mutation): ratchet the sweep backlog down one batch' \
            --body-file "$pr_body" 2>&1)"; then
        echo "$out"
        exit 0
    fi
    echo "$out" >&2
    case "$out" in
        *'not permitted to create or approve pull requests'*) ;;
        *) exit 1 ;;
    esac

    echo '::warning::Actions may not create pull requests here; filing the promotion as an issue with a compare link'
    local compare
    compare="$(server)/$REPO/compare/$BASE...$BRANCH?expand=1"
    {
        echo "<!-- mutation-ratchet batch=$batch -->"
        echo
        echo 'The ratchet swept a batch clean and pushed `'"$BRANCH"'`, but'
        echo 'GitHub Actions is not permitted to create pull requests in this'
        echo 'repository, so it could not open the promotion PR itself:'
        echo
        echo '```'
        printf '%s\n' "$out"
        echo '```'
        echo
        echo "Open it here: $compare"
        echo
        echo "Touched: $files"
        echo
        echo 'To let the ratchet open its own PR again, an admin enables'
        echo '**Settings → Actions → General → "Allow GitHub Actions to create and'
        echo 'approve pull requests"**.'
        echo
        echo 'This record stands the ratchet down while it is open, and closes'
        echo 'itself as soon as a pull request for this batch exists — nothing to'
        echo 'do by hand.'
        echo
        echo "Run: $(server)/$REPO/actions/runs/${GITHUB_RUN_ID:-local}"
    } > "$issue_body"

    # Without `--force`: rewriting a shared label's colour and description would
    # revert every human edit on the next run. "Already exists" is the steady
    # state, so the failure is not fatal; the record create below is where a
    # label that truly cannot be created surfaces.
    gh label create "$LABEL" --repo "$REPO" \
        --color 1D76DB --description "Ratchet batch waiting for its PR" \
        >/dev/null 2>&1 || true

    local existing
    existing="$(record)"
    if [ -n "$existing" ]; then
        existing="${existing%%$'\t'*}"
        # The gate reads the batch marker from the record's BODY, not its
        # comments, so refresh the marker before commenting the new batch.
        refresh_record_marker "$existing" "$batch" "$WORK_DIR/record-body.md"
        gh issue comment "$existing" --repo "$REPO" --body-file "$issue_body"
        log "updated stand-down record #$existing (marker refreshed to batch $batch)"
    else
        gh issue create --repo "$REPO" \
            --title "${PROMOTION_ISSUE_TITLE:-mutation ratchet: promotion batch waiting for a pull request}" \
            --body-file "$issue_body" --label "$LABEL"
        log 'filed the stand-down record'
    fi
}

"$COMMAND"
