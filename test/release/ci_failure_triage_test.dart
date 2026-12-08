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
/// JSON array, newest run first) filtered through real `jq` exactly as gh
/// filters it, and the open `ci-failure` issues the close pass reads — one whose
/// marker precedes a successful run, one whose marker does not.
void main() {
  final script = File('scripts/ci_failure_triage.sh').absolute.path;

  /// gh has its own `--jq` engine; the fixture stands in for it with the real
  /// `jq`. That makes jq a requirement of this gate, not of the script — which
  /// checks for `gh` and `python3` only — so a host without it reports a skip
  /// instead of a red the script never caused.
  final hasJq =
      Process.runSync('sh', const <String>['-c', 'command -v jq']).exitCode ==
      0;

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
    jq -r "$expr"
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
      through_jq "$@" < "$fixture/successful-runs.json"
    else
      printf '[]\n' | through_jq "$@"
    fi
    ;;
  "issue list")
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
  String install(List<(int, String)> openIssues) {
    fixture = Directory.systemTemp.createTempSync('zfc_triage_');
    addTearDown(() {
      if (fixture.existsSync()) fixture.deleteSync(recursive: true);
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
        <String, String>{
          'createdAt': '2026-12-08T06:25:25Z',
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
    });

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
  }, skip: hasJq ? null : 'the fixture pipes through real jq, absent here');
}
