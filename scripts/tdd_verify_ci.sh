#!/usr/bin/env bash
# Run `zfa tdd verify --branch`, post the verdict to the PR, and gate on it.
#
# zuraffa_codegen#1180: the fleet TDD gate's part 2 says a PR touching `lib/`
# must carry green `zfa tdd verify` evidence or an explicit waiver. This script
# is the one implementation both `.github/workflows/ci.yaml` and a local
# `scripts/local_ci.sh` run, so the two can never disagree about the verdict.
#
# The base ref comes from `GITHUB_BASE_REF` when GitHub sets it (a pull_request
# run) and falls back to `origin/HEAD`, then `master`, for a local run.
#
# The verdict is posted as a PR comment whenever a PR is in context
# (`GH_TOKEN` plus a pull request number in `GITHUB_EVENT_PATH`). A red verdict
# fails this script unless it is accepted by a recorded waiver: the tracked
# `.zfa/tdd-waiver.txt` entries are applied by the audit itself (a waived row
# stays visible and the audit turns green on its own). The legacy PR-body
# `test-after waiver: <reason>` line is still honoured as a fallback, and only
# when the audit actually produced a verdict (a repo-wide rule, not a per-file
# exemption): a waiver excuses a red verdict, never a missing one, so a crash
# of the audit itself stays a failure.
set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

base="${GITHUB_BASE_REF:-}"
if [ -z "$base" ]; then
  base="$(
    git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null |
      sed 's#^origin/##'
  )"
fi
base="${base:-master}"
git fetch --quiet origin "$base" || true

log="$(mktemp)"
dart run bin/zfa.dart tdd verify --branch --base "origin/$base" 2>&1 | tee "$log"
code="${PIPESTATUS[0]}"

# The PR the verdict belongs to: the event payload in Actions, or the open PR
# of the current branch for a local run (so a local run honours the same
# waiver). Posting stays Actions-only: a local run has no business writing to
# the PR.
pr=""
if [ -n "${GITHUB_EVENT_PATH:-}" ] && [ -f "${GITHUB_EVENT_PATH}" ]; then
  pr="$(jq -r '.pull_request.number // empty' "$GITHUB_EVENT_PATH" 2>/dev/null)"
fi
if [ -z "$pr" ] && command -v gh >/dev/null 2>&1; then
  branch="$(git branch --show-current 2>/dev/null)"
  if [ -n "$branch" ]; then
    pr="$(gh pr list --head "$branch" --state open --json number --jq '.[0].number' 2>/dev/null || true)"
  fi
fi

# True when the body carries a `test-after waiver:` line that is outside any
# fenced code block and has a non-empty reason. Blank-reason and fenced lines
# do not waive: honouring them let a PR hide a red verdict behind a literal
# (#2148). A blank line outside a fence is reported on stderr so the author
# sees why it was ignored.
_has_usable_test_after_waiver() {
  awk '
    /^[[:space:]]*(```|~~~)/ { infence = !infence; next }
    !infence && /^[[:space:]]*test-after waiver:[[:space:]]*$/ {
      print "warning: ignoring a blank test-after waiver line (needs a reason)" > "/dev/stderr"
      next
    }
    !infence && /^[[:space:]]*test-after waiver:[[:space:]]*[^[:space:]]/ { found = 1 }
    END { exit found ? 0 : 1 }
  '
}

# Legacy fallback only: the supported waiver is `.zfa/tdd-waiver.txt`, which
# the audit itself applies. The PR body's `test-after waiver:` line still
# excuses a red verdict so an in-flight PR does not lose its gate — but only a
# line outside any fenced code block carrying a non-empty reason (#2148).
waived=0
if [ -n "$pr" ]; then
  body="$(gh pr view "$pr" --json body --jq .body 2>/dev/null || true)"
  if printf '%s' "$body" | _has_usable_test_after_waiver; then
    # Only waive a verdict the audit actually produced: the evidence line is
    # printed on PASS and on FAIL, and absent when the audit crashed.
    if grep -q 'zfa tdd verify --branch:' "$log"; then
      waived=1
    fi
  fi
fi

if [ -n "$pr" ] && [ -n "${GITHUB_EVENT_PATH:-}" ]; then
  comment="$log.comment.md"
  {
    echo '### `zfa tdd verify --branch`'
    echo
    echo '```'
    cat "$log"
    echo '```'
    if [ "$code" -ne 0 ]; then
      echo
      if [ "$waived" -eq 1 ]; then
        echo 'The verdict is red; the PR body carries an explicit `test-after` waiver (legacy fallback), so the gate allows it.'
      else
        echo 'The verdict is red: record each accepted row in `.zfa/tdd-waiver.txt` (repo-tracked), or let the failing test land before the code.'
      fi
    fi
  } > "$comment"
  gh pr comment "$pr" --body-file "$comment" ||
    echo 'warning: could not post the verdict comment'
  rm -f "$comment"
fi
rm -f "$log"

if [ "$code" -ne 0 ] && [ "$waived" -ne 1 ]; then
  echo "tdd verify failed (exit $code) and no test-after waiver is recorded" >&2
  exit "$code"
fi
exit 0
