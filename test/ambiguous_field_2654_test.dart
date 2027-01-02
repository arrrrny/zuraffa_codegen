// Regression test for #2654.
//
// zuraffa_codegen 8.0.0-dev.74 did not compile: zuraffa_core .74 re-exported
// zorphy_annotation's query/Field, which collided with code_builder's Field in
// the self-host/DI factories and their parts
//   lib/src/core/builder/factories/di_bootstrap_factory.dart        (+ parts)
//   lib/src/self_host/testing_factory.dart                          (+ parts)
//   lib/src/self_host/link_factory.dart
// The #2654 fix hid zuraffa_core's Field in those roots. The zorphy-5
// migration (#2682) then removed the bare `Field` class outright
// (zorphy_annotation 5.0.0 renamed it `ZorphyDescriptorField`), so the
// collision is structurally impossible from 8.0.0-dev.76 and the historical
// .74/3.11.8 resolution is no longer resolvable (the migration pins
// zorphy_annotation ^5.0.0 graph-wide). This test therefore pins the three root
// libraries under the current supported .76 + 5.0.0 graph and asserts they
// compile with no ambiguous `Field`, mirroring the #1979 guard re-pin to the
// same line.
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
      '8.0.0-dev.80 + zorphy_annotation 5.0.1 (#2654, #2682)', () {
    final root = _packageRoot();
    final work = Directory.systemTemp.createTempSync('issue2654_');

    try {
      final pkg = Directory('${work.path}/consumer')..createSync();
      File('${pkg.path}/pubspec.yaml').writeAsStringSync('''
name: issue2654_consumer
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
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';
import 'package:zuraffa_codegen/src/self_host/link_factory.dart';

void main() {
  // Referencing the entry points forces compilation of the three root
  // libraries (and all their parts) under the pinned .76/5.0.0 graph. An
  // ambiguous `Field` here means the umbrella leaked a colliding symbol again.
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
      // by zuraffa_core dev.76); `dart run` resolves the closure with hooks and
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
            'zuraffa_core 8.0.0-dev.76 + zorphy_annotation 5.0.0 (#2654, #2682); '
            'ambiguous `Field` fails with:\n${run.stdout}\n${run.stderr}',
      );
    } finally {
      if (work.existsSync()) work.deleteSync(recursive: true);
    }
  });
}
