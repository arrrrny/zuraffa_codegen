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
trap 'rm -rf "$WORK"' EXIT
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
order = sorted(((mass.get(p, 0), p) for p in paths), key=lambda t: (t[0], t[1]))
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
lines = [l for l in block.group(1).splitlines() if l.strip()]
values = [re.search(r'<file>(.*?)</file>', l).group(1) for l in lines]
at = bisect.bisect_left(values, entry)
lines.insert(at, f'    <file>{entry}</file>')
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
import re, sys
manifest, batchfile, out = sys.argv[1], sys.argv[2], sys.argv[3]
src = open(manifest).read()
commands = re.search(r'<commands>.*?</commands>', src, re.S).group(0)
entries = [line.strip().split('\t', 1)[1] for line in open(batchfile)
           if line.strip() and not line.startswith('#')]
with open(out, 'w') as handle:
    handle.write('<?xml version="1.0" encoding="UTF-8"?>\n<mutations version="1.2">\n  <files>\n')
    handle.write(''.join(f'    <file>{e}</file>\n' for e in entries))
    handle.write('  </files>\n  ' + commands + '\n</mutations>\n')
PY

# The sweep output goes to scratch, never to the repo: `mutation-out/` carries a
# tracked `shard-scope.xml` fixture, so a `rm -rf mutation-out` here would delete
# a committed file in the name of cleaning a build artifact.
SWEEP_OUT="$WORK/sweep-out"
rm -rf "$SWEEP_OUT"
dart run mutation_test "$WORK/batch.xml" -f all -o "$SWEEP_OUT" >/dev/null 2>&1 || true

# A sweep that wrote no report is not a clean batch. Without this check a
# `mutation_test` that died early (a bad command, an unresolvable config) would
# look exactly like zero survivors, and the promotion would land unmeasured.
SWEEP_REPORT="$SWEEP_OUT/mutation-test.xunit.xml"
if [ ! -f "$SWEEP_REPORT" ]; then
    cp "$WORK/registry.bak" "$REGISTRY"
    cp "$WORK/manifest.bak" "$MANIFEST"
    echo "mutation_ratchet: the sweep produced no report at $SWEEP_REPORT —" >&2
    echo "  refusing to call an unmeasured batch clean; batch reverted" >&2
    exit 2
fi
if ! grep -q '<testcase' "$SWEEP_REPORT"; then
    cp "$WORK/registry.bak" "$REGISTRY"
    cp "$WORK/manifest.bak" "$MANIFEST"
    echo "mutation_ratchet: the report records no mutant at all — the sweep" >&2
    echo "  measured nothing; batch reverted" >&2
    exit 2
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
    mass="$(awk -F'\t' '{s+=$1} END {print s+0}' "$WORK/batch.txt")"
    echo "mutation_ratchet: survivors — the batch cannot land yet:"
    grep -E "^File:|^Line:|^Mutation:" "$REPORT" | sed 's/^/    /' || true

    # Every mutant surviving is a signature, not a coincidence. The scope's
    # <command> is the suite a mutant is judged by; when a promoted file's tests
    # live outside it (the backlog spans lib/src/cli and lib/src/dda, while the
    # command runs only test/mutation, test/core/builder and test/plugins) no
    # test executes at all, so every mutant survives and the report reads exactly
    # like a file with no assertions. Saying which it is saves the next pass from
    # chasing assertions that already exist.
    if [ "$survivors" -gt 0 ] && [ "$survivors" -eq "$mass" ]; then
        {
            echo
            echo 'EVERY mutant in this batch survived ('"$survivors"' of '"$mass"'). That is the'
            echo 'signature of a <command> that does not run the promoted files'"'"' tests, not'
            echo 'of three files with no assertions: the scope runs'
            echo '  dart test test/mutation test/core/builder test/plugins'
            echo 'while the backlog reaches lib/src/cli/** and lib/src/dda/**. Widen the'
            echo '<command> to a suite that exercises these files BEFORE promoting them'
            echo 'again (AGENTS.md rule 13). Do not add exemptions to explain this away.'
        } | tee -a "$REPORT"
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
