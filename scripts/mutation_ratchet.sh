#!/usr/bin/env bash
# mutation_ratchet.sh — walk the mutation backlog down, a measured batch at a time.
#
# The backlog (`mutation-scope-exempt.txt`) is a to-do list, and this script is
# the thing that works through it without a human watching:
#
#   1. CENSUS   `--measure-weights` counts each backlog file's mutants, so the
#               batch is chosen by MASS, not by filename order (a 220-mutant
#               emitter and a 1-mutant enum cost the same to *list*, not to kill).
#   2. PROMOTE  the cheapest files that fit `--budget` move from the registry into
#               `mutation-scope.xml`, the manifest the gate grades.
#   3. SWEEP    `mutation_test` runs over just those files, with the scope's own
#               `<command>` block.
#   4. VERDICT  zero survivors -> keep the promotion and lower
#               `mutationBacklogBudget` in `test/release/mutation_scope_inventory_test.dart`,
#               on a branch this script's workflow pushes. Survivors -> put every
#               file back and report them, so the next pass knows exactly which
#               assertions are missing instead of re-deriving them.
#
# Nothing is ever "excluded" by this script: a file it cannot promote stays a
# declared to-do with its reason. That is the whole difference between a ratchet
# and a rubber stamp.
#
# This is the `zuraffa_codegen` port of `zorphy`'s `scripts/mutation_ratchet.sh`.
# The model is identical; what differs is that this repo is single-package, so
# there is one manifest and one package to sweep.
#
# Usage:
#   scripts/mutation_ratchet.sh [--budget <n>] [--max-files <n>] [--dry-run]
#
#   --budget      mutants allowed in one batch (default 60). The measured cost is
#                 ~50 s per mutant, so 60 mutants is ~50 minutes: the batch is the
#                 atomic unit of review AND it has to fit the CI job that runs it.
#   --max-files   files allowed in one batch (default 3).
#   --dry-run     print the batch and exit; change nothing.
#
# Exit codes: 0 = nothing to do or a batch landed, 1 = survivors reported,
# 2 = configuration/usage error.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"
cd "$REPO_ROOT"

REGISTRY="mutation-scope-exempt.txt"
MANIFEST="mutation-scope.xml"
INVENTORY_TEST="test/release/mutation_scope_inventory_test.dart"
BUDGET=60
MAX_FILES=3
DRY_RUN=0
REPORT="${RATCHET_REPORT:-mutation-ratchet-survivors.md}"

while [ $# -gt 0 ]; do
    case "$1" in
        --budget) BUDGET="$2"; shift 2 ;;
        --max-files) MAX_FILES="$2"; shift 2 ;;
        --dry-run) DRY_RUN=1; shift ;;
        *) echo "mutation_ratchet: unknown argument: $1" >&2; exit 2 ;;
    esac
done

[ -f "$REGISTRY" ] || { echo "mutation_ratchet: no registry at $REGISTRY — the backlog is empty, nothing to do"; exit 0; }
[ -f "$MANIFEST" ] || { echo "mutation_ratchet: no manifest at $MANIFEST" >&2; exit 2; }

WORK="$(mktemp -d)"

# A sweep that is killed mid-mutant leaves that mutant IN THE TREE: `mutation_test`
# applies it to the real source, runs the tests, and only then puts it back. A CI
# job that hits its timeout therefore ends with a mutated source file sitting in
# the checkout, and anything that stages the tree afterwards (`git add -A`) would
# commit it. Restore every file this batch touched, on every exit path, before
# anything else is decided.
restore_swept_sources() {
    local status=$?
    if [ -f "$WORK/batch.txt" ]; then
        while IFS=$'\t' read -r _count path; do
            [ -z "$path" ] && continue
            git checkout -- "$path" 2>/dev/null || true
        done < "$WORK/batch.txt"
    fi
    rm -rf "$WORK"
    return "$status"
}
trap restore_swept_sources EXIT
cp "$REGISTRY" "$WORK/registry.bak"
cp "$MANIFEST" "$WORK/manifest.bak"

backlog_paths() {
    grep -vE '^[[:space:]]*(#|$)' "$REGISTRY" | cut -f1 | sed 's/[[:space:]]*$//' | sort -u
}

if [ -z "$(backlog_paths)" ]; then
    echo "mutation_ratchet: the backlog is empty — nothing to do"
    exit 0
