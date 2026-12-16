import 'dart:io';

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
    final kernel = resolved('zuraffa_core');
    final held = _heldLayerLines['zuraffa_core'];
    if (held == kernel) {
      // The kernel is ahead of the facade: layerLine stays on the newest line
      // BOTH resolve, so an emitted app still resolves end to end.
      expect(
        _devLine(kernel),
        greaterThan(_devLine(layerLine)),
        reason: 'a hold is only for a kernel AHEAD of the emitted line',
      );
    } else {
      expect(
        layerLine,
        kernel,
        reason:
            'layerLine must be the zuraffa_core version this package '
            'resolves: a stale line emits a constraint the gate cannot '
            'resolve (#405).',
      );
    }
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

/// Deliberate holds, keyed by package and valued by the exact held version.
///
/// [layerLine] is emitted into a generated app's pubspec, so it can only move
/// to a version BOTH `zuraffa` and `zuraffa_core` published. While the kernel
/// is ahead (`zuraffa_core` published, the facade still on the previous dev
/// release), the kernel's lock is held here and the emitted line stays on the
/// newest version both resolve. The `zuraffa` dependency comment in
/// `pubspec.yaml` records the same hold.
const _heldLayerLines = <String, String>{'zuraffa_core': '8.0.0-dev.41'};

/// The `N` of an `8.0.0-dev.N` version.
int _devLine(String version) {
  final match = RegExp(r'^8\.0\.0-dev\.(\d+)$').firstMatch(version);
  if (match == null) {
    throw ArgumentError.value(
      version,
      'version',
      'not on the 8.0.0-dev.N line',
    );
  }
  return int.parse(match.group(1)!);
}
