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

/// A fake compiler that "succeeds" by writing [bytes] into the output the
/// command was given: the `bundle/bin/<name>` executable (plus a sibling
/// `bundle/lib/libsqlite3.dylib`) for `dart build cli`, or the `--output`
/// file for `dart compile exe`, so the cache/rename path can run without a
/// real compiler.
///
/// The handler rebuilds the argv the manager splits (`[executable, …args]`),
/// because that is what these tests assert on.
FakeZfaProcessManager argvCompiler({
  String bytes = 'binary',
  int exitCode = 0,
  bool writeArtifact = true,
  void Function()? onCall,
  void Function(List<String> argv)? onArgv,
}) => FakeZfaProcessManager(
  onStart: (executable, arguments, workingDirectory) {
    final argv = [executable, ...arguments];
    onCall?.call();
    onArgv?.call(argv);
    if (writeArtifact) {
      if (argv.length >= 3 && argv[1] == 'build' && argv[2] == 'cli') {
        final target = _flagValue(argv, '-t') ?? _flagValue(argv, '--target');
        final output = _flagValue(argv, '-o') ?? _flagValue(argv, '--output');
        if (target != null && output != null) {
          final stem = p.basenameWithoutExtension(target);
          File('$output/bundle/bin/$stem')
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(bytes);
          File('$output/bundle/lib/libsqlite3.dylib')
            ..parent.createSync(recursive: true)
            ..writeAsStringSync('native');
        }
      } else {
        final outputIndex = argv.indexOf('--output');
        if (outputIndex >= 0 && outputIndex + 1 < argv.length) {
          File(argv[outputIndex + 1]).writeAsStringSync(bytes);
        }
      }
    }
    return scriptedProcess(
      exitCode: exitCode,
      stderr: exitCode == 0 ? '' : 'compile failed',
    );
  },
);

String? _flagValue(List<String> argv, String flag) {
  final index = argv.indexOf(flag);
  if (index < 0 || index + 1 >= argv.length) return null;
  return argv[index + 1];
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
      expect(
        File(
          '${root.path}/.dart_tool/zfa_cli_bin/zfa_exe/lib/libsqlite3.dylib',
        ),
        isFile,
        reason: 'the bundle keeps its sibling native libraries next to bin/',
      );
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
        processManager: FakeZfaProcessManager(
          onStart: (_, _, _) =>
              scriptedProcess(neverExits: true, onKill: () => killed = true),
        ),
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
      final leftovers = Directory('${root.path}/.dart_tool/zfa_cli_bin')
          .listSync()
          .where((entity) => p.basename(entity.path).startsWith('zfa_exe.tmp'));
      expect(leftovers, isEmpty, reason: 'no temp build directory survives');
    });

    test('the compile argv hands the compiler an output temp path', () async {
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
      expect(seen, contains('-t'));
      expect(seen, contains(entry.path));
      expect(seen, contains('-o'));
      expect(seen.last, startsWith('${root.path}/.dart_tool/zfa_cli_bin/'));
      expect(p.basename(seen.last), startsWith('zfa_exe.tmp'));
    });

    test('compiles a standalone script with dart compile exe', () async {
      final entry = File('${root.path}/script.dart')
        ..writeAsStringSync('void main() {}');
      late List<String> seen;

      final compiled = await ZfaExecutable.ensureCompiled(
        entry.path,
        sourceRoot: root.path,
        processManager: argvCompiler(onArgv: (argv) => seen = argv),
        environment: const {},
      );

      expect(seen.take(3), ['dart', 'compile', 'exe']);
      expect(seen, contains('--output'));
      expect(
        compiled,
        startsWith('${root.path}/.dart_tool/zfa_cli_bin/zfa_exe_'),
      );
      expect(File(compiled), isFile);
    });
  });
}