fi

# --- 1. CENSUS -----------------------------------------------------------------
# One no-op sweep counts every backlog file's mutants without grading any of them.
{
    echo '<?xml version="1.0" encoding="UTF-8"?>'
    echo '<mutations version="1.2">'
    echo '  <files>'
    backlog_paths | sed 's|^|    <file>|; s|$|</file>|'
    echo '  </files>'
    echo '  <commands>'
    echo '    <command group="test" expected-return="0">true</command>'
    echo '  </commands>'
    echo '</mutations>'
} > "$WORK/census.xml"

# `--scope`, not `--run`: the adapter defaults `--config` to the committed
# manifest, so a census passed as `--run` would measure the scope instead of the
# backlog and every file would come back with a mass of zero.
rm -rf "$WORK/census-out"
scripts/mutation_gate.sh --scope "$WORK/census.xml" \
    --measure-weights "$WORK/weights.txt" --out "$WORK/census-out" >/dev/null 2>&1 || {
    echo "mutation_ratchet: census failed" >&2; exit 2; }

[ -f "$WORK/weights.txt" ] || { echo "mutation_ratchet: census wrote no weights" >&2; exit 2; }

# --- 2. PROMOTE (choose the cheapest batch) ------------------------------------
# Ascending mass, zero-mutant files first. A file whose mass we failed to measure
# is skipped rather than guessed.
python3 - "$WORK/weights.txt" "$REGISTRY" "$BUDGET" "$MAX_FILES" > "$WORK/batch.txt" <<'PY'
import sys
weights, registry, budget, max_files = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
mass = {}
for line in open(weights):
    line = line.strip()
    if not line or line.startswith('#'):
        continue
    path, count = line.rsplit(' ', 1)
    mass[path] = int(count)
paths = [l.split('\t')[0].strip() for l in open(registry)
         if l.strip() and not l.lstrip().startswith('#')]
order = sorted(((mass[p], p) for p in paths if p in mass), key=lambda t: (t[0], t[1]))
batch, total = [], 0
for count, path in order:
    if len(batch) >= max_files:
        break
    if batch and total + count > budget:
        continue
    batch.append((count, path))
    total += count
for count, path in batch:
    print(f'{count}\t{path}')
PY

if [ ! -s "$WORK/batch.txt" ]; then
    echo "mutation_ratchet: no promotable batch within budget $BUDGET"
    exit 0
fi
echo "mutation_ratchet: batch (mutants, file):"
sed 's/^/    /' "$WORK/batch.txt"
echo "mutation_ratchet: batch mass = $(awk -F'\t' '{s+=$1} END {print s+0}' "$WORK/batch.txt") mutants"
[ "$DRY_RUN" -eq 1 ] && exit 0

# --- 3. SWEEP ------------------------------------------------------------------
# Move each file from the registry into the manifest, then sweep only that batch.
promote() {
    local path="$1"
    # Insert at the position the manifest's own order implies — never re-sort the
    # whole block. A global sort turns a one-line promotion into a reordering
    # diff over every curated entry the manifest already had.
    python3 - "$MANIFEST" "$path" <<'PY'
import bisect, re, sys
manifest, entry = sys.argv[1], sys.argv[2]
src = open(manifest).read()
if f'<file>{entry}</file>' in src:
    sys.exit(0)
block = re.search(r'  <files>\n(.*?)  </files>', src, re.S)
if not block:
    sys.exit(f'mutation_ratchet: no <files> block in {manifest}')
lines = [l for l in block.group(1).splitlines() if l.strip()]
# The block documents groups of entries with XML comments, so only <file>
# lines are entries: a comment is kept verbatim, and anything else is a
# manifest bug worth naming instead of an index to crash on.
entries, in_comment, comment_start = [], False, None
for index, line in enumerate(lines):
    rest = line.strip()
    while rest:
        if in_comment:
            if '-->' not in rest:
                rest = ''
                break
            rest = rest.split('-->', 1)[1].strip()
            in_comment = False
            continue
        if rest.startswith('<!--'):
            in_comment = '-->' not in rest
            if comment_start is None:
                comment_start = index
            if in_comment:
                rest = ''
                break
            rest = rest.split('-->', 1)[1].strip()
            continue
        match = re.fullmatch(r'<file>(.*?)</file>', rest)
        if not match:
            sys.exit(f'mutation_ratchet: unexpected line in <files> of {manifest}: {line!r}')
        # A comment block documents the entry that follows it: record where
        # the block starts so a promoted entry lands before it, never between
        # the comment and the entry it describes.
        entries.append((index, match.group(1),
                        comment_start if comment_start is not None else index))
        comment_start = None
        rest = ''
values = [path for _, path, _ in entries]
at = bisect.bisect_left(values, entry)
position = entries[at][2] if at < len(entries) else (
    entries[-1][0] + 1 if entries else 0)
lines.insert(position, f'    <file>{entry}</file>')
rebuilt = '  <files>\n' + ''.join(l.rstrip() + '\n' for l in lines) + '  </files>'
open(manifest, 'w').write(src[:block.start()] + rebuilt + src[block.end():])
PY
    grep -v "^$path	" "$REGISTRY" > "$WORK/registry.new" || true
    mv "$WORK/registry.new" "$REGISTRY"
}

