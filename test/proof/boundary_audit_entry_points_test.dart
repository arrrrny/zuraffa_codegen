import 'dart:io';

import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// Pairing test for the auditor entry points (AGENTS.md rule 11): the
/// source-only seam, the tree walk and their agreement.
void main() {
  test('a missing directory is an empty audit, never an error', () async {
    final missing = Directory.systemTemp.createTempSync('zfa_missing_')
      ..deleteSync();
    final auditor = BoundaryHygieneAuditor(root: missing.path);
    expect(await auditor.auditDirectory(missing), isEmpty);
  });

  test('a parse error is reported as ZFA000 with the parser diagnostic', () {
    final violations = BoundaryHygieneAuditor().auditSource(
      source: 'class {',
      filePath: 'lib/src/broken.dart',
    );
    expect(violations.map((violation) => violation.code), contains('ZFA000'));
    expect(
      violations.firstWhere((violation) => violation.code == 'ZFA000').message,
      isNotEmpty,
    );
  });

  test('a clean source has no violations', () {
    final violations = BoundaryHygieneAuditor().auditSource(
      source: 'class Greeting {\n  final String name = "x";\n}\n',
      filePath: 'lib/src/greeting.dart',
    );
    expect(violations, isEmpty);
  });

  test('a tree audit attributes paths relative to the root', () async {
    final root = Directory.systemTemp.createTempSync('zfa_tree_');
    addTearDown(() => root.deleteSync(recursive: true));
    final impl = File('${root.path}/lib/src/foo_impl.dart');
    impl.createSync(recursive: true);
    impl.writeAsStringSync('class FooImpl {}\n');

    final diagnostics = await BoundaryHygieneAuditor(root: root.path)
        .auditDirectory(root);

    expect(diagnostics.map((d) => d.code), contains('ZFA003'));
    expect(
      diagnostics.firstWhere((d) => d.code == 'ZFA003').filePath,
      'lib/src/foo_impl.dart',
    );
    // `audit()` is the synchronous tree walk: both surfaces agree.
    expect(
      BoundaryHygieneAuditor(root: root.path).audit().map((v) => v.path),
      contains('lib/src/foo_impl.dart'),
    );
  });

  test('a single file audit agrees with the tree audit', () async {
    final root = Directory.systemTemp.createTempSync('zfa_file_');
    addTearDown(() => root.deleteSync(recursive: true));
    final file = File('${root.path}/lib/src/foo_impl.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('class FooImpl {}\n');

    final single = await BoundaryHygieneAuditor(root: root.path)
        .auditFile(file, root: root.path);
    expect(single.map((violation) => violation.code), contains('ZFA003'));
    expect(single.first.path, 'lib/src/foo_impl.dart');
  });

  test('a symlink cycle under lib/ does not hang or traverse symlinks', () {
    final root = Directory.systemTemp.createTempSync('zfa_cycle_');
    addTearDown(() => root.deleteSync(recursive: true));
    final lib = Directory('${root.path}/lib')..createSync(recursive: true);
    File('${lib.path}/good.dart').writeAsStringSync('class Good {}\n');
    Link('${lib.path}/loop').createSync(lib.path); // lib/loop -> lib (cycle)
    final target = Directory('${root.path}/target')..createSync();
    File('${target.path}/bad.dart').writeAsStringSync('class BadImpl {}\n');
    Link('${lib.path}/ext').createSync(target.path); // lib/ext -> target

    // Unfixed audit() follows symlinks: the recursive walk loops on lib/loop
    // (reproduced standalone via `dart run`: all cycle shapes hang, exit 124)
    // and, under the test runner, still traverses lib/ext and reports
    // bad.dart. The fix passes followLinks: false -- matching auditDirectory --
    // so the walk neither loops nor descends into symlinked directories.
    final violations = BoundaryHygieneAuditor(root: root.path).audit();

    expect(
      violations.map((v) => v.path).any((path) => path.contains('bad.dart')),
      isFalse,
      reason: 'audit() must not traverse the symlinked lib/ext directory',
    );
  });

  test('tree and single-file audits report POSIX paths', () async {
    final root = Directory.systemTemp.createTempSync('zfa_posix_');
    addTearDown(() => root.deleteSync(recursive: true));
    final impl = File('${root.path}/lib/src/foo_impl.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('class FooImpl {}\n');

    final tree = await BoundaryHygieneAuditor(root: root.path)
        .auditDirectory(root);
    expect(tree.map((d) => d.filePath), contains('lib/src/foo_impl.dart'));
    expect(tree.every((d) => !d.filePath.contains(r'\')), isTrue);

    final single = await BoundaryHygieneAuditor(root: root.path)
        .auditFile(impl, root: root.path);
    expect(single.map((v) => v.path), contains('lib/src/foo_impl.dart'));
    expect(single.every((v) => !v.path.contains(r'\')), isTrue);
  });
}
