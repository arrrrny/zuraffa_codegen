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
        'pubspec.yaml',
        'test/app_smoke_test.dart',
      ]) {
        expect(
          File(p.join(temp.path, path)).existsSync(),
          isTrue,
          reason: path,
        );
      }
      expect(out.toString(), contains('wrote 6 files'));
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

    test('--json prints the plan as one JSON document', () async {
      writeManifest();

      expect(await run(['--dry-run', '--json']), ExitProtocol.success);
      final plan = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(plan['app'], 'demo_app');
      expect(plan['persistence'], 'inMemory');
      expect(plan['dryRun'], isTrue);
      expect(plan['files'], contains('pubspec.yaml'));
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
  });
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}