fail_verdict() {
    local why="$1"
    cp "$WORK/registry.bak" "$REGISTRY"
    cp "$WORK/manifest.bak" "$MANIFEST"
    [ -f "$WORK/weights.bak" ] && cp "$WORK/weights.bak" mutation-weights.txt
    echo "mutation_ratchet: $why — batch reverted"
    exit 1
}

while IFS=$'\t' read -r _count path; do
    [ -z "$path" ] && continue
    promote "$path"
done < "$WORK/batch.txt"

# The batch manifest reuses the scope's own `<commands>` so the sweep runs exactly
# what the gate runs — never a second, drifting test command.
python3 - "$MANIFEST" "$WORK/batch.txt" "$WORK/batch.xml" <<'PY'
import os, re, sys
manifest, batchfile, out = sys.argv[1], sys.argv[2], sys.argv[3]
src = open(manifest).read()
commands = re.search(r'<commands>.*?</commands>', src, re.S).group(0)
entries = [line.strip().split('\t', 1)[1] for line in open(batchfile)
           if line.strip() and not line.startswith('#')]
# `working-directory` is resolved against this manifest's own directory, and this
# manifest lives in $WORK — so `.` pointed at a temp dir with no pubspec.yaml, the
# test command failed on unmutated source, mutation_test aborted before grading
# ("Running the test commands failed with unmodified code!"), wrote no report, and
# every batch was reverted as unmeasured. Pin it to the package instead.
pkg_abs = os.getcwd()
if re.search(r'working-directory="', commands):
    commands = re.sub(r'working-directory="[^"]*"',
                      'working-directory="%s"' % pkg_abs, commands)
else:
    commands = commands.replace('<command ', '<command working-directory="%s" ' % pkg_abs)
with open(out, 'w') as handle:
    handle.write('<?xml version="1.0" encoding="UTF-8"?>\n<mutations version="1.2">\n  <files>\n')
    handle.write(''.join(f'    <file>{e}</file>\n' for e in entries))
    handle.write('  </files>\n  ' + commands + '\n</mutations>\n')
PY

# Re-measure the partition BEFORE the sweep. The sweep's `<command>` is the suite
# that grades every mutant, and that suite contains
# `test/release/mutation_weights_inventory_test.dart`, which asserts the table
# describes the scope exactly — so a promoted file with no row fails the suite on
# unmutated source and mutation_test aborts with "Running the test commands failed
# with unmodified code!" before it grades a single mutant.
if [ -f mutation-weights.txt ]; then
    cp mutation-weights.txt "$WORK/weights.bak"
    # Through the adapter, like the census above: `--measure-weights` with no
    # `--scope` measures the committed `mutation-scope.xml`, which is the scope we
    # just widened.
    # --allow-dirty: the promotion just rewrote the manifest and the registry,
    # so the tree is dirty by design here. The census above runs before any
    # rewrite and needs no waiver; this re-measure does, or the gate's
    # working-tree guard refuses it and the whole batch is reverted.
    if scripts/mutation_gate.sh --allow-dirty \
            --measure-weights "$WORK/rewoven.txt" --out "$WORK/reweigh" \
            >/dev/null 2>&1; then
        cp "$WORK/rewoven.txt" mutation-weights.txt
    else
        cp "$WORK/registry.bak" "$REGISTRY"
        git checkout -- mutation-scope.xml 2>/dev/null || true
        echo "mutation_ratchet: could not re-measure mutation-weights.txt — batch reverted" >&2
        exit 1
    fi
