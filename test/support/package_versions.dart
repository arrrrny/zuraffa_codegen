// Shared version facts for the suite's version assertions.
//
// One read of `pubspec.yaml` for the whole suite: a release bump never has to
// edit a test fixture, and a fixture that drifts from `pubspec.yaml` fails
// through the constant instead of shipping a stale version (issue #2322).
//
// The working directory must be the package root — the repo's `dart test`
// convention (see `test/release/example_lock_version_test.dart`).

import 'dart:io';

import 'package:yaml/yaml.dart';

/// The current `zuraffa_codegen` version, exactly as `pubspec.yaml` declares
/// it (e.g. `8.0.0-dev.72`).
///
/// Fail-closed: throws when the manifest declares no string `version:`.
String get packageVersion {
  final File pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    throw StateError('pubspec.yaml not found (run from the package root)');
  }
  final Object? doc = loadYaml(pubspec.readAsStringSync());
  if (doc is! YamlMap) {
    throw StateError('pubspec.yaml is not a mapping');
  }
  final Object? version = doc['version'];
  if (version is! String || version.trim().isEmpty) {
    throw StateError('pubspec.yaml declares no string version');
  }
  return version;
}

/// The `MAJOR.MINOR.PATCH` release line of [packageVersion] (`8.0.0-dev.72` -> `8.0.0`).
///
/// Fail-closed: throws when the version is not `x.y.z...`.
String get packageVersionLine {
  final RegExpMatch? match = RegExp(r'^(\d+\.\d+\.\d+)')
      .firstMatch(packageVersion);
  if (match == null) {
    throw StateError('pubspec.yaml version "$packageVersion" is not x.y.z');
  }
  return match.group(1)!;
}
