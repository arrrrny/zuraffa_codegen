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
# files ONE issue per distinct survivor, deduplicated by a marker in the issue
# body so a nightly rerun updates the record instead of duplicating it.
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
#   --file-issues Open one issue per distinct survivor (needs `gh`). Without it
#                 the survivors are written to <out>/survivors.tsv and the
#                 issue bodies to <out>/issue-<hash>.md, and nothing is filed.
#   --dry-run     Sweep and grade, print one line per survivor that would be
#                 filed, file nothing.
#   --label       Issue label for survivor records (default: mutation-survivor).
#
# Exit codes: 0 = sweep ran (survivors filed or none found), 1 = the sweep
# produced no report, 2 = usage/configuration error.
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
dart run mutation_test -f all -o "$OUT" "$SWEEP_MANIFEST" > "$OUT/sweep.log" 2>&1
sweep_status=$?
set -e
tail -n 5 "$OUT/sweep.log" | sed 's/^/    /' || true

REPORT="$OUT/mutation-test.xunit.xml"
if [ ! -f "$REPORT" ]; then
    echo "mutation_secondary: the sweep produced no report at $REPORT (exit $sweep_status)" >&2
    echo "  the sweep's last lines:" >&2
    tail -n 20 "$OUT/sweep.log" | sed 's/^/    /' >&2 || true
    exit 1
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

# Extract one record per distinct survivor and write its issue body. The
# identity is manifest + file + line + mutation text, hashed into a marker that
# dedupes across nightly runs without putting XML-hostile text in a comment.
python3 - "$REPORT" "$MANIFEST" "$FILE" "$OUT" "$LABEL" <<'PY'
import hashlib, html, os, re, sys

report, manifest, only_file, out, label = sys.argv[1:6]
source = open(report).read()
seen = set()
rows = []
for match in re.finditer(r'<testcase\b([^>]*?)>(.*?)</testcase>', source, re.S):
    body = match.group(2)
    # A mutant is not killed by <failure> alone: mutation_test writes
    # <error type="timeout"> (the command hung) and <error type="not covered by
    # tests"> (no test executes the line), and the shared gate counts both as
    # not killed (`MutationGrade.parse`: `final verdict = failure ?? error`).
    verdict = re.search(r'<(failure|error)\b([^>]*)>(.*?)</\1>', body, re.S)
    if not verdict:
        continue
    kind_match = re.search(r'type="([^"]*)"', verdict.group(2))
    if kind_match:
        kind = kind_match.group(1)
    else:
        kind = 'undetected' if verdict.group(1) == 'failure' else 'error'
    text = html.unescape(verdict.group(3))
    file = re.search(r'^File:\s*(.+)$', text, re.M)
    line = re.search(r'^Line:\s*(\d+)$', text, re.M)
    original = re.search(r'^Original line:\s*(.*?)(?=^Mutation:)', text, re.M | re.S)
    mutation = re.search(r'^Mutation:\s*(.*)$', text, re.M | re.S)
    if not (file and line):
        continue
    file = file.group(1).strip()
    if only_file and file != only_file:
        continue
    line = line.group(1).strip()
    original = (original.group(1) if original else '').rstrip()
    mutation = (mutation.group(1) if mutation else '').rstrip()
    identity = '\x1f'.join([manifest, file, line, mutation])
    digest = hashlib.sha256(identity.encode()).hexdigest()[:16]
    if digest in seen:
        continue
    seen.add(digest)
    one_line = ' '.join(mutation.split())
    title = f'mutation survivor: {file}:{line} {one_line}'[:120]
    if kind == 'timeout':
        verdict_notes = [
            '`mutation_test` reported this mutant as a **timeout**: the test',
            'command hung instead of killing it. A timeout is not a kill (the',
            'shared gate grades it as survived), so the suite must be made to',
            'finish and the mutant re-run.',
        ]
    elif kind == 'not covered by tests':
        verdict_notes = [
            '`mutation_test` reported this mutant as **not covered by tests**:',
            'no test executes the mutated line, so nothing could kill it. Per',
            '`AGENTS.md` rule 14 that is a missing assertion or a source shape',
            'that hides the change — never a reason to widen the scope or add',
            'an exemption.',
        ]
    else:
        verdict_notes = [
            '`mutation_test` reported this mutant as **undetected**: the test',
            'command ran and passed with the mutated source in place. Per',
            '`AGENTS.md` rule 14 that is a missing assertion or a source shape',
            'that hides the change — never a reason to widen the scope or add',
            'an exemption.',
        ]
    body = '\n'.join([
        f'<!-- mutation-survivor: {digest} -->',
        f'<!-- mutation-secondary label={label} -->',
        '',
        '## Mutation survivor',
        '',
        f'Manifest: `{manifest}`',
        f'File: `{file}`',
        f'Line: {line}',
        '',
        'Original:',
        '',
    ] + ['    ' + l for l in original.splitlines()] + [
        '',
        'Mutation (no test killed it):',
        '',
    ] + ['    ' + l for l in mutation.splitlines()] + [
        '',
    ] + verdict_notes + [
        '',
        f'Reproduce: `bash scripts/mutation_secondary.sh --manifest {manifest}'
        + (f' --file {file}' if only_file else '') + '`',
        '',
    ])
    path = os.path.join(out, f'issue-{digest}.md')
    with open(path, 'w') as handle:
        handle.write(body)
    rows.append((digest, title, file, line))

