import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/cli/scaffold.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// The Layer 3 line an emitted app pins (issue #405).
///
/// A release commit bumps [packageVersion] before the line is hosted, so an
/// emitted constraint interpolating it cannot resolve inside the gates that
/// build an emitted app. The constraint is [layerLine] instead, and this test
/// pins that line to the versions this package actually resolves.
void main() {
  final lock = loadYaml(File('pubspec.lock').readAsStringSync()) as YamlMap;
  final packages = lock['packages'] as YamlMap;
  String resolved(String name) =>
      ((packages[name] as YamlMap)['version'] as String);

  const manifest = AppManifest(
    name: 'demo_app',
    persistence: StorePersistence.inMemory,
    capabilities: [],
    syncTransport: 'none',
    cachePolicy: 'none',
    tasks: [],
    routes: [AppRouteSpec(name: 'Home', path: '/')],
    plugins: [],
  );

  Map<String, String> appFiles() => {
    for (final operation
        in const AppCompositionFactory().emit(manifest).operations)
      operation.path: operation.content!,
  };

  test('layerLine is the hosted line this package resolves', () {
    expect(
      layerLine,
      resolved('zuraffa'),
      reason:
          'layerLine must be the zuraffa version this package resolves: a '
          'stale line emits a constraint the gate cannot resolve (#405).',
    );
    // The kernel can publish ahead of the facade: the facade lock then holds
    // at the last hosted release (recorded and justified in
    // facade_lock_line_test.dart). What the emitted app needs is that
    // `^layerLine` still ADMITS the kernel this package resolves.
    expect(
      VersionConstraint.parse('^$layerLine')
          .allows(Version.parse(resolved('zuraffa_core'))),
      isTrue,
      reason:
          'an emitted app pins zuraffa_core to ^$layerLine, which must admit '
          'the kernel this package resolves (${resolved('zuraffa_core')}).',
    );
  });

  test('an emitted application pins zuraffa and zuraffa_core to layerLine', () {
    final pubspec = appFiles()['pubspec.yaml']!;

    expect(pubspec, contains('\n  zuraffa: ^$layerLine\n'));
    expect(pubspec, contains('\n  zuraffa_core: ^$layerLine\n'));
  });

  test('a scaffolded app pins zuraffa_core to layerLine', () {
    final pubspec = scaffoldFiles('demo_app')
        .firstWhere((file) => file.path == 'pubspec.yaml')
        .content;

    expect(pubspec, contains('\n  zuraffa_core: ^$layerLine\n'));
  });

  test('no pubspec emitter interpolates packageVersion into a constraint', () {
    for (final path in [
      'lib/src/app/app_composition_factory.dart',
      'lib/src/cli/scaffold.dart',
    ]) {
      final offenders = File(path)
          .readAsLinesSync()
          .where(
            (line) =>
                RegExp(r'zuraffa(_core)?:').hasMatch(line) &&
                line.contains(r'$packageVersion'),
          )
          .toList();

      expect(
        offenders,
        isEmpty,
        reason:
            '$path interpolates packageVersion into a dependency constraint '
            '(${offenders.join('; ')}): a release bump then emits an '
            'unresolvable pin (#405).',
      );
    }
  });
}
