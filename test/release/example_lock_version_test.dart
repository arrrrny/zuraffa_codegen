import 'dart:io';

import 'package:test/test.dart';

import '../support/file_matchers.dart';

/// `example/pubspec.lock` must record the version this package is at.
///
/// The example resolves `zuraffa_codegen` from `path: ..`, and a path
/// dependency's *version* is still written into the lockfile. CI runs
/// `cd example && dart pub get --enforce-lockfile`, which refuses to rewrite it:
///
///     > zuraffa_codegen 8.0.0-dev.14 from path .. (was 8.0.0-dev.13 from path ..)
///     Would change 1 dependency.
///     Unable to satisfy `pubspec.yaml` using `pubspec.lock`.
///
/// so a version bump that does not regenerate this file reddens every pull
/// request whose branch predates the bump — `feat/issue-201` (#244) failed four
/// jobs after `8.0.0-dev.14` landed, with `Formatter`, `Analyze` and `Test` all
/// skipped behind a lockfile nobody had looked at. The failure names no code, and
/// the branch that hits it is not the branch that caused it.
///
/// Reading two files locally is cheaper than discovering it in CI, so the
/// disagreement fails here first.
void main() {
  /// The package root: `dart test` runs with the package as cwd.
  final Directory root = Directory.current;

  String read(String relative) {
    final File file = File('${root.path}/$relative');
    expect(file, isFile, reason: 'missing $relative');
    return file.readAsStringSync();
  }

  /// The `version:` a lockfile entry records, or null when the entry is absent.
  String? lockVersion(String lock, String package) {
    final RegExp entry = RegExp(
      '^  $package:\n((?:    .*\n|      .*\n)*)',
      multiLine: true,
    );
    final RegExpMatch? match = entry.firstMatch(lock);
    if (match == null) return null;
    final RegExpMatch? version = RegExp(
      r'^    version: "?([^"\n]+)"?$',
      multiLine: true,
    ).firstMatch(match.group(1)!);
    return version?.group(1);
  }

  test('example/pubspec.lock records this package version', () {
    final String versionLine = RegExp(
      r'^version:\s*(\S+)$',
      multiLine: true,
    ).firstMatch(read('pubspec.yaml'))!.group(1)!;

    final String lock = read('example/pubspec.lock');
    expect(
      lockVersion(lock, 'zuraffa_codegen'),
      versionLine,
      reason:
          'example/pubspec.lock pins zuraffa_codegen at a different version than '
          'pubspec.yaml ($versionLine). CI runs '
          '`cd example && dart pub get --enforce-lockfile`, which cannot rewrite '
          'it, so the job dies with "Unable to satisfy `pubspec.yaml` using '
          '`pubspec.lock`" before it formats, analyzes or tests anything. '
          'Regenerate it in the same commit as the bump:\n'
          '  cd example && dart pub get',
    );
  });

  test('the example resolves this package by path, not by registry', () {
    // A registry version here would make the example compile against the last
    // published package instead of this tree — the differential between them is
    // the whole point of the self-host example in CI.
    final String lock = read('example/pubspec.lock');
    final RegExp entry = RegExp(
      r'^  zuraffa_codegen:\n((?:    .*\n)*)',
      multiLine: true,
    );
    final String? block = entry.firstMatch(lock)?.group(1);
    expect(
      block,
      isNotNull,
      reason: 'no zuraffa_codegen entry in the lockfile',
    );
    expect(block, contains('path: ".."'));
    expect(
      block,
      isNot(contains('source: hosted')),
      reason: 'the self-host example must resolve this tree, not pub.dev',
    );
  });
}
