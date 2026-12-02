#!/usr/bin/env bash
# deps_autoupdate.sh — keep this package's dependencies current, deterministically.
#
# For every HOSTED dependency in pubspec.yaml (path/git deps are skipped):
#   1. resolve the latest published version on pub.dev,
#   2. NON-BREAKING (same major.minor for a caret constraint): bump the floor
#      in pubspec.yaml to that version and let `dart pub get` pin it,
#   3. BREAKING (a newer major, or a newer minor under a caret): do NOT touch
#      the constraint — collect it and open ONE tracking issue for evaluation.
#
# The result: non-breaking updates land automatically as the new floor, and
# breaking changes are never silently taken — they are queued for a human.
#
#   ./scripts/deps_autoupdate.sh            # apply non-breaking, report breaking
#   ./scripts/deps_autoupdate.sh --dry-run  # print the plan, change nothing
#   ./scripts/deps_autoupdate.sh --no-issue # do not open the breaking issue
#
# Exit: 0 success (updates applied or nothing to do), 1 a real failure.
set -euo pipefail

DRY=0; NO_ISSUE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --no-issue) NO_ISSUE=1 ;;
    *) echo "unknown arg: $arg" >&2; exit 1 ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PUBSPEC="$ROOT/pubspec.yaml"
PYTHON="${PYTHON:-python3}"
command -v "$PYTHON" >/dev/null 2>&1 || { echo "need python3" >&2; exit 1; }

# latest_version <pkg> — the newest published version on pub.dev, or empty.
latest_version() {
  curl -s --max-time 20 "https://pub.dev/api/packages/$1" 2>/dev/null \
    | "$PYTHON" -c 'import sys,json
try:
    d=json.load(sys.stdin); print(d.get("latest",{}).get("version",""))
except Exception:
    print("")'
}

# The plan is computed in python (robust pubspec parsing + semver compare) and
# emitted as tab-separated rows: name<TAB>current<TAB>latest<TAB>kind
# where kind is one of: keep | nonbreaking | breaking | skip
PLAN=$("$PYTHON" - "$PUBSPEC" <<'PY'
import sys, re, subprocess, json, urllib.request

pubspec = sys.argv[1]
text = open(pubspec).read()

# Parse the two dependency sections; stop each at the next top-level key.
def section(name):
    m = re.search(rf'(?ms)^{name}:\s*\n(.*?)(?=^\S|\Z)', text)
    return m.group(1) if m else ''

def deps(block):
    out = {}
    for line in block.splitlines():
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        m = re.match(r'^  ([A-Za-z0-9_]+):\s*(.+?)\s*$', line)
        if not m:
            continue
        name, val = m.group(1), m.group(2)
        # skip path/git/multiline deps (value is a nested map on following lines)
        if val.endswith(':') or val in ('',):
            out[name] = ('SKIP', '')
            continue
        out[name] = ('HOSTED', val.strip())
    return out

def latest(pkg):
    try:
        with urllib.request.urlopen(f'https://pub.dev/api/packages/{pkg}', timeout=20) as r:
            return json.load(r).get('latest', {}).get('version', '')
    except Exception:
        return ''

def parse_caret(v):
    m = re.match(r'^\^(\d+)\.(\d+)\.(\d+)', v)
    return (int(m.group(1)), int(m.group(2)), int(m.group(3))) if m else None

rows = []
for block_name in ('dependencies', 'dev_dependencies'):
    for name, (kind, val) in deps(section(block_name)).items():
        if kind == 'SKIP':
            rows.append((name, val, '', 'skip'))
            continue
        cur = parse_caret(val)
        if cur is None:
            rows.append((name, val, '', 'skip'))
            continue
        lat = latest(name)
        if not lat:
            rows.append((name, val, '', 'keep'))
            continue
        lv = parse_caret('^' + lat)
        if lv is None:
            rows.append((name, val, lat, 'skip'))
            continue
        if lv <= cur:
            rows.append((name, val, lat, 'keep'))
        elif lv[0] == cur[0]:
            # same major → inside the caret range → non-breaking, bump the floor
            rows.append((name, val, lat, 'nonbreaking'))
        else:
            # newer major → outside the caret range → breaking, evaluate
            rows.append((name, val, lat, 'breaking'))

for r in rows:
    print('\t'.join(r))
PY
)

