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
  Directory? remote;
  Directory? stubBin;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg095_root');
    script = File('${Directory.current.path}/scripts/release.sh');
    remote = null;
    stubBin = null;
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
    if (remote != null && remote!.existsSync()) {
      remote!.deleteSync(recursive: true);
    }
    if (stubBin != null && stubBin!.existsSync()) {
      stubBin!.deleteSync(recursive: true);
    }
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

  ProcessResult runScript(List<String> args, {Map<String, String>? env}) =>
      Process.runSync(
        'bash',
        [script.path, ...args],
        workingDirectory: root.path,
        environment: env,
      );

  ProcessResult git(List<String> args) =>
      Process.runSync('git', args, workingDirectory: root.path);

  /// A package fixture that is a real git checkout with an `origin` bare
  /// remote, so the production path (release commit → publish → tag → push)
  /// can run hermetically. The initial commit is the pre-bump tree.
  void seedReleaseFixture(String version) {
    seedPkg(version);
    File('${root.path}/example/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('name: example\nversion: 1.0.0\n');
    File('${root.path}/example/pubspec.lock')
        .writeAsStringSync('# example lock\n');
    File('${root.path}/CHANGELOG.md').writeAsStringSync('## Unreleased\n');
    git(['init', '--quiet']);
    git(['config', 'user.email', 'release-test@example.invalid']);
    git(['config', 'user.name', 'release test']);
    git(['add', '-A']);
    git(['commit', '--quiet', '-m', 'initial']);
    remote = Directory.systemTemp.createTempSync('zcg1022_remote');
    Process.runSync('git', ['init', '--bare', '--quiet', remote!.path]);
    git(['remote', 'add', 'origin', remote!.path]);
  }

  /// A `dart` stub placed first on PATH: it records every invocation and never
  /// touches the network or a registry. With [failPublish] it exits non-zero on
  /// any `pub publish` invocation. Returns the environment to run with.
  Map<String, String> stubDart({bool failPublish = false}) {
    stubBin = Directory.systemTemp.createTempSync('zcg1022_bin');
    final log = File('${stubBin!.path}/dart.log')..createSync();
    final failLine = failPublish
        ? 'case "\$*" in *publish*) exit 1;; esac\n'
        : '';
    final stub = File('${stubBin!.path}/dart')
      ..writeAsStringSync(
        '#!/bin/sh\n'
        'printf "%s\\n" "\$*" >> "\$DART_LOG"\n'
        '$failLine'
        'exit 0\n',
      );
    Process.runSync('chmod', ['+x', stub.path]);
    return {
      'DART_LOG': log.path,
      'PATH': '${stubBin!.path}:${Platform.environment['PATH'] ?? ''}',
    };
  }

  String dartCalls(Map<String, String> env) =>
      File(env['DART_LOG']!).readAsStringSync();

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

  test('a version bump plans an example lock refresh before the enforced '
      'gate', () {
    seedPkg('8.0.0-dev.2');
    final r = runScript([
      'staging',
      '--dry-run',
      '--version',
      '8.0.0-dev.3',
      '--root',
      root.path,
    ]);
    expect(r.exitCode, 0, reason: 'dry-run succeeds:\n${out(r)}');
    final lines = out(r).split('\n');
    // The bump invalidates the version example/pubspec.lock records for this
    // package (path: ../). An enforced resolve cannot rewrite it (#1233), so
    // the plan must refresh it with a plain resolve first.
    final refresh = lines.indexWhere(
      (l) => l.contains('${root.path}/example && dart pub get )'),
    );
    final enforced = lines.indexWhere(
      (l) =>
          l.contains('${root.path}/example && dart pub get --enforce-lockfile'),
    );
    expect(
      refresh,
      isNonNegative,
      reason: 'the bump must plan a plain example resolve:\n${out(r)}',
    );
    expect(
      enforced,
      greaterThan(refresh),
      reason: 'the enforced resolve must follow the refresh:\n${out(r)}',
    );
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

  group('a release tag must name the released tree (issue #1022)', () {
    test('production commits the version bump and tags that commit', () {
      seedReleaseFixture('8.0.0-dev.2');
      final r = runScript([
        'production',
        '--skip',
        '--version',
        '8.0.0-dev.3',
        '--root',
        root.path,
      ], env: stubDart());
      expect(r.exitCode, 0, reason: 'release succeeds:\n${out(r)}');
      final head = git(['rev-parse', 'HEAD']).stdout.toString().trim();
      final tagged = git(['rev-parse', 'v8.0.0-dev.3^{commit}']).stdout
          .toString()
          .trim();
      expect(tagged, head, reason: 'the tag must name the release commit');
      expect(
        git(['show', 'v8.0.0-dev.3:pubspec.yaml']).stdout,
        contains('version: 8.0.0-dev.3'),
        reason: 'the tagged tree must carry the released pubspec version',
      );
      expect(
        git(['show', 'v8.0.0-dev.3:lib/src/version.dart']).stdout,
        contains("packageVersion = '8.0.0-dev.3'"),
        reason: 'the tagged tree must carry the released version constant',
      );
      expect(
        git(['log', '-1', '--format=%s']).stdout.toString().trim(),
        'chore(release): 8.0.0-dev.3',
        reason: 'the bump lands as the release commit',
      );
      final remoteTags = Process.runSync('git', [
        '-C',
        remote!.path,
        'tag',
        '--list',
      ]).stdout.toString();
      expect(remoteTags, contains('v8.0.0-dev.3'));
      final branch = git(['rev-parse', '--abbrev-ref', 'HEAD']).stdout
          .toString()
          .trim();
      final remoteHead = Process.runSync('git', [
        '-C',
        remote!.path,
        'rev-parse',
        '--verify',
        branch,
      ]).stdout.toString().trim();
      expect(
        remoteHead,
        head,
        reason: 'the release commit must reach its branch, not only the tag',
      );
    });

    test('production never folds a pre-staged unrelated change into the '
        'release commit', () {
      seedReleaseFixture('8.0.0-dev.2');
      File('${root.path}/lib/unrelated.dart')
          .writeAsStringSync('// unrelated\n');
      git(['add', 'lib/unrelated.dart']);
      final env = stubDart();
      final r = runScript([
        'production',
        '--skip',
        '--version',
        '8.0.0-dev.3',
        '--root',
        root.path,
      ], env: env);
      expect(
        r.exitCode,
        isNot(0),
        reason:
            'a pre-staged unrelated change must abort the release:\n'
            '${out(r)}',
      );
      expect(out(r), contains('unrelated.dart'));
      expect(
        dartCalls(env),
        isNot(contains('publish')),
        reason: 'the refusal must precede the publish',
      );
      expect(git(['tag', '--list']).stdout.toString().trim(), isEmpty);
      final releaseCommit = git(['show', '--name-only', '--format=', 'HEAD'])
          .stdout
          .toString();
      expect(
        releaseCommit,
        isNot(contains('unrelated.dart')),
        reason:
            'the release commit must carry only release files:\n'
            '$releaseCommit',
      );
    });

    test('production refuses untracked files the publish would ship', () {
      seedReleaseFixture('8.0.0-dev.2');
      File('${root.path}/.gitignore').writeAsStringSync('ignored.txt\n');
      git(['add', '.gitignore']);
      git(['commit', '--quiet', '-m', 'ignore scratch']);
      File('${root.path}/ignored.txt').writeAsStringSync('scratch\n');
      File('${root.path}/lib/untracked.dart')
          .writeAsStringSync('// untracked\n');
      final env = stubDart();
      final r = runScript([
        'production',
        '--skip',
        '--version',
        '8.0.0-dev.3',
        '--root',
        root.path,
      ], env: env);
      expect(
        r.exitCode,
        isNot(0),
        reason:
            'an untracked non-ignored file must abort the release:\n'
            '${out(r)}',
      );
      expect(out(r), contains('untracked.dart'));
      expect(
        out(r),
        isNot(contains('ignored.txt')),
        reason: 'ignored files stay hidden from the guard',
      );
      expect(
        dartCalls(env),
        isNot(contains('publish')),
        reason: 'the refusal must precede the publish',
      );
      expect(git(['tag', '--list']).stdout.toString().trim(), isEmpty);
    });

    test('production reuses a tag that already names HEAD and pushes it', () {
      seedReleaseFixture('8.0.0-dev.3');
      git(['tag', 'v8.0.0-dev.3']);
      final before = git(['rev-parse', 'HEAD']).stdout.toString().trim();
      final r = runScript([
        'production',
        '--skip',
        '--root',
        root.path,
      ], env: stubDart());
      expect(r.exitCode, 0, reason: 'release succeeds:\n${out(r)}');
      expect(out(r), contains('nothing to commit'));
      expect(
        git(['rev-parse', 'HEAD']).stdout.toString().trim(),
        before,
        reason: 'the idempotent path creates no new commit',
      );
      expect(
        git(['rev-parse', 'v8.0.0-dev.3^{commit}']).stdout.toString().trim(),
        before,
        reason: 'the tag still names HEAD',
      );
      final remoteTags = Process.runSync('git', [
        '-C',
        remote!.path,
        'tag',
        '--list',
      ]).stdout.toString();
      expect(
        remoteTags,
        contains('v8.0.0-dev.3'),
        reason: 'the existing tag is pushed',
      );
    });

    test('a failed publish leaves no tag behind', () {
      seedReleaseFixture('8.0.0-dev.2');
      final r = runScript([
        'production',
        '--skip',
        '--version',
        '8.0.0-dev.3',
        '--root',
        root.path,
      ], env: stubDart(failPublish: true));
      expect(
        r.exitCode,
        isNot(0),
        reason: 'a failed publish must fail the release:\n${out(r)}',
      );
      expect(git(['tag', '--list']).stdout.toString().trim(), isEmpty);
      final remoteTags = Process.runSync('git', [
        '-C',
        remote!.path,
        'tag',
        '--list',
      ]).stdout.toString();
      expect(
        remoteTags.trim(),
        isEmpty,
        reason: 'no tag may be pushed after a failed publish',
      );
    });

    test('production refuses a dirty tree before publishing or tagging', () {
      seedReleaseFixture('8.0.0-dev.2');
      File('${root.path}/notes.txt').writeAsStringSync('committed\n');
      git(['add', '-A']);
      git(['commit', '--quiet', '-m', 'notes']);
      File('${root.path}/notes.txt').writeAsStringSync('uncommitted\n');
      final env = stubDart();
      final r = runScript([
        'production',
        '--skip',
        '--version',
        '8.0.0-dev.3',
        '--root',
        root.path,
      ], env: env);
      expect(
        r.exitCode,
        isNot(0),
        reason: 'a dirty tree must abort the release:\n${out(r)}',
      );
      expect(out(r), contains('uncommitted'));
      expect(
        dartCalls(env),
        isNot(contains('publish')),
        reason: 'the refusal must precede the publish',
      );
      expect(git(['tag', '--list']).stdout.toString().trim(), isEmpty);
    });

    test('production refuses when the version tag names another commit', () {
      seedReleaseFixture('8.0.0-dev.3');
      git(['tag', 'v8.0.0-dev.3']);
      File('${root.path}/CHANGELOG.md')
          .writeAsStringSync('## Unreleased\n- a note\n');
      git(['add', '-A']);
      git(['commit', '--quiet', '-m', 'post-tag work']);
      final env = stubDart();
      final r = runScript([
        'production',
        '--skip',
        '--root',
        root.path,
      ], env: env);
      expect(
        r.exitCode,
        isNot(0),
        reason: 'a stale tag must abort the release:\n${out(r)}',
      );
      expect(out(r), contains('v8.0.0-dev.3'));
      expect(
        dartCalls(env),
        isNot(contains('publish')),
        reason: 'the stale-tag refusal must precede the publish',
      );
    });
  });

  group(
    'the release gate refreshes the example lock on a bump (issue #1233)',
    () {
      List<String> resolves(Map<String, String> env) =>
          dartCalls(env)
              .split('\n')
              .where((l) => l.startsWith('pub get'))
              .toList();

      test('the bump refresh precedes the enforced example gate', () {
        seedReleaseFixture('8.0.0-dev.2');
        final env = stubDart();
        final r = runScript([
          'production',
          '--skip',
          '--version',
          '8.0.0-dev.3',
          '--root',
          root.path,
        ], env: env);
        expect(r.exitCode, 0, reason: 'release succeeds:\n${out(r)}');
        expect(
          resolves(env),
          [
            'pub get --enforce-lockfile --no-example',
            'pub get',
            'pub get --enforce-lockfile',
          ],
          reason:
              'an enforced resolve cannot rewrite the lock entry the bump '
              'invalidated; the plain resolve must run first',
        );
      });

      test('without a bump the example gate stays enforced-only', () {
        seedReleaseFixture('8.0.0-dev.3');
        final env = stubDart();
        final r = runScript([
          'production',
          '--skip',
          '--root',
          root.path,
        ], env: env);
        expect(r.exitCode, 0, reason: 'release succeeds:\n${out(r)}');
        expect(
          resolves(env),
          [
            'pub get --enforce-lockfile --no-example',
            'pub get --enforce-lockfile',
          ],
          reason:
              'no bump means no drift to refresh; the gate stays as strict '
              'as CI',
        );
      });
    },
  );

  group('issue #2053 — the release gate carries the compiled-consumer gate', () {
    /// A hermetic production-release fixture rooted at `<sandbox>/root` with
    /// the release's external steps stubbed to append their name to [log] in
    /// execution order: the parity sync script, the compiled-consumer verify
    /// script, and a `dart` stub. The sibling `zuraffa_core` checkout is
    /// placed per [siblingLayout]: 'new' (the current `../zuraffa_core` path)
    /// or 'old' (the retired monorepo path). The release script under test is
    /// the real `script` field; only the steps it CALLS are stubbed.
    ProcessResult runProductionRelease({
      required Directory sandbox,
      required String siblingLayout,
    }) {
      final root = Directory('${sandbox.path}/root')..createSync();
      final log = File('${sandbox.path}/order.log')..createSync();
      final stubBin = Directory('${sandbox.path}/bin')..createSync();

      void write(String rel, String content, {bool exec = false}) {
        final f = File('${root.path}/$rel')
          ..createSync(recursive: true)
          ..writeAsStringSync(content);
        if (exec) Process.runSync('chmod', ['+x', f.path]);
      }

      // The package sources a production release commits, tags and publishes.
      write(
        'pubspec.yaml',
        'name: zuraffa_codegen\nversion: 8.0.0-dev.2\n'
            'environment:\n  sdk: $emittedSdkConstraint\n',
      );
      write(
        'lib/src/version.dart',
        "const String packageVersion = '8.0.0-dev.2';\n"
            'const String zfaToolVersion = packageVersion;\n',
      );
      write('example/pubspec.yaml', 'name: example\nversion: 1.0.0\n');
      write('example/pubspec.lock', '# example lock\n');
      write('CHANGELOG.md', '## Unreleased\n');

      // Stubbed steps the release calls via $ROOT/scripts — committed so the
      // release's dirty-tree guard sees a clean tree.
      write(
        'scripts/check_three_layer_version_sync.sh',
        '#!/bin/sh\necho parity "\$@" >> "${log.path}"\nexit 0\n',
      );
      write(
        'scripts/verify_consumer_fixtures.sh',
        '#!/bin/sh\necho verify >> "${log.path}"\nexit 0\n',
      );
      // The `dart` stub for the gate and the publish — on PATH, not in the
      // fixture tree (the release resolves it from PATH).
      final dartStub = File('${stubBin.path}/dart')
        ..writeAsStringSync(
          '#!/bin/sh\necho "dart \$*" >> "${log.path}"\nexit 0\n',
        );
      Process.runSync('chmod', ['+x', dartStub.path]);

      // git checkout + bare origin, so the production commit/tag/push path runs.
      Process.runSync('git', ['init', '--quiet'], workingDirectory: root.path);
      Process.runSync('git', [
        'config',
        'user.email',
        'release-test@example.invalid',
      ], workingDirectory: root.path);
      Process.runSync('git', [
        'config',
        'user.name',
        'release test',
      ], workingDirectory: root.path);
      Process.runSync('git', ['add', '-A'], workingDirectory: root.path);
      Process.runSync('git', [
        'commit',
        '--quiet',
        '-m',
        'initial',
      ], workingDirectory: root.path);
      final remote = Directory('${sandbox.path}/remote.git');
      Process.runSync('git', ['init', '--bare', '--quiet', remote.path]);
      Process.runSync('git', [
        'remote',
        'add',
        'origin',
        remote.path,
      ], workingDirectory: root.path);

      // The sibling zuraffa_core checkout — the single input deciding whether
      // the parity step fires at all.
      final sibling = switch (siblingLayout) {
        'new' => Directory('${sandbox.path}/zuraffa_core'),
        _ => Directory('${sandbox.path}/zuraffa/zuraffa_core'),
      };
      File('${sibling.path}/pubspec.yaml')
        ..createSync(recursive: true)
        ..writeAsStringSync('name: zuraffa_core\nversion: 8.0.0-dev.2\n');

      return Process.runSync(
        'bash',
        [script.path, 'production', '--root', root.path],
        workingDirectory: root.path,
        environment: {
          'PATH': '${stubBin.path}:${Platform.environment['PATH'] ?? ''}',
        },
      );
    }

    test('production parity runs through ../zuraffa_core, then the '
        'compiled-consumer gate, then the publish (issue #2053)', () {
      final sandbox = Directory.systemTemp.createTempSync('zcg2053_order');
      addTearDown(() {
        if (sandbox.existsSync()) sandbox.deleteSync(recursive: true);
      });
      final r = runProductionRelease(sandbox: sandbox, siblingLayout: 'new');
      expect(
        r.exitCode,
        0,
        reason: 'release must succeed:\n${r.stdout}\n${r.stderr}',
      );
      final log = File('${sandbox.path}/order.log').readAsStringSync();
      final lines = log.split('\n').where((l) => l.isNotEmpty).toList();
      final parity = lines.indexWhere((l) => l.startsWith('parity '));
      final verify = lines.indexWhere((l) => l == 'verify');
      final publish = lines.indexWhere(
        (l) => l.contains('pub publish --force'),
      );
      expect(
        parity,
        isNonNegative,
        reason:
            'parity must run through the NEW ../zuraffa_core sibling:\n$log',
      );
      expect(
        verify,
        isNonNegative,
        reason: 'the gate must run verify_consumer_fixtures.sh:\n$log',
      );
      expect(publish, isNonNegative, reason: 'the release must publish:\n$log');
      expect(
        parity,
        lessThan(verify),
        reason: 'three-layer parity precedes the compiled-consumer gate:\n$log',
      );
      expect(
        verify,
        lessThan(publish),
        reason: 'verify_consumer_fixtures.sh runs before the publish:\n$log',
      );
    });

    test('parity does not fall back to the retired monorepo path (issue '
        '#2053)', () {
      final sandbox = Directory.systemTemp.createTempSync('zcg2053_old');
      addTearDown(() {
        if (sandbox.existsSync()) sandbox.deleteSync(recursive: true);
      });
      final r = runProductionRelease(sandbox: sandbox, siblingLayout: 'old');
      expect(
        r.exitCode,
        0,
        reason: 'release must still succeed:\n${r.stdout}\n${r.stderr}',
      );
      final log = File('${sandbox.path}/order.log').readAsStringSync();
      expect(
        log,
        isNot(contains('parity ')),
        reason:
            'the release must not run parity against the retired '
            'monorepo path — only ../zuraffa_core is current:\n$log',
      );
      expect(
        log,
        contains('verify'),
        reason:
            'the compiled-consumer gate still runs without the sibling:\n$log',
      );
    });

    test('the gate plan announces verify_consumer_fixtures.sh before the '
        'publish dry-run (issue #2053)', () {
      seedPkg('8.0.0-dev.2');
      final r = runScript(['staging', '--dry-run', '--root', root.path]);
      expect(r.exitCode, 0, reason: 'dry-run succeeds:\n${out(r)}');
      final plan = out(r);
      final verify = plan.indexOf('verify_consumer_fixtures.sh');
      final publish = plan.indexOf('dart pub publish --dry-run');
      expect(
        verify,
        isNonNegative,
        reason:
            'the gate plan must announce the compiled-consumer gate:\n$plan',
      );
      expect(
        publish,
        isNonNegative,
        reason: 'the plan must contain the publish dry-run:\n$plan',
      );
      expect(
        verify,
        lessThan(publish),
        reason:
            'verify_consumer_fixtures.sh must be announced before the '
            'publish dry-run:\n$plan',
      );
    });
  });

  group(
    'issue #2297 — a failed pre-publish gate rolls the version bump back',
    () {
      /// Runs a development release with a bump, under a `dart` stub that fails
      /// the GATE (format/analyze/test) but lets the resolves through — so the
      /// release dies inside step 2, after the version rewrite and before the
      /// release commit. Returns the result plus the stub's call log.
      ({ProcessResult result, String log}) runWithFailingGate() {
        final bin = Directory.systemTemp.createTempSync('zcg2297_gate');
        addTearDown(() => bin.deleteSync(recursive: true));
        final log = File('${bin.path}/dart.log')..createSync();
        final stub = File('${bin.path}/dart')
          ..writeAsStringSync(
            '#!/bin/sh\n'
            'printf "%s\\n" "\$*" >> "${log.path}"\n'
            'case "\$1" in format|analyze|test) exit 1;; esac\n'
            'exit 0\n',
          );
        Process.runSync('chmod', ['+x', stub.path]);
        final r = runScript(
          ['development', '--version', '8.0.0-dev.9', '--root', root.path],
          env: {
            'PATH': '${bin.path}:${Platform.environment['PATH'] ?? ''}',
            'DART_LOG': log.path,
          },
        );
        return (result: r, log: log.path);
      }

      test('a failing pre-publish gate restores the bumped version files', () {
        seedPkg('8.0.0-dev.2');
        File('${root.path}/example/pubspec.yaml')
          ..createSync(recursive: true)
          ..writeAsStringSync('name: example\nversion: 1.0.0\n');
        final r = runWithFailingGate();
        expect(
          r.result.exitCode,
          isNot(0),
          reason:
              'the stubbed gate must fail the release:\n'
              '${r.result.stdout}\n${r.result.stderr}',
        );
        final calls = File(r.log).readAsStringSync();
        expect(
          calls,
          contains('format'),
          reason: 'the gate must be reached before the rollback:\n$calls',
        );
        expect(
          calls,
          isNot(contains('publish')),
          reason: 'the gate failure precedes the publish:\n$calls',
        );
        final pubspec = File('${root.path}/pubspec.yaml').readAsStringSync();
        expect(
          pubspec,
          contains('version: 8.0.0-dev.2'),
          reason: 'the bump must be rolled back when the gate fails:\n$pubspec',
        );
        expect(
          File('${root.path}/lib/src/version.dart').readAsStringSync(),
          contains("packageVersion = '8.0.0-dev.2'"),
          reason: 'version.dart must be rolled back too',
        );
      });

      test('a successful release keeps the bump (no rollback on success)', () {
        seedPkg('8.0.0-dev.2');
        File('${root.path}/example/pubspec.yaml')
          ..createSync(recursive: true)
          ..writeAsStringSync('name: example\nversion: 1.0.0\n');
        // --skip skips the gate steps but not the bump; the stub publishes
        // dry-run successfully, so the script exits 0 with the bump applied.
        final r = runScript([
          'development',
          '--skip',
          '--version',
          '8.0.0-dev.9',
          '--root',
          root.path,
        ], env: stubDart());
        expect(
          r.exitCode,
          0,
          reason: 'release succeeds:\n${r.stdout}\n${r.stderr}',
        );
        expect(
          File('${root.path}/pubspec.yaml').readAsStringSync(),
          contains('version: 8.0.0-dev.9'),
          reason: 'a successful release must NOT roll the bump back',
        );
        expect(
          File('${root.path}/lib/src/version.dart').readAsStringSync(),
          contains("packageVersion = '8.0.0-dev.9'"),
        );
      });
    },
  );
}
