import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/cli/zfa_executable.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

import '../support/fake_zfa_process_manager.dart';
import '../support/file_matchers.dart';

/// A fake that answers BOTH `start` and `run` so a test exercises the compile
/// whether [ZfaExecutable._compileCached] spawns a live child or runs it to
/// completion — the seam has two shapes and the code must not depend on which.
///
/// Both paths "succeed" by writing the `dart build cli` bundle
/// (`<output>/bundle/bin/<target stem>`) with [bytes], and record the argv
/// via [onArgv]. The `run` path mirrors the documented seam contract for
/// timeouts (see [hangingCompiler]).
FakeZfaProcessManager argvCompiler({
  String bytes = 'binary',
  int exitCode = 0,
  bool writeArtifact = true,
  void Function()? onCall,
  void Function(List<String> argv)? onArgv,
}) {
  List<String> argvOf(String executable, List<String> arguments) => [
    executable,
    ...arguments,
  ];

  void recordAndWrite(String executable, List<String> arguments) {
    onCall?.call();
    onArgv?.call(argvOf(executable, arguments));
    if (!writeArtifact) return;
    final argv = argvOf(executable, arguments);
    final outputIndex = argv.indexOf('--output');
    final targetIndex = argv.indexOf('--target');
    if (outputIndex >= 0 && outputIndex + 1 < argv.length) {
      final stem = targetIndex >= 0 && targetIndex + 1 < argv.length
          ? p.basenameWithoutExtension(argv[targetIndex + 1])
          : 'zfa';
      final artifact = File(
        p.join(argv[outputIndex + 1], 'bundle', 'bin', stem),
      );
      artifact.parent.createSync(recursive: true);
      artifact.writeAsStringSync(bytes);
    }
  }

  return FakeZfaProcessManager(
    onStart: (executable, arguments, workingDirectory) {
      recordAndWrite(executable, arguments);
      return scriptedProcess(
        exitCode: exitCode,
        stderr: exitCode == 0 ? '' : 'compile failed',
      );
    },
    onRun: (executable, arguments, workingDirectory) async {
      recordAndWrite(executable, arguments);
      return ZfaProcessResult(exitCode: exitCode);
    },
  );
}

/// A compile child that is a REAL process trapping SIGTERM (only SIGKILL
/// ends it). The fake answers both seam shapes (`start` and `run`) with that
/// one child; `run` enforces the budget with the documented
/// SIGTERM→SIGKILL escalation and throws [TimeoutException]. The test asserts
/// the child was reaped — the unfixed `start` path only SIGTERMs it and
/// orphaned it, which is the defect.
class HogManager implements ZfaProcessManager {
  HogManager();

  Future<Process>? _childFuture;
  Future<Process> get child =>
      _childFuture ??= Process.start('sh', ['-c', 'trap "" TERM; sleep 30']);

  @override
  Future<ZfaProcessResult> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    Duration? timeout,
  }) async {
    final process = await child;
    try {
      final exitCode = await process.exitCode.timeout(
        timeout ?? const Duration(minutes: 5),
      );
      return ZfaProcessResult(exitCode: exitCode);
    } on TimeoutException {
      process.kill(); // SIGTERM — ignored by the trap
      try {
        await process.exitCode.timeout(const Duration(seconds: 2));
      } on TimeoutException {
        process.kill(ProcessSignal.sigkill); // escalate
        await process.exitCode;
      }
      throw TimeoutException('compile did not exit within budget');
    }
  }

  @override
  Future<ZfaProcess> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) async {
    final process = await child;
    return ZfaProcess(
      pid: process.pid,
      stdout: process.stdout,
      stderr: process.stderr,
      exitCode: process.exitCode,
      writeLine: (_) async {},
      closeStdin: () async {},
      kill: () =>
          process.kill(), // SIGTERM — ignored; the compile must escalate
    );
  }

  @override
  ZfaProcessResult runSync(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) => throw StateError('HogManager.runSync is not used by the compile path');

  @override
  bool canRun(String executable) => true;
}

/// A compile child that never exits on its own. `run` enforces the budget,
/// kills the child (firing [onKill]) and throws [TimeoutException] —
/// mirroring the seam's documented timeout contract; `start` hands back a
/// never-exiting scripted process so the test works on either seam shape.
class HangBudgetManager implements ZfaProcessManager {
  HangBudgetManager(this.onKill);

  final void Function() onKill;
  bool killed = false;

