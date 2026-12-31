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
#      scripts/check_three_layer_version_sync.sh, when the sibling
#      zuraffa_core package is checked out beside this one — the carrier is
#      version-locked with zuraffa_core and zuraffa (arrrrny/zuraffa#2257).
#   2. Run the release gate — the SAME steps .github/workflows/release.yml
#      runs on a clean checkout (the fleet release-gate rule): resolve against
#      the committed lock, format, analyze --fatal-infos, test.
#   3. (production only) Commit the version bump as the release commit, then
#      refuse to go on unless HEAD carries RELEASE_VERSION, the tracked tree
#      is clean and v<version> does not already name another commit. A tag
#      records a COMMITTED tree, so tagging before the bump is committed
#      points the tag at the previous version's source (issue #1022).
#   4. Publish to pub.dev on the 8.0.0-dev.N line:
#        development / staging  → `dart pub publish --dry-run` (verify only)
#        production             → `dart pub publish` then tag v<version> and
#                                 push the tag and the release commit's branch.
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

# Rollback for a version bump: the two version sources are rewritten before
# the release gates run, so a failed pre-publish gate must not leave the tree
# carrying a bumped, uncommitted version. Snapshot them before the rewrite and
# restore them when the script exits non-zero with the bump applied but the
# release commit not yet made. On success, or once the release commit exists,
# the bump stays (it is committed or intentionally left for the operator).
VERSION_BACKUP_DIR=""
BUMP_APPLIED=false
RELEASE_COMMITTED=false
rollback_versions() {
  local status=$?
  if [ "$status" -ne 0 ] && [ "$BUMP_APPLIED" = true ] && [ "$RELEASE_COMMITTED" = false ]; then
    echo "release: rolling back the version bump after a failed pre-publish step (exit $status)" >&2
    [ -n "$VERSION_BACKUP_DIR" ] && cp -p "$VERSION_BACKUP_DIR/pubspec.yaml" "$PUBSPEC"
    [ -n "$VERSION_BACKUP_DIR" ] && cp -p "$VERSION_BACKUP_DIR/version.dart" "$VERSION_DART"
  fi
  [ -n "$VERSION_BACKUP_DIR" ] && rm -rf "$VERSION_BACKUP_DIR"
  return 0
}
trap rollback_versions EXIT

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
    # Snapshot the version sources so a failed pre-publish gate can roll the
    # bump back (see the EXIT trap above).
    VERSION_BACKUP_DIR="$(mktemp -d)"
    cp -p "$PUBSPEC" "$VERSION_BACKUP_DIR/pubspec.yaml"
    cp -p "$VERSION_DART" "$VERSION_BACKUP_DIR/version.dart"
    BUMP_APPLIED=true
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
CORE_PUBSPEC="$ROOT/../zuraffa_core/pubspec.yaml"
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
#
#    An enforced resolve cannot rewrite the entry the bump invalidated (#1233),
#    so a bumped release refreshes the example lock with a plain resolve
#    first (the release commit below carries it) and then re-runs the enforced
#    gate. Without a bump there is no drift to refresh and the gate stays as
#    strict as CI.
echo "release gate:"
if [ "$DRY_RUN" = true ]; then
  echo "  [dry-run] ( cd $ROOT && dart pub get --enforce-lockfile --no-example )"
  if [ "$RELEASE_VERSION" != "$CURRENT_VERSION" ]; then
    echo "  [dry-run] ( cd $ROOT/example && dart pub get )"
  fi
  echo "  [dry-run] ( cd $ROOT/example && dart pub get --enforce-lockfile )"
  echo "  [dry-run] ( cd $ROOT && dart format --set-exit-if-changed lib bin test )"
  echo "  [dry-run] ( cd $ROOT && dart analyze lib bin test --fatal-infos )"
  echo "  [dry-run] ( cd $ROOT && dart test -j 2 )"
  echo "  [dry-run] ( cd $ROOT && bash $ROOT/scripts/verify_consumer_fixtures.sh )"
else
  ( cd "$ROOT" && run dart pub get --enforce-lockfile --no-example )
  if [ "$RELEASE_VERSION" != "$CURRENT_VERSION" ]; then
    ( cd "$ROOT/example" && run dart pub get )
  fi
  ( cd "$ROOT/example" && run dart pub get --enforce-lockfile )
  if [ "$SKIP" = true ]; then
    echo "  SKIPPED (--skip): ( cd $ROOT && dart format --set-exit-if-changed lib bin test )"
    echo "  SKIPPED (--skip): ( cd $ROOT && dart analyze lib bin test --fatal-infos )"
    echo "  SKIPPED (--skip): ( cd $ROOT && dart test -j 2 )"
    echo "  SKIPPED (--skip): ( cd $ROOT && bash $ROOT/scripts/verify_consumer_fixtures.sh )"
    echo "  WARNING (--skip): the local checks did not run; CI still grades every commit"
  else
    ( cd "$ROOT" && run dart format --set-exit-if-changed lib bin test )
    ( cd "$ROOT" && run dart analyze lib bin test --fatal-infos )
    ( cd "$ROOT" && run dart test -j 2 )
    ( cd "$ROOT" && run bash "$ROOT/scripts/verify_consumer_fixtures.sh" )
  fi
fi

