#!/usr/bin/env bash
# Run this repository's pull-request CI locally, through `zuraffa_ci`.
#
# The model — workflow parsing, the job graph, expression expansion, verdicts —
# lives in the `zuraffa_ci` package so the four repositories cannot drift into
# four forked simulators. What stays here is nothing: this repository's own
# `.github/workflows/` is the configuration.
#
# The mutation sweeps are excluded by default because they are the only jobs
# measured in hours; `--include-mutation` runs them, `--dry-run` prints the plan
# with a cost hint per job.
#
# Usage:
#   scripts/local_ci.sh                        # every pull_request job but the sweeps
#   scripts/local_ci.sh --dry-run              # the plan, with cost hints
#   scripts/local_ci.sh --job test --job format
#   scripts/local_ci.sh --merge-with origin/master   # grade the merge result
#   scripts/local_ci.sh --json                 # machine-readable report
#
# Where the package lives:
#   ZURAFFA_CI_PACKAGE=/path/to/zuraffa_ci scripts/local_ci.sh
# defaults to a sibling checkout next to this repository.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CI_PACKAGE="${ZURAFFA_CI_PACKAGE:-$ROOT_DIR/../zuraffa_ci}"

if [ ! -f "$CI_PACKAGE/pubspec.yaml" ]; then
    echo "local_ci: zuraffa_ci not found at $CI_PACKAGE" >&2
    echo "local_ci: set ZURAFFA_CI_PACKAGE to the package checkout" >&2
    exit 2
fi

cd "$CI_PACKAGE"
exec dart run zuraffa_ci:local_ci --repo "$ROOT_DIR" "$@"
