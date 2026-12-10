import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../support/file_matchers.dart';

/// `example/pubspec.yaml` must declare an SDK floor this package can honour.
///
/// The example resolves `zuraffa_codegen` from `path: ..`, so its *effective*
/// floor is this package's floor no matter what its own `environment:` says.
/// A lower declaration is therefore not a working floor, it is a claim the
/// package cannot keep: it says 3.11 resolves while the path dependency it
/// pulls in already refuses anything below 3.13 (`arrrrny/zuraffa_codegen#167`
/// review finding, `example/pubspec.yaml:6` left at `^3.11.0` while the root
/// moved to `^3.13.0`).
///
/// The same disagreement reaches the committed lock, which the example job
/// pins with `dart pub get --enforce-lockfile`: a floor raised in
/// `example/pubspec.yaml` without `cd example && dart pub get` leaves the
/// lockfile recording the old floor and the job dies on a resolve error that
/// names no source file.
///
/// Reading these local files is cheaper than discovering either in CI, so they
/// fail here first.
void main() {
  /// The `environment.sdk` a pubspec declares.
  VersionConstraint sdkFloor(String path) {
    final File file = File(path);
    expect(file, isFile, reason: 'missing $path');
    final YamlMap doc = loadYaml(file.readAsStringSync()) as YamlMap;
    final Object? environment = doc['environment'];
    if (environment is! YamlMap) {
      fail('$path declares no environment: block');
    }
    final Object? sdk = environment['sdk'];
    if (sdk is! String) {
      fail('$path declares no environment.sdk');
    }
    return VersionConstraint.parse(sdk);
  }

  /// The SDK floor a lockfile records for the resolution it pins.
  VersionConstraint lockFloor(String path) {
    final File file = File(path);
    expect(file, isFile, reason: 'missing $path');
    final YamlMap lock = loadYaml(file.readAsStringSync()) as YamlMap;
    final Object? sdks = lock['sdks'];
    if (sdks is! YamlMap) {
      fail('$path records no sdks: block');
    }
    final Object? dart = sdks['dart'];
    if (dart is! String) {
      fail('$path records no sdks.dart floor');
    }
    return VersionConstraint.parse(dart);
  }

  test('the example declares an SDK floor this package can honour', () {
    final VersionConstraint root = sdkFloor('pubspec.yaml');
    final VersionConstraint example = sdkFloor('example/pubspec.yaml');
    expect(
      root.allowsAll(example),
      isTrue,
      reason:
          'example/pubspec.yaml declares `sdk: $example`, but it depends on '
          'this package by path, and `pubspec.yaml` declares `sdk: $root`. '
          'The example therefore cannot resolve on the SDKs its own '
          '`environment:` admits, and the mismatch is invisible until someone '
          'opens the file. Declare the root floor (or a higher one) in the '
          'example:\n'
          '  example/pubspec.yaml\n'
          '  environment:\n'
          '    sdk: $root',
    );
  });

  test('the lock floor stays inside the example\'s declared SDK floor', () {
    final VersionConstraint declared = sdkFloor('example/pubspec.yaml');
    final VersionConstraint locked = lockFloor('example/pubspec.lock');
    expect(
      declared.allowsAll(locked),
      isTrue,
      reason:
          'example/pubspec.lock records `sdks: dart: "$locked"`, below the '
          '`sdk: $declared` the example declares — the lockfile predates a '
          'floor bump. The example job runs '
          '`dart pub get --enforce-lockfile`, which cannot rewrite it, so the '
          'job fails before it builds anything. Regenerate it in the same '
          'commit as the bump:\n'
          '  cd example && dart pub get',
    );
    expect(
      locked.allowsAll(declared),
      isTrue,
      reason:
          'example/pubspec.lock records `sdks: dart: "$locked"`, above the '
          '`sdk: $declared` the example declares: a resolved dependency now '
          'needs a newer SDK than the example admits, so `cd example && '
          'dart pub get` fails on an SDK the `environment:` still claims to '
          'support. Unlike the case above, regenerating the lock reproduces '
          'it — raise the declaration instead:\n'
          '  example/pubspec.yaml\n'
          '  environment:\n'
          '    sdk: $locked',
    );
  });
}
