#!/usr/bin/env bash
# Run one bounded suite with package-scoped coverage and fresh-head evidence.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATH="${PUB_CACHE:-$HOME/.pub-cache}/bin:$PATH"
export PATH
: "${ZURAFFA_CI_VERSION:=^1.5.14}"
export ZURAFFA_CI_VERSION

MIN=100
LCOV="coverage/lcov.info"
EXTRA=()
HAVE_BATCH=0
while [ "$#" -gt 0 ]; do
    case "$1" in
        --min)
            MIN="$2"
            shift 2
            ;;
        --lcov)
            LCOV="$2"
            shift 2
            ;;
        --min=*)
            MIN="${1#*=}"
            shift
            ;;
        --lcov=*)
            LCOV="${1#*=}"
            shift
            ;;
        --batch-size|--batch-size=*)
            HAVE_BATCH=1
            EXTRA+=("$1")
            if [ "$1" = "--batch-size" ]; then
                EXTRA+=("$2")
                shift 2
            else
                shift
            fi
            ;;
        -h|--help)
            echo "usage: check_coverage.sh [--min percent] [--lcov path] [zci coverage options]"
            exit 0
            ;;
        *)
            EXTRA+=("$1")
            shift
            ;;
    esac
done

ARGS=(coverage --min "$MIN" --lcov "$LCOV")
[ "$HAVE_BATCH" -eq 1 ] || ARGS+=(--batch-size 16)
if [ "${#EXTRA[@]}" -gt 0 ]; then
    ARGS+=("${EXTRA[@]}")
fi

if [ -n "${ZURAFFA_CI_PACKAGE:-}" ]; then
    case "$ZURAFFA_CI_PACKAGE" in
        /*) PACKAGE_DIR="$ZURAFFA_CI_PACKAGE" ;;
        *) PACKAGE_DIR="$PWD/$ZURAFFA_CI_PACKAGE" ;;
    esac
    if [ ! -f "$PACKAGE_DIR/pubspec.yaml" ]; then
        echo "check_coverage: no zuraffa_ci at $PACKAGE_DIR" >&2
        exit 2
    fi
    COMMAND=(dart run "$PACKAGE_DIR/bin/zci.dart")
else
    . "$ROOT_DIR/scripts/zci_engine.sh"
    zci_engine_guard || exit 2
    COMMAND=(dart pub global run zuraffa_ci:zci)
fi

cd "$ROOT_DIR"
rm -f "$LCOV"
MARKER_DIR="$(dirname "$LCOV")"
MARKER_BASE="$(basename "$LCOV")"
MARKER="$MARKER_DIR/${MARKER_BASE%.info}.head"
mkdir -p "$MARKER_DIR"
rm -f "$MARKER"
set +e
"${COMMAND[@]}" "${ARGS[@]}"
STATUS=$?
set -e
if [ "$STATUS" -ne 0 ]; then
    exit "$STATUS"
fi
if [ ! -s "$LCOV" ]; then
    echo "check_coverage: the engine did not produce a non-empty report at $LCOV" >&2
    exit 3
fi
git rev-parse HEAD > "$MARKER"
