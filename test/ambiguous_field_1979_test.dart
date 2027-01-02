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
//
// The zorphy-5 migration (#2682, issues #1746/#1747) supersedes the
// dev.72-era resolution itself: zorphy_annotation 5.0.0 removed the bare
// `Field` class (renamed `ZorphyDescriptorField`), so the collision is
// structurally impossible from 8.0.0-dev.76, and a consumer pulling
// zuraffa_codegen from path can no longer resolve zorphy_annotation 3.x —
// the historical .72/3.11.8 pin is unsolvable by construction. This test
// now pins the three libraries under the supported zorphy-5 resolution and
// asserts they compile with no ambiguous import.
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
      '8.0.0-dev.80 + zorphy_annotation 5.0.1 (#1979, #2682)', () {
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
  zuraffa_core: 8.0.0-dev.80
  zorphy_annotation: 5.0.1
  code_builder: ^4.12.0
dependency_overrides:
  zuraffa_core: 8.0.0-dev.80
''');
      Directory('${pkg.path}/bin').createSync();
      File('${pkg.path}/bin/bin.dart').writeAsStringSync('''
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

void main() {
  // Referencing the entry points forces compilation of the three libraries
  // (and their parts) under the pinned .76/5.0.0 graph. An ambiguous import
  // here means the kernel umbrella leaked a colliding symbol again.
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
      // by zuraffa_core); `dart run` resolves the closure with hooks and
      // compiles the three libraries, so an ambiguous import fails the run.
      final run = Process.runSync('dart', [
        'run',
        'bin/bin.dart',
      ], workingDirectory: pkg.path);
      // The three libraries must compile under .76/5.0.0 with no ambiguous
      // import (the zorphy-5 rename removed the bare `Field`, #2682).
      expect(
        run.exitCode,
        0,
        reason:
            'the three libraries must compile under '
            'zuraffa_core 8.0.0-dev.76 + zorphy_annotation 5.0.0 '
            '(#1979, #2682); ambiguous import fails with:\n'
            '${run.stdout}\n${run.stderr}',
      );
    } finally {
      if (work.existsSync()) work.deleteSync(recursive: true);
    }
  });
}
