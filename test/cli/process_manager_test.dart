import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

import '../support/fake_zfa_process_manager.dart';

import '../support/package_root.dart';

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
      // The child writes a marker relative to its own working directory, so
      // the parent observes which directory the child actually ran in without
      // the child (or the parent) reading the process working directory (#2319).
      final path = script(
        'marker.dart',
        "import 'dart:io';\n"
            'void main(List<String> args) {\n'
            "  File(args.first).writeAsStringSync('written');\n"
            '}\n',
      );
      const processes = LocalZfaProcessManager();

      await processes.run(Platform.resolvedExecutable, [
        path,
        'marker-async.txt',
      ], workingDirectory: temp.path);
      expect(
        File(p.join(temp.path, 'marker-async.txt')).existsSync(),
        isTrue,
        reason: 'the async child must run in the workingDirectory it was given',
      );

      processes.runSync(Platform.resolvedExecutable, [
        path,
        'marker-sync.txt',
      ], workingDirectory: temp.path);
      expect(
        File(p.join(temp.path, 'marker-sync.txt')).existsSync(),
        isTrue,
        reason: 'the sync child must run in the workingDirectory it was given',
      );
    });

    test('run forwards environment entries to the child', () async {
      final path = script(
        'env.dart',
        "import 'dart:io';\n"
            'void main() => '
            "stdout.writeln(Platform.environment['ZFA_SEAM_PROBE']);\n",
      );

      final result = await const LocalZfaProcessManager().run(
        Platform.resolvedExecutable,
        [path],
        environment: const {'ZFA_SEAM_PROBE': 'forwarded'},
      );

      expect(result.stdout.trim(), 'forwarded');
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
      // out the 30s sleep and blow the test timeout. On POSIX it reports the
      // negated signal number (`-15` for SIGTERM), never `-1`.
      final exitCode = await child.exitCode;
      expect(exitCode, isNot(0));
      if (!Platform.isWindows) {
        expect(exitCode, -ProcessSignal.sigterm.signalNumber);
      }
    });

    test(
      'run kills a hung child and throws TimeoutException on expiry',
      () async {
        final pidFile = File('${temp.path}/pid.txt');
        final path = script(
          'hang.dart',
          "import 'dart:io';\n"
              'void main(List<String> args) {\n'
              "  File(args.first).writeAsStringSync('\$pid');\n"
              '  sleep(const Duration(minutes: 5));\n'
              '}\n',
        );

        await expectLater(
          const LocalZfaProcessManager().run(
            Platform.resolvedExecutable,
            [path, pidFile.path],
            // A cold Dart VM start can outlast a short timeout on a loaded
            // host, and then the child never writes its pid file. A few
            // seconds leaves the start room; the ps probe still proves the
            // kill.
            timeout: const Duration(seconds: 5),
          ),
          throwsA(isA<TimeoutException>()),
        );

        expect(
          pidFile.existsSync(),
          isTrue,
          reason: 'the child started and published its pid before the kill',
        );
        final pid = int.parse(pidFile.readAsStringSync());
        final probe = await Process.run('ps', ['-p', '$pid']);
        expect(
          probe.exitCode,
          isNot(0),
          reason: 'the timed-out child must be terminated, not left running',
        );
      },
    );

    test('run escalates to SIGKILL when the child ignores SIGTERM', () async {
      final pidFile = File('${temp.path}/ignoring.txt');
      final path = script(
        'ignore_term.sh',
        'trap "" TERM\n'
            'echo \$\$ > "\$1"\n'
            'while :; do sleep 1; done\n',
      );

      // A shell child starts in milliseconds, so the short timeout races
      // nothing: the trap is installed before it can expire. A child that
      // ignores SIGTERM must not keep the timeout pending forever.
      await expectLater(
        const LocalZfaProcessManager().run('/bin/sh', [
          path,
          pidFile.path,
        ], timeout: const Duration(milliseconds: 500)),
        throwsA(isA<TimeoutException>()),
      );

      final pid = int.parse(pidFile.readAsStringSync());
      final probe = await Process.run('ps', ['-p', '$pid']);
      expect(
        probe.exitCode,
        isNot(0),
        reason: 'a child that ignored SIGTERM must still be gone',
      );
    }, skip: Platform.isWindows ? 'POSIX signal handling' : null);

    test('run decodes both paths alike, malformed bytes included', () async {
      final path = script(
        'binary.dart',
        "import 'dart:io';\n"
            'void main() {\n'
            '  stdout.add(const [0xff, 0xfe, 0x41]);\n'
            '}\n',
      );
      const processes = LocalZfaProcessManager();

      final plain = await processes.run(Platform.resolvedExecutable, [path]);
      final timed = await processes.run(Platform.resolvedExecutable, [
        path,
      ], timeout: const Duration(seconds: 30));

      expect(plain.stdout, contains('A'));
      expect(
        timed.stdout,
        plain.stdout,
        reason: 'the decoder must not depend on whether a timeout was passed',
      );
    });

    test('run closes stdin so a child reading it to EOF finishes', () async {
      // `cat` copies stdin to stdout and exits on EOF. `Process.run` used to
      // close stdin for us; a started child keeps it open, so without the
      // close the no-timeout path waits forever.
      final result = await const LocalZfaProcessManager().run('/bin/sh', [
        '-c',
        'cat; echo done',
      ]);

      expect(result.exitCode, 0);
      expect(result.stdout, contains('done'));
    }, skip: Platform.isWindows ? 'POSIX shell' : null);

    test('run returns after the child exits even when a grandchild holds the '
        'pipes open', () async {
      final pidFile = File('${temp.path}/grandchild.pid');
      addTearDown(() {
        if (!pidFile.existsSync()) return;
        Process.runSync('kill', ['-9', pidFile.readAsStringSync().trim()]);
      });
      final stopwatch = Stopwatch()..start();

      // The shell (the direct child) exits at once, but the background
      // `sleep` inherited stdout/stderr: the pipe write ends stay open, so
      // an unbounded drain waits for the grandchild, not for the child.
      final result = await const LocalZfaProcessManager().run('/bin/sh', [
        '-c',
        'sleep 15 & echo \$! > "\$1"; echo done; exit 0',
        'sh',
        pidFile.path,
      ]);
      stopwatch.stop();

      expect(result.exitCode, 0);
      expect(result.stdout, contains('done'));
      expect(
        stopwatch.elapsed,
        lessThan(const Duration(seconds: 10)),
        reason:
            'a grandchild holding the pipe must not keep run() pending '
            'after the child it started has exited',
      );
    }, skip: Platform.isWindows ? 'POSIX shell' : null);

    test(
      'run with a timeout throws promptly when a grandchild holds the pipes',
      () async {
        final pidFile = File('${temp.path}/grandchild-timeout.pid');
        addTearDown(() {
          if (!pidFile.existsSync()) return;
          Process.runSync('kill', ['-9', pidFile.readAsStringSync().trim()]);
        });
        final stopwatch = Stopwatch()..start();
        await expectLater(
          const LocalZfaProcessManager().run('/bin/sh', [
            '-c',
            'sleep 15 & echo \$! > "\$1"; sleep 15',
            'sh',
            pidFile.path,
          ], timeout: const Duration(milliseconds: 300)),
          throwsA(isA<TimeoutException>()),
        );
        stopwatch.stop();

        expect(
          stopwatch.elapsed,
          lessThan(const Duration(seconds: 10)),
          reason: 'the timeout must not wait on pipes the grandchild holds',
        );
      },
      skip: Platform.isWindows ? 'POSIX shell' : null,
    );

    test('runSync decodes malformed UTF-8 instead of throwing', () {
      final path = script(
        'binary_sync.dart',
        "import 'dart:io';\n"
            'void main() {\n'
            '  stdout.add(const [0xff, 0xfe, 0x41]);\n'
            '}\n',
      );

      final result = const LocalZfaProcessManager().runSync(
        Platform.resolvedExecutable,
        [path],
      );

      // The host's system encoding is not the contract: malformed bytes are
      // replaced, never thrown, exactly as on the asynchronous path.
      expect(result.stdout, contains('A'));
      expect(result.stdout, contains('\uFFFD'));
    });

    test('run with an explicit null timeout behaves like no timeout', () async {
      final path = script(
        'ok.dart',
        "import 'dart:io';\n"
            'void main() {\n'
            "  stdout.writeln('ok');\n"
            '}\n',
      );

      final result = await const LocalZfaProcessManager().run(
        Platform.resolvedExecutable,
        [path],
        timeout: null,
      );

      expect(result.exitCode, 0);
      expect(result.stdout, contains('ok'));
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

    test('canRun refuses a file that exists but is not executable', () {
      final plain = File(p.join(temp.path, 'not-executable'))
        ..writeAsStringSync('');

      expect(
        const LocalZfaProcessManager().canRun(plain.path),
        isFalse,
        reason:
            'existence is not startability: a caller that trusted this '
            'would get the ProcessException it was told it could avoid',
      );
    });

    test(
      'canRun resolves a relative path with a separator against the cwd',
      () async {
        final nested = Directory(p.join(temp.path, 'nested'))..createSync();
        final tool = File(p.join(nested.path, 'zfa-tool'))
          ..writeAsStringSync('#!/bin/sh\n');
        Process.runSync('chmod', ['+x', tool.path]);

        // Drive canRun from a child whose workingDirectory is explicit, so no
        // global process CWD is mutated (which would race parallel
        // tests). The probe resolves the relative paths against that cwd
        // (#2319).
        final probe = script(
          'can_run_relative_probe.dart',
          "import 'package:zuraffa_codegen/src/cli/process_manager.dart';\n"
              'void main() {\n'
              '  const processes = LocalZfaProcessManager();\n'
              "  print('found=' + processes.canRun('nested/zfa-tool').toString());\n"
              "  print('missing=' + processes.canRun('nested/missing-tool').toString());\n"
              '}\n',
        );

        final result = await const LocalZfaProcessManager().run(
          Platform.resolvedExecutable,
          [
            '--packages=${packageRoot().path}/.dart_tool/package_config.json',
            probe,
          ],
          workingDirectory: temp.path,
        );

        expect(result.stdout, contains('found=true'));
        expect(result.stdout, contains('missing=false'));
      },
    );

    test('canRun decides PATH lookups by startability, not existence', () async {
      // A bare name is resolved against the *process's* `PATH`, so the lookup
      // is driven from a child with a controlled environment: a
      // non-executable `zfa-probe` shadow must not answer runnable, and an
      // empty PATH entry must mean the current directory.
      final bin = Directory(p.join(temp.path, 'bin'))..createSync();
      final cwd = Directory(p.join(temp.path, 'cwd'))..createSync();
      File(p.join(bin.path, 'zfa-probe')).writeAsStringSync('#!/bin/sh\n');
      final inCwd = File(p.join(cwd.path, 'zfa-cwd-probe'))
        ..writeAsStringSync('#!/bin/sh\n');
      Process.runSync('chmod', ['+x', inCwd.path]);

      final probe = script(
        'can_run_probe.dart',
        "import 'package:zuraffa_codegen/src/cli/process_manager.dart';\n"
            'void main() {\n'
            '  const processes = LocalZfaProcessManager();\n'
            "  print('shadow=' + processes.canRun('zfa-probe').toString());\n"
            "  print('cwd=' + processes.canRun('zfa-cwd-probe').toString());\n"
            '}\n',
      );

      final result = await const LocalZfaProcessManager().run(
        Platform.resolvedExecutable,
        [
          '--packages=${packageRoot().path}/.dart_tool/'
              'package_config.json',
          probe,
        ],
        workingDirectory: cwd.path,
        environment: {'PATH': '${bin.path}::/usr/bin:/bin'},
      );

      expect(result.stdout, contains('shadow=false'));
      expect(result.stdout, contains('cwd=true'));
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

    test('records the environment and shell flags it was handed', () async {
      final fake = FakeZfaProcessManager.succeeding();

      await fake.run(
        'dart',
        ['pub', 'get'],
        runInShell: true,
        environment: const {'PUB_CACHE': '/cache'},
        timeout: const Duration(seconds: 3),
      );

      final call = fake.invocations.single;
      expect(call.environment, {'PUB_CACHE': '/cache'});
      expect(call.runInShell, isTrue);
      expect(call.includeParentEnvironment, isTrue);
      expect(call.timeout, const Duration(seconds: 3));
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
