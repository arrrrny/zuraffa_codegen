import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/zfa_executable.dart';

/// The `bin/zfa.dart` entrypoint, driven as a real process (action plan 38).
///
/// `proof_command_test.dart` pins the `proof` command's grammar and exit
/// mapping by calling `proofCommand().run` in process. Those calls never
/// cross the entrypoint, so three things stay unpinned there: that `bin/zfa.dart`
/// wires `proof` into the [CliRunner] at all, that `-C` is routed to the
/// command's working directory, and that the command's return value becomes
/// the PROCESS exit code. This suite spawns the compiled CLI the way every
/// consumer does ([ZfaExecutable.ensureCompiled], never a JIT child) and
/// asserts the process-level contract of `zfa proof check --strict --json`:
/// exit 0 with a PASS report on stdout for a clean tree, exit 1 with a FAIL
/// report for a violation, and no prose on either stream besides the report.
void main() {
  late Directory scratch;
  late String entrypoint;

  setUp(() {
    scratch = Directory.systemTemp.createTempSync('zfa_proof_subprocess_');
  });

  tearDown(() {
    if (scratch.existsSync()) scratch.deleteSync(recursive: true);
  });

  /// The compiled `zfa`, resolved once and shared by every test: the AOT
  /// compile is cached by [ZfaExecutable] against the source root, so the
  /// first call pays it and the rest reuse the artifact.
  Future<String> zfa() async {
    final repoRoot = p.normalize(
      p.absolute(p.join(p.current, 'bin', 'zfa.dart')),
    );
    return ZfaExecutable.ensureCompiled(
      repoRoot,
      sourceRoot: p.current,
      compileTimeout: const Duration(minutes: 8),
    );
  }

  Future<ProcessResult> runZfa(List<String> args) async {
    entrypoint = await zfa();
    return Process.run(
      entrypoint,
      args,
      workingDirectory: scratch.path,
      environment: {kZfaAllowJitEnv: ''},
    );
  }

  /// A `ZfaTask` whose `extractIdentity` reads the wall clock (ZFA009): one
  /// strict-mode error, which is what makes the exit-1 half observable.
  void nondeterministicTask(Directory root) {
    File(p.join(root.path, 'lib', 'order_task.dart'))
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
  }

  group('bin/zfa.dart proof check --strict --json', () {
    test('a clean tree exits 0 and prints a PASS report on stdout', () async {
      final project = Directory(p.join(scratch.path, 'clean'))..createSync();
      final result = await runZfa([
        'proof',
        'check',
        '--strict',
        '--json',
        '-C',
        project.path,
      ]);

      expect(result.exitCode, 0, reason: 'stderr: ${result.stderr}');
      expect(result.stderr, isEmpty);
      final report =
          jsonDecode(result.stdout as String) as Map<String, Object?>;
      expect(report['status'], 'PASS');
      expect(report['passed'], isTrue);
      expect(report['exitCode'], 0);
      expect(report['strict'], isTrue);
      expect(report['projectRoot'], project.path);
      expect(report['summary'], {'errors': 0, 'warnings': 0, 'total': 0});
      expect(report['diagnostics'], isEmpty);
    }, timeout: const Timeout(Duration(minutes: 10)));

    test('a violation exits 1 and prints the FAIL report on stdout', () async {
      final project = Directory(p.join(scratch.path, 'violation'))
        ..createSync();
      nondeterministicTask(project);
      final result = await runZfa([
        'proof',
        'check',
        '--strict',
        '--json',
        '-C',
        project.path,
      ]);

      expect(result.exitCode, 1, reason: 'stderr: ${result.stderr}');
      expect(result.stderr, isEmpty);
      final report =
          jsonDecode(result.stdout as String) as Map<String, Object?>;
      expect(report['status'], 'FAIL');
      expect(report['passed'], isFalse);
      expect(report['exitCode'], isNot(0));
      expect(report['strict'], isTrue);
      expect(report['projectRoot'], project.path);
      expect(report['summary'], {'errors': 1, 'warnings': 0, 'total': 1});

      final finding =
          (report['diagnostics'] as List<Object?>).single
              as Map<String, Object?>;
      expect(finding['code'], 'ZFA009');
      expect(finding['severity'], 'error');
      expect(finding['filePath'], 'lib/order_task.dart');
    }, timeout: const Timeout(Duration(minutes: 10)));

    test('without --strict the same violation is a warning and the process '
        'exits 0', () async {
      final project = Directory(p.join(scratch.path, 'lax'))..createSync();
      nondeterministicTask(project);
      final result = await runZfa([
        'proof',
        'check',
        '--json',
        '-C',
        project.path,
      ]);

      expect(result.exitCode, 0, reason: 'stderr: ${result.stderr}');
      final report =
          jsonDecode(result.stdout as String) as Map<String, Object?>;
      expect(report['status'], 'PASS');
      expect(report['strict'], isFalse);
      expect(report['summary'], {'errors': 0, 'warnings': 1, 'total': 1});
    }, timeout: const Timeout(Duration(minutes: 10)));

    test(
      'an unknown subcommand exits 2 (usage) and keeps stdout clean',
      () async {
        final result = await runZfa(['proof', 'nope', '-C', scratch.path]);

        expect(result.exitCode, 2);
        expect(result.stdout, isEmpty);
        expect(
          result.stderr as String,
          contains('Could not find a subcommand named "nope"'),
        );
      },
      timeout: const Timeout(Duration(minutes: 10)),
    );
  });
}