with open(os.path.join(out, 'survivors.tsv'), 'w') as handle:
    for digest, title, file, line in rows:
        handle.write('\t'.join([digest, title.replace('\t', ' '), file, line]) + '\n')

print(f'mutation_secondary: {len(rows)} distinct survivor(s)')
PY

SURVIVORS="$OUT/survivors.tsv"

if [ ! -s "$SURVIVORS" ]; then
    echo "mutation_secondary: no survivors"
    exit 0
fi

if [ "$DRY_RUN" -eq 1 ]; then
    echo "mutation_secondary: dry run; would file:"
    while IFS=$'\t' read -r digest title _file _line; do
        [ -z "$digest" ] && continue
        echo "  $title"
    done < "$SURVIVORS"
    exit 0
fi

if [ "$FILE_ISSUES" -eq 0 ]; then
    echo "mutation_secondary: survivors written to $SURVIVORS (not filed)"
    exit 0
fi

command -v gh >/dev/null || {
    echo "mutation_secondary: --file-issues needs gh on PATH" >&2
    exit 2
}

# One listing for the whole run: the open records' markers, so a rerun skips a
# survivor it already filed instead of opening a duplicate.
gh label create "$LABEL" --color B60205 \
    --description "A mutant no test kills (mutation-secondary)" >/dev/null 2>&1 || true
# The snapshot must be read or nothing is filed: an empty snapshot (a failed
# listing, not an empty board) would re-file every survivor, one duplicate per
# survivor per night. `grep`'s exit 1 on no matches is fine; `gh`'s failure is not.
if ! gh issue list --label "$LABEL" --state open --limit 1000 --json body \
        --jq '.[].body' > "$WORK/open-bodies.txt"; then
    echo "mutation_secondary: cannot list open $LABEL issues; refusing to file duplicates" >&2
    exit 2
fi
grep -o 'mutation-survivor: [0-9a-f]*' "$WORK/open-bodies.txt" \
    | cut -d' ' -f2 | sort -u > "$WORK/filed.txt" || true

filed=0
while IFS=$'\t' read -r digest title _file _line; do
    [ -z "$digest" ] && continue
    if grep -qx "$digest" "$WORK/filed.txt"; then
        continue
    fi
    gh issue create --title "$title" --body-file "$OUT/issue-$digest.md" \
        --label "$LABEL" >/dev/null
    filed=$((filed + 1))
done < "$SURVIVORS"

echo "mutation_secondary: filed $filed new survivor issue(s) (label $LABEL)"
