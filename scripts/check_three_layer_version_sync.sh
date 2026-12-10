#!/usr/bin/env bash
#
# check_three_layer_version_sync.sh — ZCG-016 (arrrrny/zuraffa_codegen#91)
#
# Asserts, on the REAL version line, that the three Layer packages which ship
# together stay in version parity:
#
#   Layer 1  zuraffa_core      (hosted on pub.dev, 8.0.0-dev.N)
#   Layer 2  zuraffa_codegen   (this package)
#   Layer 3  zuraffa
#
# The expected version is ALWAYS an argument — never hard-coded to a past
# release. The #48 defect asserted `8.0.0-dev.0`, a downgrade that can never be
# green because `zuraffa` already publishes `8.0.0-dev.1`. All three layers are
# hosted now, so the default publish chain is core → codegen → zuraffa; a
# `publish_to: none` package named in a chain is still a hard failure (the
# guard that protected the bootstrapping era stays as a negative control).
#
# Usage:
#   check_three_layer_version_sync.sh <expected-version> [--root <dir>]
#                                       [--publish-chain <pkg,...>]
#
#   <expected-version>  version every Layer package must report (e.g. 8.0.0-dev.1)
#   --root <dir>        directory that holds zuraffa_codegen's pubspec.yaml. The
#                       sibling `zuraffa/` monorepo is resolved one level up
#                       (`<dir>/../zuraffa`). Defaults to this package's
#                       checkout — the parent of this script's directory.
#   --publish-chain     explicit comma-separated publish order. Defaults to the
#                       registry packages in dependency order (core → codegen →
#                       zuraffa — all three are hosted). A publish_to:none
#                       package named here is a HARD failure.
#
# Exit codes: 0 all in sync; 1 a mismatch or a none package in the chain;
#             2 a usage error.
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
usage: check_three_layer_version_sync.sh <expected-version> [--root <dir>]
                                       [--publish-chain <pkg,...>]

  <expected-version>  version every Layer package must report (e.g. 8.0.0-dev.1)
  --root <dir>        directory holding zuraffa_codegen's pubspec.yaml; the
                      sibling zuraffa/ monorepo is resolved one level up
                      (default: this package's checkout)
  --publish-chain     explicit comma-separated publish order; defaults to the
                      registry packages in dependency order. A publish_to:none
                      package named here is a hard failure.
EOF
}

EXPECTED=""
ROOT=""
PUBLISH_CHAIN=""

while [ $# -gt 0 ]; do
  case "$1" in
    --root)
      [ $# -ge 2 ] || { echo "error: --root needs a value" >&2; usage; exit 2; }
      ROOT="$2"; shift 2 ;;
    --publish-chain)
      [ $# -ge 2 ] || { echo "error: --publish-chain needs a value" >&2; usage; exit 2; }
      PUBLISH_CHAIN="$2"; shift 2 ;;
    -h|--help)
      usage; exit 0 ;;
    -*)
      echo "error: unknown option $1" >&2; usage; exit 2 ;;
    *)
      if [ -z "$EXPECTED" ]; then
        EXPECTED="$1"
      else
        echo "error: unexpected argument $1" >&2; usage; exit 2
      fi
      shift ;;
  esac
done

if [ -z "$EXPECTED" ]; then
  echo "error: missing <expected-version> argument" >&2
  usage
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -z "$ROOT" ]; then
  # scripts/ lives at <codegen>/scripts, so the package root — where codegen's
  # own pubspec.yaml sits — is the parent of this script's directory. The
  # sibling `zuraffa/` monorepo is one level above that.
  ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
fi

# pkg_field <pubspec-path> <key> — the first top-level (unindented) scalar.
pkg_field() {
  local file="$1" key="$2"
  [ -f "$file" ] || return 0
  sed -n "s/^${key}:[[:space:]]*//p" "$file" | head -n1 | sed 's/[[:space:]]*$//'
}

# is_registry <pubspec-path> — succeeds (exit 0) when publish_to is a registry,
# i.e. anything other than `none`. An absent publish_to defaults to the registry.
is_registry() {
  local pt
  pt="$(pkg_field "$1" publish_to)"
  [ "$pt" != "none" ]
}

CODEGEN_PUBSPEC="$ROOT/pubspec.yaml"

# The kernel is its own repository (`arrrrny/zuraffa_core`) beside this one, not
# a directory inside the `zuraffa` monorepo: it moved out before the v8 line
# shipped, and the nested path this script used to read no longer exists. The
# nested location is still honoured second, so a checkout that carries the older
# layout keeps working.
CORE_PUBSPEC="$ROOT/../zuraffa_core/pubspec.yaml"
[ -f "$CORE_PUBSPEC" ] || CORE_PUBSPEC="$ROOT/../zuraffa/zuraffa_core/pubspec.yaml"

ZURAFFA_PUBSPEC="$ROOT/../zuraffa/pubspec.yaml"

# pkg_pubspec <pkg> — the pubspec path for one of the three Layer packages.
# A plain case (not an associative array) so the script runs on stock macOS
# bash 3.2, which has no `declare -A`.
pkg_pubspec() {
  case "$1" in
    zuraffa_codegen) echo "$CODEGEN_PUBSPEC" ;;
    zuraffa_core)    echo "$CORE_PUBSPEC" ;;
    zuraffa)         echo "$ZURAFFA_PUBSPEC" ;;
    *)               echo "" ;;
  esac
}
# Dependency (publish) order: core → codegen → zuraffa.
PARITY_ORDER=(zuraffa_core zuraffa_codegen zuraffa)

fail=0
echo "expected version: $EXPECTED"
echo "root: $ROOT"

# 1) Version parity across the three Layer packages.
for pkg in "${PARITY_ORDER[@]}"; do
  file="$(pkg_pubspec "$pkg")"
  if [ ! -f "$file" ]; then
    echo "MISMATCH $pkg: pubspec not found at $file (expected $EXPECTED)" >&2
    fail=1
    continue
  fi
  found="$(pkg_field "$file" version)"
  if [ "$found" != "$EXPECTED" ]; then
    echo "MISMATCH $pkg: expected $EXPECTED, found ${found:-<none>}" >&2
    fail=1
  else
    echo "ok $pkg $found"
  fi
done

# 2) Publish chain — registry packages only, in dependency order, unless the
#    caller pinned an explicit chain.
if [ -z "$PUBLISH_CHAIN" ]; then
  chain=()
  for pkg in "${PARITY_ORDER[@]}"; do
    if is_registry "$(pkg_pubspec "$pkg")"; then
      chain+=("$pkg")
    fi
  done
else
  IFS=',' read -ra chain <<< "$PUBLISH_CHAIN"
fi

# 3) No publish_to:none package may appear in the publish chain — a chain that
#    must start (or step) through an unpublishable package cannot publish.
for pkg in "${chain[@]}"; do
  file="$(pkg_pubspec "$pkg")"
  if [ -n "$file" ] && [ -f "$file" ] && ! is_registry "$file"; then
    echo "ERROR $pkg has publish_to: none but is in the publish chain" >&2
    fail=1
  fi
done

echo "publish chain: ${chain[*]:-<empty>}"

if [ "$fail" -ne 0 ]; then
  echo "version-sync check FAILED" >&2
  exit 1
fi
echo "version-sync check OK"
