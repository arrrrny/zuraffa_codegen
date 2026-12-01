import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/version.dart';

void main() {
  test('packageVersion is the prerelease line', () {
    expect(packageVersion, startsWith('8.0.0-dev.'));
  });

  test('zfaToolVersion matches the package version', () {
    expect(zfaToolVersion, packageVersion);
  });

  test('packageVersion matches pubspec.yaml — the publish source of truth', () {
    final doc = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    expect(
      packageVersion,
      doc['version'],
      reason:
          'lib/src/version.dart must not drift from pubspec.yaml: '
          '`dart pub publish` reads the manifest, so a stale constant would '
          'ship a version the tool never reports (#51).',
    );
  });
}
