#!/usr/bin/env bash
# ci_failure_triage.sh — turn CI failures into issues, and close them when green.
#
# Three byte-identical copies: zorphy, zuraffa_core, zuraffa_codegen. Edit all
# three in one change — the same rule `ci_queue_janitor.sh` follows — and check
# with `md5 -q scripts/ci_failure_triage.sh` across the three trees. Each copy
# may carry this note verbatim: it names no PR, so `md5 -q` still matches once
# the trees converge.
#
# The mutation ratchet proved the shape: a scheduled job that finds what is
# broken, writes it down where a human will see it, and needs no one watching.
# This is that shape for CI itself. Every hour it reads the repository's failed
# runs, extracts the error each one actually reported, and files ONE issue per
# distinct failure — then closes that issue the first time the same
# workflow/branch goes green again.
#
# Why an issue per distinct failure and not per run: a red shard matrix produces
# twelve failures with one cause, and a red PR produces a new one on every push.
# The signature — workflow, failing job, and the normalized error text — collapses
# those into one row of work.
#
# What it deliberately does NOT do:
#   * never touches a `cancelled` run: a cancelled run is a limit or a superseded
#     push, not a defect, and filing issues for it trains people to ignore them.
#   * never opens more than --max-issues per hour, so a fleet-wide breakage
#     (a bad runner image, a pub.dev outage) cannot open fifty issues at once.
#   * never edits or deletes an issue it did not create: the marker below is the
#     only handle it acts on.
#
# Dedupe and close bookkeeping live in an HTML comment, invisible in the rendered
# issue:
#   <!-- ci-triage key=<sha> workflow=<name> branch=<ref> run=<id> at=<iso8601> -->
#
# Usage:
#   scripts/ci_failure_triage.sh [--repo <owner/name>] [--since-hours <n>]
#                                 [--max-issues <n>] [--max-close <n>]
#                                 [--label <name>] [--dry-run]
#
# Exit codes: 0 = ran, 2 = usage/configuration.
set -euo pipefail

REPO="${GITHUB_REPOSITORY:-}"
SINCE_HOURS=24
MAX_ISSUES=3
MAX_CLOSE=10
LABEL="ci-failure"
DRY_RUN=0
# This workflow's own name: a failure here would file an issue about the issue
# filer, every hour, forever.
SELF_WORKFLOW="CI self-heal"

while [ $# -gt 0 ]; do
    case "$1" in
        --repo) REPO="$2"; shift 2 ;;
        --since-hours) SINCE_HOURS="$2"; shift 2 ;;
        --max-issues) MAX_ISSUES="$2"; shift 2 ;;
        --max-close) MAX_CLOSE="$2"; shift 2 ;;
        --label) LABEL="$2"; shift 2 ;;
        --dry-run) DRY_RUN=1; shift ;;
        *)
            echo "ci_failure_triage: unknown argument: $1" >&2
            exit 2
            ;;
    esac
done

if [ -z "$REPO" ]; then
    echo "ci_failure_triage: --repo (or GITHUB_REPOSITORY) is required" >&2
    exit 2
fi

for bin in gh python3; do
    command -v "$bin" >/dev/null || {
        echo "ci_failure_triage: $bin is required" >&2
        exit 2
    }
done

log() { echo "ci_failure_triage: $*"; }

sha256() {
    if command -v sha256sum >/dev/null; then sha256sum | cut -d' ' -f1
    else shasum -a 256 | cut -d' ' -f1
    fi
}

# The label is the handle every later query uses; creating it is idempotent and
# cheap, so the script does not depend on it being set up out of band.
ensure_label() {
    local color="d93f0b"
    local description="Filed automatically from a failing CI run"
    if [ "$DRY_RUN" = "1" ]; then
        log "would ensure label '$LABEL'"
        return
    fi
    gh label create "$LABEL" --repo "$REPO" --color "$color" \
        --description "$description" >/dev/null 2>&1 || true
}

