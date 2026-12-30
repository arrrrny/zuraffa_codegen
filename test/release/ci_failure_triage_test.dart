import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// Meta-gate for `scripts/ci_failure_triage.sh` (issue #215).
///
/// The script's promise is the one thing nobody watches: "this issue closes
/// itself the first time the workflow goes green on the branch again". Nothing
/// exercised that clause, so it rotted silently — the recovery query was written
/// as
///
///     gh run list … --json createdAt,url --jq --arg at "$at" '.[] | …'
///
/// and `--arg` is a **jq** flag, not a `gh` one. Real gh answers
/// `unknown command "at" for "gh run list"` and exits 1; the script's
/// `2>/dev/null || true` turned that into an empty result, so every recovered
/// `ci-failure` issue stayed open forever however green the branch went, and a
/// stale record keeps a real one invisible. This file is the third of the
/// fleet's three copies; the fix is the `close_recovered()` ported from
/// zuraffa_core#138, and this gate is what proves it here.
///
/// So the fixture `gh` below answers the subcommands the script may use and
/// **rejects any flag real gh does not define for that subcommand** — that
/// rejection is the assertion. A future query that invents a flag fails here
/// instead of looking like "nothing recovered yet".
///
/// Fixtures are minimal but structurally faithful: gh's own `--json` output (a
/// JSON array, newest run first) filtered the way gh's `--jq` engine filters it,
/// and the open `ci-failure` issues the close pass reads — one whose marker
/// precedes a successful run, one whose marker does not.
void main() {
  final script = File('scripts/ci_failure_triage.sh').absolute.path;

  /// The successful run the close pass is pointed at: a `CI Gate` run on
  /// `master` created after the marker of the issue that must close.
  const greenRunUrl =
      'https://github.com/arrrrny/zuraffa_codegen/actions/runs/48002106166';

  /// The first line of every body this script files — the handle it closes by.
  String marker({required String at, String workflow = 'CI Gate'}) =>
      '<!-- ci-triage key=640d21fbe654b633 workflow=$workflow branch=master '
      'run=47998749953 at=$at -->';

  /// A gh stand-in: it answers `run list`, `issue list`, `issue close`,
  /// `issue create`, `label create` and `api`, and it refuses every flag real
  /// gh does not define for the subcommand it was handed.
  const ghStub = r'''#!/usr/bin/env bash
# Fixture `gh` for test/release/ci_failure_triage_test.dart — never a real one.
set -uo pipefail

fixture="${TRIAGE_FIXTURE:?TRIAGE_FIXTURE must name the fixture directory}"
printf '%s\n' "$*" >> "$fixture/calls.log"

# gh's documented flags for the subcommands this script is allowed to use
# (`gh <subcommand> --help`). Keep the list honest: a flag added here that gh
# does not define re-opens the hole this fixture exists to close.
flags_for() {
  case "$1" in
    "run list")
      echo "--all -a --branch -b --commit -c --created --event -e --jq -q"
      echo "--json --limit -L --status -s --template -t --user -u --workflow -w"
      echo "--repo -R"
      ;;
    "issue list")
      echo "--assignee -a --author -A --label -l --limit -L --milestone -m"
      echo "--search -S --state -s --jq -q --json --template -t --web -w"
      echo "--repo -R"
      ;;
    "issue close")
      echo "--comment -c --reason -r --repo -R"
      ;;
    "issue create")
      echo "--assignee -a --body -b --body-file -F --label -l --milestone -m"
      echo "--project -p --recover --template -t --title -T --web --repo -R"
      ;;
    "label create")
      echo "--color --description --force --repo -R"
      ;;
    "api")
      echo "--jq -q --method -X --paginate --slurp -s --input -i --template -t"
      echo "--cache --header -H --field -f --repo -R"
      ;;
    *)
      return 1
      ;;
  esac
}

value_of() {
  local want="$1" prev="" arg
  shift
  for arg in "$@"; do
    case "$arg" in
      "$want"=*) printf '%s' "${arg#*=}"; return 0 ;;
    esac
    if [ "$prev" = "$want" ]; then
      printf '%s' "$arg"
      return 0
    fi
    prev="$arg"
  done
  return 1
}

through_jq() {
  local expr
  if expr="$(value_of --jq "$@" || value_of -q "$@")"; then
    # gh has its own `--jq` engine. The fixture stands in for it with `python3`,
    # which the script already requires for the recovery comparison, so this
    # gate never skips: a host without `jq` cannot report a green suite that
    # asserted nothing. Only the expression shapes the script asks for are
    # rendered; anything else fails loudly rather than echoing the payload.
    python3 -c '
import json, re, sys

def render(value):
    if value is True:
        return "true"
    if value is False:
        return "false"
    if value is None:
        return "null"
    if isinstance(value, str):
        return value
    return json.dumps(value, separators=(",", ":"))

def dig(item, path):
    cursor = item
    for part in path.split("."):
        if part != "":
            cursor = cursor[part]
    return cursor

# `--jq` in the fixture implements the two expression shapes this script asks
# for: a column list piped to @tsv, and a "template" with \(expr) substitutions
# -- where an expr may be a gsub of a field, how the script flattens a multiline
# body onto a single record. Anything else fails loudly.
# The python sits inside a bash single-quoted string, so it carries no single
# quote; DQ holds the double-quote character so the gsub parser needs no literal
# quote inside a python string.
DQ = chr(34)


def substitution_end(template, open_paren):
    # Index of the closing paren matching the one at open_paren, skipping string
    # literals so a paren inside a string cannot close the substitution early.
    depth, i, in_str = 0, open_paren, False
    while i < len(template):
        c = template[i]
        if in_str:
            if c == "\\":
                i += 2
                continue
            if c == DQ:
                in_str = False
        elif c == DQ:
            in_str = True
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError("unbalanced substitution")


def eval_expr(item, expr):
    gi = expr.find("gsub(")
    if gi != -1 and expr.rstrip().endswith(")"):
        # expr is a field piped to a gsub; pull its field and two quoted args.
        field = expr[:gi].rsplit(" | ", 1)[0].strip()
        rest = expr[gi + len("gsub("):]
        p1 = rest.find(DQ)
        p2 = rest.find(DQ, p1 + 1)
        pat = rest[p1 + 1:p2]
        semi = rest.find(";", p2)
        p3 = rest.find(DQ, semi)
        p4 = rest.find(DQ, p3 + 1)
        rep = rest[p3 + 1:p4]
        # pat/rep arrive as jq-source escapes; Python re reads \r \n \t the same way.
        return re.sub(pat, rep, dig(item, field))
    return render(dig(item, expr))


def expand(item, template):
    out, index = [], 0
    while index < len(template):
        if template.startswith("\\(", index):
            end = substitution_end(template, index + 1)
            out.append(eval_expr(item, template[index + 2:end]))
            index = end + 1
        elif template[index] == "\\" and index + 1 < len(template):
            out.append({"t": "\t", "n": "\n"}.get(template[index + 1],
                                                  template[index + 1]))
            index += 2
        else:
            out.append(template[index])
            index += 1
    return "".join(out)

expr = sys.argv[1]
rows = json.load(sys.stdin)
head, tail = ".[] | [", "] | @tsv"
if expr.startswith(head) and expr.endswith(tail):
    fields = [field.strip() for field in expr[len(head):-len(tail)].split(",")]
    for row in rows:
        print("\t".join(render(dig(row, field)) for field in fields))
elif expr.startswith(".[] | \"") and expr.endswith("\""):
    template = expr[len(".[] | \""):-1]
    for row in rows:
        print(expand(row, template))
else:
    sys.stderr.write("gh: fixture --jq does not implement: %s\n" % expr)
    raise SystemExit(1)
' "$expr"
  else
    cat
  fi
}

sub=""
case "${1:-}" in
  run|issue|label)
    sub="${1:-} ${2:-}"
    shift 2 || exit 1
    ;;
  api)
    sub="api"
    shift || exit 1
    ;;
  *)
    echo "gh: unknown command: ${1:-}" >&2
    exit 1
    ;;
esac

allowed="$(flags_for "$sub")" || {
  echo "gh: unknown subcommand for this fixture: $sub" >&2
  exit 1
}
allowed=" $(printf '%s' "$allowed" | tr '\n' ' ')"

# The assertion this fixture exists for: every flag-shaped token must be one gh
# defines for this subcommand. `--arg` is not, and must fail here.
for token in "$@"; do
  case "$token" in
    --*=*) flag="${token%%=*}" ;;
    --*) flag="$token" ;;
    -[A-Za-z]) flag="$token" ;;
    *) continue ;;
  esac
  case "$allowed" in
    *" $flag "*) ;;
    *)
      echo "gh: unknown flag: $flag (for \"gh $sub\")" >&2
      exit 1
      ;;
  esac
done

case "$sub" in
  "run list")
    # gh writes warnings on stderr while still exiting 0; merged into the JSON
    # that is what put the close pass back to sleep. Opted into by the test.
    if [ -n "${TRIAGE_WARN_RUN_LIST:-}" ]; then
      echo "warning: gh is checking for updates" >&2
    fi
    # The failure half of the script's own contract: a query it cannot read must
    # be logged with gh's text and close nothing. Opted into by the test.
    if [ -n "${TRIAGE_FAIL_RUN_LIST:-}" ]; then
      echo "gh: HTTP 502 from the runs API" >&2
      exit 1
    fi
    status="$(value_of --status "$@" || value_of -s "$@" || true)"
    if [ "$status" = "success" ]; then
      # A wrapper or proxy banner on stdout: not JSON at all, exit 0. The close
      # pass must say so instead of folding it into an empty run list. Opted
      # into by the test.
      if [ -n "${TRIAGE_GARBAGE_RUN_LIST:-}" ]; then
        echo "note: gh release 2.80.0 is available"
        exit 0
      fi
      through_jq "$@" < "$fixture/successful-runs.json"
    else
      printf '[]\n' | through_jq "$@"
    fi
    ;;
  "issue list")
    # The fail-closed dedupe test's hook: a `gh issue list` that cannot be read
    # must abort the run, not read as an empty known set. Opted in by the test
    # in the 'fail-closed dedupe' group.
    if [ -n "${TRIAGE_FAIL_ISSUE_LIST:-}" ]; then
      echo "gh: HTTP 503 from the issues API" >&2
      exit 1
    fi
    through_jq "$@" < "$fixture/open-issues.json"
    ;;
  "issue close")
    number=""
    for token in "$@"; do
      case "$token" in
        -*) continue ;;
        *) number="$token"; break ;;
      esac
    done
    [ -n "$number" ] || { echo "gh: issue close needs a number" >&2; exit 1; }
    printf '%s\n' "$number" >> "$fixture/closed.txt"
    ;;
  "issue create")
    title="$(value_of --title "$@" || value_of -T "$@" || true)"
    printf '%s\n' "$title" >> "$fixture/created.txt"
    ;;
  "label create")
    ;;
  api)
    printf '{}\n'
    ;;
esac
''';

  late Directory fixture;

  String path(String relative) => '${fixture.path}/$relative';

  List<String> readLines(String relative) {
    final file = File(path(relative));
    if (!file.existsSync()) return const <String>[];
    return const LineSplitter()
        .convert(file.readAsStringSync())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  /// Writes the fixture repo: a `gh` stand-in on `PATH`, one successful run
  /// created at 2026-12-08T06:25:25Z, and the open issues given.
  String install(
    List<(int, String)> openIssues, {
    Map<String, String>? successfulRun,
  }) {
    final created = Directory.systemTemp.createTempSync('zfc_triage_');
    fixture = created;
    addTearDown(() {
      if (created.existsSync()) created.deleteSync(recursive: true);
    });

    final bin = Directory(path('bin'))..createSync(recursive: true);
    final gh = File('${bin.path}/gh')..writeAsStringSync(ghStub);
    final chmod = Process.runSync('chmod', ['+x', gh.path]);
    expect(
      chmod.exitCode,
      0,
      reason:
          'the fixture gh must be executable or every later assertion reports '
          'the wrong cause:\n${chmod.stderr}',
    );

    File(path('successful-runs.json')).writeAsStringSync(
      jsonEncode(<Map<String, String>>[
        successfulRun ??
            <String, String>{
              'createdAt': '2026-12-08T06:25:25Z',
              'startedAt': '2026-12-08T06:25:25Z',
              'url': greenRunUrl,
            },
      ]),
    );
    File(path('open-issues.json')).writeAsStringSync(
      jsonEncode(<Map<String, Object>>[
        for (final (number, body) in openIssues)
          <String, Object>{'number': number, 'body': body},
      ]),
    );
    File(path('closed.txt')).writeAsStringSync('');
    File(path('created.txt')).writeAsStringSync('');
    return bin.path;
  }

  ProcessResult runTriage(
    String binPath, {
    Map<String, String> extraEnv = const <String, String>{},
  }) => Process.runSync(
    'bash',
    [script, '--repo', 'arrrrny/zuraffa_codegen'],
    environment: <String, String>{
      'PATH': '$binPath:${Platform.environment['PATH'] ?? ''}',
      'TRIAGE_FIXTURE': fixture.path,
      ...extraEnv,
    },
  );

  group('recovery close pass', () {
    test('a recovered failure closes its own issue', () {
      final bin = install(<(int, String)>[
        // Filed 24 minutes before the branch went green again: recovered.
        (134, marker(at: '2026-12-08T06:01:03Z')),
        // Filed a day after it: still unrecovered, so it must stay open.
        (137, marker(at: '2026-12-09T06:01:03Z')),
      ]);

      final result = runTriage(bin);

      expect(
        result.exitCode,
        0,
        reason: 'triage exited non-zero:\n${result.stdout}${result.stderr}',
      );
      expect(
        readLines('closed.txt'),
        <String>['134'],
        reason:
            'the recovered issue must close and the unrecovered one must stay '
            'open:\n${result.stdout}${result.stderr}',
      );
      expect(
        readLines('created.txt'),
        isEmpty,
        reason: 'the fixture reports no failed run, so nothing may be filed',
      );
    });

    test('the branch that never recovered closes nothing', () {
      final bin = install(<(int, String)>[
        (137, marker(at: '2026-12-09T06:01:03Z')),
      ]);

      final result = runTriage(bin);

      expect(result.exitCode, 0);
      expect(
        readLines('closed.txt'),
        isEmpty,
        reason:
            'no successful run was created after the marker:\n'
            '${result.stdout}${result.stderr}',
      );
    });

    test('a failed gh query is logged and closes nothing', () {
      final bin = install(<(int, String)>[
        (134, marker(at: '2026-12-08T06:01:03Z')),
      ]);

      final result = runTriage(
        bin,
        extraEnv: <String, String>{'TRIAGE_FAIL_RUN_LIST': '1'},
      );

      expect(result.exitCode, 0);
      expect(
        result.stdout,
        contains("could not read successful runs of 'CI Gate' on 'master'"),
        reason:
            'a query that fails must say so, or the pass is silent again:\n'
            '${result.stdout}${result.stderr}',
      );
      expect(
        result.stdout,
        contains('HTTP 502 from the runs API'),
        reason:
            "gh's own failure text must reach the run log:\n${result.stdout}",
      );
      expect(
        readLines('closed.txt'),
        isEmpty,
        reason: 'a query that could not be read proves nothing about recovery',
      );
    });

    test('a stderr warning cannot corrupt the successful-runs payload', () {
      final bin = install(<(int, String)>[
        (134, marker(at: '2026-12-08T06:01:03Z')),
      ]);

      // gh exits 0 and warns on stderr, as it does when it checks for updates.
      final result = runTriage(
        bin,
        extraEnv: <String, String>{'TRIAGE_WARN_RUN_LIST': '1'},
      );

      expect(
        readLines('closed.txt'),
        <String>['134'],
        reason:
            'a warning on stderr must not put the close pass back to sleep:\n'
            '${result.stdout}${result.stderr}',
      );
      expect(result.exitCode, 0);
      expect(result.stderr, isNot(contains('could not read successful runs')));
    });

    test('a run that only went green on a re-run still closes its issue', () {
      final bin = install(
        <(int, String)>[(134, marker(at: '2026-12-08T06:01:03Z'))],
        // Attempt 1 failed and was re-run: `createdAt` precedes the marker,
        // while the attempt that went green started after it.
        successfulRun: <String, String>{
          'createdAt': '2026-12-08T05:40:00Z',
          'startedAt': '2026-12-08T06:22:00Z',
          'url': greenRunUrl,
        },
      );

      final result = runTriage(bin);

      expect(
        result.exitCode,
        0,
        reason: 'triage exited non-zero:\n${result.stdout}${result.stderr}',
      );
      expect(
        readLines('closed.txt'),
        <String>['134'],
        reason:
            '`createdAt` does not move on a re-run, so a recovery by "Re-run '
            'failed jobs" is only visible through `startedAt`:\n'
            '${result.stdout}${result.stderr}',
      );
    });

    test(
      'an unreadable successful-runs payload is reported, not swallowed',
      () {
        final bin = install(<(int, String)>[
          (134, marker(at: '2026-12-08T06:01:03Z')),
        ]);

        // gh exits 0 and writes a non-JSON banner on stdout.
        final result = runTriage(
          bin,
          extraEnv: <String, String>{'TRIAGE_GARBAGE_RUN_LIST': '1'},
        );

        expect(result.exitCode, 0);
        expect(
          result.stderr,
          contains('unreadable successful-runs payload'),
          reason:
              'a payload the script cannot read must leave a line in the run '
              'log, or it is the original silence again:\n${result.stderr}',
        );
        expect(
          readLines('closed.txt'),
          isEmpty,
          reason:
              'a payload that could not be read proves nothing about recovery',
        );
      },
    );

    test('a marker without a timezone is read as UTC, not fatal', () {
      final bin = install(<(int, String)>[
        // Hand-edited marker, no offset. Comparing it to gh's aware stamps
        // raised TypeError and killed the whole run before this fix.
        (134, marker(at: '2026-12-08T06:01:03')),
      ]);

      final result = runTriage(bin);

      expect(
        result.exitCode,
        0,
        reason:
            'one naive marker must not abort the run:\n'
            '${result.stdout}${result.stderr}',
      );
      expect(
        readLines('closed.txt'),
        <String>['134'],
        reason:
            'a naive marker is UTC, so the later green run still recovers '
            'it:\n${result.stdout}${result.stderr}',
      );
    });

    test('an unparseable marker is reported, not swallowed', () {
      final bin = install(<(int, String)>[(135, marker(at: '----'))]);

      final result = runTriage(bin);

      expect(result.exitCode, 0);
      expect(
        result.stderr,
        contains('unparseable ci-triage marker timestamp'),
        reason:
            'a marker the script cannot read must leave a line in the run '
            'log:\n${result.stderr}',
      );
      expect(readLines('closed.txt'), isEmpty);
    });

    test('the fixture rejects the flag real gh rejects', () {
      // The historical query, verbatim. If the fixture ever accepts it the case
      // above stops being a regression gate, so the rejection is pinned here
      // instead of assumed.
      final bin = install(const <(int, String)>[]);

      final rejection = Process.runSync(
        '$bin/gh',
        <String>[
          'run',
          'list',
          '--repo',
          'arrrrny/zuraffa_codegen',
          '--jq',
          '--arg',
          'at',
          '2026-12-08T06:01:03Z',
          r'.[] | select(.createdAt > $at) | .url',
        ],
        environment: <String, String>{'TRIAGE_FIXTURE': fixture.path},
      );

      expect(rejection.exitCode, isNot(0));
      expect(rejection.stderr.toString(), contains('unknown flag: --arg'));
    });

    test('the fixture refuses a --jq expression it cannot render', () {
      // The stand-in for gh's `--jq` engine implements the shapes this script
      // asks for. A fourth shape must fail loudly here rather than echo the
      // payload, which is how a skip-free gate stays honest as the script grows.
      final bin = install(const <(int, String)>[]);

      final rejection = Process.runSync(
        '$bin/gh',
        <String>[
          'issue',
          'list',
          '--repo',
          'arrrrny/zuraffa_codegen',
          '--json',
          'number,body',
          '--jq',
          '.[] | .body',
        ],
        environment: <String, String>{'TRIAGE_FIXTURE': fixture.path},
      );

      expect(rejection.exitCode, isNot(0));
      expect(rejection.stderr.toString(), contains('does not implement'));
    });
  });

  group('multiline bodies and the shared issue-list query', () {
    test('a multiline body with the marker on line 2 still closes its issue', () {
      // The body's marker sits on line 2. A raw multiline body splits it into a
      // separate record the close pass cannot match; flattening keeps the whole
      // body as one record so the marker is still found.
      final bin = install(<(int, String)>[
        (
          134,
          'first line\n'
              '${marker(at: '2026-12-08T06:01:03Z')}\n'
              'last line',
        ),
      ]);

      final result = runTriage(bin);

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(
        readLines('closed.txt'),
        <String>['134'],
        reason:
            'the marker on line 2 of a multiline body must still be found '
            'after flattening:\n${result.stdout}${result.stderr}',
      );
    });

    test('the issue queries share one gh issue list call', () {
      // The known-issue set and the close-pass list used to be two separate
      // `gh issue list` calls over the same open set; they are one now. The
      // fixture logs every invocation, so the call count pins the single query.
      final bin = install(<(int, String)>[
        (134, marker(at: '2026-12-08T06:01:03Z')),
      ]);

      final result = runTriage(bin);
      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');

      final callsFile = File(path('calls.log'));
      final issueListCalls = callsFile.existsSync()
          ? callsFile
                .readAsStringSync()
                .split('\n')
                .where((line) => line.contains('issue list'))
                .toList()
          : <String>[];
      expect(
        issueListCalls,
        hasLength(1),
        reason:
            'the open ci-failure issues are read once and shared by dedupe and '
            'the close pass, not twice.\n'
            '${callsFile.existsSync() ? callsFile.readAsStringSync() : '<no calls.log>'}',
      );
    });
  });

  group('fail-closed dedupe', () {
    test('a failed gh issue list aborts the run and files nothing', () {
      // The dedupe source must fail closed: a `gh issue list` that cannot be
      // read must abort the run rather than read as "no known issues", which
      // would re-file every current failure as a duplicate up to --max-issues.
      // The stub fails only the issue-list call, so the run reaches the dedupe
      // query and aborts there — no issue filed, none closed, non-zero exit.
      final bin = install(<(int, String)>[
        (134, marker(at: '2026-12-08T06:01:03Z')),
      ]);

      final result = runTriage(
        bin,
        extraEnv: const <String, String>{'TRIAGE_FAIL_ISSUE_LIST': '1'},
      );

      expect(
        result.exitCode,
        isNot(0),
        reason:
            'a failed dedupe query must abort the run (fail closed), not read '
            'as an empty known set:\n${result.stdout}${result.stderr}',
      );
      expect(
        readLines('created.txt'),
        isEmpty,
        reason: 'nothing may be filed when the dedupe query failed',
      );
      expect(
        readLines('closed.txt'),
        isEmpty,
        reason: 'nothing may be closed when the dedupe query failed',
      );
    });
  });
}
