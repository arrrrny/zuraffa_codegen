import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/commands/self_host_command.dart';

/// The `zfa self-host` command (ZCG-011 / issue #45).
///
/// `emit` writes the deterministic Layer 3 packages; `verify` re-emits and
/// diffs them, exiting non-zero (the repo's drift code) on any manual drift.
/// Both subcommands take explicit target directories so the command is a pure
/// function of its arguments and the resolved manifest.
void main() {
  late Directory root;
  late String barrel;
  late Directory zuraffaDir;
  late Directory flutterDir;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('zcg_self_host_cmd_');
    barrel = '${root.path}/core_barrel.dart';
    File(
      barrel,
    ).writeAsStringSync("export 'core.dart' show Result, ZfaContext;\n");
    File(
      '${root.path}/core.dart',
    ).writeAsStringSync('class Result {}\nclass ZfaContext {}\n');
    zuraffaDir = Directory('${root.path}/out/zuraffa');
    flutterDir = Directory('${root.path}/out/zuraffa_flutter');
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  Future<int> run(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    return selfHostCommand(
      coreBarrelPath: barrel,
    ).run(args, CliRunContext(stdout: out, stderr: err, cwd: root.path));
  }

  test('emit writes both packages and succeeds', () async {
    final code = await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
    expect(File('${zuraffaDir.path}/pubspec.yaml').existsSync(), isTrue);
    expect(File('${zuraffaDir.path}/lib/zuraffa.dart').existsSync(), isTrue);
    expect(
      File('${flutterDir.path}/lib/zuraffa_flutter.dart').existsSync(),
      isTrue,
    );
  });

  test('verify succeeds on a freshly emitted tree', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    final code = await run([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
  });

  test('verify exits non-zero (drift) on a manual edit', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);
    final barrelFile = File('${zuraffaDir.path}/lib/zuraffa.dart');
    barrelFile.writeAsStringSync(
      '${barrelFile.readAsStringSync()}\n// drift\n',
    );

    final code = await run([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, isNot(ExitProtocol.success));
    expect(code, ExitProtocol.drift);
  });

  test('an unknown subcommand is a usage error', () async {
    final code = await run(['frobnicate']);
    expect(code, ExitProtocol.usage);
  });
}