# The failing candidates, one tab-separated record per run, newest first.
#
# Queried by status rather than filtered from "the latest runs": a busy hour puts
# a repo's queued and in-progress runs ahead of any failure, so a plain
# `gh run list --limit 80` stops containing failures at all and the triage reports
# a quiet repository while red runs pile up behind it.
candidates() {
    local status
    for status in failure timed_out startup_failure; do
        gh run list --repo "$REPO" --status "$status" --limit 40 \
            --json databaseId,workflowName,headBranch,event,conclusion,createdAt,url \
            --jq '.[] | [.databaseId, .workflowName, .headBranch, .event, .conclusion, .createdAt, .url] | @tsv' \
            2>/dev/null || true
    done \
    | python3 -c '
import sys, datetime
since_hours = float(sys.argv[1])
self_workflow = sys.argv[2]
cutoff = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(hours=since_hours)
rows = []
for line in sys.stdin:
    parts = line.rstrip("\n").split("\t")
    if len(parts) != 7:
        continue
    run_id, workflow, branch, event, conclusion, created_at, url = parts
    if conclusion not in ("failure", "timed_out", "startup_failure"):
        continue
    if workflow == self_workflow:
        continue
    try:
        when = datetime.datetime.fromisoformat(created_at.replace("Z", "+00:00"))
    except ValueError:
        continue
    if when < cutoff:
        continue
    rows.append((when, [run_id, workflow, branch, event, conclusion, created_at, url]))
rows.sort(key=lambda r: r[0], reverse=True)
seen = set()
for _, parts in rows:
    if parts[0] in seen:
        continue
    seen.add(parts[0])
    print("\t".join(parts))
' "$SINCE_HOURS" "$SELF_WORKFLOW"
}

