// Regression test for #2676.
//
// zuraffa_core 8.0.0-dev.75 re-exports zorphy_annotation's
// query/field.dart `Field` unqualified from its umbrella barrel
// (zuraffa_core#881), which collides with code_builder's `Field` in the
// di_bootstrap and self_host emitter libraries when zuraffa_codegen is built
// against .75:
//
//   lib/src/core/builder/factories/di_bootstrap_factory.dart    (5 parts)
//   lib/src/self_host/testing_factory.dart                      (5 parts)
//   lib/src/self_host/link_factory.dart                         (standalone)
//
// The three parents above cover every file the analyzer flags: the five
// di_bootstrap_* and five testing_factory_* erroring files are `part of` one
// of the two factory parents, and link_factory is standalone. Parts inherit
// the parent's import scope, so hiding `Field` on the zuraffa_core import in
// the three parents fixes all eleven.
//
// This test builds a throwaway consumer that imports the three parent
// libraries under the supported .75 resolution and asserts they compile with
// no ambiguous `Field`. It fails on the unfixed tree with the ambiguous-import
// error and passes once the parents hide `Field` from the zuraffa_core import
// and build with code_builder.Field (the fix for #2676).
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
  test('the ambiguous-Field parents compile under zuraffa_core '
      '8.0.0-dev.75 + zorphy_annotation 3.11.8 (#2676)', () {
    final root = _packageRoot();
    final work = Directory.systemTemp.createTempSync('issue2676_');

    try {
      final pkg = Directory('${work.path}/consumer')..createSync();
      File('${pkg.path}/pubspec.yaml').writeAsStringSync('''
name: issue2676_consumer
environment:
  sdk: ^3.9.0
dependencies:
  zuraffa_codegen:
    path: $root
  zuraffa_core: 8.0.0-dev.75
  zorphy_annotation: 3.11.8
  code_builder: ^4.12.0
dependency_overrides:
  zuraffa_core: 8.0.0-dev.75
''');
      Directory('${pkg.path}/bin').createSync();
      File('${pkg.path}/bin/bin.dart').writeAsStringSync('''
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

void main() {
  // Referencing the entry points forces compilation of the three parent
  // libraries (and all their parts) under the pinned .75 graph. An ambiguous
  // `Field` here means zuraffa_core .75's barrel leaked zorphy's query
  // `Field` without the parents hiding it (#2676).
  final factories = <Object>[
    DiBootstrapFactory.new,
    TestingFactory.new,
    LinkFactory.new,
  ];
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

      // `dart compile exe` refuses a graph with build hooks (sqlite3, pulled
      // by zuraffa_core dev.75); `dart run` resolves the closure with hooks
      // and compiles the three parent libraries, so an ambiguous `Field` fails
      // the run.
      final run = Process.runSync('dart', [
        'run',
        'bin/bin.dart',
      ], workingDirectory: pkg.path);
      // The three parents (and their parts) must compile under .75/3.11.8 with
      // no ambiguous `Field` (#2676).
      expect(
        run.exitCode,
        0,
        reason:
            'the three ambiguous-Field parents must compile under '
            'zuraffa_core 8.0.0-dev.75 + zorphy_annotation 3.11.8 '
            '(#2676); ambiguous `Field` fails with:\n'
            '${run.stdout}\n${run.stderr}',
      );
    } finally {
      if (work.existsSync()) work.deleteSync(recursive: true);
    }
  });
}
