#!/usr/bin/env bash
# Run this repository's GitHub Actions workflows through zuraffa_ci.
# The full pull_request workflow is budgeted for 150m: verify's 120m job
# timeout (the >45m coverage suite, #1258) plus the remaining jobs.
# gate-timeout: 9000
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATH="${PUB_CACHE:-$HOME/.pub-cache}/bin:$PATH"
export PATH
: "${ZURAFFA_CI_VERSION:=^1.5.1}"
export ZURAFFA_CI_VERSION

if [ -n "${ZURAFFA_CI_PACKAGE:-}" ]; then
    case "$ZURAFFA_CI_PACKAGE" in
        /*) PACKAGE_DIR="$ZURAFFA_CI_PACKAGE" ;;
        *) PACKAGE_DIR="$PWD/$ZURAFFA_CI_PACKAGE" ;;
    esac
    if [ ! -f "$PACKAGE_DIR/pubspec.yaml" ]; then
        echo "local_ci: no zuraffa_ci at $PACKAGE_DIR" >&2
        exit 2
    fi
    cd "$ROOT_DIR"
    exec dart run "$PACKAGE_DIR/bin/local_ci.dart" --repo "$ROOT_DIR" "$@"
fi

. "$ROOT_DIR/scripts/zci_engine.sh"
zci_engine_guard || exit 2
cd "$ROOT_DIR"
exec dart pub global run zuraffa_ci:local_ci --repo "$ROOT_DIR" "$@"