# The error a run actually reported: its first failed job, and the lines that job
# printed closest to the failure. `gh run view --log-failed` is not used — on a
# matrix it can dump unrelated passing steps, and this caller wants one signature.
#
# `gh run view --job <id> --log` prefixes every line with `job \t step \t
# timestamp content` (three fields, the timestamp glued to the content, and the
# step column reading `UNKNOWN STEP` on some runners), so the prefix is stripped
# by pattern rather than by field count. The runner's own `##[error]Process
# completed with exit code N` closes every failure and says nothing, so it is a
# trailer and never the signature.
error_text() {
    local run_id="$1"
    local job
    job="$(gh api "repos/$REPO/actions/runs/$run_id/jobs" \
        --jq '.jobs[] | select(.conclusion=="failure" or .conclusion=="timed_out") | "\(.id)\t\(.name)"' \
        2>/dev/null | head -1)"
    if [ -z "$job" ]; then
        echo ""
        return
    fi
    local job_id="${job%%$'\t'*}"
    local job_name="${job#*$'\t'}"
    local log
    # Strip colour before anything reads the text: a failing step's output is
    # wrapped in `ESC[36;1m ... ESC[0m`, and the digits inside a style code are
    # what the normalizer would otherwise turn into a token. Some runners leave
    # the escape as literal `^[`, so both forms are removed here — one place, at
    # the source, instead of in every pattern downstream.
    log="$(gh run view --repo "$REPO" --job "$job_id" --log 2>/dev/null \
        | sed -E $'s/\x1b\\[[0-9;]*[A-Za-z]//g' \
        | sed -E 's/\^\[\[[0-9;]*[A-Za-z]//g' || true)"
    if [ -z "$log" ]; then
        printf '%s\n' "$job_name"
        return
    fi
    printf '%s\n%s\n' "$job_name" "$(printf '%s\n' "$log" | python3 -c '
import re, sys

PREFIX = re.compile(r"^[^\t]*\t[^\t]*\t(\d{4}-\d{2}-\d{2}T[\d:.]+Z)?\s?")
NOISE = re.compile(
    r"^(##\[warning\]|##\[group|##\[endgroup|##\[section|##\[debug\]"
    r"|Post job cleanup|Cleaning up orphan|Temporarily overriding"
    r"|Adding repository directory|git version|Finishing: "
    # A comment a script echoes while it runs is not a verdict, and the
    # runner logs every command it executes as `[command]...`.
    r"|#\s|\[command\]|env:$)"
)
GENERIC = re.compile(r"^##\[error\]Process completed with exit code")
# Git plumbing a failing step prints while preparing to fail. It matches the
# signal words by accident and describes the transport, never the defect.
PLUMBING = re.compile(
    r"(^From github\.com|-> origin/|\[new branch\]|\[new tag\]|^Updating [0-9a-f]{7,}"
    r"|^HEAD is now at|^Already up to date|^\* \[new)"
)
# A failing step echoes the shell that failed before it fails: `+ printf ...`,
# XML it is about to write, and unrendered ANSI. Those are the script, not the
# result, and `failures=` inside them matches the signal words.
SHELL_NOISE = re.compile(
    r"^(\+|printf |echo |\| |[A-Za-z_][A-Za-z0-9_]*=)"
    r"|(^(if|then|else|elif|fi|for|while|until|do|done|case|esac|function)\b)"
    r"|(<testsuites|<testsuite|tests=\")"
)
# GitHub dumps the environment of a step before it runs (ISSUE_TITLE: ...,
# GH_TOKEN: ***). Those lines match the signal words whenever a variable name
# contains one, and they describe configuration rather than the failure.
ENVDUMP = re.compile(r"^[A-Za-z_][A-Za-z0-9_]{2,}: ")
ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]|\\\^\[\[[0-9;]*m?")

# Ranked, because a job prints dozens of lines containing the word "failure" and
# exactly one that says what failed.
LEAD = re.compile(
    r"(^##\[error\]|\d+ tests? passed.*\d+ (failed|skipped)|^Expected:|^Actual:"
    r"|survivors?\b|^Error:|^Unhandled exception|^FAILED)"
)
SIGNAL = re.compile(
    r"(?i)(error|exception|failed|failure|survivor|expected|actual|assert"
    r"|denied|not found|no such|timeout|panic)"
)

kept = []
for line in sys.stdin:
    content = ANSI.sub("", PREFIX.sub("", line.rstrip("\n")))
    # A runner writes a BOM at the head of a step log, and the timestamp is glued
    # to the content when the log has fewer than three prefix fields; either one
    # defeats every anchor below.
    content = content.replace("\ufeff", "").strip()
    content = re.sub(r"^\d{4}-\d{2}-\d{2}T[\d:.]+Z\s*", "", content).strip()
    if not content or NOISE.match(content) or PLUMBING.search(content):
        continue
    if SHELL_NOISE.search(content):
        continue
    kept.append(content)

annotations = [l for l in kept if LEAD.match(l) and not GENERIC.match(l)]
signal = [
    l for l in kept
    if SIGNAL.search(l) and not GENERIC.match(l) and not ENVDUMP.match(l)
    and l not in annotations
]
generic = [l for l in kept if GENERIC.match(l)]
context = [
    l for l in kept
    if l not in annotations and l not in signal and l not in generic
    and not ENVDUMP.match(l)
][-3:]

# The LEAD/SIGNAL lines lead the report when the job printed any; the tail of the
# step is the fallback for a job that failed without one. A context line never
# outranks a diagnostic — that is how an environment dump became a headline.
ordered = (annotations[-6:] + signal[-8:]) if (annotations or signal) else context
if generic:
    ordered = ordered + [generic[-1]]
print("\n".join(ordered))
')"
}

# A signature is the same failure across days, branches and runner images. Strip
# what changes when nothing is wrong: timestamps, durations, shas, temp paths,
# and the numbers that only measure how much work happened.
normalize() {
    python3 -c '
import re, sys
text = sys.stdin.read()
text = re.sub(r"\d{4}-\d{2}-\d{2}T[\d:.]+Z?", "<ts>", text)
text = re.sub(r"\b[0-9a-f]{7,40}\b", "<sha>", text)
text = re.sub(r"/home/runner/work/[^ \n]*", "<path>", text)
text = re.sub(r"/tmp/[^ \n]*", "<tmp>", text)
text = re.sub(r"\b\d+(\.\d+)?(s|ms|m|h)\b", "<dur>", text)
text = re.sub(r"\b\d+\b", "<n>", text)
lines = [l.strip(" \t|") for l in text.splitlines() if l.strip(" \t|")]
print("\n".join(lines[:12]))
'
}

# The open ci-failure issues as number<TAB>body records, from ONE gh call.
# Bodies are flattened (newlines to spaces) so a multiline body stays a single
# record: a marker on line 2+ used to split one issue across several records,
# breaking both the dedupe key and the close pass. The same records feed the
# dedupe keys and the close pass, so it is one query, not two.
owned_issues() {
    gh issue list --repo "$REPO" --label "$LABEL" --state open --limit 100 \
        --json number,body \
        --jq '.[] | "\(.number)\t\(.body | gsub("\r?\n"; " "))"' 2>/dev/null || true
}

record_issue() {
    local key="$1" workflow="$2" branch="$3" run_id="$4" created_at="$5"
    local url="$6" title="$7" body="$8"
    if [ "$DRY_RUN" = "1" ]; then
        log "would file: $title"
        return
    fi
    gh issue create --repo "$REPO" --label "$LABEL" \
        --title "$title" --body "$body" >/dev/null
    log "filed: $title"
}

# One issue per distinct signature, bounded per hour.
file_new_failures() {
    local known="$1"
    local filed=0
    while IFS=$'\t' read -r run_id workflow branch event conclusion created_at url; do
        [ -z "$run_id" ] && continue
        [ "$filed" -ge "$MAX_ISSUES" ] && break

        local text signature key
        text="$(error_text "$run_id")"
        [ -z "$text" ] && continue
        signature="$(printf '%s' "$text" | normalize)"
        local job_name headline
        job_name="$(printf '%s\n' "$signature" | head -1)"
        headline="$(printf '%s\n' "$signature" | tail -n +2 | grep -v '^$' | head -1)"
        # The key is the workflow, the job and the ONE diagnostic line that leads
        # the report, not the whole body. A survivor list names different files on
        # every run, so keying the body filed one issue per run of the same
        # defect; keying the headline collapses a day of them into one.
        key="$(printf '%s\n%s\n%s\n%s' "$workflow" "$job_name" "$headline" "$REPO" | sha256 | cut -c1-16)"

        if printf '%s\n' "$known" | cut -f1 | grep -qx "$key"; then
            continue
        fi

        headline="$(printf '%s' "$headline" | cut -c1-120)"
        [ -z "$headline" ] && headline="$conclusion"

        local title="CI: \`$workflow\` / \`$job_name\` fails — $headline"
        local body
        body="$(cat <<EOF
<!-- ci-triage key=$key workflow=$workflow branch=$branch run=$run_id at=$created_at -->

A scheduled triage found this failing on \`$branch\`:

- workflow: **$workflow**
- job: \`$job_name\`
- conclusion: \`$conclusion\`
- run: $url (+$SINCE_HOURS h window)

### What the job reported

\`\`\`
$signature
\`\`\`

### Why this exists

Filed by \`scripts/ci_failure_triage.sh\` (workflow \`CI self-heal\`), the CI twin of
the mutation ratchet: the failure is written down where a human will see it
instead of scrolling out of a run list. This issue closes itself the first time
\`$workflow\` goes green on \`$branch\` again — no one has to remember to tidy up.

If the signature above is a flake rather than a defect, close this issue with why;
the same failure returning reopens the record under a new key.
EOF
)"
        record_issue "$key" "$workflow" "$branch" "$run_id" "$created_at" "$url" "$title" "$body"
        known="$known
$key	(new)"
        filed=$((filed + 1))
    done <<< "$2"
    log "filed $filed new issue(s) (cap $MAX_ISSUES)"
}

# A fixed failure closes its own issue: the reviewer does not have to watch.
close_recovered() {
    local closed=0
    while IFS=$'\t' read -r number body; do
        [ -z "$number" ] && continue
        [ "$closed" -ge "$MAX_CLOSE" ] && break

        local parsed workflow branch at
        parsed="$(printf '%s' "$body" | python3 -c '
import re, sys
body = sys.stdin.read()
m = re.search(r"ci-triage key=([0-9a-f]+) workflow=(.*?) branch=(.*?) run=(\d+) at=([0-9T:+\-.Z]+)", body)
print("\t".join(m.group(2, 3, 5)) if m else "")
')"
        [ -z "$parsed" ] && continue
        IFS=$'\t' read -r workflow branch at <<< "$parsed"

        # `gh run list` takes `--jq` but NOT `--arg` (that is a jq CLI flag): the
        # old form `--jq --arg at "$at" …` made gh answer `unknown command "at"`
        # and exit 1, and the `2>/dev/null || true` beside it turned that into an
        # empty result — so no recovered issue ever closed and the fallback read
        # as "nothing recovered yet" (zuraffa_core#134). The comparison therefore
        # runs where the timestamp is an argument rather than filter source:
        # gh is asked for the newest successful runs, and python3 — already a
        # hard dependency of this script — keeps the first one that started
        # after the failure's marker.
        # stderr goes to its own file, never into the payload: gh writes
        # warnings on stderr, and a warning merged into `[` makes json.load
        # fail, `runs` empty, and the pass report `closed 0` with exit 0 —
        # byte-for-byte the silence this fix exists to remove.
        local green_json green green_err
        # A failed `mktemp` must skip one issue, not kill the run: `2>""` is an
        # ambiguous redirect, which `set -e` makes fatal.
        green_err="$(mktemp)" || continue
        if ! green_json="$(gh run list --repo "$REPO" --workflow "$workflow" \
                --branch "$branch" --status success --limit 5 \
                --json startedAt,createdAt,url 2>"$green_err")"; then
            log "could not read successful runs of '$workflow' on '$branch': $(cat "$green_err")"
            rm -f "$green_err"
            continue
        fi
        rm -f "$green_err"
        green="$(printf '%s' "$green_json" | python3 -c '
import datetime, json, sys

def parse(stamp):
    try:
        when = datetime.datetime.fromisoformat(str(stamp).replace("Z", "+00:00"))
    except ValueError:
        return None
    # A hand-edited marker can carry no offset; assume UTC rather than raise
    # TypeError against the aware stamps gh returns, which killed the run.
    return when if when.tzinfo else when.replace(tzinfo=datetime.timezone.utc)

since = parse(sys.argv[1])
if since is None:
    print("skipping issue: unparseable ci-triage marker timestamp", file=sys.stderr)
    raise SystemExit(0)
try:
    runs = json.load(sys.stdin)
except ValueError:
    # A `gh` wrapper, an updater notice, or a proxy writing a banner to stdout
    # reproduces the original symptom byte for byte — an empty `runs` prints
    # nothing, closes nothing, and exits 0. Say so, as the gh failure above does.
    print("skipping issue: unreadable successful-runs payload", file=sys.stderr)
    raise SystemExit(0)
# `startedAt` is what moves on "Re-run failed jobs" / "Re-run all jobs", while
# `createdAt` is the creation time of the run and stays put — so a branch that
# recovered by re-running the failed job never looked recovered and its issue
# stayed open. Fall back to `createdAt` for a run that has not started yet.
# Both stamps carry the gh timezone, and the order is the newest-first one
# gh returned, so the first match is the run the old `head -1` picked.
recovered = []
for run in runs:
    when = parse(run.get("startedAt") or run.get("createdAt"))
    if when is not None and when > since:
        recovered.append(run)
print(recovered[0].get("url", "") if recovered else "")
' "$at")"
        [ -z "$green" ] && continue

        if [ "$DRY_RUN" = "1" ]; then
            log "would close #$number — $workflow green at $green"
        else
            gh issue close "$number" --repo "$REPO" \
                --comment "Recovered: \`$workflow\` is green on \`$branch\` at $green." >/dev/null
            log "closed #$number — $workflow green at $green"
        fi
        closed=$((closed + 1))
    done <<< "$1"
    log "closed $closed recovered issue(s)"
}

main() {
    ensure_label
    local found
    found="$(candidates)"
    if [ -z "$found" ]; then
        log "no failed run in the last ${SINCE_HOURS}h — nothing to file"
    else
        log "$(printf '%s\n' "$found" | wc -l | tr -d ' ') failed run(s) in the last ${SINCE_HOURS}h"
    fi

    local owned known
    # One query: the records feed both the dedupe keys and the close pass.
    owned="$(owned_issues)"
    known="$(printf '%s\n' "$owned" | python3 -c '
import re, sys
for line in sys.stdin:
    number, _, body = line.partition("\t")
    m = re.search(r"ci-triage key=([0-9a-f]+)", body)
    if m:
        print(m.group(1) + "\t" + number.strip())
')"

    file_new_failures "$known" "$found"
    close_recovered "$owned"
}

main
