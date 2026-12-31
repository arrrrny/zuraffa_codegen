import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/cli/scaffold.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../support/package_versions.dart' as package_versions;

/// The constraints this package emits are mirrored from its own metadata.
///
/// A literal is only as good as the gate keeping it current: `layerLine`
/// already has one (`layer_line_test.dart`), and these values drifted anyway
/// (issue #733). Reading `pubspec.yaml` here makes a stale mirror red instead
/// of silently emitted.
void main() {
  final doc = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
  final environment = doc['environment'] as YamlMap;
  final dependencies = doc['dependencies'] as YamlMap;

  test('packageVersion is this package release', () {
    expect(packageVersion, package_versions.packageVersion);
    expect(zfaToolVersion, package_versions.packageVersion);
  });

  test("emittedSdkConstraint is this package's own SDK floor", () {
    expect(
      emittedSdkConstraint,
      environment['sdk'],
      reason:
          'an emitted app cannot declare an SDK floor below the one the '
          'generator itself requires',
    );
  });

  test("the scaffolded zorphy line is this package's own zorphy line", () {
    expect(
      scaffoldZorphyConstraint,
      dependencies['zorphy'],
      reason:
          'a scaffold older than the line this generator resolves emits '
          'parts its own annotation cannot read',
    );
  });

  test("the manifest fallback is this package's own annotation line", () {
    expect(
      ManifestReader.defaultZorphyAnnotationConstraint,
      dependencies['zorphy_annotation'],
    );
  });

  test(
    "packageZuraffaCoreConstraint is this package's own zuraffa_core floor",
    () {
      expect(
        packageZuraffaCoreConstraint,
        dependencies['zuraffa_core'],
        reason:
            'the emitted floor is mirrored from pubspec.yaml; a stale mirror '
            'would emit an app the kernel cannot build (issue #2216)',
      );
    },
  );

  test('emittedCoreVersion is the bare zuraffa_core floor', () {
    expect(
      '^$emittedCoreVersion',
      dependencies['zuraffa_core'],
      reason:
          'the bare version must equal the constraint floor in pubspec.yaml',
    );
  });
}
