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

  /// Runs [args] and returns the exit code alongside captured stdout/stderr.
  Future<(int, String, String)> runCaptured(List<String> args) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await selfHostCommand(
      coreBarrelPath: barrel,
    ).run(args, CliRunContext(stdout: out, stderr: err, cwd: root.path));
    return (code, out.toString(), err.toString());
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

  test('verify --strict succeeds on a freshly emitted tree', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    final code = await run([
      'verify',
      '--strict',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
  });

  test(
    'verify --strict exits drift on an extra file under target lib/',
    () async {
      await run([
        'emit',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);
      // A hand-added file the emitter never produces.
      File('${zuraffaDir.path}/lib/src/hand_added.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('// not emitted\n');

      final (code, _, err) = await runCaptured([
        'verify',
        '--strict',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);

      expect(code, ExitProtocol.drift);
      // Pin the user-facing drift output: the offending path is named.
      expect(err, contains('hand_added.dart'));
    },
  );

  test('plain verify ignores an extra file under target lib/', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);
    File('${zuraffaDir.path}/lib/src/hand_added.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('// not emitted\n');

    final code = await run([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
  });

  test('verify --help documents --strict', () async {
    final out = StringBuffer();
    final code = await selfHostCommand(coreBarrelPath: barrel).run([
      'verify',
      '--help',
    ], CliRunContext(stdout: out, stderr: StringBuffer(), cwd: root.path));

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('--strict'));
  });

  test('verify exits usage (2) on a non-Layer-3 (v7) target', () async {
    // Emit a real tree, then stamp the target pubspecs with a v7 version: the
    // target is not a v8 Layer 3 checkout, so verify refuses with usage (2)
    // instead of reporting permanent false drift (issue #129).
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);
    for (final pubspec in [
      '${zuraffaDir.path}/pubspec.yaml',
      '${flutterDir.path}/pubspec.yaml',
    ]) {
      File(pubspec).writeAsStringSync(
        File(pubspec).readAsStringSync().replaceAll(
          RegExp(r'^version: .*$', multiLine: true),
          'version: 7.6.1',
        ),
      );
    }

    final (code, _, err) = await runCaptured([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.usage);
    expect(err, contains('not a v8 Layer 3'));
  });

  test('an unknown subcommand is a usage error', () async {
    final code = await run(['frobnicate']);
    expect(code, ExitProtocol.usage);
  });

  test('a stray positional is rejected as an unexpected argument', () async {
    final err = StringBuffer();
    // Grammar errors throw CliUsageException, which the CliRunner funnel
    // renders with the standard per-command `--> fix:` line (issue #134
    // review) — drive the real entrypoint, not the command body directly.
    final runner = CliRunner()..add(selfHostCommand(coreBarrelPath: barrel));
    final code = await runner.run(
      ['self-host', 'emit', 'extra'],
      out: StringBuffer(),
      err: err,
    );

    expect(code, ExitProtocol.usage);
    expect(err.toString(), contains('unexpected argument extra'));
  });

  test('the --flag=value form is accepted', () async {
    final code = await run([
      'emit',
      '--zuraffa=${zuraffaDir.path}',
      '--zuraffa-flutter=${flutterDir.path}',
    ]);

    expect(code, ExitProtocol.success);
    expect(File('${zuraffaDir.path}/lib/zuraffa.dart').existsSync(), isTrue);
  });

  test(
    'resolves the core barrel from a relative rootUri against the config dir',
    () async {
      // A path dep's rootUri is written relative to the package_config.json in
      // .dart_tool (e.g. ../../zuraffa_core), not the process CWD. From the
      // package root the old CWD-relative join landed two levels too high.
      final coreRoot = Directory('${root.path}/vendor/zuraffa_core');
      await coreRoot.create(recursive: true);
      File(
        '${coreRoot.path}/lib/zuraffa_core.dart',
      ).createSync(recursive: true);
      File(
        '${coreRoot.path}/lib/zuraffa_core.dart',
      ).writeAsStringSync("export 'src/core.dart' show Result;\n");
      File('${coreRoot.path}/lib/src/core.dart').createSync(recursive: true);
      File(
        '${coreRoot.path}/lib/src/core.dart',
      ).writeAsStringSync('class Result {}\n');

      final toolDir = Directory('${root.path}/.dart_tool');
      await toolDir.create(recursive: true);
      File('${toolDir.path}/package_config.json').writeAsStringSync(
        '{"configVersion":2,"packages":['
        '{"name":"zuraffa_core","rootUri":"../vendor/zuraffa_core",'
        '"packageUri":"lib/","languageVersion":"3.0"}]}',
      );

      // No coreBarrelPath override — the command must resolve it from cwd.
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await selfHostCommand().run([
        'emit',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));

      expect(code, ExitProtocol.success, reason: err.toString());
      expect(File('${zuraffaDir.path}/lib/zuraffa.dart').existsSync(), isTrue);
    },
  );
}
