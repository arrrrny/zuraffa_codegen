import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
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

  test('sdkLanguageVersion is the SDK constraint floor, not a ceiling', () {
    // The formatter runs at the language version the emitted pubspec pins, so
    // a caret/range constraint must resolve to its *lower* bound even when
    // dart_style supports a newer language (issue #1353).
    expect(sdkLanguageVersion('^3.11.0'), Version(3, 11, 0));
    expect(sdkLanguageVersion('>=3.9.1 <4.0.0'), Version(3, 9, 1));
    expect(sdkLanguageVersion('3.12.0'), Version(3, 12, 0));
    expect(() => sdkLanguageVersion('any'), throwsArgumentError);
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
