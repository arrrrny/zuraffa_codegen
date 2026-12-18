#!/usr/bin/env bash
#
# release.sh — the local publish flow for zuraffa_codegen (issue #95).
#
# The fleet PUBLISH task invokes this script verbatim as:
#
#   ./scripts/release.sh <environment>
#
# where <environment> is one of the ZikZak Environment tiers:
# development, staging, production.
#
# What a release does, in order:
#   1. (production only) assert three-Layer version parity via
#      scripts/check_three_layer_version_sync.sh, when the sibling zuraffa/
#      monorepo is present — the carrier is version-locked with zuraffa_core
#      and zuraffa (arrrrny/zuraffa#2257).
#   2. Run the release gate — the SAME steps .github/workflows/release.yml
#      runs on a clean checkout (the fleet release-gate rule): resolve against
#      the committed lock, format, analyze --fatal-infos, test.
#   3. Publish to pub.dev on the 8.0.0-dev.N line:
#        development / staging  → `dart pub publish --dry-run` (verify only)
#        production             → `dart pub publish` then tag v<version> and
#                                 push the tag.
#
# This package publishes to a SINGLE registry (pub.dev): there is no separate
# staging registry, so staging == a production dry-run — the pass that must be
# green before a production publish. The <environment> token is validated and
# recorded, never used to pick a registry pub.dev does not have.
#
# Usage:
#   release.sh <environment> [--dry-run] [--version <v>] [--root <dir>]
#
#   <environment>   development | staging | production
#   --dry-run       print every step the release would take and change NOTHING
#                   (no file rewritten, no commit, no tag, no publish). This is
#                   the testable plan seam; it never touches the network.
#   --version <v>   release as version <v> (e.g. 8.0.0-dev.3). When it differs
#                   from the current pubspec version, the pubspec `version:` and
#                   lib/src/version.dart `packageVersion` are rewritten to <v>
#                   before the gate. Default: the current pubspec version.
#   --root <dir>    directory holding this package's pubspec.yaml. Defaults to
#                   the parent of this script's directory.
#
# Exit codes: 0 success; 1 a gate/publish failure; 2 a usage error.
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
usage: release.sh <environment> [--dry-run] [--version <v>] [--root <dir>]

  <environment>   development | staging | production
  --dry-run       print every step the release would take; change nothing
  --version <v>   release as version <v> (rewrites pubspec + version.dart)
  --root <dir>    directory holding this package's pubspec.yaml
                  (default: the parent of this script's directory)
EOF
}

ENVIRONMENT=""
DRY_RUN=false
VERSION=""
ROOT=""

# `--skip` (or SKIP_LOCAL_CHECKS=1) bypasses the check steps of the release
# gate and still publishes and tags. The bump, the sync, the lockfile
# resolves and the publish itself are never skipped, and every skipped step
# is printed at its step and again in the summary.
SKIP=false
[ "${SKIP_LOCAL_CHECKS:-0}" = "1" ] && SKIP=true

while [ $# -gt 0 ]; do
  case "$1" in
    --skip)
      SKIP=true; shift ;;
    --dry-run)
      DRY_RUN=true; shift ;;
    --version)
      [ $# -ge 2 ] || { echo "error: --version needs a value" >&2; usage; exit 2; }
      VERSION="$2"; shift 2 ;;
    --root)
      [ $# -ge 2 ] || { echo "error: --root needs a value" >&2; usage; exit 2; }
      ROOT="$2"; shift 2 ;;
    -h|--help)
      usage; exit 0 ;;
    -*)
      echo "error: unknown option $1" >&2; usage; exit 2 ;;
    *)
      if [ -z "$ENVIRONMENT" ]; then
        ENVIRONMENT="$1"
      else
        echo "error: unexpected argument $1" >&2; usage; exit 2
      fi
      shift ;;
  esac
done

case "$ENVIRONMENT" in
  development|staging|production) ;;
  "")
    echo "error: missing <environment> argument" >&2; usage; exit 2 ;;
  *)
    echo "error: unknown environment '$ENVIRONMENT' — expected one of: development, staging, production" >&2
    usage; exit 2 ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -z "$ROOT" ]; then
  # scripts/ lives at <pkg>/scripts, so the package root — where this package's
  # own pubspec.yaml sits — is the parent of this script's directory.
  ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
fi

PUBSPEC="$ROOT/pubspec.yaml"
VERSION_DART="$ROOT/lib/src/version.dart"

# pkg_field <pubspec-path> <key> — the first top-level (unindented) scalar.
pkg_field() {
  local file="$1" key="$2"
  [ -f "$file" ] || return 0
  sed -n "s/^${key}:[[:space:]]*//p" "$file" | head -n1 | sed 's/[[:space:]]*$//'
}

CURRENT_VERSION="$(pkg_field "$PUBSPEC" version)"
[ -n "$CURRENT_VERSION" ] || { echo "error: no version in $PUBSPEC" >&2; exit 1; }

# A --version value is sed-substituted into pubspec.yaml and version.dart, so a
# malformed value (spaces, quotes, empty) would corrupt both. Fail fast on
# anything that is not a dotted numeric [semver] version (e.g. 8.0.0-dev.3).
if [ -n "$VERSION" ] && ! printf '%s' "$VERSION" | grep -Eq '^[0-9]+(\.[0-9]+)*(-[0-9A-Za-z.-]+)?$'; then
  echo "error: invalid --version '$VERSION' — expected a semver like 8.0.0-dev.3" >&2
  exit 2
