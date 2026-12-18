import 'dart:io';

import 'package:test/test.dart';

/// Regression gate for `scripts/mutation_ratchet.sh` (issue #318).
///
/// The ratchet's promote step rewrites the `<files>` block of
/// `mutation-scope.xml` in place. That block carries XML comments between
/// entries — the manifest documents why a group of files is scoped there — and
/// the original parser ran a `<file>` regex over every non-empty line, so the
/// first comment line crashed the run with
/// `AttributeError: 'NoneType' object has no attribute 'group'` before a single
/// mutant was swept.
///
/// These tests run the real script in a throwaway fixture (a stubbed gate for
/// the census and a stubbed `dart` for the sweep) and pin four things: the
/// promotion is inserted in order, a comment stays attached to the entry it
/// documents, the comments survive the rewrite verbatim, and a line that is
/// neither a comment nor a `<file>` entry fails with a named error instead of
/// a traceback.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg318_root');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  void chmod(String path) {
    final r = Process.runSync('chmod', ['+x', '${root.path}/$path']);
    expect(r.exitCode, 0, reason: 'chmod +x $path: ${r.stderr}');
  }

  /// A minimal ratchet fixture: one backlog entry (`lib/b.dart`, one mutant)
  /// that sorts between the two already-scoped files around an XML comment.
  ///
  /// [censusWeights] is what the stubbed census measures, [sweepReport] what
  /// the stubbed sweep writes: both are knobs because the ratchet's verdict
  /// hangs on the difference between a measured zero and a sweep that graded
  /// nothing.
  void seedFixture({
    String extraFilesLine = '',
    String censusWeights = 'lib/a.dart 5\nlib/b.dart 1\nlib/c.dart 5\n',
    String sweepReport = '<testsuite><testcase name="mutant"><system-out>ok</system-out></testcase></testsuite>\n',
  }) {
    File('${root.path}/scripts/mutation_ratchet.sh')
      ..createSync(recursive: true)
      ..writeAsBytesSync(
        File('${Directory.current.path}/scripts/mutation_ratchet.sh')
            .readAsBytesSync(),
      );

    write('mutation-scope.xml', '''<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
  <files>
    <file>lib/a.dart</file>
    <!-- The middle group. Kept between the entries on purpose,
         and rewritten by the promote step. -->
    <file>lib/c.dart</file>$extraFilesLine
  </files>
  <commands>
    <command group="test">true</command>
  </commands>
</mutations>
''');

    write('mutation-scope-exempt.txt', '''# the backlog
lib/b.dart	one measured mutant (#318)
''');

    write(
      'test/release/mutation_scope_inventory_test.dart',
      'const int mutationBacklogBudget = 1;\n',
    );

    write('census-weights.txt', censusWeights);
    write('sweep-report.xml', sweepReport);

    // The census stub: answer --measure-weights with a mass per backlog file.
    write('scripts/mutation_gate.sh', r'''#!/usr/bin/env bash
set -euo pipefail
weights=''
while [ $# -gt 0 ]; do
    case "$1" in
        --measure-weights) weights="$2"; shift 2 ;;
        *) shift ;;
    esac
done
[ -n "$weights" ] || exit 0
cp "$(dirname "$0")/../census-weights.txt" "$weights"
''');

    // The sweep stub: `dart run mutation_test <batch.xml> -f all -o <dir>`
    // captures the batch manifest and writes the seeded report.
    write('bin/dart', r'''#!/usr/bin/env bash
set -euo pipefail
[ "${1:-}" = run ] && [ "${2:-}" = mutation_test ] || exit 0
shift 2
out=''
batch=''
while [ $# -gt 0 ]; do
    case "$1" in
        -o) out="$2"; shift 2 ;;
        *.xml) batch="$1"; shift ;;
        *) shift ;;
    esac
done
mkdir -p "$out"
cp "$batch" "$(dirname "$0")/../captured-batch.xml"
cp "$(dirname "$0")/../sweep-report.xml" "$out/mutation-test.xunit.xml"
''');

    chmod('scripts/mutation_gate.sh');
    chmod('bin/dart');
  }

  ProcessResult runRatchet() => Process.runSync(
    'bash',
    ['scripts/mutation_ratchet.sh'],
    workingDirectory: root.path,
    environment: {'PATH': '${root.path}/bin:${Platform.environment['PATH']}'},
  );

  String combined(ProcessResult r) => '${r.stdout}\n${r.stderr}';

  String read(String path) => File('${root.path}/$path').readAsStringSync();

  test('promotes the batch past an XML comment and keeps the comment', () {
    seedFixture();
    final r = runRatchet();
    expect(
      r.exitCode,
      0,
      reason: 'the ratchet must land a clean batch:\n${combined(r)}',
    );
    expect(combined(r), isNot(contains('Traceback')));

    final manifest = read('mutation-scope.xml');
    expect(
      manifest,
      contains('''
    <file>lib/a.dart</file>
    <file>lib/b.dart</file>
    <!-- The middle group. Kept between the entries on purpose,
         and rewritten by the promote step. -->
    <file>lib/c.dart</file>'''),
      reason:
          'the promoted entry joins the sorted entries and the comment stays '
          'attached to the entry it documents:\n$manifest',
    );

    final batch = read('captured-batch.xml');
    expect(batch, contains('<file>lib/b.dart</file>'));
    expect(
      batch,
      contains('group="test">true</command>'),
      reason: 'the batch reuses the scope command:\n$batch',
    );

    expect(
      read('mutation-scope-exempt.txt'),
      isNot(contains('lib/b.dart')),
      reason: 'a promoted file leaves the backlog',
    );
    expect(
      read('test/release/mutation_scope_inventory_test.dart'),
      contains('const int mutationBacklogBudget = 0;'),
      reason: 'a clean batch lowers the budget to the new entry count',
    );
  });

  test('re-measures the promoted tree with --allow-dirty, so the promotion is '
      'not reverted by the working-tree guard', () {
    seedFixture();
    // The re-measure only runs when a weights table already exists.
    write('mutation-weights.txt', '# weights\nlib/a.dart 5\nlib/c.dart 5\n');
    // The census runs on a clean tree; the re-measure runs after the
    // promotion dirtied mutation-scope.xml, and the gate refuses a dirty
    // tree unless --allow-dirty is passed. Mirror that guard here: the
    // re-measure (no --scope) fails without the waiver, exactly as the real
    // adapter does.
    write('scripts/mutation_gate.sh', r'''#!/usr/bin/env bash
set -euo pipefail
weights=''
scope=0
allow_dirty=0
while [ $# -gt 0 ]; do
    case "$1" in
        --measure-weights) weights="$2"; shift 2 ;;
        --scope) scope=1; shift 2 ;;
        --allow-dirty) allow_dirty=1; shift ;;
        *) shift ;;
    esac
done
[ -n "$weights" ] || exit 0
if [ "$scope" -eq 0 ] && [ "$allow_dirty" -eq 0 ]; then
    echo 'mutation_gate: refusing to sweep a dirty working tree' >&2
    exit 2
fi
printf 'lib/a.dart 5\nlib/b.dart 1\nlib/c.dart 5\n' > "$weights"
''');
    chmod('scripts/mutation_gate.sh');

    final r = runRatchet();
    expect(
      r.exitCode,
      0,
      reason: 'the re-measure must pass --allow-dirty:\n${combined(r)}',
    );
    expect(
      read('mutation-weights.txt'),
      contains('lib/b.dart'),
      reason: 'the re-measured table must describe the promoted scope',
    );
  });

  test('forwards --allow-dirty through the gate adapter', () {
    File('${root.path}/scripts/mutation_gate.sh')
      ..createSync(recursive: true)
      ..writeAsBytesSync(
        File('${Directory.current.path}/scripts/mutation_gate.sh')
            .readAsBytesSync(),
      );
    write('bin/dart', r'''#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$@" > "$(dirname "$0")/../captured-args.txt"
''');
    chmod('bin/dart');

    final r = Process.runSync(
      'bash',
      [
        'scripts/mutation_gate.sh',
        '--allow-dirty',
        '--measure-weights',
        'w.txt',
        '--out',
        'count-out',
      ],
      workingDirectory: root.path,
      environment: {'PATH': '${root.path}/bin:${Platform.environment['PATH']}'},
    );
    expect(
      r.exitCode,
      0,
      reason: 'the adapter must accept --allow-dirty:\n${combined(r)}',
    );
    expect(
      read('captured-args.txt'),
      contains('--allow-dirty'),
      reason: 'the waiver must reach the shared gate',
    );
  });

  test('a malformed <files> line is a named error, not a traceback', () {
    seedFixture(extraFilesLine: '\n    not-a-file-entry');
    final r = runRatchet();
    expect(r.exitCode, isNot(0));
    final text = combined(r);
    expect(text, contains('unexpected line in <files>'));
    expect(text, isNot(contains('Traceback')));
  });

  test(
    'a manifest with no <files> block is a named error, not a traceback',
    () {
      seedFixture();
      write('mutation-scope.xml', '''<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
  <commands>
    <command group="test">true</command>
  </commands>
</mutations>
''');
      final r = runRatchet();
      expect(r.exitCode, isNot(0));
      final text = combined(r);
      expect(text, contains('no <files> block'));
      expect(text, isNot(contains('Traceback')));
    },
  );

  test('an entry sharing a line with a comment close is still indexed', () {
    seedFixture(censusWeights: 'lib/a.dart 5\nlib/c.dart 5\nlib/e.dart 1\n');
    write('mutation-scope.xml', '''<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
  <files>
    <file>lib/a.dart</file>
    <!-- done --> <file>lib/c.dart</file>
  </files>
  <commands>
    <command group="test">true</command>
  </commands>
</mutations>
''');
    write('mutation-scope-exempt.txt', '''# the backlog
lib/e.dart	one measured mutant (#318)
''');
    final r = runRatchet();
    expect(
      r.exitCode,
      0,
      reason: 'the ratchet must land a clean batch:\n${combined(r)}',
    );
    final manifest = read('mutation-scope.xml');
    expect(
      manifest,
      contains('''
    <file>lib/a.dart</file>
    <!-- done --> <file>lib/c.dart</file>
    <file>lib/e.dart</file>'''),
      reason:
          'lib/c.dart is an entry, so lib/e.dart lands after it instead of '
          'between the comment and its entry:\n$manifest',
    );
  });

  test('a measured zero-mutant batch lands instead of being called '
      'unmeasured', () {
    // A file that generates no mutant at all (a library shell whose code lives
    // in its parts, a part holding only string literals) sweeps to an EMPTY
    // report. The census already measured that zero, so the emptiness is the
    // measurement, not evidence of a sweep that died early.
    seedFixture(
      censusWeights: 'lib/b.dart 0\n',
      sweepReport: '<testsuite></testsuite>\n',
    );
    final r = runRatchet();
    expect(
      r.exitCode,
      0,
      reason:
          'a batch measured at zero mutants has nothing to grade and must '
          'land:\n${combined(r)}',
    );
    expect(combined(r), contains('batch landed cleanly'));
    expect(
      read('mutation-scope.xml'),
      contains('<file>lib/b.dart</file>'),
      reason: 'the promoted file joins the scope',
    );
    expect(
      read('mutation-scope-exempt.txt'),
      isNot(contains('lib/b.dart')),
      reason: 'the promoted file leaves the backlog',
    );
    expect(
      read('test/release/mutation_scope_inventory_test.dart'),
      contains('const int mutationBacklogBudget = 0;'),
      reason: 'the budget drops to the new entry count',
    );
  });

  test('an empty report is still refused when the batch has mass', () {
    // The zero-mass waiver above must not weaken the guard: a batch the census
    // measured at one mutant and the sweep graded none of is unmeasured.
    seedFixture(sweepReport: '<testsuite></testsuite>\n');
    final r = runRatchet();
    expect(r.exitCode, 2, reason: combined(r));
    expect(combined(r), contains('measured nothing'));
    expect(
      read('mutation-scope-exempt.txt'),
      contains('lib/b.dart'),
      reason: 'an unmeasured batch is reverted',
    );
    expect(
      read('mutation-scope.xml'),
      isNot(contains('<file>lib/b.dart</file>')),
    );
  });

  test('a file the census did not measure is skipped, not guessed zero', () {
    // Absence from the census table is a measurement gap: treating it as a
    // zero would promote the file (and, after the zero-mass waiver, call the
    // empty sweep clean) on no evidence at all.
    seedFixture(censusWeights: 'lib/a.dart 5\nlib/c.dart 5\n');
    final r = runRatchet();
    expect(r.exitCode, 0, reason: combined(r));
    expect(combined(r), contains('no promotable batch'));
    expect(
      read('mutation-scope-exempt.txt'),
      contains('lib/b.dart'),
      reason: 'an unmeasured file stays a declared to-do',
    );
  });
}
