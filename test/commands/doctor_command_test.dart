// zci-manifest-check: ignore-file — command test — names banned symbols / proof.v2 headers as data
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/commands/doctor_command.dart';

/// The `zfa doctor` command (ZCG-013 / issue #47).
///
/// `doctor` runs the proof chain and the three-layer skew contract together and
/// maps the combined verdict onto the exit protocol: `0` when both are clean,
/// `1` on a boundary/receipt failure, `2` (usage) when a required layer cannot
/// be resolved and `3` (drift) on a resolved-but-skewed layer. An optional
/// Layer 3 package that does not resolve is reported as `skipped` and still
/// exits `0` unless `--strict` escalates it (issue #129). These tests pin the
/// grammar and the exit-code mapping against temp trees.
void main() {
  late Directory root;
  final packages = <dynamic>[];

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_doctor_cmd_test_');
    packages.clear();
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes a package at [name] with [version] and a package_config that
  /// resolves it from a `file://` root under the temp tree.
  void writePackage(String name, String version) {
    final pkgDir = Directory('${root.path}/packages/$name')
      ..createSync(recursive: true);
    File('${pkgDir.path}/pubspec.yaml')
        .writeAsStringSync('name: $name\nversion: $version\n');
    File('${pkgDir.path}/lib/$name.dart').parent.createSync(recursive: true);
    File('${pkgDir.path}/lib/$name.dart').writeAsStringSync('library;\n');

    packages.add({
      'name': name,
      'rootUri': 'file://${pkgDir.path}',
      'packageUri': 'lib/',
      'languageVersion': '3.11',
    });
    final config = <String, dynamic>{'configVersion': 2, 'packages': packages};
    File('${root.path}/.dart_tool/package_config.json').parent
        .createSync(recursive: true);
    File('${root.path}/.dart_tool/package_config.json')
        .writeAsStringSync(jsonEncode(config));
  }

  // Registered after writePackage: a local function cannot be referenced
  // before its declaration. Layer 0 is required by the skew contract and every
  // real package config resolves it, so seed it for every test.
  setUp(() {
    writePackage('zorphy', '3.9.1');
    writePackage('zorphy_annotation', '3.9.1');
  });

  Future<int> runDoctor(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    // Isolate the exit-code mapping from the host PATH: an empty PATH probes no
    // shadowing `zfa`, so these tests exercise the skew outcome alone (the
    // PATH-shadow behaviour is pinned by the #130 group below).
    return doctorCommand(shadow: PathShadow(environment: const {'PATH': ''}))
        .run(args, CliRunContext(stdout: out, stderr: err, cwd: root.path));
  }

  test('--help is a success', () async {
    final code = await runDoctor(['--help']);
    expect(code, ExitProtocol.success);
  });

  test('exits non-zero when the tree has no resolved layers', () async {
    // No package_config → the required core layer is unavailable.
    final code = await runDoctor([]);
    expect(code, isNonZero);
  });

  test('exits 0 when only an optional Layer 3 package is unresolved', () async {
    // core + zuraffa resolve; zuraffa_flutter (optional) does not → skipped, 0.
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');

    final code = await runDoctor([]);

    expect(code, ExitProtocol.success);
  });

  test('exits usage (2) when a required layer is unresolved', () async {
    // zuraffa_core (required) missing → the command cannot run as invoked.
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final code = await runDoctor([]);

    expect(code, ExitProtocol.usage);
  });

  test('exits drift (3) on a resolved-but-skewed layer', () async {
    // core on the wrong major → resolved but skewed → drift.
    writePackage('zuraffa_core', '7.2.0');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');

    final code = await runDoctor([]);

    expect(code, ExitProtocol.drift);
  });

  test('--strict escalates a skipped optional layer to a failure', () async {
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');

    final code = await runDoctor(['--strict']);

    expect(code, isNot(ExitProtocol.success));
    expect(code, ExitProtocol.usage);
  });

  test('registers on a CliRunner', () {
    final runner = CliRunner(staleness: _QuietStaleness())
      ..add(doctorCommand());
    expect(runner.commandNames, contains('doctor'));
  });

  group('PATH-shadowing detection (issue #130)', () {
    test(
      'a shadowing zfa earlier on PATH warns and exits 3 under --strict',
      () async {
        final shadowDir = root.path;
        // A real global-activation shim: the remedy printed for it is pub's,
        // and a compiled binary gets a path remedy instead (issue #224 review).
        final shim = File('$shadowDir/zfa')
          ..writeAsStringSync(
            '#!/usr/bin/env sh\n'
            '# Package: zuraffa\n'
            '# Version: 7.6.1\n',
          );
        // A pub shim is executable; a non-executable `zfa` is not resolvable.
        if (!Platform.isWindows) Process.runSync('chmod', ['+x', shim.path]);
        final shadow = PathShadow(
          environment: {'PATH': shadowDir},
          shadowedPackage: 'zuraffa',
          shadowedVersion: '7.6.1',
        );

        final out = StringBuffer();
        final err = StringBuffer();
        final code = await doctorCommand(shadow: shadow).run([
          '--strict',
        ], CliRunContext(stdout: out, stderr: err, cwd: root.path));

        final combined = '${out.toString()}\n${err.toString()}';
        expect(combined, contains('resolves to a different package (zuraffa'));
        expect(combined, contains('dart pub global deactivate zuraffa'));
        expect(code, ExitProtocol.drift);
      },
    );

    test('a clean PATH (only this package) does not warn', () async {
      final onlyThis = Directory.systemTemp.createTempSync('zfa_shadow_ok_');
      addTearDown(() {
        if (onlyThis.existsSync()) onlyThis.deleteSync(recursive: true);
      });
      final shadow = PathShadow(
        environment: {'PATH': onlyThis.path},
        shadowedPackage: 'zuraffa',
        shadowedVersion: '7.6.1',
      );

      final err = StringBuffer();
      final shadowOut = StringBuffer();
      final code = await doctorCommand(shadow: shadow).run([
        '--strict',
      ], CliRunContext(stdout: shadowOut, stderr: err, cwd: root.path));
      // This empty tree has no package_config, so the required core layer is
      // unavailable — the strict exit is usage (2) for THAT reason — but the
      // shadow warning must be absent. The command writes to shadowOut, so the
      // assertion must read shadowOut: an assertion on the unused `out` buffer
      // would pass even if the warning were printed (issue #130 review).
      expect(
        shadowOut.toString(),
        isNot(contains('resolves to a different package')),
      );
      expect(code, ExitProtocol.usage);
    });
  });

  group('v7 -> v8 migration diagnostics (issue #555)', () {
    Future<(int, String)> runCaptured(List<String> args) async {
      final out = StringBuffer();
      final code =
          await doctorCommand(
            shadow: PathShadow(environment: const {'PATH': ''}),
          ).run(
            args,
            CliRunContext(stdout: out, stderr: StringBuffer(), cwd: root.path),
          );
      return (code, out.toString());
    }

    void writeLegacy(String source) {
      File('${root.path}/lib/legacy.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(source);
    }

    test('a clean resolved tree prints OK', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');

      final (code, out) = await runCaptured([]);

      expect(code, ExitProtocol.success);
      expect(out, contains('doctor: OK'));
    });

    test('a v7 symbol is reported with its v8 replacement', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');
      writeLegacy('QueryParams? params;');

      final (code, out) = await runCaptured([]);

      // Diagnostic, not a hard failure: the default doctor still passes.
      expect(code, ExitProtocol.success);
      expect(out, contains('QueryParams'));
      expect(out, contains('ZfaQuery'));
    });

    test('--strict escalates a v7 symbol to drift', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');
      writeLegacy('CancelToken? token;');

      final (code, _) = await runCaptured(['--strict']);

      expect(code, ExitProtocol.drift);
    });
  });

  group('CI health diagnostics (issue #760)', () {
    Future<(int, String)> runCaptured(List<String> args) async {
      final out = StringBuffer();
      final code =
          await doctorCommand(
            shadow: PathShadow(environment: const {'PATH': ''}),
          ).run(
            args,
            CliRunContext(stdout: out, stderr: StringBuffer(), cwd: root.path),
          );
      return (code, out.toString());
    }

    /// The complete Day-1 wiring a scaffold writes.
    void writeWiring() {
      final workflows = Directory('${root.path}/.github/workflows')
        ..createSync(recursive: true);
      File('${workflows.path}/ci.yml').writeAsStringSync(
        'name: CI\n'
        'permissions:\n'
        '  contents: read\n'
        'jobs:\n'
        '  ci:\n'
        '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
        '@${'a' * 40}\n',
      );
      File('${workflows.path}/mutation.yml').writeAsStringSync(
        'name: mutation\n'
        'permissions:\n'
        '  contents: read\n'
        'jobs:\n'
        '  mutation:\n'
        '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
        'reusable-mutation.yml@${'b' * 40}\n'
        '    with:\n'
        '      mode: diff\n',
      );
      File('${root.path}/scripts/local_ci.sh')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('#!/usr/bin/env sh\n');
      for (final hook in ['pre_commit', 'pre_push']) {
        File('${root.path}/hooks/$hook.sh')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('#!/usr/bin/env bash\n');
      }
    }

    test('CI findings are diagnostics by default', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');

      final (code, out) = await runCaptured([]);

      // The temp tree has no workflows: doctor reports that and still passes.
      expect(code, ExitProtocol.success);
      expect(out, contains('CI health findings:'));
      expect(out, contains('no GitHub workflows'));
      expect(out, contains('doctor: OK'));
    });

    test('--strict escalates CI findings to drift', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');

      final (code, _) = await runCaptured(['--strict']);

      expect(code, ExitProtocol.drift);
    });

    test('--strict passes on a fully wired tree', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');
      writeWiring();

      final (code, out) = await runCaptured(['--strict']);

      expect(code, ExitProtocol.success);
      expect(out, isNot(contains('CI health findings:')));
      expect(out, contains('doctor: OK'));
    });

    test('--strict passes from a monorepo package (issue #1348)', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');
      // The checkout root owns the workflows GitHub actually loads.
      Directory('${root.path}/.git').createSync();
      final workflows = Directory('${root.path}/.github/workflows')
        ..createSync(recursive: true);
      File('${workflows.path}/ci-v8.yml').writeAsStringSync(
        'name: CI\n'
        'permissions:\n'
        '  contents: read\n'
        'jobs:\n'
        '  ci:\n'
        '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
        '@${'a' * 40}\n',
      );
      File('${workflows.path}/mutation-v8.yml').writeAsStringSync(
        'name: mutation\n'
        'permissions:\n'
        '  contents: read\n'
        'jobs:\n'
        '  mutation:\n'
        '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
        'reusable-mutation.yml@${'b' * 40}\n'
        '    with:\n'
        '      mode: diff\n',
      );
      // The package owns the local gate, the hooks and the dev deps.
      final package = Directory('${root.path}/packages/demo_package')
        ..createSync(recursive: true);
      File('${package.path}/scripts/local_ci.sh')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('#!/usr/bin/env sh\n');
      for (final hook in ['pre_commit', 'pre_push']) {
        File('${package.path}/hooks/$hook.sh')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('#!/usr/bin/env bash\n');
      }
      File('${package.path}/pubspec.yaml').writeAsStringSync(
        'name: demo_package\n'
        'dev_dependencies:\n'
        '  zuraffa_ci: ^1.4.0\n'
        '  zuraffa_mutation_gate: ^0.17.0\n',
      );
      // The skew contract resolves layers from the cwd's package config.
      Directory('${package.path}/.dart_tool').createSync();
      File('${root.path}/.dart_tool/package_config.json')
          .copySync('${package.path}/.dart_tool/package_config.json');

      final out = StringBuffer();
      final code =
          await doctorCommand(
            shadow: PathShadow(environment: const {'PATH': ''}),
          ).run(
            ['--strict'],
            CliRunContext(
              stdout: out,
              stderr: StringBuffer(),
              cwd: package.path,
            ),
          );

      expect(code, ExitProtocol.success);
      expect(out.toString(), isNot(contains('CI health findings:')));
      expect(out.toString(), contains('doctor: OK'));
    });

    test('--strict still fails in a package that is its own root', () async {
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');
      Directory('${root.path}/.git').createSync();

      final (code, _) = await runCaptured(['--strict']);

      expect(code, ExitProtocol.drift);
    });
  });

  group('proof-chain --strict grading (issue #2051)', () {
    /// Doctor's own capture helper: the PATH-shadow probe isolated so the
    /// skew outcome alone decides the exit code (issue #130).
    Future<(int, String)> runCaptured(List<String> args) async {
      final out = StringBuffer();
      final code =
          await doctorCommand(
            shadow: PathShadow(environment: const {'PATH': ''}),
          ).run(
            args,
            CliRunContext(stdout: out, stderr: StringBuffer(), cwd: root.path),
          );
      return (code, out.toString());
    }

    test('--strict fails on a ZFA009 warning in the proof chain', () async {
      // All layers resolve and the tree is otherwise clean, so the ONLY
      // verdict-changing input is the ZFA009 warning the strict flag must
      // forward to ProofChainRunner (issue #2051).
      writePackage('zuraffa_core', '8.0.0-dev.1');
      writePackage('zuraffa', '8.0.0-dev.1');
      writePackage('zuraffa_flutter', '8.0.0-dev.1');
      File('${root.path}/lib/order_task.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
ZfaTask<Object?, Object?> buildTask(Object? input) => ZfaTask<Object?, Object?>(
      name: 'Order',
      version: 1,
      input: input,
      extractIdentity: (item) => <String, Object?>{'ts': DateTime.now()},
      phases: const <ZfaTaskPhase<Object?, Object?>>[],
    );
''');

      // Non-strict: ZFA009 is a warning, doctor still passes.
      final (loose, looseOut) = await runCaptured([]);
      expect(loose, ExitProtocol.success);
      expect(looseOut, contains('doctor: OK'));

      // Strict: the same warning must be escalated by the proof chain and
      // reported by name. On the unfixed tree doctor --strict does not forward
      // `strict` to ProofChainRunner, so the output never names ZFA009 and the
      // test fails — the red that proves this test discriminates the fix.
      final (strict, strictOut) = await runCaptured(['--strict']);
      expect(strict, isNot(ExitProtocol.success));
      expect(strictOut, contains('ZFA009'));
    });
  });
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}