fi

RELEASE_VERSION="${VERSION:-$CURRENT_VERSION}"

# run <cmd...> — execute, or in dry-run just print the command.
run() {
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] $*"
  else
    echo "  \$ $*"
    "$@"
  fi
}

echo "release: zuraffa_codegen $RELEASE_VERSION → $ENVIRONMENT"
echo "root: $ROOT"
if [ "$DRY_RUN" = true ]; then
  echo "mode: dry-run (nothing will change)"
fi

# A version bump rewrites the two version sources of truth. In dry-run it is
# only announced.
if [ "$RELEASE_VERSION" != "$CURRENT_VERSION" ]; then
  echo "version bump: $CURRENT_VERSION → $RELEASE_VERSION"
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] rewrite version: in $PUBSPEC"
    echo "  [dry-run] rewrite packageVersion in $VERSION_DART"
  else
    # Rewrite only the top-level version: line, leaving the rest byte-identical.
    tmp="$(mktemp)"
    sed "s/^version:[[:space:]]*.*/version: $RELEASE_VERSION/" "$PUBSPEC" > "$tmp"
    mv "$tmp" "$PUBSPEC"
    tmp="$(mktemp)"
    sed "s/^const String packageVersion = .*/const String packageVersion = '$RELEASE_VERSION';/" \
      "$VERSION_DART" > "$tmp"
    mv "$tmp" "$VERSION_DART"
  fi
fi

# 1) Three-Layer parity — production only, and only when the sibling monorepo
#    is checked out. The parity gate lives in the sibling tree; a standalone
#    clone (the publish task's /tmp clone) does not carry it, so it is skipped
#    there rather than failing the carrier publish for a missing sibling.
SYNC_SCRIPT="$ROOT/scripts/check_three_layer_version_sync.sh"
CORE_PUBSPEC="$ROOT/../zuraffa/zuraffa_core/pubspec.yaml"
if [ "$ENVIRONMENT" = production ] && [ -f "$CORE_PUBSPEC" ]; then
  echo "three-layer version parity:"
  run bash "$SYNC_SCRIPT" "$RELEASE_VERSION" --root "$ROOT"
fi

# 2) The release gate — identical to .github/workflows/release.yml. In dry-run
#    the gate is announced but NOT executed: `dart pub get` mutates .dart_tool/
#    and may hit the network, which would break the "changes nothing / no
#    network" dry-run promise. The plan still lists every step.
#
#    The example resolve is part of the version bump: `example/` depends on
#    this package by `path: ../`, so `example/pubspec.lock` records the ROOT
#    manifest's version. The `--no-example` root resolve leaves that recording
#    stale, and the next `cd example && dart pub get --enforce-lockfile` (or
#    any consumer of the committed lock) fails with "Unable to satisfy
#    pubspec.yaml using pubspec.lock" — the drift class filed as #190.
echo "release gate:"
if [ "$DRY_RUN" = true ]; then
  echo "  [dry-run] ( cd $ROOT && dart pub get --enforce-lockfile --no-example )"
  echo "  [dry-run] ( cd $ROOT/example && dart pub get --enforce-lockfile )"
  echo "  [dry-run] ( cd $ROOT && dart format --set-exit-if-changed lib bin test )"
  echo "  [dry-run] ( cd $ROOT && dart analyze lib bin test --fatal-infos )"
  echo "  [dry-run] ( cd $ROOT && dart test -j 2 )"
else
  ( cd "$ROOT" && run dart pub get --enforce-lockfile --no-example )
  ( cd "$ROOT/example" && run dart pub get --enforce-lockfile )
  if [ "$SKIP" = true ]; then
    echo "  SKIPPED (--skip): ( cd $ROOT && dart format --set-exit-if-changed lib bin test )"
    echo "  SKIPPED (--skip): ( cd $ROOT && dart analyze lib bin test --fatal-infos )"
    echo "  SKIPPED (--skip): ( cd $ROOT && dart test -j 2 )"
    echo "  WARNING (--skip): the local checks did not run; CI still grades every commit"
  else
    ( cd "$ROOT" && run dart format --set-exit-if-changed lib bin test )
    ( cd "$ROOT" && run dart analyze lib bin test --fatal-infos )
    ( cd "$ROOT" && run dart test -j 2 )
  fi
fi

# 3) Publish. development/staging verify with a dry-run publish; production
#    publishes for real, then tags and pushes the tag.
echo "publish:"
if [ "$ENVIRONMENT" = production ]; then
  # --force skips the interactive "looks good?" confirmation. Keep it for
  # unattended automation (no TTY, e.g. the fleet PUBLISH task) but preserve the
  # safety prompt for a human running `production` by hand.
  if [ "$DRY_RUN" = true ]; then
    run dart pub publish --force
  elif [ -t 1 ]; then
    ( cd "$ROOT" && run dart pub publish )
  else
    ( cd "$ROOT" && run dart pub publish --force )
  fi
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] git tag v$RELEASE_VERSION"
    echo "  [dry-run] git push origin v$RELEASE_VERSION"
  else
    git -C "$ROOT" tag "v$RELEASE_VERSION"
    git -C "$ROOT" push origin "v$RELEASE_VERSION"
  fi
else
  # development and staging: a single-registry package has no separate staging
  # registry, so both verify publishability without shipping.
  ( cd "$ROOT" && run dart pub publish --dry-run )
fi

echo "done: $RELEASE_VERSION → $ENVIRONMENT"
