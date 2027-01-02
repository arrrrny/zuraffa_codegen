import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// Gate for the generated `zuraffa` facade line (issue #408, updated #2696).
///
/// `zuraffa`, `zuraffa_core` and this generator publish on one lockstep
/// `8.0.0-dev.N` line. The facade is GENERATED from the kernel by
/// `tool/regen_facade.dart` / the emitted-facade gate and published through
/// arrrrny/zuraffa — it is NOT a dependency of this generator (the published
/// facade is a separate-repo hold that zuraffa_codegen 5.0.0 no longer pins;
/// #2696). So this gate asserts the facade is generated, not a stale
/// dependency, and that the emitted facade line ([layerLine]) tracks the
/// resolved kernel.
void main() {
  final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
  final lock =
      (loadYaml(File('pubspec.lock').readAsStringSync()) as YamlMap)['packages']
          as YamlMap;
  String resolved(String name) =>
      ((lock[name] as YamlMap)['version'] as String);

  test('zuraffa is not a dependency of this generator (the facade is generated)',
      () {
    final declared = <String>{
      ...((pubspec['dependencies'] as YamlMap).keys.cast<String>()),
      ...((pubspec['dev_dependencies'] as YamlMap).keys.cast<String>()),
    };
    expect(
      declared,
      isNot(contains('zuraffa')),
      reason:
          'zuraffa_codegen generates the facade (emitted-facade gate / '
          'regen_facade.dart) and publishes 5.0.0 through arrrrny/zuraffa; it '
          'must not pin the separate-repo facade as a dependency (#2696).',
    );
  });

  test('the facade line (layerLine) is the generated facade, on the kernel\'s '
      'dev.N line', () {
    // The facade is generated from the kernel, so it tracks the kernel line.
    expect(
      layerLine,
      resolved('zuraffa_core'),
      reason:
          'the generated facade ($layerLine) must match the kernel this '
          'generator resolves (${resolved('zuraffa_core')}) on the '
          '8.0.0-dev.N line (the facade is generated, not a held dependency).',
    );
    expect(
      VersionConstraint.parse('^$layerLine')
          .allows(Version.parse(resolved('zuraffa_core'))),
      isTrue,
      reason: '^layerLine must admit the resolved kernel.',
    );
  });
}