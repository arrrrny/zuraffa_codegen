// zci-manifest-check: ignore-file — command test — names banned symbols / proof.v2 headers as data
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/cli/app_command.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

/// `zfa app` end-to-end against temp directories: the manifest is the only
/// input and the planned files are the only output.
void main() {
  group('app command', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;
    late Directory temp;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner(staleness: _QuietStaleness())..add(appCommand());
      temp = Directory.systemTemp.createTempSync('zfa_app_test_');
    });

    tearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    void writeManifest([Map<String, Object?>? app]) {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'app':
              app ??
              {
                'name': 'demo_app',
                'persistence': 'inMemory',
                'capabilities': ['session'],
                'routes': [
                  {'name': 'Home', 'path': '/'},
                ],
              },
        }),
      );
    }

    Future<int> run(List<String> args) =>
        runner.run(['app', ...args, '-C', temp.path], out: out, err: err);

    test('a missing manifest is a usage error naming the file', () async {
      expect(await run([]), ExitProtocol.usage);
      expect(err.toString(), contains('no $appManifestFileName'));
    });

    test('a malformed manifest is a usage error with a fix line', () async {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync('{');

      expect(await run([]), ExitProtocol.usage);
      expect(err.toString(), contains('--> fix:'));
    });

    test('--dry-run prints the plan and writes nothing', () async {
      writeManifest();

      expect(await run(['--dry-run']), ExitProtocol.success);
      expect(out.toString(), contains('lib/src/app/demo_app_bootstrap.dart'));
      expect(Directory(p.join(temp.path, 'lib')).existsSync(), isFalse);
    });

    test('writes the composition and reports it', () async {
      writeManifest();

      expect(await run([]), ExitProtocol.success);
      for (final path in [
        'lib/src/app/demo_app_bootstrap.dart',
        'lib/src/app/demo_app.dart',
        'lib/src/app/jsonl_durable_storage.dart',
        'lib/src/app/sqlite_durable_storage.dart',
        'lib/src/xray/xray_test_client.dart',
        'lib/src/xray/zfa_xray.dart',
        'pubspec.yaml',
        'test/app_smoke_test.dart',
        'test/xray/zfa_xray_test.dart',
      ]) {
        expect(
          File(p.join(temp.path, path)).existsSync(),
          isTrue,
          reason: path,
        );
      }
      // Derive the count from the plan the command printed: a hardcoded
      // number goes stale every time the composition gains a file (#821).
      final planned = out
          .toString()
          .split('\n')
          .where((line) => line.startsWith('  '))
          .length;
      expect(out.toString(), contains('wrote $planned files'));
    });

    test('refuses to overwrite existing files without --force', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync('name: mine\n');

      expect(await run([]), ExitProtocol.conflict);
      expect(err.toString(), contains('pubspec.yaml'));
      expect(
        File(p.join(temp.path, 'pubspec.yaml')).readAsStringSync(),
        'name: mine\n',
      );
    });

    test('--force composes over existing files', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync('name: mine\n');

      expect(await run(['--force']), ExitProtocol.success);
      expect(
        File(p.join(temp.path, 'pubspec.yaml')).readAsStringSync(),
        contains('name: demo_app'),
      );
    });

    test(
      '--force merges the pubspec instead of clobbering a Flutter manifest',
      () async {
        writeManifest();
        File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync('''
name: mine
dependencies:
  flutter:
    sdk: flutter
''');

        expect(await run(['--force']), ExitProtocol.success);
        final doc = loadYaml(
          File(p.join(temp.path, 'pubspec.yaml')).readAsStringSync(),
        ) as YamlMap;
        final dependencies = doc['dependencies'] as YamlMap;

        expect(dependencies['flutter'], containsPair('sdk', 'flutter'));
        expect(dependencies['zuraffa'], startsWith('^8.'));
        expect(doc['name'], 'demo_app');
      },
    );

    test('--force writes nothing when the pubspec merge refuses', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: mine\ndependencies: {http: ^1.0.0}\n');

      expect(await run(['--force']), ExitProtocol.conflict);
      expect(
        File(p.join(temp.path, 'pubspec.yaml')).readAsStringSync(),
        'name: mine\ndependencies: {http: ^1.0.0}\n',
      );
      expect(Directory(p.join(temp.path, 'lib')).existsSync(), isFalse);
    });

    test('stamps proof.v2 headers from the consumer pubspec.lock', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.lock')).writeAsStringSync('''
packages:
  zuraffa_core:
    dependency: "direct main"
    description:
      name: zuraffa_core
      sha256: "0000"
      url: "https://pub.dev"
    source: hosted
    version: "8.0.0-dev.52"
sdks:
  dart: ">=3.14.0 <4.0.0"
''');

      expect(await run([]), ExitProtocol.success);
      final storage = File(
        p.join(temp.path, 'lib/src/app/jsonl_durable_storage.dart'),
      ).readAsStringSync();
      expect(storage, contains('source:zuraffa_core@8.0.0-dev.52'));
    });

    test('a consumer declaring zuraffa_flutter keeps no direct zuraffa entry '
        'and kernel files import the aggregate', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync('''
name: mine
dependencies:
  flutter:
    sdk: flutter
  zuraffa_flutter: ^8.0.0-dev.51
''');

      expect(await run(['--force']), ExitProtocol.success);
      final doc = loadYaml(
        File(p.join(temp.path, 'pubspec.yaml')).readAsStringSync(),
      ) as YamlMap;
      final dependencies = doc['dependencies'] as YamlMap;

      expect(dependencies['zuraffa_flutter'], '^8.0.0-dev.51');
      expect(dependencies.containsKey('zuraffa'), isFalse);
      final facadeImport = RegExp(
        r'''^\s*(?:import|export)\s+['"]package:zuraffa_flutter/''',
        multiLine: true,
      );
      final emitted = [
        for (final dir in ['lib', 'test'])
          if (Directory(p.join(temp.path, dir)).existsSync())
            ...Directory(p.join(temp.path, dir))
                .listSync(recursive: true)
                .whereType<File>()
                .where((file) => file.path.endsWith('.dart')),
      ];
      expect(emitted, isNotEmpty);
      for (final file in emitted) {
        expect(
          facadeImport.hasMatch(file.readAsStringSync()),
          isFalse,
          reason: file.path,
        );
      }
      // The kernel files import the pure aggregate even when the consumer
      // declares the Flutter facade (zuraffa_codegen#1341): the facade drags
      // the Flutter binding into a headless kernel closure.
      for (final path in [
        'lib/src/app/demo_app.dart',
        'lib/src/app/demo_app_bootstrap.dart',
        'lib/src/xray/zfa_xray.dart',
        'lib/src/xray/xray_test_client.dart',
      ]) {
        expect(
          File(p.join(temp.path, path)).readAsStringSync(),
          contains("import 'package:zuraffa/zuraffa.dart'"),
          reason: path,
        );
      }
    });

    test('a dev-only zuraffa_flutter keeps the aggregate zuraffa entry and '
        'import', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync('''
name: mine
dependencies:
  flutter:
    sdk: flutter
dev_dependencies:
  zuraffa_flutter: ^8.0.0-dev.51
''');

      expect(await run(['--force']), ExitProtocol.success);
      final doc = loadYaml(
        File(p.join(temp.path, 'pubspec.yaml')).readAsStringSync(),
      ) as YamlMap;
      final dependencies = doc['dependencies'] as YamlMap;

      // A dev-only facade exports nothing to the generated lib/ code, so the
      // aggregate package stays the production import.
      expect(dependencies['zuraffa_flutter'], isNull);
      expect(dependencies.containsKey('zuraffa'), isTrue);
      final bootstrap = File(
        p.join(temp.path, 'lib/src/app/demo_app_bootstrap.dart'),
      ).readAsStringSync();
      expect(bootstrap, contains('package:zuraffa/zuraffa.dart'));
      expect(bootstrap, isNot(contains('package:zuraffa_flutter/')));
    });

    test('--json prints the plan as one JSON document', () async {
      writeManifest();

      expect(await run(['--dry-run', '--json']), ExitProtocol.success);
      final plan = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(plan['app'], 'demo_app');
      expect(plan['persistence'], 'inMemory');
      expect(plan['dryRun'], isTrue);
      expect(plan['files'], contains('pubspec.yaml'));
    });

    // #2050: `zfa app --json` must emit one JSON document on stdout for a
    // real write, and a JSON error envelope (never a plan or prose) on every
    // failure path.
    test(
      '--json writes the composition and stdout is one JSON document',
      () async {
        writeManifest();

        expect(await run(['--json']), ExitProtocol.success);
        final plan = jsonDecode(out.toString()) as Map<String, Object?>;
        expect(plan['app'], 'demo_app');
        expect(plan['dryRun'], isFalse);
        expect(plan['files'], contains('pubspec.yaml'));
        // No trailing 'wrote N files; next: ...' summary on the JSON path (#2050).
        expect(out.toString(), isNot(contains('wrote ')));
      },
    );

    test('--json conflict exits 4 with one JSON envelope on stdout', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync('name: mine\n');

      expect(await run(['--json']), ExitProtocol.conflict);
      final envelope = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(envelope['exitCode'], ExitProtocol.conflict);
      expect(envelope['error'], contains('refusing to overwrite'));
      expect(envelope['fix'], contains('--force'));
    });

    test(
      '--json malformed manifest exits 2 with one JSON envelope on stdout',
      () async {
        File(p.join(temp.path, appManifestFileName)).writeAsStringSync('{');

        expect(await run(['--json']), ExitProtocol.usage);
        final envelope = jsonDecode(out.toString()) as Map<String, Object?>;
        expect(envelope['exitCode'], ExitProtocol.usage);
        expect(envelope['error'], contains('.zfa.json'));
      },
    );

    test('--json manifest declaring both app and package exits 2 with an '
        'envelope', () async {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'app': {'name': 'demo', 'persistence': 'inMemory'},
          'package': {'name': 'ledger'},
        }),
      );

      expect(await run(['--json']), ExitProtocol.usage);
      final envelope = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(envelope['exitCode'], ExitProtocol.usage);
      expect(envelope['error'], contains('both "app" and "package"'));
    });

    test('--json pubspec merge refusal exits 4 with one JSON envelope on '
        'stdout', () async {
      writeManifest();
      File(p.join(temp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: mine\ndependencies: {http: ^1.0.0}\n');

      expect(await run(['--force', '--json']), ExitProtocol.conflict);
      final envelope = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(envelope['exitCode'], ExitProtocol.conflict);
      expect(envelope['fix'], contains('block mapping'));
    });

    test('--help prints the usage and writes nothing', () async {
      expect(await run(['--help']), ExitProtocol.success);
      expect(out.toString(), contains('zfa app'));
      expect(File(p.join(temp.path, 'pubspec.yaml')).existsSync(), isFalse);
    });

    test('a positional argument is refused', () async {
      writeManifest();

      expect(await run(['extra']), ExitProtocol.usage);
      expect(err.toString(), contains('no positional arguments'));
    });

    test('composes a package-mode manifest', () async {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'package': {'name': 'ledger'},
        }),
      );

      expect(await run([]), ExitProtocol.success);
      expect(
        File(p.join(temp.path, 'lib/src/package/ledger_package.dart'))
            .readAsStringSync(),
        contains('class LedgerPackage'),
      );
      expect(out.toString(), contains('composing ledger'));
      expect(out.toString(), contains('wrote 1 files'));
    });

    test('--json prints a package plan', () async {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'package': {'name': 'ledger', 'mode': 'zfa.package_mode'},
        }),
      );

      expect(await run(['--dry-run', '--json']), ExitProtocol.success);
      final plan = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(plan['package'], 'ledger');
      expect(plan['mode'], 'zfa.package_mode');
      expect(plan['dryRun'], isTrue);
    });

    test('refuses a manifest declaring both app and package', () async {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'app': {'name': 'demo', 'persistence': 'inMemory'},
          'package': {'name': 'ledger'},
        }),
      );

      expect(await run([]), ExitProtocol.usage);
      expect(err.toString(), contains('both "app" and "package"'));
    });

    test('a v7 document without --migrate names the migration', () async {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'plugins': {
            'defaults': {'di': true},
          },
        }),
      );

      expect(await run([]), ExitProtocol.usage);
      expect(err.toString(), contains('v7 project-defaults document'));
      expect(err.toString(), contains('--migrate'));
    });

    test('--migrate upgrades a v7 document and composes it', () async {
      File(p.join(temp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: legacy_app\n');
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'plugins': {
            'defaults': {'di': true},
          },
        }),
      );

      expect(await run(['--migrate', '--force']), ExitProtocol.success);
      final rewritten = jsonDecode(
        File(p.join(temp.path, appManifestFileName)).readAsStringSync(),
      ) as Map<String, Object?>;
      expect((rewritten['app']! as Map)['name'], 'legacy_app');
      expect(
        File(p.join(temp.path, 'lib/src/app/legacy_app_bootstrap.dart'))
            .existsSync(),
        isTrue,
      );
    });

    test(
      '--migrate --package upgrades a v7 document into package mode',
      () async {
        File(p.join(temp.path, 'pubspec.yaml'))
            .writeAsStringSync('name: legacy_pkg\n');
        File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
          jsonEncode({
            'plugins': {
              'defaults': {'di': true},
            },
          }),
        );

        expect(
          await run(['--migrate', '--package', '--dry-run']),
          ExitProtocol.success,
        );
        // A dry run plans but leaves the v7 document on disk.
        expect(
          File(p.join(temp.path, appManifestFileName)).readAsStringSync(),
          contains('plugins'),
        );
        expect(out.toString(), contains('package: zfa.package_mode'));
      },
    );

    test('--migrate without a pubspec name is a usage error', () async {
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'plugins': {
            'defaults': {'di': true},
          },
        }),
      );

      expect(await run(['--migrate']), ExitProtocol.usage);
      expect(err.toString(), contains('no "name" in pubspec.yaml'));
    });

    // #2181: the v7 rewrite used to land BEFORE the conflict check, so a
    // refused run still mutated .zfa.json and printed the plan on stdout.
    test('--migrate refuses a conflict without rewriting the manifest or '
        'printing the plan', () async {
      File(p.join(temp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: legacy_app\n');
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'plugins': {
            'defaults': {'di': true},
          },
        }),
      );
      // pubspec.yaml is a planned operation and exists, so the run
      // conflicts and must refuse.

      expect(await run(['--migrate']), ExitProtocol.conflict);
      // The manifest is still the v7 document — not rewritten to v8.
      final onDisk = File(p.join(temp.path, appManifestFileName))
          .readAsStringSync();
      expect(onDisk, contains('"plugins"'));
      expect(onDisk, isNot(contains('"app"')));
      // No plan was printed to stdout before the refusal.
      expect(out.toString(), isNot(contains('composing')));
      expect(err.toString(), contains('refusing to overwrite'));
    });

    test('--migrate reads a QUOTED pubspec name (YAML, not a regex)', () async {
      File(p.join(temp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: "quoted_app"\n');
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'plugins': {
            'defaults': {'di': true},
          },
        }),
      );

      expect(await run(['--migrate', '--force']), ExitProtocol.success);
      final rewritten = jsonDecode(
        File(p.join(temp.path, appManifestFileName)).readAsStringSync(),
      ) as Map<String, Object?>;
      expect((rewritten['app']! as Map)['name'], 'quoted_app');
    });

    test('--migrate reads a pubspec name with a trailing comment', () async {
      File(p.join(temp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: legacy_app # the app name\n');
      File(p.join(temp.path, appManifestFileName)).writeAsStringSync(
        jsonEncode({
          'plugins': {
            'defaults': {'di': true},
          },
        }),
      );

      expect(await run(['--migrate', '--force']), ExitProtocol.success);
      final rewritten = jsonDecode(
        File(p.join(temp.path, appManifestFileName)).readAsStringSync(),
      ) as Map<String, Object?>;
      expect((rewritten['app']! as Map)['name'], 'legacy_app');
    });
  });
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}
