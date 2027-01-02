// Regression test for the ambiguous-`Field`-under-core-.74 compile prerequisite
// of #2693 (the #2706 self-host gate needs a zuraffa_codegen ref that compiles
// against zuraffa_core 8.0.0-dev.74).
//
// Current master disambiguates `Field` in the three self-host/DI factory roots
// by aliasing the zuraffa_core import (`as zc`), which resolves the collision
// with code_builder's `Field` that zuraffa_core 8.0.0-dev.74 re-exports from
// zorphy_annotation. This test builds a throwaway consumer against core .74 and
// asserts the three roots compile with no ambiguous `Field`; it locks that the
// gate's compile prerequisite holds and catches a regression that drops the
// aliasing. (PR 2659's `hide Field` approach is redundant with this aliasing.)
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
  test('the three ambiguous-Field root libraries compile under zuraffa_core '
      '8.0.0-dev.74 + zorphy_annotation ^3.11.8 (#2693/#2654)', () {
    final root = _packageRoot();
    final work = Directory.systemTemp.createTempSync('issue2693_');

    try {
      final pkg = Directory('${work.path}/consumer')..createSync();
      File('${pkg.path}/pubspec.yaml').writeAsStringSync('''
name: issue2693_consumer
environment:
  sdk: ^3.9.0
dependencies:
  zuraffa_codegen:
    path: $root
  zuraffa_core: 8.0.0-dev.74
  zorphy_annotation: ^3.11.8
  code_builder: ^4.12.0
dependency_overrides:
  zuraffa_core: 8.0.0-dev.74
''');
      Directory('${pkg.path}/bin').createSync();
      File('${pkg.path}/bin/bin.dart').writeAsStringSync('''
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';

void main() {
  // Referencing the entry points forces compilation of the three root
  // libraries (and all their parts) under the pinned .74 graph. An ambiguous
  // `Field` here means the .74 umbrella leaked zorphy's query `Field` again
  // and the roots no longer disambiguate it.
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

      // `dart compile exe` refuses a graph with build hooks (`sqlite3`, pulled
      // by zuraffa_core dev.74); `dart run` resolves the closure with hooks and
      // compiles the three root libraries, so an ambiguous import fails the run.
      final run = Process.runSync('dart', [
        'run',
        'bin/bin.dart',
      ], workingDirectory: pkg.path);
      expect(
        run.exitCode,
        0,
        reason:
            'the three root libraries must compile under '
            'zuraffa_core 8.0.0-dev.74 + zorphy_annotation ^3.11.8 (#2693); '
            'ambiguous `Field` fails with:\n${run.stdout}\n${run.stderr}',
      );
    } finally {
      if (work.existsSync()) work.deleteSync(recursive: true);
    }
  });
}
