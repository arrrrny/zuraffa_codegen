#!/usr/bin/env bash
# Thin adapter over the shared gate (`zuraffa_mutation_gate`).
#
# The model — scope parsing, shard partition and manifest emission, report
# grading, the generated-output policy and `mutation_test` execution — lives in
# the published package, the same one `zorphy` and `zuraffa_core` run. What
# stays here is this repository's configuration: which manifest, which report
# pair, and which trees are in scope.
#
# There is no engine here any more. This repo used to carry its own textual
# mutant runner (`lib/src/mutation/`), which applied mutants itself and spawned
# `dart test` per mutant — a third engine, a second scope resolver and a second
# report model. `mutation_test` does the same work with a coverage pass and an
# xunit report the package already grades, so the runner is gone.
#
# Usage:
#   scripts/mutation_gate.sh
#     Gate the diff, as CI does:
#       [--base <ref>] [--head <ref>] [--report <xml>] [--require-report]
#       [--shard <i>/<n>]
#                            (`--shard` sweeps a slice for `--run` and
#                            planning; it cannot grade a report — grade the
#                            config the sweep wrote, via `--scope`. Gate 0.6.0.)
#   scripts/mutation_gate.sh --emit-shard-config <i>/<n> <out.xml>
#   scripts/mutation_gate.sh --emit-changed-config <out.xml> --base <ref> --head <ref>
#     The slice a pushed range touches, for a push sweep that costs the diff.
#   scripts/mutation_gate.sh --list-scope
#   scripts/mutation_gate.sh --measure-weights <table> --out <dir>
#     Census: sweep with a no-op test command and record each file's mutant
#     count. The table is the CI artifact the shards partition by.
#   scripts/mutation_gate.sh --weights <table> --emit-shard-plan <i>/<n>
#     Print shard `i` of `n` by measured mass (files + total), so a shard's
#     assignment is visible in the log instead of implied by arithmetic.
#   scripts/mutation_gate.sh --run <mutation_test config>
#     Sweep and grade in one step (the package drives `mutation_test`).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"

args=()
have_scope=0
have_lib=0
report=""

while [ $# -gt 0 ]; do
    case "$1" in
        --base|--head|--run|--out|--weights|--measure-weights|--emit-shard-plan)
            args+=("$1" "$2"); shift 2 ;;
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
        # The push half of the gate: write a manifest of just the scoped files
        # `--base`/`--head` touch, so a post-merge run costs the diff instead of
        # the whole scope. The path is the caller's (CI writes it beside the
        # manifest the sweep will then be handed).
        --emit-changed-config)
            args+=(--emit-changed-config "$2"); shift 2 ;;
        --command-timeout)
            # Bound each mutant's test command in the manifest this run emits, so a
            # machine sweeping several shards at once does not turn verdicts into
            # timeouts. Falls back to $MUTATION_COMMAND_TIMEOUT in the package.
            args+=(--command-timeout "$2"); shift 2 ;;
        *)
            echo "mutation_gate: unknown argument: $1" >&2; exit 2 ;;
    esac
done

[ "$have_scope" -eq 0 ] && args+=(--config mutation-scope.xml)
[ "$have_lib" -eq 0 ] && args+=(--lib-path lib)

# `--list-scope`, `--emit-shard-config` and `--run` never read a committed
# report; everything else is graded against the pair under `mutation-out/`.
emit=0
for a in "${args[@]}"; do
    case "$a" in
        --emit-shard-config|--emit-shard-plan|--emit-changed-config|\
            --measure-weights|--list-scope|--run) emit=1 ;;
    esac
done
if [ "$emit" -eq 0 ]; then
    [ -z "$report" ] && report="mutation-out/mutation-test.xunit.xml" && args+=(--report "$report")
    args+=(--require-cover)
    # A shard can own only pure barrels, whose sweep records zero mutants. The
    # waiver is evidence-backed: every scoped file needs a `0 / 0` row in the
    # HTML report, which an empty or truncated report cannot fake.
    args+=(--allow-zero-mutants)
    args+=(--zero-mutant-evidence "$(dirname "$report")/mutation-test-report.html")
    args+=(--head-marker "$(dirname "$report")/mutation-run.head")
fi

TARGET="$(pwd)"
cd "$REPO_ROOT"
exec dart run zuraffa_mutation_gate:zmutation_gate --root "$TARGET" "${args[@]}"
