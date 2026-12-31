// zci-manifest-check: ignore-file — migration test — names the v7 symbols it asserts/codemods
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/commands/migrate_command.dart';

/// The `zfa migrate` command (issue #555).
///
/// It scans a tree for symbols v8 removed and prints each one's v8
/// replacement, so an operator upgrades an app with a list instead of a
/// compiler error. Findings are a non-zero (drift) exit: the tree is not
/// migrated yet.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg_migrate_cmd_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  Future<(int, String, String)> run(List<String> args) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await migrateCommand().run(
      args,
      CliRunContext(stdout: out, stderr: err, cwd: root.path),
    );
    return (code, out.toString(), err.toString());
  }

  test('--help is a success', () async {
    final (code, _, _) = await run(['--help']);

    expect(code, ExitProtocol.success);
  });

  test('a clean tree succeeds and says so', () async {
    write('lib/clean.dart', 'ZfaQuery<int>? query;\n');

    final (code, out, _) = await run([]);

    expect(code, ExitProtocol.success);
    expect(out, contains('no removed v7 symbols'));
  });

  test(
    'a v7 symbol is a drift exit and is named with its replacement',
    () async {
      write('lib/legacy.dart', 'QueryParams? params;\n');

      final (code, out, _) = await run([]);

      expect(code, ExitProtocol.drift);
      expect(out, contains('QueryParams'));
      expect(out, contains('ZfaQuery'));
      expect(
        out,
        contains(
          '--> fix: replace each v7 symbol with its v8 equivalent above',
        ),
      );
    },
  );

  test('--path scans another directory', () async {
    write('app/lib/legacy.dart', 'CancelToken? token;\n');

    final (code, out, _) = await run(['--path', '${root.path}/app']);

    expect(code, ExitProtocol.drift);
    expect(out, contains('CancelToken'));
  });

  test('--path relative resolves against the run context', () async {
    write('app/lib/legacy.dart', 'CancelToken? token;\n');

    final (code, out, _) = await run(['--path', 'app']);

    expect(code, ExitProtocol.drift);
    expect(out, contains('CancelToken'));
  });

  test('v7-to-v8 --path relative resolves against the run context', () async {
    write('app/lib/token.dart', 'void main(CancelToken token) {}\n');

    final (code, out, _) = await run(['v7-to-v8', '--path', 'app']);

    expect(code, ExitProtocol.drift);
    expect(out, contains('CancelToken -> CancellationToken'));
  });

  test('--json prints the findings as a machine-readable array', () async {
    write('lib/legacy.dart', 'void main() { GetIt.instance.get<int>(); }\n');

    final (code, out, _) = await run(['--json']);

    expect(code, ExitProtocol.drift);
    final decoded = jsonDecode(out.trim()) as List<dynamic>;
    expect(decoded, hasLength(1));
    final finding = decoded.single as Map<String, dynamic>;
    expect(finding['path'], 'lib/legacy.dart');
    expect(finding['v7'], 'GetIt.instance');
    expect(finding['v8'], 'ZfaScope');
    expect(finding['line'], 1);
    expect(finding['hint'], isNotEmpty);
  });

  test('--json on a clean tree prints an empty array', () async {
    write('lib/clean.dart', 'ZfaQuery<int>? query;\n');

    final (code, out, _) = await run(['--json']);

    expect(code, ExitProtocol.success);
    expect(jsonDecode(out.trim()), isEmpty);
  });

  test('registers on a CliRunner', () {
    final runner = CliRunner()..add(migrateCommand());

    expect(runner.commandNames, contains('migrate'));
  });

  group('v7-to-v8 codemod', () {
    test('a mechanical rewrite is a drift exit without --apply', () async {
      write('lib/token.dart', 'void main(CancelToken token) {}\n');

      final (code, out, _) = await run(['v7-to-v8']);

      expect(code, ExitProtocol.drift);
      expect(out, contains('CancelToken -> CancellationToken'));
      expect(
        File('${root.path}/lib/token.dart').readAsStringSync(),
        contains('CancelToken'),
        reason: 'a dry run must not write',
      );
    });

    test(
      '--apply writes the rewrite and succeeds when nothing is left',
      () async {
        write('lib/token.dart', 'void main(CancelToken token) {}\n');

        final (code, out, _) = await run(['v7-to-v8', '--apply']);

        expect(code, ExitProtocol.success);
        expect(
          File('${root.path}/lib/token.dart').readAsStringSync(),
          contains('CancellationToken token'),
        );
        expect(out, contains('1 file(s) rewritten'));
      },
    );

    test(
      'a remaining ZFA016 site keeps the drift exit after --apply',
      () async {
        write(
          'lib/locator.dart',
          "import 'package:get_it/get_it.dart';\n"
              'void main() { GetIt.instance.get<int>(); }\n',
        );

        final (code, out, _) = await run(['v7-to-v8', '--apply']);

        expect(code, ExitProtocol.drift);
        expect(out, contains('ZFA016'));
        expect(out, contains('--> fix: resolve through ZfaContainer'));
      },
    );

    test('--json prints one report per file', () async {
      write('lib/token.dart', 'void main(CancelToken token) {}\n');

      final (code, out, _) = await run(['v7-to-v8', '--json', '--apply']);

      expect(code, ExitProtocol.success);
      final decoded = jsonDecode(out.trim()) as List<dynamic>;
      final report = decoded.single as Map<String, dynamic>;
      expect(report['path'], 'lib/token.dart');
      expect(report['changed'], isTrue);
      expect(
        (report['edits'] as List<dynamic>).single,
        containsPair('reason', 'CancelToken -> CancellationToken'),
      );
      expect(report['diagnostics'], isEmpty);
    });

    test('reads the resolved zuraffa major from package_config.json', () async {
      write('lib/app.dart', "import 'package:zuraffa/zuraffa.dart';\n");
      final zuraffaRoot = Directory('${root.path}/zuraffa')
        ..createSync(recursive: true);
      File('${zuraffaRoot.path}/pubspec.yaml')
        ..createSync()
        ..writeAsStringSync('name: zuraffa\nversion: 7.6.1\n');
      write(
        '.dart_tool/package_config.json',
        '{"configVersion": 2, "packages": ['
            '{"name": "zuraffa", "rootUri": "../zuraffa"}]}',
      );

      final (code, out, _) = await run(['v7-to-v8']);

      expect(code, ExitProtocol.drift);
      expect(out, contains('ZFA017'));
      expect(out, contains('resolves from a 7.x zuraffa package'));
    });

    test('a quoted zuraffa version still resolves the 7.x major', () async {
      // issue #2222: the inline reader scanned `version:` lines, so a quoted
      // version yielded a null major and the 7.x rule never fired. The shared
      // ZfaPubspec reader parses YAML and reports 7.
      write('lib/app.dart', "import 'package:zuraffa/zuraffa.dart';\n");
      final zuraffaRoot = Directory('${root.path}/zuraffa')
        ..createSync(recursive: true);
      File('${zuraffaRoot.path}/pubspec.yaml')
        ..createSync()
        ..writeAsStringSync('name: zuraffa\nversion: "7.6.1"\n');
      write(
        '.dart_tool/package_config.json',
        '{"configVersion": 2, "packages": ['
            '{"name": "zuraffa", "rootUri": "../zuraffa"}]}',
      );

      final (code, out, _) = await run(['v7-to-v8']);

      expect(code, ExitProtocol.drift);
      expect(out, contains('resolves from a 7.x zuraffa package'));
    });
  });

  group('migrate --path with a dot-ancestor root (parent scanner)', () {
    test('migrate --path <dir with a hidden ancestor> scans it', () async {
      write('.worktrees/proj/lib/legacy.dart', 'PackageModule? m;\n');

      final (code, out, _) = await run([
        '--path',
        '${root.path}/.worktrees/proj',
      ]);

      expect(code, ExitProtocol.drift);
      expect(out, contains('PackageModule'));
    });
  });

  group('positional arguments', () {
    test('v7-to-v8 <positional> scans that directory, not the cwd', () async {
      final target = Directory.systemTemp.createTempSync('zcg_migrate_tgt_');
      addTearDown(() {
        if (target.existsSync()) target.deleteSync(recursive: true);
      });
      write('lib/clean.dart', '// clean, no v7 symbols\n');
      File('${target.path}/lib/token.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('void main(CancelToken token) {}\n');

      final (code, out, _) = await run(['v7-to-v8', target.path]);

      expect(code, ExitProtocol.drift);
      expect(out, contains('CancelToken -> CancellationToken'));
    });

    test('v7-to-v8 --apply <positional> rewrites that directory', () async {
      final target = Directory.systemTemp.createTempSync('zcg_migrate_tgt_');
      addTearDown(() {
        if (target.existsSync()) target.deleteSync(recursive: true);
      });
      write('lib/clean.dart', '// clean, no v7 symbols\n');
      File('${target.path}/lib/token.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('void main(CancelToken token) {}\n');

      final (code, out, _) = await run(['v7-to-v8', '--apply', target.path]);

      expect(code, ExitProtocol.success);
      expect(out, contains('1 file(s) rewritten'));
      expect(
        File('${target.path}/lib/token.dart').readAsStringSync(),
        contains('CancellationToken token'),
      );
    });

    test('v7-to-v8 rejects two positionals', () async {
      await expectLater(
        run(['v7-to-v8', 'a', 'b']),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('v7-to-v8 rejects --path together with a positional', () async {
      await expectLater(
        run(['v7-to-v8', '--path', 'x', 'y']),
        throwsA(isA<CliUsageException>()),
      );
    });

    group('migrate positional contract (direct execute seam)', () {
      // The parent routes any non-child first token to its child dispatch in
      // `CliCommand.run`, so its positional rule is exercised at the execute
      // seam the rule lives in.
      ArgResults parentResults(List<String> args) {
        final parser = ArgParser()
          ..addOption('path')
          ..addFlag('json', negatable: false);
        return parser.parse(args);
      }

      CliRunContext ctx() => CliRunContext(
        stdout: StringBuffer(),
        stderr: StringBuffer(),
        cwd: root.path,
      );

      test('migrate accepts one positional path and scans it', () async {
        final target = Directory.systemTemp.createTempSync('zcg_migrate_tgt_');
        addTearDown(() {
          if (target.existsSync()) target.deleteSync(recursive: true);
        });
        write('lib/clean.dart', '// clean, no v7 symbols\n');
        File('${target.path}/lib/token.dart')
          ..createSync(recursive: true)
          ..writeAsStringSync('void main(CancelToken token) {}\n');

        final code = await migrateCommand().execute(
          parentResults([target.path]),
          ctx(),
        );

        expect(code, ExitProtocol.drift);
      });

      test('migrate accepts one relative positional and resolves it against the run context', () async {
        write('app/lib/legacy.dart', 'CancelToken? token;\n');

        final code = await migrateCommand().execute(
          parentResults(['app']),
          ctx(),
        );

        expect(code, ExitProtocol.drift);
      });

      test('migrate rejects two positionals', () async {
        await expectLater(
          migrateCommand().execute(parentResults(['a', 'b']), ctx()),
          throwsA(isA<CliUsageException>()),
        );
      });

      test('migrate rejects --path together with a positional', () async {
        await expectLater(
          migrateCommand().execute(parentResults(['--path', 'x', 'y']), ctx()),
          throwsA(isA<CliUsageException>()),
        );
      });
    });
  });

  test('zfa migrate v7-to-v8 --path . scans the cwd (end to end)', () async {
    write('lib/legacy.dart', 'void main(CancelToken token) {}\n');
    final script = File('bin/zfa.dart').absolute.path;
    final ProcessResult result = await Process.run(
      Platform.resolvedExecutable,
      ['run', script, 'migrate', 'v7-to-v8', '--path', '.'],
      workingDirectory: root.path,
    );

    expect(
      result.exitCode,
      ExitProtocol.drift,
      reason: 'v7-to-v8 --path . should scan the cwd',
    );
    expect(result.stdout, contains('CancelToken'));
  });
}
