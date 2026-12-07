import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

import '../support/fake_zfa_process_manager.dart';

/// The seam that every subprocess in this package now runs through
/// (zuraffa_codegen#159).
///
/// Two halves, on purpose: [LocalZfaProcessManager] is driven against REAL
/// child processes — the positive control that keeps the port honest, because a
/// fake manager must never become the only path anything is tested on — and
/// [FakeZfaProcessManager] is asserted to answer what a script says it answers.
void main() {
  group('LocalZfaProcessManager (real subprocesses)', () {
    late Directory temp;

    setUp(() => temp = Directory.systemTemp.createTempSync('zfa_processes_'));
    tearDown(() => temp.deleteSync(recursive: true));

    /// Writes a runnable Dart [source] into [temp] and returns its path.
    String script(String name, String source) {
      final file = File('${temp.path}/$name')..writeAsStringSync(source);
      return file.path;
    }

    test(
      'run captures the exit code, stdout and stderr of a real child',
      () async {
        final path = script(
          'reporter.dart',
          "import 'dart:io';\n"
              'void main() {\n'
              "  stdout.writeln('hello');\n"
              "  stderr.writeln('oops');\n"
              '  exit(3);\n'
              '}\n',
        );

        final result = await const LocalZfaProcessManager().run(
          Platform.resolvedExecutable,
          [path],
        );

        expect(result.exitCode, 3);
        expect(result.stdout, contains('hello'));
        expect(result.stderr, contains('oops'));
      },
    );

    test('run and runSync honour workingDirectory', () async {
      final path = script(
        'cwd.dart',
        "import 'dart:io';\n"
            'void main() {\n'
            '  stdout.writeln(Directory.current.path);\n'
            '}\n',
      );
      const processes = LocalZfaProcessManager();

      final async = await processes.run(Platform.resolvedExecutable, [
        path,
      ], workingDirectory: temp.path);
      final sync = processes.runSync(Platform.resolvedExecutable, [
        path,
      ], workingDirectory: temp.path);

      final expected = Directory(temp.path).resolveSymbolicLinksSync();
      expect(async.stdout.trim(), expected);
      expect(sync.stdout.trim(), expected);
    });

    test('runSync blocks and reports a non-zero exit', () {
      final path = script(
        'fail.dart',
        'import \'dart:io\';\n'
            'void main() => exit(5);\n',
      );

      final result = const LocalZfaProcessManager().runSync(
        Platform.resolvedExecutable,
        [path],
      );

      expect(result.exitCode, 5);
    });

    test('start hands back a live child that answers on stdin', () async {
      final path = script(
        'echo.dart',
        "import 'dart:convert';\n"
            "import 'dart:io';\n"
            'Future<void> main() async {\n'
            '  final line = await stdin\n'
            '      .transform(utf8.decoder)\n'
            '      .transform(const LineSplitter())\n'
            '      .first;\n'
            "  stdout.writeln('echo:\$line');\n"
            '}\n',
      );

      final child = await const LocalZfaProcessManager().start(
        Platform.resolvedExecutable,
        [path],
      );
      final firstLine = child.stdout
          .transform(const SystemEncoding().decoder)
          .transform(const LineSplitter())
          .first;

      expect(child.pid, greaterThan(0));
      await child.writeLine('ping');
      await child.closeStdin();

      expect(await firstLine, 'echo:ping');
      expect(await child.exitCode, 0);
    });

    test('kill reaps the child pid', () async {
      final path = script(
        'sleep.dart',
        "import 'dart:io';\n"
            'void main() {\n'
            '  sleep(const Duration(seconds: 30));\n'
            '}\n',
      );

      final child = await const LocalZfaProcessManager().start(
        Platform.resolvedExecutable,
        [path],
      );
      child.kill();

      // A signalled child settles non-zero; without the kill this would wait
      // out the 30s sleep and blow the test timeout.
      expect(await child.exitCode, isNot(0));
    });

    test('canRun resolves a bare name on PATH and refuses an absent one', () {
      const processes = LocalZfaProcessManager();

      expect(processes.canRun(Platform.resolvedExecutable), isTrue);
      expect(
        processes.canRun('zfa-definitely-not-installed-xyz'),
        isFalse,
        reason: 'a name absent from PATH must not be reported runnable',
      );
      expect(
        processes.canRun('${temp.path}/no-such-binary'),
        isFalse,
        reason: 'a path with a separator is decided by existence, not PATH',
      );
    });
  });

  group('FakeZfaProcessManager', () {
    test('answers what the script says and records every call', () async {
      final fake = FakeZfaProcessManager(
        onRun: (executable, arguments, workingDirectory) async =>
            ZfaProcessResult(
              exitCode: arguments.contains('fail') ? 1 : 0,
              stdout: 'ran $executable ${arguments.join(' ')}',
            ),
      );

      final ok = await fake.run('dart', ['pub', 'get'], workingDirectory: '/w');
      final bad = await fake.run('dart', ['fail']);

      expect(ok.exitCode, 0);
      expect(ok.stdout, 'ran dart pub get');
      expect(bad.exitCode, 1);
      expect(fake.commands, [
        ['dart', 'pub', 'get'],
        ['dart', 'fail'],
      ]);
      expect(fake.invocations.first.workingDirectory, '/w');
    });

    test('succeeding answers zero for everything it is asked', () async {
      final fake = FakeZfaProcessManager.succeeding();

      expect((await fake.run('dart', ['analyze'])).exitCode, 0);
      expect(fake.runSync('dart', ['test']).exitCode, 0);
      expect(fake.canRun('anything'), isTrue);
      expect(fake.commands, hasLength(2));
    });

    test('runSync refuses an asynchronous script', () {
      final fake = FakeZfaProcessManager(
        onRunSync: (_, _, _) =>
            Future.value(const ZfaProcessResult(exitCode: 0)),
      );

      expect(
        () => fake.runSync('dart', ['test']),
        throwsA(isA<StateError>()),
        reason: 'a sync seam cannot await; the fake must say so, not hang',
      );
    });

    test('start without a script is a stated error', () {
      final fake = FakeZfaProcessManager.succeeding();

      expect(() => fake.start('plugin', const []), throwsA(isA<StateError>()));
    });

    test('canRun can name the binaries it pretends to have', () {
      final fake = FakeZfaProcessManager(
        runnable: const {'flutter': true, 'dart': false},
      );

      expect(fake.canRun('flutter'), isTrue);
      expect(fake.canRun('dart'), isFalse);
      expect(fake.canRun('anything-else'), isTrue);
    });
  });
}