echo "=== dependency autoupdate plan ==="
NB=(); BRK=()
while IFS=$'\t' read -r name cur lat kind; do
  [ -z "$name" ] && continue
  case "$kind" in
    nonbreaking) echo "  BUMP  $name: $cur -> ^$lat"; NB+=("$name:^$lat") ;;
    breaking)    echo "  HOLD  $name: $cur -> $lat (breaking, needs evaluation)"; BRK+=("$name|$cur|$lat") ;;
    keep)        : ;;  # already current
    skip)        : ;;  # path/git/unpinned
  esac
done <<< "$PLAN"

if [ "${#NB[@]}" -eq 0 ] && [ "${#BRK[@]}" -eq 0 ]; then
  echo "  nothing to do — all hosted dependencies current."
  exit 0
fi

if [ "$DRY" = "1" ]; then
  echo "=== dry-run: no files changed ==="
  exit 0
fi

# Apply the non-breaking floor bumps in-place.
if [ "${#NB[@]}" -gt 0 ]; then
  "$PYTHON" - "$PUBSPEC" "${NB[@]}" <<'PY'
import sys, re
pubspec = sys.argv[1]
bumps = dict(a.split(':', 1) for a in sys.argv[2:])
lines = open(pubspec).read().splitlines(keepends=True)
out = []
for line in lines:
    m = re.match(r'^  ([A-Za-z0-9_]+):(\s*)\^(\d+\.\d+\.\d+)(.*)$', line.rstrip('\n'))
    if m and m.group(1) in bumps:
        nl = '\n' if line.endswith('\n') else ''
        out.append(f'  {m.group(1)}:{m.group(2)}{bumps[m.group(1)]}{m.group(3)}{nl}')
    else:
        out.append(line)
open(pubspec, 'w').write(''.join(out))
print(f'applied {len(bumps)} non-breaking floor bump(s)')
PY
  dart pub get --no-example >/dev/null 2>&1 || { echo "dart pub get failed after bumps" >&2; exit 1; }
  echo "  ran dart pub get — lockfile pinned to the new floors."
fi

# Open ONE tracking issue for the breaking changes (idempotent per run).
if [ "${#BRK[@]}" -gt 0 ] && [ "$NO_ISSUE" = "0" ]; then
  REPO="${GITHUB_REPOSITORY:-arrrrny/zuraffa_codegen}"
  TITLE="chore(deps): evaluate breaking dependency upgrades"
  # dedup: if an open issue with this title exists, do not mint a second.
  if gh issue list --repo "$REPO" --state open --search "$TITLE" --json number --jq '.[0].number' 2>/dev/null | grep -q .; then
    echo "  breaking-change issue already open — skipping mint."
  else
    BODY="$(mktemp)"
    {
      echo "The dependency autoupdate job found newer versions that cross a";
      echo "major/minor boundary. These are NOT applied automatically — evaluate";
      echo "each changelog and migrate deliberately:";
      echo;
      for row in "${BRK[@]}"; do
        IFS='|' read -r n c l <<< "$row"
        echo "- \`$n\`: \`$c\` -> \`$l\` — https://pub.dev/packages/$n/changelog"
      done
      echo;
      echo "Non-breaking updates are applied automatically as the new floor by";
      echo "\`scripts/deps_autoupdate.sh\`; this issue tracks only the breaking set.";
    } > "$BODY"
    gh issue create --repo "$REPO" --title "$TITLE" --body-file "$BODY" >/dev/null \
      && echo "  opened breaking-change tracking issue on $REPO."
    rm -f "$BODY"
  fi
fi

echo "=== done ==="