#!/usr/bin/env bash
# verify_consumer_fixtures.sh — the mandatory compiled-consumer gate
# (zuraffa_codegen#700, Oracle Ruling 5).
#
# Golden string diffs cannot see that emitted code does not compile: four
# consecutive generator defects (#637 -> #639 -> #643 -> #648) reached
# zuraffa_agent before a real consumer build caught them. This gate closes that
# hole by materializing representative consumer manifests (a zuraffa_ui-shaped
# and a zuraffa_agent-shaped package), emitting the full feature/module/state/UI
# slices through the checkout's real `zfa make`, and proving the result:
#
#   dart pub get
#   dart run build_runner build
#   dart analyze --fatal-infos
#   dart test -j 2
#
# The fixtures cover a zuraffa_ui-shaped and a zuraffa_agent-shaped package
# plus the durable/sqlite shape (a @ZfaDurableTask over a generated entity and
# a typed sqlite data source) — (zuraffa_codegen#2082).
#
# Any compile error, analyzer warning/info or failing test exits non-zero, so
# the same script blocks a PR merge (ci.yaml) and a pub.dev release
# (release.yml, before the publish dry-run).
#
# The `zuraffa` facade is emitted from THIS checkout (`zfa self-host emit`),
# the convention every compiles-clean gate in this repo follows
# (AGENTS.md rule 15): analyzing the last published facade measures a release,
# not the generator under test. `zuraffa_core` and `zorphy` still resolve from
# pub.dev through the constraints this checkout declares, which is where
# published-package drift actually bites.
#
# Usage:
#   scripts/verify_consumer_fixtures.sh [--fixture ui|agent]... [--keep]
#                                      [--workspace <dir>] [--zfa <path>]
#
# Exit codes: 0 every selected fixture is green, 1 a fixture failed, 2 usage or
# environment error.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIXTURE_ROOT="$ROOT/scripts/consumer_fixtures"
ZFA="$ROOT/bin/zfa.dart"
KEEP=0
WORKSPACE=""
FIXTURES=()

usage() {
  sed -n 's/^# \{0,1\}//p' <<'USAGE'
# Usage: scripts/verify_consumer_fixtures.sh [--fixture ui|agent|durable_sqlite]... [--keep]
#                                           [--workspace <dir>] [--zfa <path>]
#   --fixture <name>  run only this fixture (repeatable; default: ui agent durable_sqlite)
#   --keep            keep the temp workspace (its path is printed)
#   --workspace <d>   use this empty directory instead of a fresh mktemp one
#   --zfa <path>      the zfa entrypoint to drive (default: bin/zfa.dart)
USAGE
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --fixture)
      [ "$#" -ge 2 ] || { usage >&2; exit 2; }
      FIXTURES+=("$2")
      shift 2
      ;;
    --keep)
      KEEP=1
      shift
      ;;
    --workspace)
      [ "$#" -ge 2 ] || { usage >&2; exit 2; }
      WORKSPACE="$2"
      shift 2
      ;;
    --zfa)
      [ "$#" -ge 2 ] || { usage >&2; exit 2; }
      ZFA="$2"
      shift 2
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [ "${#FIXTURES[@]}" -eq 0 ]; then
  FIXTURES=(ui agent durable_sqlite)
fi

for fixture in "${FIXTURES[@]}"; do
  if [ ! -d "$FIXTURE_ROOT/$fixture" ]; then
    echo "unknown fixture: $fixture (no $FIXTURE_ROOT/$fixture)" >&2
    exit 2
  fi
done

command -v dart >/dev/null 2>&1 || {
  echo "dart is not on PATH" >&2
  exit 2
}
if [ ! -f "$ROOT/.dart_tool/package_config.json" ]; then
  echo "this checkout has no resolved dependencies: run \`dart pub get\` in $ROOT first" >&2
  exit 2
fi

# One constraint source: this checkout's own manifest. A copy of a version
# string here would drift exactly like every gate that hardcoded one (#405).
constraint_of() { # <pubspec> <dependency name>
  # One YAML parse of the manifest via python3+PyYAML. The old sed extraction
  # over an indented line also matched comments and the wrong section, and
  # its typo'd variable leaked the wrong name (#2082).
  python3 - "$1" "$2" <<'PY'
import sys
import yaml

with open(sys.argv[1]) as fh:
    pubspec = yaml.safe_load(fh) or {}
name = sys.argv[2]
sections = (
    pubspec.get("environment") or {},
    pubspec.get("dependencies") or {},
    pubspec.get("dev_dependencies") or {},
)
for section in sections:
    if name in section:
        print(section[name])
        break
else:
    sys.exit(f"constraint for {name!r} not found in {sys.argv[1]}")
PY
}
SDK_CONSTRAINT="$(constraint_of "$ROOT/pubspec.yaml" sdk)"
ZURAFFA_CORE="$(constraint_of "$ROOT/pubspec.yaml" zuraffa_core)"
ZORPHY="$(constraint_of "$ROOT/pubspec.yaml" zorphy)"
ZORPHY_ANNOTATION="$(constraint_of "$ROOT/pubspec.yaml" zorphy_annotation)"
BUILD_RUNNER="$(constraint_of "$ROOT/pubspec.yaml" build_runner)"
LINTS="$(constraint_of "$ROOT/pubspec.yaml" lints)"
TEST_PACKAGE="$(constraint_of "$ROOT/pubspec.yaml" test)"
for pair in \
  "SDK_CONSTRAINT:$SDK_CONSTRAINT" \
  "zuraffa_core:$ZURAFFA_CORE" \
  "zorphy:$ZORPHY" \
  "zorphy_annotation:$ZORPHY_ANNOTATION" \
  "build_runner:$BUILD_RUNNER" \
  "lints:$LINTS" \
  "test:$TEST_PACKAGE"; do
  if [ -z "${pair#*:}" ]; then
    echo "cannot read the ${pair%%:*} constraint from the checkout" >&2
    exit 2
  fi
