// Regression test for #1979.
//
// The ambiguous-`Field` compile error in zuraffa_codegen manifested when the
// code was compiled against zuraffa_core 8.0.0-dev.68 + zorphy_annotation
// 3.11.7 (the resolution zuraffa_ocr uses): zuraffa_core's barrel then
// re-exported `package:zorphy_annotation/src/query/field.dart`'s `Field`,
// which collided with code_builder's `Field` in
//   lib/src/core/builder/factories/di_bootstrap_factory.dart
//   lib/src/self_host/testing_factory.dart
//   lib/src/self_host/link_factory.dart
// (and their parts).
//
// Upstream zuraffa_core#2618 fixed the barrel: from 8.0.0-dev.72 the umbrella
// hides `Field`, so the interim `hide Field` workaround on those three
// libraries was retired and this package's kernel floor moved to that release.
// This test builds a throwaway consumer that imports the three libraries under
// the supported resolution and asserts they compile with no ambiguous
// `Field`.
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
      '8.0.0-dev.72 + zorphy_annotation 3.11.8 (#1979)', () {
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
  zuraffa_core: 8.0.0-dev.72
  zorphy_annotation: 3.11.8
  code_builder: ^4.12.0
dependency_overrides:
  zuraffa_core: 8.0.0-dev.72
''');
      Directory('${pkg.path}/bin').createSync();
      File('${pkg.path}/bin/bin.dart').writeAsStringSync('''
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

void main() {
  // Referencing the entry points forces compilation of the three libraries
  // (and their parts) under the pinned .72/3.11.8 graph. An ambiguous `Field`
  // here means the kernel umbrella leaked zorphy's query `Field` again.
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

      // `dart compile exe` refuses a graph with build hooks (`sqlite3`, pulled
      // by zuraffa_core dev.72); `dart run` resolves the closure with hooks and
      // compiles the three libraries, so an ambiguous import fails the run.
      final run = Process.runSync('dart', [
        'run',
        'bin/bin.dart',
      ], workingDirectory: pkg.path);
      // The three libraries must compile under .72/3.11.8 with no ambiguous
      // `Field` (kernel #2618 hides it from the umbrella).
      expect(
        run.exitCode,
        0,
        reason:
            'the three libraries must compile under '
            'zuraffa_core 8.0.0-dev.72 + zorphy_annotation 3.11.8 '
            '(#1979); ambiguous `Field` fails with:\n'
            '${run.stdout}\n${run.stderr}',
      );
    } finally {
      if (work.existsSync()) work.deleteSync(recursive: true);
    }
  });
}
