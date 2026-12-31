import 'dart:io';

import 'package:test/test.dart';

/// Regression gate for `scripts/mutation_secondary.sh` (issue #399).
///
/// The nightly lane's script is the only thing that turns a mutation report
/// into survivor records, and it runs unattended: a dedupe bug files the same
/// issue every night, and a per-file shard bug sweeps the wrong scope. These
/// tests run the real script in a throwaway fixture with a stubbed gate, a
/// stubbed `dart` (which captures the manifest it was handed and writes a
/// report) and a stubbed `gh` (which records what was filed), and pin:
///
///  * a per-file run sweeps EXACTLY that file, judged by the manifest's own
///    `<commands>` block;
///  * the survivors are filed by the shared gate, and only with
///    `--file-issues`;
///  * `--dry-run` forwards to the gate and files nothing;
///  * a sweep that writes no report exits 1 instead of reading as clean.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg399_root');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  String read(String path) => File('${root.path}/$path').readAsStringSync();

  bool exists(String path) => File('${root.path}/$path').existsSync();

  void chmod(String path) {
    final result = Process.runSync('chmod', ['+x', '${root.path}/$path']);
    expect(result.exitCode, 0, reason: 'chmod +x $path: ${result.stderr}');
  }

  void seedFixture() {
    File('${root.path}/scripts/mutation_secondary.sh')
      ..createSync(recursive: true)
      ..writeAsBytesSync(
        File('${Directory.current.path}/scripts/mutation_secondary.sh')
            .readAsBytesSync(),
      );

    write(
      'mutation-scope-catalog.xml',
      '''<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
  <files>
    <file>lib/a.dart</file>
    <file>lib/b.dart</file>
  </files>
  <commands>
    <command group="test" timeout="900" working-directory=".">dart test test/a test/b</command>
    <command group="test" timeout="900">dart test test/c</command>
  </commands>
  <threshold failure="100">
    <rating over="99" name="A"/>
  </threshold>
</mutations>
''',
    );

    write('lib/a.dart', '// fixture a\n');
    write('lib/b.dart', '// fixture b\n');

    // The gate stub: record what it was asked to grade and pass.
    write('scripts/mutation_gate.sh', r'''#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >> "$(dirname "$0")/../gate-args.txt"
exit "${GATE_EXIT:-0}"
''');

    // The sweep stub: `dart run zuraffa_mutation_test -f all -o <out> <manifest>`.
    // It captures the manifest it was handed and writes a report with three
    // failure rows: one duplicated mutant in lib/a.dart and one in lib/b.dart.
    write('bin/dart', r'''#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >> "$(dirname "$0")/../dart-args.txt"
[ "${1:-}" = run ] && [ "${2:-}" = zuraffa_mutation_test ] || exit 0
shift 2
out=''
manifest=''
while [ $# -gt 0 ]; do
    case "$1" in
        -o) out="$2"; shift 2 ;;
        *.xml) manifest="$1"; shift ;;
        *) shift ;;
    esac
done
mkdir -p "$out"
cp "$manifest" "$(dirname "$0")/../captured-manifest.xml"
if [ "${ZERO_EMPTY:-}" = "1" ]; then
    # A clean zero-mutant sweep runs green (exit 0) but writes no xunit report.
    exit 0
fi
if [ "${NO_REPORT:-}" = "1" ]; then
    # The sweep died: no report AND a non-zero exit is a crash, not a clean run.
    exit 1
fi
cat > "$out/mutation-test.xunit.xml" <<'XML'
<testsuites>
  <testsuite>
    <testcase name="a1"><failure>
File: lib/a.dart
Line: 1
Original line: if (a == b) {
Mutation: if (a != b) {
</failure></testcase>
    <testcase name="a1-dup"><failure>
File: lib/a.dart
Line: 1
Original line: if (a == b) {
Mutation: if (a != b) {
</failure></testcase>
    <testcase name="b1"><failure>
File: lib/b.dart
Line: 2
Original line: x = true;
Mutation: x = false;
</failure></testcase>
    <testcase name="killed"><system-out>ok</system-out></testcase>
  </testsuite>
</testsuites>
XML
if [ "${WITH_ERRORS:-}" = "1" ]; then
# A timeout and an uncovered line: both are <error> verdicts, and neither is a
# kill, so both must become survivor records.
cat > "$out/mutation-test.xunit.xml" <<'XML'
<testsuites>
  <testsuite>
    <testcase name="timeout1"><error type="timeout">
File: lib/a.dart
Line: 3
Original line: await slow();
Mutation: await fast();
</error></testcase>
    <testcase name="uncovered1"><error type="not covered by tests">
File: lib/b.dart
Line: 9
Original line: if (x) {
Mutation: if (!x) {
</error></testcase>
  </testsuite>
</testsuites>
XML
fi
printf '<html></html>\n' > "$out/mutation-test-report.html"
''');

    // The gh stub: `issue list` answers with what earlier runs filed, so a
    // second run exercises the dedupe path for real.
    write('bin/gh', r'''#!/usr/bin/env bash
set -euo pipefail
state="$(dirname "$0")/../gh-state"
mkdir -p "$state"
case "$1" in
    label) exit 0 ;;
    issue)
        case "$2" in
            list)
                [ "${GH_LIST_FAILS:-}" != "1" ] || exit 1
                cat "$state/filed.txt" 2>/dev/null || true ;;
            create)
                shift 2
                title=''
                body=''
                while [ $# -gt 0 ]; do
                    case "$1" in
                        --title) title="$2"; shift 2 ;;
                        --body-file) body="$2"; shift 2 ;;
                        --label) shift 2 ;;
                        *) shift ;;
                    esac
                done
                grep -o 'mutation-survivor: [0-9a-f]*' "$body" | head -1 \
                    | sed 's/^/<!-- /; s/$/ -->/' >> "$state/filed.txt"
                printf '%s\n' "$title" >> "$state/created-titles.txt"
                ;;
        esac
        ;;
esac
''');

    chmod('scripts/mutation_gate.sh');
    chmod('bin/dart');
    chmod('bin/gh');

    // The script restores the tree after a sweep only when it was clean, so
    // the fixture has to be a real, clean checkout.
    Process.runSync('git', ['init', '-q'], workingDirectory: root.path);
    Process.runSync('git', ['add', '-A'], workingDirectory: root.path);
    Process.runSync('git', [
      '-c',
      'user.name=fixture',
      '-c',
      'user.email=fixture@example.com',
      'commit',
      '-qm',
      'fixture',
    ], workingDirectory: root.path);
  }

  ProcessResult runScript(List<String> args, {Map<String, String>? env}) =>
      Process.runSync(
        'bash',
        ['scripts/mutation_secondary.sh', ...args],
        workingDirectory: root.path,
        environment: {
          'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
          ...?env,
        },
      );

  test('a per-file shard sweeps exactly that file with the manifest command', () {
    seedFixture();

    final result = runScript([
      '--manifest',
      'mutation-scope-catalog.xml',
      '--file',
      'lib/a.dart',
      '--out',
      'out',
    ]);
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');

    final captured = read('captured-manifest.xml');
    expect(captured, contains('<file>lib/a.dart</file>'));
    expect(captured, isNot(contains('<file>lib/b.dart</file>')));
    expect(captured, contains('dart test test/a test/b'));
    // A shard is the committed manifest minus <files>, never a re-creation of
    // it: the threshold survives.
    expect(captured, contains('<threshold failure="100">'));
    // The shard manifest lives in a temp dir, so a relative
    // `working-directory="."` would run the tests where they are not.
    expect(
      captured,
      contains(
        'working-directory="${Directory(root.path).resolveSymbolicLinksSync()}"',
      ),
    );
    // Every command is pinned, not only the one that already carried the
    // attribute.
    expect(
      RegExp('working-directory="').allMatches(captured).length,
      2,
      reason: 'both commands must be pinned: $captured',
    );

    // The gate was handed the same one-file manifest the sweep ran.
    expect(read('gate-args.txt'), contains('--scope'));
  });

  test('a sweep with no report is a failure, never a clean run', () {
    seedFixture();

    final result = runScript(
      ['--manifest', 'mutation-scope-catalog.xml', '--out', 'out'],
      env: {'NO_REPORT': '1'},
    );
    expect(result.exitCode, 1);
    expect(result.stderr, contains('no report'));
    expect(exists('out/survivors.tsv'), isFalse);
  });

  test('a manifest with no commands is a configuration error', () {
    seedFixture();
    write(
      'mutation-scope-catalog.xml',
      '''<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
  <files>
    <file>lib/a.dart</file>
  </files>
</mutations>
''',
    );

    final result = runScript([
      '--manifest',
      'mutation-scope-catalog.xml',
      '--file',
      'lib/a.dart',
      '--out',
      'out',
    ]);
    expect(result.exitCode, isNot(0));
    expect(result.stderr, contains('<commands>'));
  });

  test('every committed manifest is well-formed XML for the shard step', () {
    // The nightly lane generates a shard by parsing the committed manifest with
    // ElementTree. A `--` inside an XML comment is invalid XML, which killed
    // every GraphQL shard with a ParseError (issue #585). These files declare an
    // XML version, so they must survive the strict parse, not only
    // mutation_test's lenient one.
    final manifests = [
      ...Directory('.')
          .listSync()
          .whereType<File>()
          .map((file) => file.uri.pathSegments.last)
          .where((name) => RegExp(r'^mutation-.*\.xml$').hasMatch(name)),
      // Tracked on purpose (.gitignore whitelists it, .pubignore ships it,
      // and the ratchet workflow restores it after the sweep deletes
      // mutation-out/) and parsed by the same shard step, so it carries the
      // same well-formedness guarantee.
      'mutation-out/shard-scope.xml',
    ]..sort();
    expect(manifests, isNotEmpty, reason: 'no mutation manifest at the root');

    for (final manifest in manifests) {
      String? failure;
      try {
        final result = Process.runSync('python3', [
          '-c',
          'import sys, xml.etree.ElementTree as ET; ET.parse(sys.argv[1])',
          manifest,
        ]);
        if (result.exitCode != 0) {
          failure = '$manifest is not well-formed XML: ${result.stderr}';
        }
      } on ProcessException catch (error) {
        failure = 'python3 is required to parse $manifest: $error';
      }
      expect(failure, isNull);
    }
  });

  test('the survivors are filed by the shared gate, not by this script', () {
    seedFixture();

    final result = runScript([
      '--manifest',
      'mutation-scope-catalog.xml',
      '--file-issues',
      '--out',
      'out',
    ]);

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    final calls = read('dart-args.txt');
    // The whole lane — extraction, marker, dedupe, label, gh calls — belongs to
    // `zmutation_gate issues`; this script's job is to hand it the report.
    expect(
      calls,
      contains('run zuraffa_mutation_gate:zmutation_gate issues --report'),
    );
    expect(calls, contains('out/mutation-test.xunit.xml'));
    expect(calls, contains('--label mutation-survivor'));
  });

  test('--dry-run forwards to the gate and files nothing', () {
    seedFixture();

    final result = runScript([
      '--manifest',
      'mutation-scope-catalog.xml',
      '--dry-run',
      '--out',
      'out',
    ]);

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    final calls = read('dart-args.txt');
    // --dry-run stays a real mode: the gate prints what it would file, so the
    // script forwards the flag instead of falling into the not-filed branch.
    expect(
      calls,
      contains('run zuraffa_mutation_gate:zmutation_gate issues --report'),
    );
    expect(calls, contains('--dry-run'));
    expect(result.stdout, isNot(contains('pass --file-issues')));
    expect(exists('gh-state/created-titles.txt'), isFalse);
  });

  test('--dry-run wins over --file-issues and never asks for it', () {
    seedFixture();

    final result = runScript([
      '--manifest',
      'mutation-scope-catalog.xml',
      '--dry-run',
      '--file-issues',
      '--out',
      'out',
    ]);

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    expect(read('dart-args.txt'), contains('--dry-run'));
    expect(result.stdout, isNot(contains('pass --file-issues')));
    expect(exists('gh-state/created-titles.txt'), isFalse);
  });

  test('without --file-issues nothing is filed and the report is named', () {
    seedFixture();

    final result = runScript([
      '--manifest',
      'mutation-scope-catalog.xml',
      '--out',
      'out',
    ]);

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    expect(read('dart-args.txt'), isNot(contains('issues')));
    expect(result.stdout, contains('not filed'));
  });

  group('zero-mutant reports and the grading verdict', () {
    test('a clean zero-mutant sweep synthesizes an empty 0/0 report and still exits 0', () {
      seedFixture();

      final result = runScript(
        ['--manifest', 'mutation-scope-catalog.xml', '--out', 'out'],
        env: {'ZERO_EMPTY': '1'},
      );

      expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
      // A green sweep that wrote no report is zero mutants, not a crash: the
      // script synthesizes the 0/0 evidence and grades it instead of exiting 1.
      final report = read('out/mutation-test.xunit.xml');
      expect(report, contains('tests="0"'), reason: report);
      expect(report, contains('failures="0"'), reason: report);
      // The gate was handed the synthesized report, so the absence was not read
      // as a crash.
      expect(read('gate-args.txt'), contains('out/mutation-test.xunit.xml'));
    });

    test('a grading gate that exits 2 fails the run instead of exiting 0', () {
      seedFixture();

      final result = runScript(
        ['--manifest', 'mutation-scope-catalog.xml', '--out', 'out'],
        env: {'GATE_EXIT': '2'},
      );

      // A grading gate exit outside {0,1} is a hard error (usage/config), not a
      // normal grade; the script must fail non-zero rather than report success.
      expect(result.exitCode, isNot(0));
      expect(result.exitCode, 2);
      expect(result.stdout, contains('gate verdict exit 2'));
    });
  });
}
