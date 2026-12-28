// Regression test for #1979.
//
// The ambiguous-`Field` compile error in zuraffa_codegen manifests when the
// code is compiled against zuraffa_core 8.0.0-dev.68 + zorphy_annotation
// 3.11.7 (the resolution zuraffa_ocr uses): zuraffa_core's barrel then
// re-exports `package:zorphy_annotation/src/query/field.dart`'s `Field`,
// which collides with code_builder's `Field` in
//   lib/src/core/builder/factories/di_bootstrap_factory.dart
//   lib/src/self_host/testing_factory.dart
//   lib/src/self_host/link_factory.dart
// (and their parts). The master repo's own dev.67 resolution does not leak
// zorphine's `Field`, so this test pins the consumer's .68/3.11.7 graph in a
// throwaway package rather than bumping the repo's own dependencies.
//
// The fix hides zorphy's `Field` from the `zuraffa_core` import in each of
// those three libraries. This test builds a throwaway consumer that imports
// the three fixed libraries under .68/3.11.7 and asserts they compile with no
// ambiguous `Field`. On the unfixed tree the build fails with:
//   'Field' is imported from both
//   'package:code_builder/src/specs/field.dart' and
//   'package:zorphy_annotation/src/query/field.dart'.
import 'dart:io';

import 'package:test/test.dart';

/// Finds the zuraffa_codegen package root by walking up from the current
/// directory to the nearest `pubspec.yaml` naming zuraffa_codegen.
String _packageRoot() {
  var dir = Directory.current;
  while (true) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync()) {
      final lines = pubspec.readAsStringSync().split('\n');
      final isRoot = lines.any((l) => l.trim() == 'name: zuraffa_codegen');
      if (isRoot) return dir.path;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      fail('could not locate the zuraffa_codegen package root');
    }
    dir = parent;
  }
}

void main() {
  test('the three ambiguous-Field libraries compile under zuraffa_core '
      '8.0.0-dev.68 + zorphy_annotation 3.11.7 (#1979)', () {
    final root = _packageRoot();
    final work = Directory.systemTemp.createTempSync('issue1979_');

    try {
      final pkg = Directory('${work.path}/consumer')..createSync();
      File('${pkg.path}/pubspec.yaml').writeAsStringSync('''
name: issue1979_consumer
environment:
  sdk: ^3.9.0
dependencies:
  zuraffa_codegen:
    path: $root
  zuraffa_core: 8.0.0-dev.68
  zorphy_annotation: 3.11.7
  code_builder: ^4.12.0
dependency_overrides:
  zuraffa_core: 8.0.0-dev.68
''');
      Directory('${pkg.path}/bin').createSync();
      File('${pkg.path}/bin/bin.dart').writeAsStringSync('''
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

void main() {
  // Referencing the entry points forces compilation of the three libraries
  // (and their parts) under the pinned .68/3.11.7 graph. On the unfixed
  // tree this fails to compile with the ambiguous `Field` error.
  final factories = <Object>[DiBootstrapFactory.new, TestingFactory.new, LinkFactory.new];
  print(factories);
}
''');

      final pubGet = Process.runSync('dart', [
        'pub',
        'get',
        '--no-example',
      ], workingDirectory: pkg.path);
      if (pubGet.exitCode != 0) {
        fail('pub get failed:\n${pubGet.stderr}');
      }

      final compile = Process.runSync('dart', [
        'compile',
        'exe',
        'bin/bin.dart',
        '-o',
        '${work.path}/out',
      ], workingDirectory: pkg.path);
      // The fixed libraries must compile under .68/3.11.7 with no ambiguous
      // `Field`. On the unfixed tree this exits non-zero with the #1979 error.
      expect(
        compile.exitCode,
        0,
        reason:
            'the three fixed libraries must compile under '
            'zuraffa_core 8.0.0-dev.68 + zorphy_annotation 3.11.7 '
            '(#1979); unfixed tree fails with:\n${compile.stderr}',
      );
    } finally {
      if (work.existsSync()) work.deleteSync(recursive: true);
    }
  });
}
