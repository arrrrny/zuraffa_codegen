#!/usr/bin/env bash
# ci_queue_janitor.sh — this repository's scheduled CI cleanup, as an adapter.
#
# The model lives in `zuraffa_ci` (`zci janitor`): one published implementation,
# a one-line adapter per repository, so the four repos cannot drift into four
# forked janitors. This file finds the engine, names this repository, and passes
# the flags through.
#
# Why a queue needs cleaning at all: `concurrency: cancel-in-progress` only
# covers a ref somebody pushed again. A run left behind by a rebase, a
# force-push, a deleted branch or a merge is never reached by it and keeps its
# runner slot — and every run record keeps its artifacts, which is the small
# quota that eventually fails an upload. `zci janitor` therefore has two passes:
#
#   cancel  an `in_progress` / `queued` / `waiting` run whose own branch has a
#           NEWER run. The newest run of a branch is never cancelled: it is the
#           verdict somebody is waiting for.
#   delete  a `completed` run older than `--older-than` (30 days). The newest run
#           of each branch stays whatever its age, so the head verdict is still
#           readable, and a run that is not `completed` is never touched.
#
# Usage — the shape the scheduled workflows already call:
#   scripts/ci_queue_janitor.sh [--repo <owner/name>] [--dry-run]
#                               [--max-age-hours <n>] [--limit <n>]
#
# `--repo` defaults to $GITHUB_REPOSITORY. `--limit` becomes the engine's `--cap`
# (mutations per invocation, cancels first). `--max-age-hours` has no equivalent:
# pass 1 cancels what a NEWER run superseded, not what is merely old, so a
# non-zero value warns rather than acting on its own.
#
# Without --dry-run the plan is applied. The plan, its per-repo counts and one
# audit line per mutation all go to stderr, so a job log is the record of what
# the run touched.
#
# Where the engine comes from, in order:
#   1. $ZURAFFA_CI_PACKAGE        — an explicit checkout
#   2. a sibling ../zuraffa_ci    — the usual development layout
#   3. the published package      — `dart pub global activate` once, then run
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CI_VERSION="${ZURAFFA_CI_VERSION:-^0.4.0}"

REPO="${GITHUB_REPOSITORY:-}"
DRY_RUN=0
CAP="${JANITOR_CAP:-1000}"
MAX_AGE_HOURS=0

while [ $# -gt 0 ]; do
    case "$1" in
        --repo) REPO="$2"; shift 2 ;;
        --dry-run) DRY_RUN=1; shift ;;
        --max-age-hours) MAX_AGE_HOURS="$2"; shift 2 ;;
        --limit) CAP="$2"; shift 2 ;;
        --cap) CAP="$2"; shift 2 ;;
        -h|--help) sed -n '2,40p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "ci_queue_janitor: unknown argument: $1" >&2; exit 2 ;;
    esac
done

[ -n "$REPO" ] || { echo "ci_queue_janitor: no --repo and no GITHUB_REPOSITORY" >&2; exit 2; }
command -v dart >/dev/null 2>&1 || { echo "ci_queue_janitor: dart is required" >&2; exit 2; }

if [ "$MAX_AGE_HOURS" != "0" ]; then
    echo "ci_queue_janitor: --max-age-hours $MAX_AGE_HOURS has no equivalent — zci" >&2
    echo "  janitor cancels what a newer run superseded, not what is old. Nothing" >&2
    echo "  was age-cancelled; --older-than deletes old COMPLETED runs instead." >&2
fi

OWNER="${REPO%%/*}"
NAME="${REPO##*/}"
args=(janitor --owner "$OWNER" --repos "$OWNER/$NAME" --older-than 30 --cap "$CAP")
if [ "$DRY_RUN" -eq 1 ]; then
    args+=(--dry-run)
else
    args+=(--yes)
fi

# `zci janitor` reads GITHUB_TOKEN, else `gh auth token`. In Actions the token
# arrives as GH_TOKEN, so promote it rather than depending on `gh` being logged
# in on the runner.
if [ -z "${GITHUB_TOKEN:-}" ] && [ -n "${GH_TOKEN:-}" ]; then
    export GITHUB_TOKEN="$GH_TOKEN"
fi

PACKAGE_DIR=""
if [ -n "${ZURAFFA_CI_PACKAGE:-}" ]; then
    PACKAGE_DIR="$ZURAFFA_CI_PACKAGE"
elif [ -f "$ROOT_DIR/../zuraffa_ci/pubspec.yaml" ]; then
    PACKAGE_DIR="$ROOT_DIR/../zuraffa_ci"
fi

set +e
if [ -n "$PACKAGE_DIR" ]; then
    if [ ! -f "$PACKAGE_DIR/pubspec.yaml" ]; then
        echo "ci_queue_janitor: no zuraffa_ci at $PACKAGE_DIR" >&2
        echo "ci_queue_janitor: unset ZURAFFA_CI_PACKAGE or point it at a checkout" >&2
        exit 2
    fi
    cd "$PACKAGE_DIR"
    echo "ci_queue_janitor: zuraffa_ci $(GIT_CEILING_DIRECTORIES="$PWD/.." git rev-parse --short HEAD 2>/dev/null || echo unknown)" >&2
    dart run zuraffa_ci:zci "${args[@]}"
    status=$?
else
    activated="$(dart pub global list 2>/dev/null | awk '$1=="zuraffa_ci"{print $2; exit}')"
    if [ -z "$activated" ]; then
        echo "ci_queue_janitor: activating zuraffa_ci $CI_VERSION" >&2
        dart pub global activate zuraffa_ci "$CI_VERSION"
    fi
    dart pub global run zuraffa_ci:zci "${args[@]}"
    status=$?
fi
set -e

# Exit 3 means the shared rate budget was at its floor: the pass was skipped to
# protect the release train, not because this repository is broken. A scheduled
# housekeeping job should say so and stay green.
if [ "$status" -eq 3 ]; then
    echo "::warning::janitor stopped at the rate floor; nothing was cancelled or deleted"
    exit 0
fi
exit "$status"
