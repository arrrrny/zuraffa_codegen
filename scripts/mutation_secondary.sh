#!/usr/bin/env bash
# mutation_secondary.sh — sweep a manifest the pull-request gate never runs.
#
# `mutation-scope.xml` is swept on every pull request by the `CI Gate` shards.
# Three more manifests declare hand-written sources that no workflow ever
# swept before issue #399:
#
#   mutation-scope-catalog.xml      the symbol catalog and the MCP surface
#   mutation-scope-di-bootstrap.xml the Layer 3 self_host factories
#   mutation-graphql.config.xml     the GraphQL subsystem
#
# They cannot join the pull-request shards: `dart test test/self_host` alone
# costs about a minute and a half per mutant, so one manifest is an overnight
# job, not a PR check. This script is that overnight job's body: it sweeps ONE
# manifest (or one file of it) with `mutation_test`, grades the report through
# the shared gate (`zuraffa_mutation_gate`, via `scripts/mutation_gate.sh`), and
# hands the report to the same gate's `issues` command, which owns the marker,
# the dedupe and the label: a nightly rerun recognises its own record instead of
# duplicating it.
#
# The sweep is sharded by FILE in the workflow (`.github/workflows/
# mutation-secondary.yaml`): a single manifest can carry hundreds of mutants and
# one GitHub job is capped at six hours, so each file is its own job with the
# manifest's own `<commands>` block copied verbatim.
#
# Usage:
#   scripts/mutation_secondary.sh [--manifest <path>] [--file <path>]
#                                 [--out <dir>] [--file-issues] [--dry-run]
#                                 [--label <name>]
#
#   --manifest    Manifest to sweep. Default: tonight's rotation (one manifest
#                 per night, chosen by day-of-year modulo the manifest count).
#   --file        Sweep only this one file of the manifest, judging it by the
#                 manifest's own `<commands>` block (the shard unit).
#   --out         Report directory. Default: mutation-secondary-out/<key>.
#   --file-issues File one issue per distinct survivor through the shared gate
#                 (`zmutation_gate issues`, needs `gh`). Without it the report
#                 is left in <out> and nothing is filed.
#   --dry-run     Sweep and grade, then let the gate print the survivors it
#                 would file; files nothing.
#   --label       Issue label for survivor records (default: mutation-survivor).
#
# Exit codes: 0 = sweep ran (survivors filed or none found), 1 = the sweep
# produced no report, 2 = usage/configuration error. The grading gate's exit
# is propagated verbatim when it is outside {0,1}: 3 = the gate found the sweep
# incomplete (a shard left no report or the total short of the plan), 4 = a
# crashed child/worker — both hard failures, never a silent pass.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"
cd "$REPO_ROOT"

# One manifest per night. The order is the rotation order; the workflow passes
# its own selection, so this list only serves a bare `mutation_secondary.sh`.
MANIFESTS=(
    mutation-scope-catalog.xml
    mutation-scope-di-bootstrap.xml
    mutation-graphql.config.xml
)

MANIFEST=""
FILE=""
OUT=""
FILE_ISSUES=0
DRY_RUN=0
LABEL="mutation-survivor"

while [ $# -gt 0 ]; do
    case "$1" in
        --manifest) MANIFEST="$2"; shift 2 ;;
        --file) FILE="$2"; shift 2 ;;
        --out) OUT="$2"; shift 2 ;;
        --file-issues) FILE_ISSUES=1; shift ;;
        --dry-run) DRY_RUN=1; shift ;;
        --label) LABEL="$2"; shift 2 ;;
        *) echo "mutation_secondary: unknown argument: $1" >&2; exit 2 ;;
    esac
done

if [ -z "$MANIFEST" ]; then
    day="$(date -u +%j)"
    MANIFEST="${MANIFESTS[$((10#$day % ${#MANIFESTS[@]}))]}"
fi
[ -f "$MANIFEST" ] || {
    echo "mutation_secondary: no manifest at $MANIFEST" >&2
    exit 2
}
if [ "$FILE_ISSUES" -eq 1 ] && [ "$DRY_RUN" -eq 1 ]; then
    FILE_ISSUES=0
fi

KEY="$(basename "$MANIFEST" .xml)"
if [ -n "$FILE" ]; then
    [ -f "$FILE" ] || { echo "mutation_secondary: no source at $FILE" >&2; exit 2; }
    KEY="$KEY-$(basename "$FILE" .dart)"
fi
OUT="${OUT:-mutation-secondary-out/$KEY}"

# mutation_test applies each mutant to the REAL source and only puts it back
# after the test command returns. A killed sweep therefore leaves a mutated
# file in the checkout, and anything that commits afterwards would capture it.
# When the tree was clean at start, restore it on every exit path; when it was
# not, leave the operator's own edits alone.
CLEAN_AT_START=0
if [ -z "$(git status --porcelain --untracked-files=no)" ]; then
    CLEAN_AT_START=1
fi
restore_swept_sources() {
    local status=$?
    if [ "$CLEAN_AT_START" -eq 1 ]; then
        git checkout -- . 2>/dev/null || true
    fi
    return "$status"
}
trap restore_swept_sources EXIT

WORK="$(mktemp -d)"
trap 'restore_swept_sources; rm -rf "$WORK"' EXIT

