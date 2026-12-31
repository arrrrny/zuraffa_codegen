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
#   cancel  an `in_progress` / `queued` / `waiting` run when its own branch has
#           a NEWER run, when its pull request is no longer open, or when it is
#           older than `--max-age-hours`. The newest run of a branch is kept
#           unless the pull-request or age rule applies: it is the verdict
#           somebody is waiting for.
#   delete  a `completed` run older than `--older-than` (30 days). The newest run
#           of each branch stays whatever its age, so the head verdict is still
#           readable, and a run that is not `completed` is never touched.
#
# Usage — the shape the scheduled workflows already call:
#   scripts/ci_queue_janitor.sh [--repo <owner/name>] [--owner <login>]
#                               [--dry-run] [--max-age-hours <n>]
#                               [--limit <n>]
#
# `--repo` defaults to $GITHUB_REPOSITORY. `--owner` without `--repo` cleans
# every repo that owner owns (account-wide): the local account scheduler uses
# that form. `--limit` becomes the engine's `--cap` (mutations per invocation,
# cancels first). `--max-age-hours` is forwarded to the engine when it knows
# the flag; an older engine falls back to supersession-only with a warning.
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
CI_VERSION="${ZURAFFA_CI_VERSION:-^1.5.14}"

REPO="${GITHUB_REPOSITORY:-}"
OWNER_ARG=""
DRY_RUN=0
CAP="${JANITOR_CAP:-1000}"
MAX_AGE_HOURS=0

while [ $# -gt 0 ]; do
    case "$1" in
        --repo) REPO="$2"; shift 2 ;;
        --owner) OWNER_ARG="$2"; shift 2 ;;
        --dry-run) DRY_RUN=1; shift ;;
        --max-age-hours) MAX_AGE_HOURS="$2"; shift 2 ;;
        --limit) CAP="$2"; shift 2 ;;
        --cap) CAP="$2"; shift 2 ;;
        -h|--help) sed -n '2,42p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "ci_queue_janitor: unknown argument: $1" >&2; exit 2 ;;
    esac
done

[ -n "$REPO" ] || [ -n "$OWNER_ARG" ] || { echo "ci_queue_janitor: no --repo, --owner or GITHUB_REPOSITORY" >&2; exit 2; }
command -v dart >/dev/null 2>&1 || { echo "ci_queue_janitor: dart is required" >&2; exit 2; }

if [ -n "$REPO" ]; then
    OWNER="${REPO%%/*}"
    NAME="${REPO##*/}"
else
    OWNER="$OWNER_ARG"
    NAME=""
fi
args=(janitor --owner "$OWNER" --older-than 30 --cap "$CAP")
if [ -n "$NAME" ]; then
    args+=(--repos "$OWNER/$NAME")
fi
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
    zci_cmd=(dart run zuraffa_ci:zci)
else
    activated="$(dart pub global list 2>/dev/null | awk '$1=="zuraffa_ci"{print $2; exit}')"
    if [ -z "$activated" ]; then
        echo "ci_queue_janitor: activating zuraffa_ci $CI_VERSION" >&2
        dart pub global activate zuraffa_ci "$CI_VERSION"
    fi
    zci_cmd=(dart pub global run zuraffa_ci:zci)
fi
# Forward --max-age-hours only when the engine knows it: a newly merged adapter
# must not fail its scheduled run on an engine release that predates the flag.
if [ "$MAX_AGE_HOURS" != "0" ]; then
    if "${zci_cmd[@]}" janitor --help 2>/dev/null | grep -q -- '--max-age-hours'; then
        args+=(--max-age-hours "$MAX_AGE_HOURS")
    else
        echo "ci_queue_janitor: the engine does not support --max-age-hours; the age rule is skipped" >&2
    fi
fi
"${zci_cmd[@]}" "${args[@]}"
status=$?
set -e

# Exit 3 means the shared rate budget was at its floor: the pass was skipped to
# protect the release train, not because this repository is broken. A scheduled
# housekeeping job should say so and stay green.
if [ "$status" -eq 3 ]; then
    echo "::warning::janitor stopped at the rate floor; nothing was cancelled or deleted"
    exit 0
fi
exit "$status"
