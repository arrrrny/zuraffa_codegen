import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';
import 'package:zuraffa_codegen/src/commands/test_command.dart';

import '../support/fake_zfa_process_manager.dart';

/// The `zfa test --matrix` command (arrrrny/zuraffa_codegen#741).
///
/// It emits the global QA matrix suite for one presentation and, with
/// `--run`, hands it to `flutter test`.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg_test_cmd_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  Future<(int, String, String)> run(
    List<String> args, {
    ZfaProcessManager? processes,
  }) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await testCommand(processManager: processes)
        .run(args, CliRunContext(stdout: out, stderr: err, cwd: root.path));
    return (code, out.toString(), err.toString());
  }

  Future<(int, String, String)> runWithCwd(
    List<String> args,
    String cwd, {
    ZfaProcessManager? processes,
  }) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await testCommand(processManager: processes)
        .run(args, CliRunContext(stdout: out, stderr: err, cwd: cwd));
    return (code, out.toString(), err.toString());
  }

  List<String> matrix({List<String> extra = const []}) => [
    '--matrix',
    '--screen',
    'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
    '--registry',
    'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    '--registry-class',
    'AgentWorkspaceUiCodecRegistry',
    ...extra,
  ];

  group('zfa test --matrix', () {
    test('--help is a success', () async {
      final (code, _, _) = await run(['--help']);

      expect(code, ExitProtocol.success);
    });

    test('refuses to run without --matrix', () async {
      await expectLater(run([]), throwsA(isA<CliUsageException>()));
    });

    test('refuses to run without the screen and registry inputs', () async {
      await expectLater(run(['--matrix']), throwsA(isA<CliUsageException>()));
    });

    test('writes the default mirrored suite with the full matrix', () async {
      final (code, out, _) = await run(matrix());

      expect(code, ExitProtocol.success);
      expect(out, contains('48 cells'));
      final emitted = File(
        '${root.path}/test/presentation/dynamic_ui/'
        'agent_workspace_ui_matrix_test.dart',
      );
      expect(emitted.existsSync(), isTrue);
      final source = emitted.readAsStringSync();
      expect(source, contains("'ar-SA'"));
      expect(source, contains('TextDirection.rtl'));
      expect(source, contains('overflowed in'));
    });

    test('honours every narrowed axis and an explicit output path', () async {
      final (code, _, _) = await run(
        matrix(
          extra: [
            '--output',
            'matrix/one.dart',
            '--locales',
            'fr-FR,ar-SA:rtl:1.2',
            '--viewports',
            'watch:200x200',
            '--brightness',
            'dark',
            '--animations',
            'off',
            '--goldens',
          ],
        ),
      );

      expect(code, ExitProtocol.success);
      final source = File('${root.path}/matrix/one.dart').readAsStringSync();
      expect(RegExp(r'\n  _MatrixCell\(').allMatches(source).length, 2);
      expect(source, contains("'fr-FR'"));
      expect(source, contains("'ar-SA'"));
      expect(source, contains('TextDirection.rtl'));
      expect(source, contains('1.2'));
      expect(source, contains("'watch'"));
      // The cell list is `const`, so a `const` on the entry is
      // `unnecessary_const` under the consumer lint set (#794).
      expect(source, contains('Size(200.0, 200.0)'));
      expect(source, contains('Brightness.dark'));
      expect(source, contains('matches its golden'));
    });

    test('a locale tag defaults to its language direction', () async {
      await run(matrix(extra: ['--locales', 'ar,en-US']));

      final source = File(
        '${root.path}/test/presentation/dynamic_ui/'
        'agent_workspace_ui_matrix_test.dart',
      ).readAsStringSync();
      expect(source, contains("'ar',\n    TextDirection.rtl"));
      expect(source, contains("'en-US',\n    TextDirection.ltr"));
    });

    test(
      '--run hands the emitted suite to flutter test with --concurrency=2',
      () async {
        final processes = FakeZfaProcessManager.succeeding();

        final (code, _, _) = await run(
          matrix(extra: ['--run']),
          processes: processes,
        );

        expect(code, ExitProtocol.success);
        final invocation = processes.invocations.single;
        // The fix resolves the flutter executable instead of spawning the bare
        // 'flutter' name, and caps the suite at --concurrency=2 (issue #2088).
        expect(invocation.executable, resolveFlutterExecutable());
        expect(invocation.arguments, [
          'test',
          '--concurrency=2',
          '${root.path}/test/presentation/dynamic_ui/'
              'agent_workspace_ui_matrix_test.dart',
        ]);
      },
    );

    test('--run maps a failing flutter test onto the failure exit', () async {
      final processes = FakeZfaProcessManager(
        onRunSync: (_, _, _) => const ZfaProcessResult(exitCode: 1),
      );

      final (code, _, err) = await run(
        matrix(extra: ['--run']),
        processes: processes,
      );

      expect(code, ExitProtocol.failure);
      expect(err, contains('--> fix:'));
    });

    test(
      '--run maps a missing flutter executable onto the failure exit',
      () async {
        final processes = FakeZfaProcessManager(
          onRunSync: (executable, arguments, _) =>
              throw ProcessException(executable, arguments),
        );

        final (code, _, err) = await run(
          matrix(extra: ['--run']),
          processes: processes,
        );

        expect(code, ExitProtocol.failure);
        expect(err, contains('flutter test could not run'));
      },
    );

    group('a relative -C resolves against the run context', () {
      test('--run passes one absolute suite path and working directory (no double prefix)', () async {
        // A relative -C: the emitted suite and the flutter child must both
        // resolve against the same absolute base, or the path double-prefixes
        // (apps/demo/apps/demo/...).
        final rel = p.relative('${root.path}/apps/demo');
        final base = p.normalize(p.absolute(rel));
        final processes = FakeZfaProcessManager.succeeding();

        final (code, _, _) = await runWithCwd(
          matrix(extra: ['--run']),
          rel,
          processes: processes,
        );

        expect(code, ExitProtocol.success);
        final invocation = processes.invocations.single;
        final expected = p.join(
          base,
          'test/presentation/dynamic_ui/'
          'agent_workspace_ui_matrix_test.dart',
        );
        expect(invocation.arguments, ['test', '--concurrency=2', expected]);
        expect(invocation.workingDirectory, base);
      });

      test('a relative -C emits the golden directory under the run context', () async {
        final rel = p.relative('${root.path}/apps/demo');
        final base = p.normalize(p.absolute(rel));
        final out = StringBuffer();

        await testCommand().run(
          matrix(extra: ['--goldens']),
          CliRunContext(stdout: out, stderr: StringBuffer(), cwd: rel),
        );

        final emitted = File(
          p.join(
            base,
            'test/presentation/dynamic_ui/'
            'agent_workspace_ui_matrix_test.dart',
          ),
        ).readAsStringSync();
        expect(
          emitted,
          contains(p.join(base, 'test/presentation/dynamic_ui/goldens')),
          reason:
              'the golden directory must resolve under -C, not the process cwd',
        );
      });
    });

    test('rejects a malformed locale', () async {
      await expectLater(
        run(matrix(extra: ['--locales', 'en-US:sideways'])),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects a malformed viewport', () async {
      await expectLater(
        run(matrix(extra: ['--viewports', 'tablet'])),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects an unknown brightness', () async {
      await expectLater(
        run(matrix(extra: ['--brightness', 'sepia'])),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects an empty comma list', () async {
      await expectLater(
        run(matrix(extra: ['--locales', ','])),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects an unknown animations mode', () async {
      await expectLater(
        run(matrix(extra: ['--animations', 'sometimes'])),
        throwsA(isA<CliUsageException>()),
      );
    });

    for (final bad in const ['NaN', 'Infinity']) {
      test('--locales rejects a non-finite text scale ($bad)', () async {
        await expectLater(
          run(matrix(extra: ['--locales', 'en-US:$bad'])),
          throwsA(isA<CliUsageException>()),
        );
      });
    }

    test('--viewports rejects a non-finite dimension', () async {
      await expectLater(
        run(matrix(extra: ['--viewports', 'wide:NaNx100'])),
        throwsA(isA<CliUsageException>()),
      );
      await expectLater(
        run(matrix(extra: ['--viewports', 'wide:100xInfinity'])),
        throwsA(isA<CliUsageException>()),
      );
    });
  });
}