fi

# The sweep output goes to scratch, never to the repo: `mutation-out/` carries a
# tracked `shard-scope.xml` fixture, so a `rm -rf mutation-out` here would delete
# a committed file in the name of cleaning a build artifact.
SWEEP_OUT="$WORK/sweep-out"
rm -rf "$SWEEP_OUT"
dart run mutation_test "$WORK/batch.xml" -f all -o "$SWEEP_OUT" >"$WORK/sweep.log" 2>&1 || true

# A sweep that wrote no report is not a clean batch. Without this check a
# `mutation_test` that died early (a bad command, an unresolvable config) would
# look exactly like zero survivors, and the promotion would land unmeasured.
SWEEP_REPORT="$SWEEP_OUT/mutation-test.xunit.xml"
if [ ! -f "$SWEEP_REPORT" ]; then
    cp "$WORK/registry.bak" "$REGISTRY"
    cp "$WORK/manifest.bak" "$MANIFEST"
    echo "mutation_ratchet: the sweep produced no report at $SWEEP_REPORT —" >&2
    echo "  refusing to call an unmeasured batch clean; batch reverted" >&2
    # The sweep's own words are the only way to tell an aborted run from a clean
    # one. They used to go to /dev/null, so the job said "no report" and nothing
    # else, and the next pass had to reproduce the abort by hand. Read with
    # errors='replace' (a crashed sweep can emit bytes that are not UTF-8) and
    # indent every line, so a pasted log cannot read as a File:/Line:/Mutation:
    # finding when the report is re-grepped.
    python3 - "$WORK/sweep.log" <<'PY'
import sys

path = sys.argv[1]
try:
    lines = open(path, 'r', errors='replace').read().splitlines()[-40:]
except OSError:
    lines = ['(no sweep log at %s)' % path]
sys.stderr.write('  sweep output (last 40 lines):\n')
for line in lines:
    sys.stderr.write('    ' + line + '\n')
PY
    exit 2
fi
batch_mass="$(awk -F'\t' '{s+=$1} END {print s+0}' "$WORK/batch.txt")"
if [ "$batch_mass" -gt 0 ] && ! grep -q '<testcase' "$SWEEP_REPORT"; then
    cp "$WORK/registry.bak" "$REGISTRY"
    cp "$WORK/manifest.bak" "$MANIFEST"
    echo "mutation_ratchet: the report records no mutant at all — the sweep" >&2
    echo "  measured nothing; batch reverted" >&2
    exit 2
fi
# A batch the census measured at zero mutants has nothing to grade, so an
# empty report is its measurement, not evidence of a sweep that died early.
# The guard above stays for every batch with mass.
if [ "$batch_mass" -eq 0 ]; then
    echo "mutation_ratchet: the batch measured 0 mutants — nothing to grade;"
    echo "  the promotion is bookkeeping, not a coverage claim"
fi

: > "$REPORT"
python3 - "$SWEEP_REPORT" "$REPORT" <<'PY'
import html, re, sys
source = open(sys.argv[1]).read()
report = sys.argv[2]
rows = []
for m in re.finditer(r'<testcase\b([^>]*?)>(.*?)</testcase>', source, re.S):
    if '<failure' not in m.group(2):
        continue
    detail = re.search(r'<failure[^>]*>(.*?)</failure>', m.group(2), re.S)
    rows.append(html.unescape(detail.group(1)).strip() if detail else '')
if rows:
    with open(report, 'a') as handle:
        for row in rows:
            handle.write(row + '\n\n')
PY

