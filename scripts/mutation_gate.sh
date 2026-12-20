#!/usr/bin/env bash
# Thin adapter over the shared gate (`zuraffa_mutation_gate`).
#
# Scope parsing, shard partition, manifest emission, report grading, diff scoping
# and engine execution live in the published package. This file holds only this
# repository's configuration and evidence checks.
#
# Usage:
#   scripts/mutation_gate.sh [--base <ref>] [--head <ref>] [--report <xml>]
#                            [--scope <xml>] [--require-report]
#                            [--shard <i>/<n>] [--emit-shard-config <i>/<n> <out>]
#                            [--emit-changed-config <out>]
#   scripts/mutation_gate.sh --changed-only --base <ref> --head <ref> \
#       --run mutation-scope.xml --out mutation-out/pr \
#       --coverage coverage/lcov.info \
#       --engine-arg=--select-tests=imports \
#       --engine-arg=--fail-fast-tests \
#       --engine-arg=--coverage=coverage/lcov.info \
#       --engine-arg=--cache=.dart_tool/mutation_cache
#   scripts/mutation_gate.sh --measure-weights <table> --out <dir>
#   scripts/mutation_gate.sh --weights <table> --emit-shard-plan <i>/<n>
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"

# Generated outputs are not hand-written mutation targets. Their contracts are
# regenerated and checked separately by scripts/check_zorphy_parts.sh.
EXCLUDES=(
    'lib/**/*.zorphy.dart'
    'lib/**/*.g.dart'
    'lib/**/*.zfa.dart'
)

args=()
have_scope=0
have_lib=0
report=""
sweep=0
out="mutation-out"
coverage=""
TARGET="$(pwd)"

while [ "$#" -gt 0 ]; do
    case "$1" in
        --base|--head|--weights|--measure-weights|--emit-shard-plan)
            args+=("$1" "$2"); shift 2 ;;
        --out)
            out="$2"; args+=(--out "$2"); shift 2 ;;
        --run)
            sweep=1; args+=(--run "$2"); have_scope=1; shift 2 ;;
        --changed-only)
            sweep=1; args+=(--changed-only); shift ;;
        --engine-arg)
            case "$2" in
                --coverage=*) coverage="${2#*=}" ;;
            esac
            args+=(--engine-arg "$2")
            shift 2
            ;;
        --engine-arg=*)
            case "$1" in
                --engine-arg=--coverage=*) coverage="${1#--engine-arg=--coverage=}" ;;
            esac
            args+=("$1")
            shift
            ;;
        --coverage)
            coverage="$2"; shift 2 ;;
        --report)
            report="$2"; args+=(--report "$2"); shift 2 ;;
        --scope)
            args+=(--config "$2"); have_scope=1; shift 2 ;;
        --lib-path)
            args+=(--lib-path "$2"); have_lib=1; shift 2 ;;
        --require-report|--require-cover|--strict|--json|--list-scope|--allow-dirty)
            args+=("$1"); shift ;;
        --include-generated)
            args+=(--include-generated); shift ;;
        --shard)
            args+=(--shard "$2"); shift 2 ;;
        --emit-shard-config)
            args+=(--emit-shard-config "$2" --emit-out "$3"); shift 3 ;;
        --emit-changed-config)
            args+=(--emit-changed-config "$2"); shift 2 ;;
        --command-timeout)
            args+=(--command-timeout "$2"); shift 2 ;;
        *)
            echo "mutation_gate: unknown argument: $1" >&2; exit 2 ;;
    esac
done

[ "$have_scope" -eq 0 ] && args+=(--config mutation-scope.xml)
[ "$have_lib" -eq 0 ] && args+=(--lib-path lib)
for glob in "${EXCLUDES[@]}"; do args+=(--exclude "$glob"); done

emit=0
for a in "${args[@]}"; do
    case "$a" in
        --emit-shard-config|--emit-shard-plan|--emit-changed-config|\
            --measure-weights|--list-scope) emit=1 ;;
    esac
done

if [ "$sweep" -eq 1 ] && [ -n "$coverage" ]; then
    head="$(git -C "$TARGET" rev-parse HEAD)"
    marker="${coverage%.info}.head"
    if [ ! -f "$TARGET/$coverage" ] || [ ! -f "$TARGET/$marker" ] || \
        [ "$(cat "$TARGET/$marker")" != "$head" ]; then
        echo "mutation_gate: FAIL — coverage evidence does not match HEAD; run scripts/check_coverage.sh first" >&2
        exit 1
    fi
fi
if [ "$sweep" -eq 1 ] && [ "$emit" -eq 0 ] && [ -d "$TARGET/$out" ]; then
    for evidence in mutation-test.xunit.xml mutation-test-report.json mutation-test-report.html; do
        if [ -f "$TARGET/$out/$evidence" ]; then
            echo "mutation_gate: FAIL — refusing to grade a stale $evidence in $out; remove the previous sweep output first" >&2
            exit 1
        fi
    done
fi
if [ "$emit" -eq 0 ] && [ "$sweep" -eq 0 ]; then
    [ -z "$report" ] && report="mutation-out/mutation-test.xunit.xml" && args+=(--report "$report")
    args+=(--require-cover)
    args+=(--allow-zero-mutants)
    args+=(--zero-mutant-evidence "$(dirname "$report")/mutation-test-report.html")
    args+=(--head-marker "$(dirname "$report")/mutation-run.head")
    if [ -f "$report" ] && [ ! -f "$(dirname "$report")/mutation-test-report.html" ]; then
        echo "mutation_gate: FAIL — HTML completeness report is missing at $(dirname "$report")/mutation-test-report.html" >&2
        exit 1
    fi
fi
if [ "$sweep" -eq 1 ]; then
    args+=(--require-cover --allow-zero-mutants)
    args+=(--zero-mutant-evidence "$out/mutation-test-report.html")
fi

cd "$REPO_ROOT"
exec dart run zuraffa_mutation_gate:zmutation_gate --root "$TARGET" "${args[@]}"