  @override
  Future<ZfaProcessResult> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    Duration? timeout,
  }) async {
    final child = await Process.start('sh', ['-c', 'sleep 30']);
    try {
      final exitCode = await child.exitCode.timeout(
        timeout ?? const Duration(minutes: 5),
      );
      return ZfaProcessResult(exitCode: exitCode);
    } on TimeoutException {
      child.kill(); // SIGTERM — this child dies
      await child.exitCode;
      killed = true;
      onKill();
      throw TimeoutException('compile did not exit within budget');
    }
  }

  @override
  Future<ZfaProcess> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) async {
    return scriptedProcess(
      neverExits: true,
      onKill: () {
        killed = true;
        onKill();
      },
    );
  }

  @override
  ZfaProcessResult runSync(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) => throw StateError(
    'HangBudgetManager.runSync is not used by the compile path',
  );

  @override
  bool canRun(String executable) => true;
}

/// A live child whose exit code only settles when scripted, or when [kill]
/// ends it, so a timeout test can prove the child was actually terminated.
ZfaProcess scriptedProcess({
  int exitCode = 0,
  String stdout = '',
  String stderr = '',
  bool neverExits = false,
  void Function()? onKill,
}) {
  final exit = Completer<int>();
  if (!neverExits) exit.complete(exitCode);
  return ZfaProcess(
    pid: 4242,
    stdout: Stream.value(utf8.encode(stdout)),
    stderr: Stream.value(utf8.encode(stderr)),
    exitCode: exit.future,
    writeLine: (_) async {},
    closeStdin: () async {},
    kill: () {
      onKill?.call();
      if (!exit.isCompleted) exit.complete(-15);
    },
  );
}

