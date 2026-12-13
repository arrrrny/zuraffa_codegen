import 'dart:convert';
import 'dart:io';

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
}
