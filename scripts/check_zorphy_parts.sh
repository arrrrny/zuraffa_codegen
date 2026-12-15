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

changed="$(git status --porcelain -- '*.zorphy.dart')"
if [ -n "$changed" ]; then
  echo "$changed"
  cat >&2 <<'MESSAGE'
check_zorphy_parts: committed `.zorphy.dart` parts are stale.

Regenerate them with the locked zorphy and commit the output:

  dart run zorphy:zorphy_cli build
  git add -- '*.zorphy.dart'
MESSAGE
  exit 1
fi

echo "check_zorphy_parts: every committed .zorphy.dart part is byte-identical to zorphy build output"