done

if [ -z "$WORKSPACE" ]; then
  WORKSPACE="$(mktemp -d "${TMPDIR:-/tmp}/zcg_consumer_fixtures.XXXXXX")"
else
  if [ -e "$WORKSPACE" ] && [ -n "$(ls -A "$WORKSPACE" 2>/dev/null)" ]; then
    echo "--workspace must be empty: $WORKSPACE" >&2
    exit 2
  fi
  mkdir -p "$WORKSPACE"
fi
mkdir -p "$WORKSPACE/facade"

cleanup() {
  if [ "$KEEP" -eq 1 ]; then
    echo "workspace kept: $WORKSPACE"
  else
    rm -rf "$WORKSPACE"
  fi
}
trap cleanup EXIT

CURRENT_STEP="startup"
on_error() {
  echo "consumer fixture gate FAILED during: $CURRENT_STEP" >&2
}
trap on_error ERR

step() {
  CURRENT_STEP="$*"
  printf '\n==> %s\n' "$*"
}

# Bounded steps: a hung analyzer or build_runner must not hold the lane. CI
# always has `timeout`; macOS only through coreutils, so it is optional.
TIMEOUT_SECONDS="${CONSUMER_FIXTURE_TIMEOUT:-900}"
bounded() {
  if command -v timeout >/dev/null 2>&1; then
    timeout "$TIMEOUT_SECONDS" "$@"
  else
    "$@"
  fi
}

step "emit the zuraffa facade from this checkout"
(
  cd "$ROOT"
  bounded dart run "$ZFA" self-host emit \
    --zuraffa "$WORKSPACE/facade/zuraffa" \
    --zuraffa-flutter "$WORKSPACE/facade/zuraffa_flutter" >/dev/null
)

for fixture in "${FIXTURES[@]}"; do
  consumer="$WORKSPACE/$fixture"
  mkdir -p "$consumer"
  cp -R "$FIXTURE_ROOT/$fixture/." "$consumer/"
  cp "$FIXTURE_ROOT/analysis_options.yaml" "$consumer/"
  cp "$FIXTURE_ROOT/build.yaml" "$consumer/"

  cat >"$consumer/pubspec.yaml" <<EOF
name: consumer_${fixture}_fixture
description: Compiled-consumer fixture for zuraffa_codegen (the $fixture shape).
publish_to: none
version: 0.1.0
environment:
  sdk: $SDK_CONSTRAINT
dependencies:
  zuraffa:
    path: ../facade/zuraffa
  zuraffa_core: $ZURAFFA_CORE
  zorphy_annotation: $ZORPHY_ANNOTATION
dev_dependencies:
  zorphy: $ZORPHY
  build_runner: $BUILD_RUNNER
  lints: $LINTS
  test: $TEST_PACKAGE
EOF

  # zorphy is the dev-time builder (issue #733): a consumer that ships it in
  # its runtime graph would prove the wrong shape. Assert on the written file,
  # not on the heredoc above.
  if awk '
    /^[[:space:]]*#/ { next }
    /^[^[:space:]]/ { runtime = ($0 ~ /^dependencies:[[:space:]]*$/); next }
    runtime && /^[[:space:]]+zorphy:/ { found = 1 }
    END { exit found ? 0 : 1 }
  ' "$consumer/pubspec.yaml"; then
    echo "$fixture: zorphy must not be a runtime dependency" >&2
    exit 1
  fi

  # Resolve the consumer lock BEFORE the make: the presentation emitters gate
  # their imports on the locked core version (from dev.68 the zuraffa_core barrel
  # re-exports the zorphy surface, so a direct zorphy_annotation import is
  # redundant under --fatal-infos). Generating while the lock is still absent
  # passes a null core version and re-emits the redundant import, which then
  # fails `analyze --fatal-infos` (zuraffa_codegen#2019).
  step "pub get (before make): $fixture"
  (cd "$consumer" && bounded dart pub get)

  step "make: $fixture (full feature/module/state/UI slices)"
  # --only: the fixture chain declares its whole slice explicitly; capability
  # closure would synthesize a use case from the target alone, which cannot
  # resolve the intent/entity types the chain has not written yet.
  (
    cd "$ROOT"
    bounded dart run "$ZFA" make --only \
      --from "$consumer/chain.yaml" \
      -C "$consumer"
  )

  # A chain that stops early still exits 0 in some shapes (a truncated YAML
  # silently parsed as two steps), so the gate asserts the artifacts, not just
  # the exit code.
  while IFS= read -r expected; do
    [ -n "$expected" ] || continue
    case "$expected" in \#*) continue ;; esac
    if [ ! -e "$consumer/$expected" ]; then
      echo "$fixture: zfa make did not emit $expected" >&2
      exit 1
    fi
  done <"$FIXTURE_ROOT/$fixture/expected.txt"

  step "build_runner: $fixture (zorphy parts)"
  (cd "$consumer" && bounded dart run build_runner build)

  step "analyze --fatal-infos: $fixture"
  (cd "$consumer" && bounded dart analyze --fatal-infos)

  step "test: $fixture"
  # The shared-host concurrency cap (AGENTS.md test-concurrency guard).
  (cd "$consumer" && bounded dart test -j 2)
done

CURRENT_STEP="done"
echo
echo "consumer fixtures: all green (${FIXTURES[*]})"