# 3) The release commit. A tag records HEAD's COMMITTED tree, never the
#    working tree, so the version bump must be committed before the tag can
#    name it (issue #1022: v8.0.0-dev.49 pointed at a tree still saying
#    8.0.0-dev.48). The commit carries the two version sources, the example
#    lock the gate just refreshed, and a prepared CHANGELOG entry. The guards
#    after it refuse a release whose tag could not reproduce the artifact,
#    and every one of them runs BEFORE the publish.
RELEASE_FILES=(pubspec.yaml lib/src/version.dart example/pubspec.lock CHANGELOG.md)
if [ "$ENVIRONMENT" = production ]; then
  echo "release commit:"
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] git add ${RELEASE_FILES[*]}"
    echo "  [dry-run] git commit -m \"chore(release): $RELEASE_VERSION\""
  else
    RELEASE_PATHS=()
    for f in "${RELEASE_FILES[@]}"; do
      if [ -e "$ROOT/$f" ]; then
        git -C "$ROOT" add -- "$f"
        RELEASE_PATHS+=("$f")
      fi
    done
    # The commit names the release paths: a bare `git commit` commits the whole
    # index, which folds a pre-staged, unrelated change into the release commit
    # (and, when no release file changed, makes that change the release
    # commit). Anything else left staged is refused by the dirty-tree guard
    # below, which runs before the publish.
    if [ "${#RELEASE_PATHS[@]}" -eq 0 ] \
      || git -C "$ROOT" diff --cached --quiet -- "${RELEASE_PATHS[@]}"; then
      echo "  nothing to commit (the tree already carries $RELEASE_VERSION)"
    else
      git -C "$ROOT" commit -m "chore(release): $RELEASE_VERSION" -- "${RELEASE_PATHS[@]}"
    fi

    # The bump is committed from here on: a later guard/publish failure must
    # not roll back files that are already in the release commit.
    RELEASE_COMMITTED=true

    HEAD_VERSION="$(git -C "$ROOT" show HEAD:pubspec.yaml 2>/dev/null \
      | sed -n 's/^version:[[:space:]]*//p' | head -n1 | sed 's/[[:space:]]*$//' || true)"
    if [ "$HEAD_VERSION" != "$RELEASE_VERSION" ]; then
      echo "error: refusing to release: HEAD's pubspec.yaml carries '${HEAD_VERSION:-<none>}', not '$RELEASE_VERSION'" >&2
      echo "       commit the version bump (or pass --version) before tagging" >&2
      exit 1
    fi
    # No --untracked-files=no: `dart pub publish` archives the package
    # directory minus .gitignore/.pubignore matches, so an untracked,
    # non-ignored file ships in the artifact but is absent from the tag this
    # guard exists to make reproducible. Ignored files stay hidden (status
    # lists them only with --ignored), so build scratch does not block.
    DIRTY="$(git -C "$ROOT" status --porcelain || true)"
    if [ -n "$DIRTY" ]; then
      echo "error: refusing to release: the working tree has uncommitted changes:" >&2
      printf '%s\n' "$DIRTY" >&2
      echo "       commit, revert or remove them first; the tag must name the released tree" >&2
      exit 1
    fi
    if git -C "$ROOT" rev-parse -q --verify "refs/tags/v$RELEASE_VERSION" >/dev/null; then
      EXISTING_TAG="$(git -C "$ROOT" rev-parse "v$RELEASE_VERSION^{commit}")"
      if [ "$EXISTING_TAG" != "$(git -C "$ROOT" rev-parse HEAD)" ]; then
        echo "error: refusing to release: tag v$RELEASE_VERSION already names $EXISTING_TAG, not HEAD ($(git -C "$ROOT" rev-parse --short HEAD))" >&2
        echo "       verify it, then reconcile the stale tag (git tag -f … / git push --force origin …) and re-run" >&2
        exit 1
      fi
    fi
  fi
fi

# 4) Publish. development/staging verify with a dry-run publish; production
#    publishes for real, then tags the release commit and pushes the tag and
#    the release commit's branch.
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
    echo "  [dry-run] git push origin HEAD:<current branch>"
  else
    # The guard above proved an existing tag names this commit already; a new
    # one is created here, after the publish, so a failed upload leaves no tag.
    if ! git -C "$ROOT" rev-parse -q --verify "refs/tags/v$RELEASE_VERSION" >/dev/null; then
      git -C "$ROOT" tag "v$RELEASE_VERSION"
    fi
    git -C "$ROOT" push origin "v$RELEASE_VERSION"
    # The tag is not the release commit's only home: push its branch too, or
    # the commit is reachable only through the tag once this publish clone
    # dies, and the next release starts from the stale branch version.
    RELEASE_BRANCH="$(git -C "$ROOT" symbolic-ref --short HEAD 2>/dev/null || true)"
    if [ -n "$RELEASE_BRANCH" ]; then
      git -C "$ROOT" push origin "HEAD:$RELEASE_BRANCH"
    else
      echo "  warning: detached HEAD; the release commit is reachable only through v$RELEASE_VERSION" >&2
    fi
  fi
else
  # development and staging: a single-registry package has no separate staging
  # registry, so both verify publishability without shipping.
  ( cd "$ROOT" && run dart pub publish --dry-run )
fi

echo "done: $RELEASE_VERSION → $ENVIRONMENT"