# The manifest the sweep is judged by. For a whole-manifest run it is the
# committed file; for a per-file shard it is the committed file's own
# <commands> block over one <file>, byte for byte (the ratchet's rule: never a
# second, drifting test command).
SWEEP_MANIFEST="$MANIFEST"
if [ -n "$FILE" ]; then
    SWEEP_MANIFEST="$WORK/shard.xml"
    python3 - "$MANIFEST" "$FILE" "$SWEEP_MANIFEST" <<'PY'
import os, sys
import xml.etree.ElementTree as ET

source, target, out = sys.argv[1:4]
tree = ET.parse(source)
root = tree.getroot()
files = root.find('files')
if files is None:
    sys.exit(f'mutation_secondary: {source} declares no <files> block')
commands = root.find('commands')
if commands is None:
    sys.exit(f'mutation_secondary: {source} declares no <commands> block')
# A shard is the committed manifest minus its <files>, never a re-creation of
# it: everything else it declares (<commands>, <threshold>, <rules>, future
# elements) survives verbatim.
for entry in list(files):
    files.remove(entry)
ET.SubElement(files, 'file').text = target
# `working-directory` resolves against THIS manifest's directory, and this one
# lives in a temp dir. Pin EVERY command to the package, exactly as the ratchet
# does, or a command runs where the tests are not and mutation_test aborts with
# "Running the test commands failed with unmodified code!".
package = os.getcwd()
for command in commands.iter('command'):
    command.set('working-directory', package)
tree.write(out, encoding='UTF-8', xml_declaration=True)
PY
fi

rm -rf "$OUT"
mkdir -p "$OUT"

echo "mutation_secondary: sweeping $MANIFEST${FILE:+ (file $FILE)}"
echo "mutation_secondary: report -> $OUT"

# The sweep itself. A non-zero exit is expected on survivors; the report is the
# verdict, so the exit code is only used to tell "ran" from "died".
set +e
dart run zuraffa_mutation_test -f all -o "$OUT" "$SWEEP_MANIFEST" > "$OUT/sweep.log" 2>&1
sweep_status=$?
set -e
tail -n 5 "$OUT/sweep.log" | sed 's/^/    /' || true

REPORT="$OUT/mutation-test.xunit.xml"
if [ ! -f "$REPORT" ]; then
    if [ "$sweep_status" -eq 0 ]; then
        # A clean zero-mutant sweep exits green but writes no xunit report.
        # Synthesize the empty 0/0 evidence the shared gate grades, as
        # mutation-gate.yaml does for the pull-request shards, instead of
        # reading the absence as a crash.
        cat > "$REPORT" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<testsuites>
  <testsuite name="mutation" tests="0" failures="0" errors="0"/>
</testsuites>
XML
        echo "mutation_secondary: zero mutants, synthesized empty 0/0 report" >&2
    else
        echo "mutation_secondary: the sweep produced no report at $REPORT (exit $sweep_status)" >&2
        echo "  the sweep's last lines:" >&2
        tail -n 20 "$OUT/sweep.log" | sed 's/^/    /' >&2 || true
        exit 1
    fi
fi
git rev-parse HEAD > "$OUT/mutation-run.head"

# Grade through the shared gate: the same model the pull-request shards run.
# Survivors are a normal outcome here (these manifests were never swept), so
# the grade is captured for the log and the report decides what is filed.
set +e
scripts/mutation_gate.sh --scope "$SWEEP_MANIFEST" --report "$REPORT" \
    --require-report --strict > "$OUT/gate.log" 2>&1
gate_status=$?
set -e
echo "mutation_secondary: gate verdict exit $gate_status (see $OUT/gate.log)"

# The gate's exit is the verdict: 0 (clean) and 1 (survivors graded) are normal
# outcomes for these manifests; anything else (2 = usage/configuration, or a
# crash) is a hard error and must fail the run rather than fall through to the
# not-filed exit 0.
case "$gate_status" in
    0|1) ;;
    *)
        echo "mutation_secondary: grading gate failed with exit $gate_status (see $OUT/gate.log)" >&2
        exit "$gate_status"
        ;;
esac

# One issue per distinct survivor — filed by the SHARED gate.
#
# This script used to carry its own copy of that lane: a python extractor, a
# `gh issue list` snapshot, a marker hashing scheme, its own label creation.
# That is the custom flow `zmutation_gate issues` replaced; the gate owns the
# marker, the dedupe and the label now, and every repo files the same way.
if [ "$DRY_RUN" -eq 1 ]; then
    # --dry-run stays a real mode: the gate prints what it would file and
    # touches nothing, so it needs neither gh nor the filing path.
    dart run zuraffa_mutation_gate:zmutation_gate issues \
        --report "$REPORT" --label "$LABEL" --dry-run
    exit $?
fi

if [ "$FILE_ISSUES" -eq 0 ]; then
    echo "mutation_secondary: report left at $REPORT (not filed; pass --file-issues)"
    exit 0
fi

command -v gh >/dev/null || {
    echo "mutation_secondary: --file-issues needs gh on PATH" >&2
    exit 2
}

dart run zuraffa_mutation_gate:zmutation_gate issues \
    --report "$REPORT" --label "$LABEL"
