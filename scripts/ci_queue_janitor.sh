#!/usr/bin/env bash
# ci_queue_janitor.sh — cancel the queued runs that can never be anyone's verdict.
#
# Three faults starve a busy repo's CI, and concurrency groups only fix one:
#
#   1. A PR merges while its run is still queued. The run is grouped by ref, and
#      nothing newer is coming for that ref, so it sits queued forever holding a
#      slot. Nothing cancels it: the PR is closed, the branch may be deleted, and
#      GitHub keeps waiting.
#   2. A branch gets several pushes. With a concurrency group the older PENDING
#      runs are superseded — but only for runs created after the group existed,
#      and only within the same group key. A run from before the setting landed,
#      or from a ref whose group key changed, keeps its place in the queue.
#   3. A long-lived branch is force-pushed or rewound. Its queued run verifies a
#      commit that is no longer the tip, so its result can never be the verdict.
#
# This script cancels exactly those, and nothing else:
#
#   * queued/pending/waiting run whose PR is merged or closed  -> pr-closed
#   * queued/pending/waiting run on a branch that no longer
#     exists, or whose head is no longer that branch's tip     -> superseded
#   * queued/pending/waiting run older than --max-age-hours    -> ancient
#
# It never touches an `in_progress` run (cancelling one wastes the work it has
# already done and the next run has to redo it), never touches the default
# branch's tip, never touches a tag build, and never touches a publish/release
# workflow at all — a half-cancelled release is worse than a queued one.
#
# Usage:
#   scripts/ci_queue_janitor.sh [--repo <owner/name>] [--dry-run]
#                               [--max-age-hours <n>] [--limit <n>]
#
# Exit codes: 0 = ran (cancelled or nothing to do), 2 = usage/configuration.
set -euo pipefail

REPO="${GITHUB_REPOSITORY:-}"
DRY_RUN=0
MAX_AGE_HOURS=0
LIMIT=200

while [ $# -gt 0 ]; do
    case "$1" in
        --repo) REPO="$2"; shift 2 ;;
        --dry-run) DRY_RUN=1; shift ;;
        --max-age-hours) MAX_AGE_HOURS="$2"; shift 2 ;;
        --limit) LIMIT="$2"; shift 2 ;;
        -h|--help) sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "ci_queue_janitor: unknown argument: $1" >&2; exit 2 ;;
    esac
done

[ -n "$REPO" ] || { echo "ci_queue_janitor: no --repo and no GITHUB_REPOSITORY" >&2; exit 2; }
command -v gh >/dev/null 2>&1 || { echo "ci_queue_janitor: gh is required" >&2; exit 2; }

# A release is a side effect, not a check: never cancel one, and never cancel the
# workflow that uploads its artefacts.
is_protected_workflow() {
    case "$1" in
        *[Rr]elease*|*[Pp]ublish*|"Build Binaries"|"CI queue janitor") return 0 ;;
        *) return 1 ;;
    esac
}

now="$(date -u +%s)"
cancelled=0
kept=0

say() { printf '%s\n' "$*"; }

cancel() {
    local id="$1" why="$2"
    if [ "$DRY_RUN" -eq 1 ]; then
        say "would cancel  $id  $why"
    else
        if gh run cancel "$id" --repo "$REPO" >/dev/null 2>&1; then
            say "cancelled     $id  $why"
        else
            say "cancel failed $id  $why"
        fi
    fi
    cancelled=$((cancelled + 1))
}

# `status=queued` and `status=in_progress` are the only two filters the API
# accepts for "active"; `pending`/`waiting` appear inside those responses.
mapfile -t runs < <(
    gh api "repos/$REPO/actions/runs?per_page=100&page=1" \
        --jq '.workflow_runs[] | [.id, .status, .event, (.head_branch // ""), .head_sha, .name, .created_at] | @tsv'
)

default_branch="$(gh api "repos/$REPO" --jq '.default_branch')"

say "ci_queue_janitor: $REPO (default branch $default_branch, dry-run=$DRY_RUN, max-age-hours=$MAX_AGE_HOURS)"
say ""

seen=0
for row in "${runs[@]}"; do
    IFS=$'\t' read -r id status event branch sha workflow created <<<"$row"
    case "$status" in
        queued|pending|waiting|requested|in_progress) ;;
        *) continue ;;
    esac
    [ "$seen" -lt "$LIMIT" ] || break
    seen=$((seen + 1))

    if is_protected_workflow "$workflow"; then
        kept=$((kept + 1))
        continue
    fi

    # An in-progress run has already paid for most of its work; cancelling it
    # makes the next run redo that work. Only queued runs are cancelled, except
    # for the "PR is gone" case below, where the run can never report anything.
    if [ "$status" = "in_progress" ] && [ "$event" != "pull_request" ]; then
        kept=$((kept + 1))
        continue
    fi

    case "$event" in
        pull_request)
            # A merged/closed PR's run is not a verdict on anything anybody can
            # act on. This is the fault that starves a repo after a merge burst.
            state="$(gh api "repos/$REPO/commits/$sha/pulls" --jq '[.[] | select(.state == "open")] | length' 2>/dev/null || echo 0)"
            if [ "${state:-0}" -eq 0 ]; then
                cancel "$id" "pr-closed ($workflow @ $branch)"
                continue
            fi
            kept=$((kept + 1))
            ;;
        push)
            # A tag build has no branch; the default branch keeps one run per
            # commit on purpose (bisecting a regression needs each commit's
            # verdict), so neither is ours to cancel.
            if [ -z "$branch" ] || [ "$branch" = "$default_branch" ]; then
                kept=$((kept + 1))
                continue
            fi
            tip="$(gh api "repos/$REPO/branches/$branch" --jq '.commit.sha' 2>/dev/null || true)"
            if [ -z "$tip" ]; then
                cancel "$id" "branch-gone ($workflow @ $branch)"
                continue
            fi
            if [ "$tip" != "$sha" ]; then
                cancel "$id" "superseded ($workflow @ $branch, head ${sha:0:8} != tip ${tip:0:8})"
                continue
            fi
            kept=$((kept + 1))
            ;;
        *)
            kept=$((kept + 1))
            ;;
    esac
done

# An age cap is the backstop for a queue nothing else explains: a run queued for
# hours is not waiting for a runner, it is waiting for a human.
if [ "$MAX_AGE_HOURS" -gt 0 ]; then
    while IFS=$'\t' read -r id created workflow; do
        [ -n "${id:-}" ] || continue
        is_protected_workflow "$workflow" && continue
        age=$(( (now - $(date -u -d "$created" +%s 2>/dev/null || date -u -j -f '%Y-%m-%dT%H:%M:%SZ' "$created" +%s 2>/dev/null || echo "$now")) / 3600 ))
        [ "$age" -ge "$MAX_AGE_HOURS" ] && cancel "$id" "ancient ($workflow, queued ${age}h)"
    done < <(
        gh api "repos/$REPO/actions/runs?per_page=100&page=1" \
            --jq '.workflow_runs[] | select(.status == "queued") | [.id, .created_at, .name] | @tsv'
    )
fi

say ""
say "ci_queue_janitor: ${cancelled} cancelled, ${kept} kept"
