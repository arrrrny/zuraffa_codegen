#!/usr/bin/env bash
# check_zorphy_parts.sh — the committed `.zorphy.dart` freshness gate
# (zuraffa_codegen#761).
#
# A `.zorphy.dart` part is generator output: `zorphy build` is its only author
# (AGENTS.md rule 12). A part committed under an older locked zorphy still
# compiles, so nothing else in the suite sees it, but it carries a stale wire
# codec, `copyWith` and boundary guard. The gate IS the diff: regenerate every
# part with the locked zorphy and fail if the working tree changed.
#
# `dart run` resolves the builder from pubspec.lock, so the regeneration uses
# the same zorphy CI resolves — never a global latest that would turn the gate
# red with no repo change.
#
# Usage:
#   scripts/check_zorphy_parts.sh
#
# Exit codes: 0 every committed part is byte-identical to the build output,
# 1 stale parts, 2 usage or environment error.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [ ! -f pubspec.lock ]; then
  echo "check_zorphy_parts: no pubspec.lock at $ROOT" >&2
  exit 2
fi

# Writes the parts in place (build_to: source); the diff below is the verdict.
dart run zorphy:zorphy_cli build

# The same build writes both generated surfaces: the colocated
# `*.zorphy.dart` parts and the `zorphy:zorphy_contract_test` suite under
# `test/contracts/` (build.yaml). Diff both, or a zorphy upgrade that rewrites
# the contract-test template leaves those files stale while this gate stays
# green.
changed="$(git status --porcelain -- '*.zorphy.dart' 'test/contracts/**/*.dart')"
if [ -n "$changed" ]; then
  echo "$changed"
  cat >&2 <<'MESSAGE'
check_zorphy_parts: committed zorphy build output is stale.

Regenerate it with the locked zorphy and commit the output:

  dart run zorphy:zorphy_cli build
  git add -- '*.zorphy.dart' 'test/contracts/**/*.dart'
MESSAGE
  exit 1
fi

echo "check_zorphy_parts: every committed zorphy build output (.zorphy.dart parts and test/contracts contract tests) is byte-identical to zorphy build output"
