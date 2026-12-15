#!/usr/bin/env bash
# check_coverage.sh — the line-coverage gate, through `zuraffa_ci`.
#
# The gate itself lives in `zuraffa_ci` (`zci coverage`): one published
# implementation, a one-line adapter per repository. This file is that adapter —
# and this repository had no coverage gate at all, so it is also the whole of
# what was added locally. Nothing here measures anything: it hands off.
#
# The one exemption this package needs is the engine's default: zorphy's
# generator-input `$`-archetypes (`$ZfaEntitySymbol`, `$PairingFinding`, …) are
# build-time vocabulary whose hand-written bodies never run (zuraffa_core#94).
# The engine prints every exempted line as `exempt: <file>:<line> (<symbol>)`;
# the 12 ranges it names here are listed in the PR that wired this gate, copied
# from that output rather than invented. Every other uncovered line fails.
#
# What the engine does, i.e. what used to be ~120 lines in `zuraffa_core`:
#
#   * it runs the suite with coverage collection and formats the report to lcov;
#   * it measures ONLY this package's own `lib/` — the lcov also carries every
#     transitive dependency (pub-cache) and the test files themselves, and
#     summing those measures nothing;
#   * it closes the completeness hole: `dart test --coverage` records only the
#     files that were COMPILED, so a lib source no test imports is absent from
#     the report and would pass vacuously. A throwaway bootstrap test importing
#     every non-generated, non-`part of` lib source joins the same run. It lives
#     in a temp directory, never in this checkout — and the tree is
#     byte-identical afterwards;
#   * it names every uncovered line, and treats a red suite as no verdict at all.
#
# Usage:
#   bash scripts/check_coverage.sh [--min <percent>] [--lcov <path>]
#
# `--min` defaults to 100. The committed floor is `coverage-floor.txt`; CI reads
# it — `bash scripts/check_coverage.sh --min "$(cat coverage-floor.txt)"` — and
# `test/release/coverage_floor_ratchet_test.dart` is the ratchet that keeps that
# number from going down. `test/release/mutation_scope_inventory_test.dart`'s
# `mutationBacklogBudget` is the same idea for the mutation backlog.
#
# Exit codes: 0 pass (or nothing to cover yet), 1 below --min, 2 usage, 3 the
# suite itself failed red.
#
# Where the engine comes from, in order:
#   1. $ZURAFFA_CI_PACKAGE        — an explicit checkout
#   2. a sibling ../zuraffa_ci    — the usual development layout
#   3. the published package      — `dart pub global activate` once, then run
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CI_VERSION="${ZURAFFA_CI_VERSION:-^0.5.0}"

MIN=100
LCOV="coverage/lcov.info"
while [ $# -gt 0 ]; do
    case "$1" in
        --min|--lcov)
            [ $# -ge 2 ] || { echo "check_coverage: $1 needs a value" >&2; exit 2; }
            if [ "$1" = --min ]; then MIN="$2"; else LCOV="$2"; fi
            shift 2 ;;
        # The header is the usage text; print it up to the first non-comment
        # line so it cannot drift out of sync with a fixed line range.
        -h|--help)
            awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$0"
            exit 0 ;;
        *) echo "check_coverage: unknown argument: $1" >&2; exit 2 ;;
    esac
done

command -v dart >/dev/null 2>&1 || { echo "check_coverage: dart is required" >&2; exit 2; }

args=(coverage --min "$MIN" --lcov "$LCOV")

PACKAGE_DIR=""
if [ -n "${ZURAFFA_CI_PACKAGE:-}" ]; then
    PACKAGE_DIR="$ZURAFFA_CI_PACKAGE"
elif [ -f "$ROOT_DIR/../zuraffa_ci/pubspec.yaml" ]; then
    PACKAGE_DIR="$ROOT_DIR/../zuraffa_ci"
fi

if [ -n "$PACKAGE_DIR" ] && [ -d "$PACKAGE_DIR" ]; then
    # The value may be relative to the invocation directory, but it is used
    # again from $ROOT_DIR below; normalize it once so it means one directory.
    PACKAGE_DIR="$(cd "$PACKAGE_DIR" && pwd)"
fi

if [ -n "$PACKAGE_DIR" ]; then
    if [ ! -f "$PACKAGE_DIR/pubspec.yaml" ]; then
        echo "check_coverage: no zuraffa_ci at $PACKAGE_DIR" >&2
        echo "check_coverage: unset ZURAFFA_CI_PACKAGE or point it at a checkout" >&2
        exit 2
    fi
    cd "$PACKAGE_DIR"
    # Name the revision being run. The ceiling keeps `git rev-parse` inside the
    # package: without it a package that is not its own checkout reports the
    # consumer's HEAD.
    echo "check_coverage: zuraffa_ci $(GIT_CEILING_DIRECTORIES="$PWD/.." git rev-parse --short HEAD 2>/dev/null || echo unknown)" >&2
    # `zci coverage` measures the package it is STARTED in, so run from the
    # consumer root. The sibling's entrypoint is addressed by path: its own
    # package config resolves there, while `dart run zuraffa_ci:zci` would
    # resolve from this package, which does not depend on zuraffa_ci.
    cd "$ROOT_DIR"
    exec dart run "$PACKAGE_DIR/bin/zci.dart" "${args[@]}"
fi

# The activation is checked against $CI_VERSION rather than merely for
# presence. A machine that once activated an older release would otherwise
# keep running that release forever - `--help` succeeds, so nothing
# re-activates - and the fleet splits into engines that disagree about what
# CI means.
ge() { # $1 >= $2, as major.minor.patch
    local want_i have_i
    for i in 1 2 3; do
        have_i="$(printf '%s' "$1" | cut -d. -f"$i")"
        want_i="$(printf '%s' "$2" | cut -d. -f"$i")"
        have_i="${have_i%%[!0-9]*}"; have_i="${have_i:-0}"
        want_i="${want_i%%[!0-9]*}"; want_i="${want_i:-0}"
        [ "$have_i" -gt "$want_i" ] && return 0
        [ "$have_i" -lt "$want_i" ] && return 1
    done
    return 0
}
satisfies() { # $1 = activated, $2 = the ^X.Y.Z requirement
    local w_major="${2#^}"
    w_major="${w_major%%.*}"
    local w_rest="${2#^}"; w_rest="${w_rest#*.}"
    local w_minor="${w_rest%%.*}"
    local upper
    ge "$1" "${2#^}" || return 1
    # The upper bound is exclusive: ^0.2.0 means < 0.3.0, not <= 0.3.0.
    if [ "$w_major" -eq 0 ]; then
        upper="0.$((w_minor + 1)).0"
    else
        upper="$((w_major + 1)).0.0"
    fi
    ! ge "$1" "$upper"
}

activated="$(dart pub global list 2>/dev/null | awk '$1=="zuraffa_ci"{print $2; exit}')"
if [ -z "$activated" ] || ! satisfies "$activated" "$CI_VERSION"; then
    echo "check_coverage: activating zuraffa_ci $CI_VERSION (had ${activated:-none})" >&2
    dart pub global activate zuraffa_ci "$CI_VERSION"
fi

cd "$ROOT_DIR"
exec dart pub global run zuraffa_ci:zci "${args[@]}"
