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

  /// The minimum version a `dependencies` [key] constraint in [pubspecYaml]
  /// admits.
  Version minimumConstraint(String pubspecYaml, String key) {
    final doc = loadYaml(pubspecYaml) as YamlMap;
    final constraint = (doc['dependencies'] as YamlMap)[key] as String;
    // The constraints this package emits are caret pins (or exact versions);
    // the minimum is the version the constraint starts at.
    final match = RegExp(r'^\^?\s*(\d+\.\d+\.\d+.*)$')
        .firstMatch(constraint.trim());
    if (match == null) {
      throw ArgumentError.value(
        constraint,
        'constraint',
        'unsupported constraint',
      );
    }
    return Version.parse(match.group(1)!);
  }

  test('layerLine is the generated facade line, on the kernel\'s dev.N line', () {
    // The facade is GENERATED from the kernel (tool/regen_facade.dart /
    // emitted-facade gate), not a dependency of this generator (#2696: the
    // published facade is a separate-repo hold zuraffa_codegen no longer pins).
    // So layerLine must equal the resolved kernel's line and `^layerLine` must
    // admit it — a stale line emits a constraint the gate cannot resolve (#405).
    expect(
      layerLine,
      resolved('zuraffa_core'),
      reason:
          'layerLine is the generated facade line and must match the kernel '
          'this generator resolves on the 8.0.0-dev.N line (the facade is '
          'generated from the kernel, not a held dependency).',
    );
    expect(
      VersionConstraint.parse('^$layerLine')
          .allows(Version.parse(resolved('zuraffa_core'))),
      isTrue,
      reason:
          'an emitted app pins zuraffa to ^$layerLine, which must admit the '
          'kernel this package resolves (${resolved('zuraffa_core')}).',
    );
  });

  test('an emitted application pins zuraffa to layerLine and zuraffa_core to the core floor', () {
    final pubspec = appFiles()['pubspec.yaml']!;

    expect(pubspec, contains('\n  zuraffa: ^$layerLine\n'));
    expect(
      pubspec,
      contains('\n  zuraffa_core: $packageZuraffaCoreConstraint\n'),
      reason:
          'the emitted zuraffa_core floor is the pubspec-mirrored kernel '
          'floor, not the facade line (issue #2216)',
    );
  });

  test('a scaffolded app pins zuraffa_core to the core floor', () {
    final pubspec = scaffoldFiles('demo_app')
        .firstWhere((file) => file.path == 'pubspec.yaml')
        .content;

    expect(
      pubspec,
      contains('\n  zuraffa_core: $packageZuraffaCoreConstraint\n'),
    );
  });

  test('the emitted zuraffa_core floor meets or exceeds pubspec.yaml\'s kernel floor', () {
    final ownFloor = minimumConstraint(
      File('pubspec.yaml').readAsStringSync(),
      'zuraffa_core',
    );
    for (final pubspec in [
      appFiles()['pubspec.yaml']!,
      scaffoldFiles('demo_app')
          .firstWhere((file) => file.path == 'pubspec.yaml')
          .content,
    ]) {
      expect(
        minimumConstraint(pubspec, 'zuraffa_core'),
        greaterThanOrEqualTo(ownFloor),
        reason:
            'an emitted zuraffa_core floor below the kernel floor this '
            'generator resolves would not compile the generated code '
            '(issue #2216)',
      );
    }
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
