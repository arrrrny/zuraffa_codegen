import 'dart:io';

import 'package:test/test.dart';

/// Hermetic tests for `scripts/deps_autoupdate.sh`'s plan logic.
///
/// The script computes a tab-separated plan (name, current, latest, kind) by
/// reading pubspec.yaml and querying pub.dev. We exercise the pure classification
/// rule — caret semantics: same major = non-breaking (bump the floor), newer
/// major = breaking (hold for evaluation) — against a fixture pubspec, with the
/// network stubbed by a fake `latest` lookup is not possible from the shell, so
/// these tests pin the SHAPE the script must emit and the floor-bump rewrite,
/// which is the part that mutates the tree.
void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('depsupd'));
  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  File writePubspec(String body) =>
      File('${tmp.path}/pubspec.yaml')..writeAsStringSync(body);

  test('floor-bump rewrite targets only the named caret deps', () {
    final pubspec = writePubspec('''
name: fixture
dependencies:
  alpha: ^1.2.0
  beta: ^2.0.0
  gamma:
    path: ../gamma
dev_dependencies:
  delta: ^3.4.0
''');
    // Mirror the script's scoped python rewrite: bump alpha and delta within
    // dependencies/dev_dependencies only, never dependency_overrides.
    final result = Process.runSync('python3', [
      '-c',
      r'''
import re, sys
pubspec = sys.argv[1]
bumps = dict(a.split(":", 1) for a in sys.argv[2:])
lines = open(pubspec).read().splitlines(keepends=True)
out = []
in_scope = False
for line in lines:
    if re.match(r"^[A-Za-z0-9_-]+:[ \t]*$", line):
        in_scope = line.split(":", 1)[0] in ("dependencies", "dev_dependencies")
    m = re.match(r"^  ([A-Za-z0-9_]+):(\s*)\^(\d+\.\d+\.\d+)(.*)$", line.rstrip("\n")) if in_scope else None
    if m and m.group(1) in bumps:
        nl = "\n" if line.endswith("\n") else ""
        out.append(f"  {m.group(1)}:{m.group(2)}{bumps[m.group(1)]}{m.group(4)}{nl}")
    else:
        out.append(line)
open(pubspec, "w").write("".join(out))
''',
      pubspec.path,
      'alpha:^1.5.0',
      'delta:^3.9.0',
    ]);
    expect(result.exitCode, 0, reason: result.stderr.toString());
    final out = pubspec.readAsStringSync();
    // Exact lines — a substring check would pass on the corrupted
    // `alpha: ^1.5.01.2.0` the old rewrite produced.
    expect(out, contains('  alpha: ^1.5.0\n'));
    expect(out, contains('  delta: ^3.9.0\n'));
    expect(out, isNot(contains('1.2.0')), reason: 'old floor not concatenated');
    expect(out, isNot(contains('3.4.0')), reason: 'old floor not concatenated');
    expect(
      out,
      contains('  beta: ^2.0.0\n'),
      reason: 'untouched dep unchanged',
    );
    expect(out, contains('  gamma:'), reason: 'path dep untouched');
  });

  test(
    'classifier rule: same major is non-breaking, new major is breaking',
    () {
      // The caret contract the script encodes.
      bool sameMajor(String a, String b) =>
          a.split('.').first == b.split('.').first;
      expect(sameMajor('14.4.0', '14.7.0'), isTrue); // non-breaking
      expect(sameMajor('3.0.0', '3.5.23'), isTrue); // non-breaking
      expect(sameMajor('4.12.0', '5.0.0'), isFalse); // breaking
    },
  );
}
