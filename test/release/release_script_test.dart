import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../support/file_matchers.dart';

/// Gate for `scripts/release.sh` (issue #95 — the publish-flow contract).
///
/// The fleet PUBLISH task invokes this script verbatim as
/// `./scripts/release.sh <environment>`. The script runs the repo's release
/// gate (the same steps as `.github/workflows/release.yml`) and then publishes
/// to pub.dev on the `8.0.0-dev.N` line:
///
///   development  gate + `dart pub publish --dry-run`   (build & verify)
///   staging      gate + `dart pub publish --dry-run`   (the staging pass)
///   production   gate + `dart pub publish` + tag + push tag
///
/// `--dry-run` prints every step the release would take and changes NOTHING —
/// no file rewritten, no commit, no tag, no publish. That seam is what makes
/// the flow testable without a network or a real publish: the tests below run
/// only the argument contract and the dry-run plan, never a real release.
///
/// The script is exercised against a throwaway fixture tree (`--root`) so the
/// tests are hermetic: they never touch the real checkout's pubspec or version
/// constant and never reach the network.
void main() {
  late Directory root;
  late File script;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg095_root');
    script = File('${Directory.current.path}/scripts/release.sh');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes a minimal package fixture at `<root>/pubspec.yaml` and
  /// `<root>/lib/src/version.dart` reporting [version].
  void seedPkg(String version) {
    File('${root.path}/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        'name: zuraffa_codegen\n'
        'version: $version\n'
        'environment:\n'
        '  sdk: $emittedSdkConstraint\n',
      );
    File('${root.path}/lib/src/version.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        "const String packageVersion = '$version';\n"
        'const String zfaToolVersion = packageVersion;\n',
      );
  }

  ProcessResult runScript(List<String> args) => Process.runSync('bash', [
    script.path,
    ...args,
  ], workingDirectory: root.path);

  String out(ProcessResult r) => '${r.stdout}\n${r.stderr}';

  test('missing environment argument is a usage error', () {
    seedPkg('8.0.0-dev.2');
    final r = runScript(['--root', root.path]);
    expect(r.exitCode, 2, reason: 'usage errors exit 2:\n${out(r)}');
    expect(out(r).toLowerCase(), contains('usage'));
  });

  test('an unknown environment is rejected and names the valid tiers', () {
    seedPkg('8.0.0-dev.2');
    final r = runScript(['qa', '--root', root.path]);
    expect(r.exitCode, 2, reason: 'unknown env is a usage error:\n${out(r)}');
    final text = out(r).toLowerCase();
    expect(text, contains('qa'));
    for (final env in ['development', 'staging', 'production']) {
      expect(
        text,
        contains(env),
        reason: 'must list valid env $env:\n${out(r)}',
      );
    }
  });

  test('development --dry-run plans a dry-run publish and ships nothing', () {
    seedPkg('8.0.0-dev.2');
    final r = runScript(['development', '--dry-run', '--root', root.path]);
    expect(r.exitCode, 0, reason: 'dry-run succeeds:\n${out(r)}');
    final text = out(r);
    expect(text, contains('dart pub publish --dry-run'));
    // A development release must never run a real publish or create a tag.
    final realPublish = text
        .split('\n')
        .where((l) => l.contains('dart pub publish'))
        .where((l) => !l.contains('--dry-run'))
        .where((l) => !l.trimLeft().startsWith('#'));
    expect(
      realPublish,
      isEmpty,
      reason: 'development must not plan a real publish:\n$text',
    );
    expect(text, isNot(contains('git tag')));
  });

  test('staging --dry-run runs the gate then a dry-run publish', () {
    seedPkg('8.0.0-dev.2');
    final r = runScript(['staging', '--dry-run', '--root', root.path]);
    expect(r.exitCode, 0, reason: 'dry-run succeeds:\n${out(r)}');
    final text = out(r);
    // The gate steps the release.yml authority runs must appear in the plan.
    for (final step in [
      'dart pub get --enforce-lockfile',
      'dart format',
      'dart analyze',
      'dart test',
    ]) {
      expect(
        text,
        contains(step),
        reason: 'plan must include gate step: $step',
      );
    }
    // The example resolves through `path: ../`, so its committed lock records
    // the root manifest's version. A version bump must refresh it here or the
    // next `cd example && dart pub get --enforce-lockfile` fails on the stale
    // stamp (#190).
    expect(
      text,
      contains('${root.path}/example && dart pub get --enforce-lockfile'),
      reason: 'plan must refresh example/pubspec.lock:\n$text',
    );
    expect(text, contains('dart pub publish --dry-run'));
    expect(text, isNot(contains('git tag')));
  });

  test(
    'production --dry-run plans a real publish and a tag but executes none',
    () {
      seedPkg('8.0.0-dev.2');
      final r = runScript(['production', '--dry-run', '--root', root.path]);
      expect(r.exitCode, 0, reason: 'dry-run succeeds:\n${out(r)}');
      final text = out(r);
      expect(text, contains('dart pub publish'));
      expect(text, contains('git tag'));
      // Dry-run must not have created a tag in the fixture checkout.
      final tags = Process.runSync('git', [
        '-C',
        root.path,
        'tag',
      ]).stdout.toString();
      expect(tags.trim(), isEmpty, reason: 'no tag may be created:\n$tags');
    },
  );

  test('--version bump is planned in dry-run but rewrites no file', () {
    seedPkg('8.0.0-dev.2');
    final r = runScript([
      'production',
      '--dry-run',
      '--version',
      '8.0.0-dev.3',
      '--root',
      root.path,
    ]);
    expect(r.exitCode, 0, reason: 'dry-run succeeds:\n${out(r)}');
    expect(out(r), contains('8.0.0-dev.3'));
    // Dry-run: the fixture pubspec and version constant are untouched.
    final doc = loadYaml(
      File('${root.path}/pubspec.yaml').readAsStringSync(),
    ) as YamlMap;
    expect(
      doc['version'],
      '8.0.0-dev.2',
      reason: 'dry-run must not rewrite pubspec.yaml',
    );
    expect(
      File('${root.path}/lib/src/version.dart').readAsStringSync(),
      contains('8.0.0-dev.2'),
      reason: 'dry-run must not rewrite version.dart',
    );
  });

  test('a malformed --version is rejected before any rewrite', () {
    seedPkg('8.0.0-dev.2');
    for (final bad in ['8.0.0 dev.3', 'v8;rm -rf', '8.0.0"']) {
      final r = runScript([
        'production',
        '--version',
        bad,
        '--root',
        root.path,
      ]);
      expect(
        r.exitCode,
        2,
        reason: 'malformed --version "$bad" must be a usage error:\n${out(r)}',
      );
      // Neither source of truth may be touched on a rejected version.
      final doc = loadYaml(
        File('${root.path}/pubspec.yaml').readAsStringSync(),
      ) as YamlMap;
      expect(doc['version'], '8.0.0-dev.2');
    }
  });

  test('--dry-run does not execute the mutating release gate', () {
    seedPkg('8.0.0-dev.2');
    final r = runScript(['staging', '--dry-run', '--root', root.path]);
    expect(r.exitCode, 0, reason: 'dry-run succeeds:\n${out(r)}');
    // The gate (dart pub get et al.) must be announced, not run: a real
    // `dart pub get` would create <root>/.dart_tool, breaking the dry-run
    // "changes nothing / no network" promise.
    expect(
      Directory('${root.path}/.dart_tool'),
      isNot(isDirectory),
      reason: 'dry-run must not run `dart pub get` (no .dart_tool)',
    );
  });
}