if [ -s "$REPORT" ]; then
    survivors="$(grep -cE '^Mutation:' "$REPORT")"
    mass="$batch_mass"
    echo "mutation_ratchet: survivors — the batch cannot land yet:"
    grep -E "^File:|^Line:|^Mutation:" "$REPORT" | sed 's/^/    /' || true

    # Every mutant surviving is a signature, not a coincidence. The scope's
    # <command> is the suite a mutant is judged by; when a promoted file's tests
    # live outside it, no test executes at all, so every mutant survives and the
    # report reads exactly like a file with no assertions. Saying which it is
    # saves the next pass from chasing assertions that already exist. The command
    # is read from the manifest, never restated here — a restated command is a
    # second copy that goes stale the first time the real one changes.
    if [ "$survivors" -gt 0 ] && [ "$survivors" -eq "$mass" ]; then
        scope_command="$(sed -n 's:.*<command group="test"[^>]*>\\(.*\\)</command>.*:\\1:p' "$MANIFEST" | head -1)"
        {
            echo
            echo "EVERY mutant in this batch survived ($survivors of $mass). That is the"
            echo 'signature of a <command> that does not run the promoted files'"'"' tests,'
            echo 'not of files with no assertions. The scope runs:'
            echo "  $scope_command"
            echo 'Widen that <command> to a suite that exercises these files BEFORE'
            echo 'promoting them again (AGENTS.md rule 13). Do not add exemptions to'
            echo 'explain this away.'
        } | tee -a "$REPORT"
    fi

    # Salvage the batch file by file. The sweep already attributed every survivor
    # to its file, so a batch file the report never names was killed outright by
    # the command that ran. Reverting the whole batch because one file survived
    # throws that away and lets a single ungradeable file block every gradeable
    # one it shares a batch with.
    grep -E '^File:' "$REPORT" | sed 's/^File:[[:space:]]*//' | sort -u \
        > "$WORK/survivor-files.txt"

    python3 - "$MANIFEST" "$REGISTRY" "$WORK/registry.bak" "$WORK/survivor-files.txt" <<'PY'
import sys
manifest, registry, backup, failed = sys.argv[1:5]
failed_paths = {line.strip() for line in open(failed) if line.strip()}

src = open(manifest).read()
for path in failed_paths:
    src = src.replace(f'    <file>{path}</file>\n', '', 1)
open(manifest, 'w').write(src)

# The working registry already holds every entry the batch did NOT take, headers
# included. Put back only the files that survived, with the reason they carried —
# rebuilding the file from the backup here would drop the whole remaining backlog.
reasons = {}
for line in open(backup).read().splitlines():
    if line.strip() and not line.lstrip().startswith('#'):
        reasons[line.split('\t')[0].strip()] = line

current = open(registry).read().splitlines()
restored = [reasons[p] for p in sorted(failed_paths) if p in reasons]
open(registry, 'w').write('\n'.join(current + restored) + '\n')
print(f'    returned to the backlog: {len(restored)} file(s)')
PY

    batch_total="$(wc -l < "$WORK/batch.txt" | tr -d ' ')"
    failed_total="$(wc -l < "$WORK/survivor-files.txt" | tr -d ' ')"
    salvaged=$((batch_total - failed_total))
    echo "mutation_ratchet: salvaged $salvaged of $batch_total file(s); survivors in $failed_total"

    if [ "$salvaged" -gt 0 ]; then
        # Keep the clean promotions. The workflow commits whatever is in the tree
        # even on a red run, so a partial batch is a real advance; the exit code
        # still fails because survivors are a finding.
        python3 - "$REGISTRY" "$INVENTORY_TEST" <<'PY'
import re, sys
registry, test = sys.argv[1], sys.argv[2]
count = sum(1 for l in open(registry) if l.strip() and not l.lstrip().startswith('#'))
src = open(test).read()
new, hits = re.subn(r'const int mutationBacklogBudget = \d+;',
                    f'const int mutationBacklogBudget = {count};', src, count=1)
if hits:
    open(test, 'w').write(new)
print(f'mutation_ratchet: backlog now {count} entries after a partial batch')
PY
        exit 1
    fi

    fail_verdict "survivors in the promoted batch"
fi

# --- 4. VERDICT -----------------------------------------------------------------
python3 - "$REGISTRY" "$INVENTORY_TEST" <<'PY'
import re, sys
registry, test = sys.argv[1], sys.argv[2]
count = sum(1 for l in open(registry) if l.strip() and not l.lstrip().startswith('#'))
src = open(test).read()
new, hits = re.subn(r'const int mutationBacklogBudget = \d+;',
                    f'const int mutationBacklogBudget = {count};', src, count=1)
if hits == 0:
    sys.exit(f'mutation_ratchet: no mutationBacklogBudget const in {test}')
open(test, 'w').write(new)
print(f'mutation_ratchet: backlog now {count} entries, budget lowered to {count}')
PY

# A clean batch leaves no survivor report behind: an empty file reads as "we
# measured something and found nothing", which this pass did not do.
rm -f "$REPORT"

echo "mutation_ratchet: batch landed cleanly"