void main() {
  group('ZfaExecutable.isDartScript', () {
    test('is true only for .dart paths', () {
      expect(ZfaExecutable.isDartScript('bin/zfa.dart'), isTrue);
      expect(ZfaExecutable.isDartScript('bin/zfa_exe'), isFalse);
    });
  });

  group('ZfaExecutable.commandFor', () {
    test('passes a compiled entrypoint through unchanged', () {
      expect(ZfaExecutable.commandFor('/tmp/zfa_exe', ['make', 'Product']), [
        '/tmp/zfa_exe',
        'make',
        'Product',
      ]);
    });

    test('refuses a source entrypoint without the escape hatch', () {
      expect(
        () => ZfaExecutable.commandFor(
          'bin/zfa.dart',
          const [],
          environment: const {},
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('allows the VM prefix under ZFA_ALLOW_JIT=1', () {
      expect(
        ZfaExecutable.commandFor(
          'bin/zfa.dart',
          const ['help'],
          environment: const {kZfaAllowJitEnv: '1'},
        ),
        ['dart', 'bin/zfa.dart', 'help'],
      );
    });

    test('a non-1 escape-hatch value keeps the policy', () {
      expect(
        () => ZfaExecutable.commandFor(
          'bin/zfa.dart',
          const [],
          environment: const {kZfaAllowJitEnv: 'true'},
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('ZfaExecutable.sourceRootOf', () {
    late Directory root;

    setUp(() => root = Directory.systemTemp.createTempSync('source-root-'));
    tearDown(() => root.deleteSync(recursive: true));

    test('a canonical bin/zfa.dart resolves to the package root', () {
      final repo = Directory('${root.path}/pkg')..createSync();
      Directory('${repo.path}/bin').createSync();
      File('${repo.path}/pubspec.yaml').writeAsStringSync('name: zuraffa\n');
      File('${repo.path}/bin/zfa.dart').writeAsStringSync('void main() {}');

      expect(
        ZfaExecutable.sourceRootOf('${repo.path}/bin/zfa.dart'),
        repo.path,
      );
    });

    test('bin/zuraffa.dart is canonical too', () {
      final repo = Directory('${root.path}/pkg')..createSync();
      Directory('${repo.path}/bin').createSync();
      File('${repo.path}/pubspec.yaml').writeAsStringSync('name: zuraffa\n');
      File('${repo.path}/bin/zuraffa.dart').writeAsStringSync('void main() {}');

      expect(
        ZfaExecutable.sourceRootOf('${repo.path}/bin/zuraffa.dart'),
        repo.path,
      );
    });

    test('another .dart candidate resolves to the nearest package root', () {
      final repo = Directory('${root.path}/pkg')..createSync();
      File('${repo.path}/pubspec.yaml').writeAsStringSync('name: other\n');
      Directory('${repo.path}/tool').createSync();
      File('${repo.path}/tool/custom.dart').writeAsStringSync('void main() {}');

      expect(
        ZfaExecutable.sourceRootOf('${repo.path}/tool/custom.dart'),
        repo.path,
      );
    });

    test('a standalone script resolves to no root', () {
      final dir = Directory('${root.path}/standalone')..createSync();
      File('${dir.path}/script.dart').writeAsStringSync('void main() {}');

      expect(ZfaExecutable.sourceRootOf('${dir.path}/script.dart'), isNull);
    });
  });

  group('ZfaExecutable.ensureCompiled', () {
    late Directory root;

    setUp(() => root = Directory.systemTemp.createTempSync('zfa-exe-'));
    tearDown(() => root.deleteSync(recursive: true));

    test(
      'returns a compiled path unchanged without touching the cache',
      () async {
        final compiled = '${root.path}/zfa_exe';
        final processes = argvCompiler();
        expect(
          await ZfaExecutable.ensureCompiled(
            compiled,
            processManager: processes,
            environment: const {},
          ),
          compiled,
        );
        expect(Directory('${root.path}/.dart_tool'), isNot(isDirectory));
      },
    );

    test('returns a .dart candidate unchanged under the JIT hatch', () async {
      File('${root.path}/bin.dart').writeAsStringSync('void main() {}');
      expect(
        await ZfaExecutable.ensureCompiled(
          '${root.path}/bin.dart',
          environment: const {kZfaAllowJitEnv: '1'},
        ),
        '${root.path}/bin.dart',
      );
    });

    test('compiles a source entrypoint into the shared cache once', () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
      Directory('${root.path}/bin').createSync();
      File('${root.path}/bin/zfa.dart').writeAsStringSync('void main() {}');
      var compiles = 0;

      final first = await ZfaExecutable.ensureCompiled(
        '${root.path}/bin/zfa.dart',
        sourceRoot: root.path,
        processManager: argvCompiler(onCall: () => compiles++),
        environment: const {},
      );

      expect(first, '${root.path}/.dart_tool/zfa_cli_bin/zfa_exe/bin/zfa');
      expect(File(first), isFile);
      expect(compiles, 1);

      final second = await ZfaExecutable.ensureCompiled(
        '${root.path}/bin/zfa.dart',
        sourceRoot: root.path,
        processManager: argvCompiler(onCall: () => compiles++),
        environment: const {},
      );

      expect(second, first);
      expect(compiles, 1, reason: 'a fresh artifact must not recompile');
    });

    test('recompiles when the source is newer than the artifact', () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
      Directory('${root.path}/bin').createSync();
      final entry = File('${root.path}/bin/zfa.dart')
        ..writeAsStringSync('void main() {}');
      var compiles = 0;

      await ZfaExecutable.ensureCompiled(
        entry.path,
        sourceRoot: root.path,
        processManager: argvCompiler(onCall: () => compiles++),
        environment: const {},
      );

      entry.writeAsStringSync('void main() { print(1); }');
      entry.setLastModifiedSync(DateTime.now().add(const Duration(seconds: 5)));

      await ZfaExecutable.ensureCompiled(
        entry.path,
        sourceRoot: root.path,
        processManager: argvCompiler(onCall: () => compiles++),
        environment: const {},
      );

      expect(compiles, 2);
    });

    test('gives each non-canonical entrypoint its own cache slot', () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
      Directory('${root.path}/tool').createSync();
      final a = File('${root.path}/tool/a.dart')
        ..writeAsStringSync('void main() {}');
      final b = File('${root.path}/tool/b.dart')
        ..writeAsStringSync('void main() {}');

      final first = await ZfaExecutable.ensureCompiled(
        a.path,
        sourceRoot: root.path,
        processManager: argvCompiler(),
        environment: const {},
      );
      final second = await ZfaExecutable.ensureCompiled(
        b.path,
        sourceRoot: root.path,
        processManager: argvCompiler(),
        environment: const {},
      );

      expect(first, isNot(second));
    });

    test('throws ZfaCompilationException when the compiler fails', () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
      Directory('${root.path}/bin').createSync();
      File('${root.path}/bin/zfa.dart').writeAsStringSync('void main() {}');

      expect(
        () => ZfaExecutable.ensureCompiled(
          '${root.path}/bin/zfa.dart',
          sourceRoot: root.path,
          processManager: argvCompiler(exitCode: 2),
          environment: const {},
        ),
        throwsA(
          isA<ZfaCompilationException>()
              .having((e) => e.exitCode, 'exitCode', 2)
              .having((e) => e.command, 'command', contains('dart build cli')),
        ),
      );
    });

    test(
      'throws when the compiler claims success but writes nothing',
      () async {
        File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
        Directory('${root.path}/bin').createSync();
        File('${root.path}/bin/zfa.dart').writeAsStringSync('void main() {}');

        expect(
          () => ZfaExecutable.ensureCompiled(
            '${root.path}/bin/zfa.dart',
            sourceRoot: root.path,
            processManager: argvCompiler(writeArtifact: false),
            environment: const {},
          ),
          throwsA(
            isA<ZfaCompilationException>().having(
              (e) => e.reason,
              'reason',
              contains('wrote no artifact'),
            ),
          ),
        );
      },
    );

    test('a timeout throws and leaves no partial artifact', () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
      Directory('${root.path}/bin').createSync();
      File('${root.path}/bin/zfa.dart').writeAsStringSync('void main() {}');

      // A child that never exits on its own: the compile budget must end it,
      // and the child must be KILLED, not merely abandoned.
      var killed = false;
      final failing = ZfaExecutable.ensureCompiled(
        '${root.path}/bin/zfa.dart',
        sourceRoot: root.path,
        processManager: HangBudgetManager(() => killed = true),
        environment: const {},
        compileTimeout: const Duration(milliseconds: 100),
      );

      await expectLater(
        failing,
        throwsA(
          isA<ZfaCompilationException>()
              .having((e) => e.reason, 'reason', contains('budget'))
              .having((e) => e.exitCode, 'exitCode', -1),
        ),
      );
      expect(killed, isTrue, reason: 'the timed-out compiler must be killed');
      expect(
        File('${root.path}/.dart_tool/zfa_cli_bin/zfa_exe/bin/zfa'),
        isNot(isFile),
      );
      expect(
        Directory('${root.path}/.dart_tool/zfa_cli_bin/zfa_exe.tmp'),
        isNot(isDirectory),
        reason: 'a timed-out build must clean its partial bundle',
      );
    });

    test(
      'the compile argv hands the compiler a --target and temp --output',
      () async {
        File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
        Directory('${root.path}/bin').createSync();
        final entry = File('${root.path}/bin/zfa.dart')
          ..writeAsStringSync('void main() {}');
        late List<String> seen;

        await ZfaExecutable.ensureCompiled(
          entry.path,
          sourceRoot: root.path,
          processManager: argvCompiler(onArgv: (argv) => seen = argv),
          environment: const {},
        );

        expect(seen.take(3), ['dart', 'build', 'cli']);
        expect(seen, contains('--target'));
        expect(seen, contains(entry.path));
        expect(seen, contains('--output'));
        expect(seen.last, endsWith('zfa_exe.tmp'));
      },
    );

    test('a relative candidate and sourceRoot are canonicalized on the compile argv', () async {
      final root = Directory.systemTemp.createTempSync('zcg-rel-');
      addTearDown(() {
        if (root.existsSync()) root.deleteSync(recursive: true);
      });
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
      Directory('${root.path}/bin').createSync();
      File('${root.path}/bin/zfa.dart').writeAsStringSync('void main() {}');

      // Relative to the process cwd: the unfixed code passed them straight
      // to the compiler with a relative workingDirectory, double-prefixing
      // them (bin/zfa.dart under <root>/bin/...).
      final relRoot = p.relative(root.path);
      final relCandidate = p.join(relRoot, 'bin/zfa.dart');
      late List<String> argv;
      late String? workingDirectory;

      // Dual fake: answers both `start` (the unfixed path) and `run` (the
      // fixed path) so this test is red before the fix and green after,
      // capturing the argv and working directory the compile is handed.
      FakeZfaProcessManager capturingCompiler() {
        void recordAndWrite(
          String executable,
          List<String> arguments,
          String? wd,
        ) {
          argv = [executable, ...arguments];
          workingDirectory = wd;
          final outputIndex = argv.indexOf('--output');
          final targetIndex = argv.indexOf('--target');
          final stem = p.basenameWithoutExtension(argv[targetIndex + 1]);
          File(p.join(argv[outputIndex + 1], 'bundle', 'bin', stem))
            ..parent.createSync(recursive: true)
            ..writeAsStringSync('binary');
        }

        return FakeZfaProcessManager(
          onStart: (executable, arguments, wd) {
            recordAndWrite(executable, arguments, wd);
            return scriptedProcess(exitCode: 0);
          },
          onRun: (executable, arguments, wd) async {
            recordAndWrite(executable, arguments, wd);
            return const ZfaProcessResult(exitCode: 0);
          },
        );
      }

      await ZfaExecutable.ensureCompiled(
        relCandidate,
        sourceRoot: relRoot,
        processManager: capturingCompiler(),
        environment: const {},
      );

      final target = argv[argv.indexOf('--target') + 1];
      final output = argv[argv.indexOf('--output') + 1];
      expect(p.isAbsolute(target), isTrue, reason: '--target must be absolute');
      expect(p.isAbsolute(output), isTrue, reason: '--output must be absolute');
      expect(
        workingDirectory,
        isNotNull,
        reason: 'the compile must carry a working directory',
      );
      expect(p.isAbsolute(workingDirectory!), isTrue);
      expect(target, p.normalize(p.absolute(relCandidate)));
      expect(
        output,
        startsWith(
          p.normalize(p.absolute(p.join(relRoot, '.dart_tool/zfa_cli_bin'))),
        ),
      );
      expect(output, endsWith('zfa_exe.tmp'));
    });

    test(
      'a compile timeout on a child that ignores SIGTERM escalates to SIGKILL',
      () async {
        final root = Directory.systemTemp.createTempSync('zcg-sigkill-');
        addTearDown(() {
          if (root.existsSync()) root.deleteSync(recursive: true);
        });
        File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
        Directory('${root.path}/bin').createSync();
        File('${root.path}/bin/zfa.dart').writeAsStringSync('void main() {}');

        // A real child that traps SIGTERM: only SIGKILL can end it. The fake
        // answers both seam shapes with that child and `run` enforces the
        // budget with the documented escalation.
        final manager = HogManager();
        addTearDown(() async {
          try {
            (await manager.child).kill(ProcessSignal.sigkill);
          } on ProcessException {
            // Already reaped.
          }
        });

        await expectLater(
          ZfaExecutable.ensureCompiled(
            '${root.path}/bin/zfa.dart',
            sourceRoot: root.path,
            processManager: manager,
            environment: const {},
            compileTimeout: const Duration(milliseconds: 300),
          ),
          throwsA(
            isA<ZfaCompilationException>().having(
              (e) => e.reason,
              'reason',
              contains('budget'),
            ),
          ),
        );

        // SIGTERM was ignored, so the child only exits if SIGKILL was sent
        // and reaped it; the unfixed start-based path left it running and this
        // times out.
        await (await manager.child).exitCode.timeout(
          const Duration(seconds: 15),
        );
      },
    );

    test(
      'recompiles when a file under bin/ or hook/ is newer than the artifact',
      () async {
        File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
        Directory('${root.path}/bin').createSync();
        Directory('${root.path}/hook').createSync();
        File('${root.path}/bin/zfa.dart').writeAsStringSync('void main() {}');
        File('${root.path}/bin/helper.dart')
            .writeAsStringSync('void helper() {}');
        File('${root.path}/hook/build.dart').writeAsStringSync('void run() {}');
        var compiles = 0;

        await ZfaExecutable.ensureCompiled(
          '${root.path}/bin/zfa.dart',
          sourceRoot: root.path,
          processManager: argvCompiler(onCall: () => compiles++),
          environment: const {},
        );
        expect(compiles, 1);

        // Issue #2088: _isStale skipped sibling files in bin/ and hook/.
        File('${root.path}/bin/helper.dart')
          ..writeAsStringSync('void helper() {}')
          ..setLastModifiedSync(DateTime.now().add(const Duration(seconds: 5)));
        File('${root.path}/hook/build.dart')
          ..writeAsStringSync('void run() {}')
          ..setLastModifiedSync(DateTime.now().add(const Duration(seconds: 5)));

        await ZfaExecutable.ensureCompiled(
          '${root.path}/bin/zfa.dart',
          sourceRoot: root.path,
          processManager: argvCompiler(onCall: () => compiles++),
          environment: const {},
        );

        expect(
          compiles,
          2,
          reason: 'a bin/ or hook/ change must invalidate the bundle',
        );
      },
    );

    /// A fake compiler that redirects the attempt directory onto another
    /// filesystem ([otherDir]) before writing the bundle, so the final
    /// bundle->slot rename crosses devices (EXDEV) while the slot->.old rename
    /// stays on-device and succeeds. No timing involved: the cross-device
    /// rename cannot succeed by construction.
    FakeZfaProcessManager argvCompilerCrossDevice({
      String bytes = 'new',
      required String otherDir,
    }) {
      var redirected = false;
      void redirectAndWrite(List<String> argv) {
        final outputIndex = argv.indexOf('--output');
        final targetIndex = argv.indexOf('--target');
        final tmpDir = argv[outputIndex + 1];
        final attemptDir = p.dirname(tmpDir);
        final stem = p.basenameWithoutExtension(argv[targetIndex + 1]);
        if (!redirected) {
          redirected = true;
          // The attempt tree does not exist yet; the code only creates the
          // cache dir. Symlink it onto the other filesystem so everything
          // under it (the bundle) lives there.
          Link(attemptDir).createSync(otherDir);
        }
        final artifact = File(p.join(tmpDir, 'bundle', 'bin', stem));
        artifact.parent.createSync(recursive: true);
        artifact.writeAsStringSync(bytes);
      }

      // Dual: answers both `start` (unfixed) and `run` (fixed) so this test
      // stays green across the seam-shape change.
      return FakeZfaProcessManager(
        onStart: (executable, arguments, workingDirectory) {
          redirectAndWrite([executable, ...arguments]);
          return scriptedProcess(exitCode: 0);
        },
        onRun: (executable, arguments, workingDirectory) async {
          redirectAndWrite([executable, ...arguments]);
          return const ZfaProcessResult(exitCode: 0);
        },
      );
    }

    /// A directory on a filesystem other than [anchor]'s, or null when every
    /// candidate shares it (the caller skips: no EXDEV to provoke on this
    /// host).
    String? crossDeviceDir(String anchor) {
      final candidates = <String>[
        '/dev/shm',
        '/tmp',
        '/var/tmp',
        Directory.systemTemp.path,
      ];
      for (final base in candidates) {
        final Directory dir;
        final Directory probe;
        final Directory src;
        try {
          dir = Directory(
            '$base/issue-2088-d83fc329-919f-48b4-aeca-b999f4cfb734-xdev'
            '-${pid}_${DateTime.now().microsecondsSinceEpoch}',
          )..createSync(recursive: true);
          probe = Directory('${dir.path}/probe')..createSync();
          File('${probe.path}/f').writeAsStringSync('x');
          src = Directory('$anchor/issue-2088-xdev-probe-src')..createSync();
          File('${src.path}/f').writeAsStringSync('x');
        } on FileSystemException {
          // This candidate cannot be created on this host (for example
          // /dev/shm on macOS); try the next base.
          continue;
        }
        try {
          src.renameSync('${dir.path}/probe-moved');
          // Same filesystem — not usable. Clean up and try the next base.
          dir.deleteSync(recursive: true);
        } on FileSystemException {
          return dir.path;
        }
      }
      return null;
    }

    test('restores the previous bundle when the slot swap fails', () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: pkg\n');
      Directory('${root.path}/bin').createSync();
      final entry = File('${root.path}/bin/zfa.dart')
        ..writeAsStringSync('void main() {}');

      // 1. A first bundle lands on the slot.
      await ZfaExecutable.ensureCompiled(
        entry.path,
        sourceRoot: root.path,
        processManager: argvCompiler(bytes: 'old'),
        environment: const {},
      );
      final slot = File('${root.path}/.dart_tool/zfa_cli_bin/zfa_exe/bin/zfa');
      expect(slot.readAsStringSync(), 'old');

      // 2. The attempt tree must be on a genuinely cross-device filesystem,
      //    otherwise the second rename would succeed and there is no swap
      //    failure to restore from.
      final otherDir = crossDeviceDir(root.path);
      if (otherDir == null) {
        markTestSkipped(
          'no second filesystem available for the cross-device swap',
        );
        return;
      }

      // 3. Rebuild; the fake puts the attempt tree on the other filesystem,
      //    so the final rename fails with EXDEV after the old slot moved.
      File('${root.path}/bin/zfa.dart')
        ..writeAsStringSync('void main() { print(2); }')
        ..setLastModifiedSync(DateTime.now().add(const Duration(seconds: 5)));

      await expectLater(
        ZfaExecutable.ensureCompiled(
          entry.path,
          sourceRoot: root.path,
          processManager: argvCompilerCrossDevice(
            bytes: 'new',
            otherDir: otherDir,
          ),
          environment: const {},
        ),
        throwsA(isA<FileSystemException>()),
      );

      // 4. The previous bundle must be back at the slot (issue #2088: a
      //    failed swap used to leave slotDir missing with the old bundle
      //    stranded in .old_<id>).
      expect(slot.readAsStringSync(), 'old');
    });
  });
}
