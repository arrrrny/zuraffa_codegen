import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/plugin_command.dart';

void main() {
  late Directory root;
  late StringBuffer out;
  late StringBuffer err;

  CliRunContext context() => CliRunContext(stdout: out, stderr: err);

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_plugin_cli_');
    out = StringBuffer();
    err = StringBuffer();
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  group('zfa plugin create', () {
    test('emits a complete workspace and reports it', () async {
      final code = await pluginCommand(root: root.path).run([
        'create',
        '--name',
        'share',
        '--platforms',
        'android,ios',
      ], context());

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('Emitted'));
      expect(
        File(p.join(root.path, 'packages', 'share', 'pubspec.yaml'))
            .existsSync(),
        isTrue,
      );
      expect(
        File(p.join(root.path, '.github', 'workflows', 'ci.yml')).existsSync(),
        isTrue,
      );
    });

    test('refuses to clobber without --force, and --force rewrites', () async {
      final command = pluginCommand(root: root.path);
      expect(
        await command.run(['create', '--name', 'share'], context()),
        ExitProtocol.success,
      );
      final pubspec = File(p.join(root.path, 'pubspec.yaml'))
        ..writeAsStringSync('name: custom\n');

      out.clear();
      err.clear();
      expect(
        await command.run(['create', '--name', 'share'], context()),
        ExitProtocol.failure,
      );
      expect(err.toString(), contains('already exist'));
      expect(pubspec.readAsStringSync(), 'name: custom\n');

      expect(
        await command.run(['create', '--name', 'share', '--force'], context()),
        ExitProtocol.success,
      );
      expect(pubspec.readAsStringSync(), isNot('name: custom\n'));
    });

    test('--dry-run writes nothing', () async {
      final code = await pluginCommand(root: root.path)
          .run(['create', '--name', 'share', '--dry-run'], context());

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('would write'));
      expect(Directory(p.join(root.path, 'packages')).existsSync(), isFalse);
    });

    test('rejects an unknown platform', () async {
      expect(
        () => pluginCommand(
          root: root.path,
        ).run(['create', '--name', 'share', '--platforms', 'beos'], context()),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects a missing name', () async {
      expect(
        () => pluginCommand(root: root.path).run(['create'], context()),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects an unsafe plugin name (path escape)', () async {
      await expectLater(
        pluginCommand(root: root.path)
            .run(['create', '--name', '../../escape'], context()),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects an unsafe plugin name (not an identifier)', () async {
      await expectLater(
        pluginCommand(root: root.path)
            .run(['create', '--name', '123-bad'], context()),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('accepts a valid package name (negative control)', () async {
      final code = await pluginCommand(root: root.path)
          .run(['create', '--name', 'my_app'], context());

      expect(code, ExitProtocol.success);
      expect(
        File(p.join(root.path, 'packages', 'my_app', 'pubspec.yaml'))
            .existsSync(),
        isTrue,
      );
    });

    test('a relative --output resolves against the run context, not the process cwd', () async {
      final code = await pluginCommand(
        root: root.path,
      ).run(['create', '--name', 'share', '--output', 'rel-output'], context());

      expect(code, ExitProtocol.success);
      expect(
        File(
          p.join(root.path, 'rel-output', 'packages', 'share', 'pubspec.yaml'),
        ).existsSync(),
        isTrue,
      );
    });
  });

  group('relative path options resolve against the run context', () {
    test('verify --root relative resolves against the run context', () async {
      final command = pluginCommand(root: root.path);
      // Absolute output so the create itself does not depend on the fix.
      expect(
        await command.run([
          'create',
          '--name',
          'share',
          '--output',
          '${root.path}/ws',
        ], context()),
        ExitProtocol.success,
      );
      out.clear();

      expect(
        await command.run(['verify', '--root', 'ws'], context()),
        ExitProtocol.success,
      );
      expect(out.toString(), contains('ZFA019 clean'));
    });

    test('ci --root relative resolves against the run context', () async {
      final command = pluginCommand(root: root.path);
      expect(
        await command.run([
          'create',
          '--name',
          'share',
          '--output',
          '${root.path}/ws',
        ], context()),
        ExitProtocol.success,
      );
      out.clear();

      expect(
        await command.run(['ci', '--root', 'ws', '--force'], context()),
        ExitProtocol.success,
      );
      expect(out.toString(), contains('Refreshed'));
    });
  });

  group('zfa plugin verify', () {
    test('a generated workspace is ZFA019 clean', () async {
      final command = pluginCommand(root: root.path);
      await command.run(['create', '--name', 'share'], context());
      out.clear();

      final code = await command.run(['verify'], context());

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('ZFA019 clean'));
    });

    test('a drifted workspace fails with ZFA019 rows', () async {
      final command = pluginCommand(root: root.path);
      await command.run(['create', '--name', 'share'], context());
      File(p.join(root.path, '.github', 'workflows', 'ci.yml')).deleteSync();
      out.clear();

      final code = await command.run(['verify'], context());

      expect(code, ExitProtocol.failure);
      expect(out.toString(), contains('ZFA019'));
      expect(out.toString(), contains('no hardened launch CI'));
      expect(out.toString(), contains('--> fix:'));
    });

    test('--json prints the findings as data', () async {
      final command = pluginCommand(root: root.path);
      await command.run(['create', '--name', 'share'], context());
      File(p.join(root.path, '.github', 'workflows', 'ci.yml')).deleteSync();
      out.clear();

      final code = await command.run(['verify', '--json'], context());
      final decoded = jsonDecode(out.toString()) as List<Object?>;

      expect(code, ExitProtocol.failure);
      expect(decoded, isNotEmpty);
      expect((decoded.first as Map<String, Object?>)['code'], 'ZFA019');
    });
  });

  group('zfa plugin ci', () {
    test('refreshes the automation of an existing workspace', () async {
      final command = pluginCommand(root: root.path);
      await command.run(['create', '--name', 'share'], context());
      final workflow = File(p.join(root.path, '.github', 'workflows', 'ci.yml'))
        ..writeAsStringSync('name: stale\n');
      out.clear();

      final code = await command.run(['ci', '--force'], context());

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('Refreshed'));
      expect(workflow.readAsStringSync(), contains('permissions:'));
    });

    test('reports a tree that is not a federated workspace', () async {
      expect(
        () => pluginCommand(root: root.path).run(['ci'], context()),
        throwsA(isA<CliUsageException>()),
      );
    });
  });

  test('the bare command prints its usage', () async {
    final code = await pluginCommand(root: root.path).run([], context());

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('usage: zfa plugin'));
  });
}
