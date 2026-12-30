import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/tdd_command.dart';
import 'package:zuraffa_codegen/src/cli/zfa_executable.dart';

/// `zfa tdd verify` (issue #407): the command the fleet TDD gate names.
///
/// The in-process group pins the grammar and the exit mapping; the
/// `bin/zfa.dart` group pins the same contract through the real compiled
/// entrypoint, in the shape `proof_subprocess_test.dart` uses, because the
/// gate is only real if the process-level command exists.
void main() {
  group('tdd command grammar', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner(staleness: quietStaleness())..add(tddCommand());
    });

    test('verify --help prints the usage', () async {
      final code = await runner.run(
        ['tdd', 'verify', '--help'],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('Usage: zfa tdd verify'));
      expect(out.toString(), contains('--branch'));
      expect(out.toString(), contains('--base'));
    });

    test('verify with no argument is a typed usage error, not "unknown '
        'command"', () async {
      final code = await runner.run(['tdd', 'verify'], out: out, err: err);

      expect(code, ExitProtocol.usage);
      expect(err.toString(), isNot(contains('unknown command')));
      expect(err.toString(), contains('<feature-dir>'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('a missing feature directory is a usage error', () async {
      final code = await runner.run(
        ['tdd', 'verify', '/no/such/feature'],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('no such feature directory'));
    });

    test('verify --branch prints the ZfaMisuseError fixHint, not a generic '
        'one', () async {
      final repo = _gitRepo();
      addTearDown(() => repo.deleteSync(recursive: true));

      final code = await runner.run(
        ['tdd', 'verify', '--branch', '--base', 'no-such-ref', '-C', repo.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('does not resolve'));
      expect(err.toString(), contains('pass a ref that exists'));
      expect(
        err.toString(),
        isNot(contains('run `zfa help` to list commands')),
        reason:
            'the ZfaMisuseError hint must survive, not be replaced by the '
            'generic CliUsageException line',
      );
    });

    test('verify treats a feature directory named "branch" as the feature, '
        'not branch mode', () async {
      final ws = Directory.systemTemp.createTempSync('zfa-branch-named-');
      addTearDown(() => ws.deleteSync(recursive: true));
      Directory(p.join(ws.path, 'branch')).createSync(recursive: true);
      Directory(p.join(ws.path, '.specify/memory')).createSync(recursive: true);

      final code = await runner.run(
        ['tdd', 'verify', 'branch', '-C', ws.path],
        out: out,
        err: err,
      );

      expect(err.toString(), isNot(contains('not inside a git repository')));
      expect(out.toString(), isNot(contains('zfa tdd verify --branch')));
      expect(code, ExitProtocol.failure);
      expect(out.toString(), contains('BLOCKED'));
    });

    test('an unknown tdd subcommand is a grammar error', () async {
      final code = await runner.run(['tdd', 'nope'], out: out, err: err);

      expect(code, ExitProtocol.usage);
      expect(
        err.toString(),
        contains('Could not find a subcommand named "nope"'),
      );
    });

    test('-C resolves the feature directory, not the process cwd', () async {
      final ws = Directory.systemTemp.createTempSync('zfa-feature-dir-');
      addTearDown(() => ws.deleteSync(recursive: true));
      Directory(p.join(ws.path, 'specs/001')).createSync(recursive: true);
      Directory(p.join(ws.path, '.specify/memory')).createSync(recursive: true);

      final code = await runner.run(
        ['tdd', 'verify', 'specs/001', '-C', ws.path],
        out: out,
        err: err,
      );

      expect(err.toString(), isNot(contains('no such feature directory')));
      expect(code, ExitProtocol.failure);
      expect(out.toString(), contains('BLOCKED'));
    });

    test('verify --branch with no lib changes prints the empty-branch line '
        'and passes', () async {
      final repo = _gitRepo();
      addTearDown(() => repo.deleteSync(recursive: true));
      _write(repo, 'README.md', '# changed\n');
      _commit(repo, 'docs: readme');

      final code = await runner.run(
        ['tdd', 'verify', '--branch', '--base', 'HEAD~1', '-C', repo.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('no lib/ behaviour changes'));
      expect(out.toString(), contains('PASS (0/0'));
    });

    test('verify --branch passes when only a generated source is '
        'regenerated', () async {
      final repo = _gitRepo();
      addTearDown(() => repo.deleteSync(recursive: true));
      const header = '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n';
      _write(
        repo,
        'lib/src/domain/usecases/apply_registry.dart',
        '${header}class ApplyRegistry {}\n',
      );
      _write(
        repo,
        'test/domain/usecases/apply_registry_test.dart',
        '${header}void main() { expect(1, 1); }\n',
      );
      _commit(repo, 'feat: generated use case');
      _write(
        repo,
        'lib/src/domain/usecases/apply_registry.dart',
        '${header}class ApplyRegistry { int version = 2; }\n',
      );
      _commit(repo, 'chore: regenerate');

      final code = await runner.run(
        ['tdd', 'verify', '--branch', '--base', 'HEAD~1', '-C', repo.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('no lib/ behaviour changes'));
      expect(out.toString(), contains('PASS (0/0'));
    });

    test(
      'verify --branch prints a per-file verdict and the evidence line',
      () async {
        final repo = _gitRepo();
        addTearDown(() => repo.deleteSync(recursive: true));
        _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
        _commit(repo, 'test: pin foo');
        _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
        _commit(repo, 'feat: foo');

        final code = await runner.run(
          ['tdd', 'verify', '--branch', '--base', 'HEAD~2', '-C', repo.path],
          out: out,
          err: err,
        );

        expect(code, ExitProtocol.success);
        expect(out.toString(), contains('TEST_FIRST'));
        expect(out.toString(), contains('lib/foo.dart'));
        expect(out.toString(), contains('zfa tdd verify --branch: PASS'));
      },
    );

    test('verify --branch fails and names the order when the behaviour '
        'landed first', () async {
      final repo = _gitRepo();
      addTearDown(() => repo.deleteSync(recursive: true));
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      final libSha = _commit(repo, 'feat: foo');
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      final testSha = _commit(repo, 'test: pin foo');

      final code = await runner.run(
        ['tdd', 'verify', '--branch', '--base', 'HEAD~2', '-C', repo.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.failure);
      final rows = out.toString();
      expect(rows, contains('TEST_AFTER'));
      expect(rows, contains('lib/foo.dart'));
      final row = rows
          .split('\n')
          .firstWhere((line) => line.contains('TEST_AFTER'));
      expect(row, contains(libSha));
      expect(row, contains(testSha));
      expect(
        row.indexOf(libSha),
        lessThan(row.indexOf(testSha)),
        reason: 'the row must name the behaviour commit before the test',
      );
      expect(err.toString(), contains('zfa tdd verify --branch: FAIL'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('tdd --help documents the waiver grammar', () async {
      final code = await runner.run(['tdd', '--help'], out: out, err: err);

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('.zfa/tdd-waiver.txt'));
      expect(out.toString(), contains('<path-or-glob>'));
      expect(out.toString(), contains('<reason>'));
    });

    test('verify --help documents the waiver grammar', () async {
      final code = await runner.run(
        ['tdd', 'verify', '--help'],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('.zfa/tdd-waiver.txt'));
      expect(out.toString(), contains('<path-or-glob>'));
      expect(out.toString(), contains('<reason>'));
    });

    test('verify --branch accepts a recorded waiver and prints the waived '
        'row', () async {
      final repo = _gitRepo();
      addTearDown(() => repo.deleteSync(recursive: true));
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: foo');
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      _commit(repo, 'test: pin foo');
      _write(
        repo,
        '.zfa/tdd-waiver.txt',
        'lib/foo.dart  accepted test-after: pinned by the follow-up\n',
      );
      _commit(repo, 'chore: record waiver');

      final code = await runner.run(
        ['tdd', 'verify', '--branch', '--base', 'HEAD~3', '-C', repo.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('WAIVED'));
      expect(out.toString(), contains('accepted test-after'));
      expect(out.toString(), contains('1 waived'));
      expect(out.toString(), isNot(contains(': FAIL')));
    });

    test('verify --branch keeps failing on an unrecorded red row', () async {
      final repo = _gitRepo();
      addTearDown(() => repo.deleteSync(recursive: true));
      _write(repo, 'lib/a.dart', 'int a() => 1;\n');
      _write(repo, 'lib/b.dart', 'int b() => 1;\n');
      _commit(repo, 'feat: pair');
      _write(repo, 'test/a_test.dart', 'void main() { expect(1, 1); }\n');
      _write(repo, 'test/b_test.dart', 'void main() { expect(1, 1); }\n');
      _commit(repo, 'test: pair');
      _write(repo, '.zfa/tdd-waiver.txt', 'lib/a.dart  accepted test-after\n');
      _commit(repo, 'chore: record waiver');

      final code = await runner.run(
        ['tdd', 'verify', '--branch', '--base', 'HEAD~3', '-C', repo.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.failure);
      expect(err.toString(), contains('zfa tdd verify --branch: FAIL'));
      expect(out.toString(), contains('WAIVED'));
      expect(out.toString(), contains('TEST_AFTER'));
    });
  });

  group('bin/zfa.dart tdd verify', () {
    late Directory scratch;

    setUp(() {
      scratch = Directory.systemTemp.createTempSync('zfa_tdd_subprocess_');
    });

    tearDown(() {
      if (scratch.existsSync()) scratch.deleteSync(recursive: true);
    });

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
      final entrypoint = await zfa();
      return Process.run(
        entrypoint,
        args,
        workingDirectory: scratch.path,
        environment: {kZfaAllowJitEnv: ''},
      );
    }

    test('verify --help prints the usage and exits 0', () async {
      final result = await runZfa(['tdd', 'verify', '--help']);

      expect(result.exitCode, 0, reason: 'stderr: ${result.stderr}');
      expect(result.stdout as String, contains('Usage: zfa tdd verify'));
    }, timeout: const Timeout(Duration(minutes: 10)));

    test('verify with no argument exits 2 with the fix line', () async {
      final result = await runZfa(['tdd', 'verify']);

      expect(result.exitCode, 2);
      expect(result.stderr as String, isNot(contains('unknown command')));
      expect(result.stderr as String, contains('--> fix:'));
    }, timeout: const Timeout(Duration(minutes: 10)));

    test('verify --branch passes when the test landed first', () async {
      final repo = _gitRepo(parent: scratch);
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      _commit(repo, 'test: pin foo');
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      _commit(repo, 'feat: foo');

      final result = await runZfa([
        'tdd',
        'verify',
        '--branch',
        '--base',
        'HEAD~2',
        '-C',
        repo.path,
      ]);

      expect(result.exitCode, 0, reason: 'stderr: ${result.stderr}');
      expect(
        result.stdout as String,
        contains('zfa tdd verify --branch: PASS'),
      );
    }, timeout: const Timeout(Duration(minutes: 10)));

    test('verify --branch fails and names the file and commit order on the '
        'reverse', () async {
      final repo = _gitRepo(parent: scratch);
      _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
      final libSha = _commit(repo, 'feat: foo');
      _write(repo, 'test/foo_test.dart', 'void main() { expect(1, 1); }\n');
      final testSha = _commit(repo, 'test: pin foo');

      final result = await runZfa([
        'tdd',
        'verify',
        '--branch',
        '--base',
        'HEAD~2',
        '-C',
        repo.path,
      ]);

      expect(result.exitCode, 1);
      final output = '${result.stdout}${result.stderr}';
      expect(output, contains('TEST_AFTER'));
      expect(output, contains('lib/foo.dart'));
      final row = output
          .split('\n')
          .firstWhere((line) => line.contains('TEST_AFTER'));
      expect(row, contains(libSha));
      expect(row, contains(testSha));
      expect(row.indexOf(libSha), lessThan(row.indexOf(testSha)));
    }, timeout: const Timeout(Duration(minutes: 10)));

    test(
      'the legacy tdd_verify binary exits 0 on passWithGaps, not 1',
      () async {
        // Regression: bin/tdd_verify.dart mapped every non-pass verdict to
        // failure, so passWithGaps exited 1 while `zfa tdd verify` (same
        // mapping as the CLI) exited 0. The fixture has no git history, so
        // every row classifies LIKELY and the audit returns PASS_WITH_GAPS
        // with no HIGH findings.
        final ws = Directory.systemTemp.createTempSync(
          'zfa-legacy-tdd-verify-',
        );
        addTearDown(() => ws.deleteSync(recursive: true));
        _copyTree(
          Directory(p.join('test', 'fixtures')),
          p.join(ws.path, 'test', 'fixtures'),
        );
        _copyTree(
          Directory(p.join('test', 'fixtures', '.specify')),
          p.join(ws.path, '.specify'),
        );
        final featureDir = p.join(
          ws.path,
          'test',
          'fixtures',
          'sample-feature',
        );

        final entrypoint = await ZfaExecutable.ensureCompiled(
          p.absolute(p.join(p.current, 'bin', 'tdd_verify.dart')),
          sourceRoot: p.current,
          compileTimeout: const Duration(minutes: 8),
        );
        final result = await Process.run(
          entrypoint,
          [featureDir, 'quick'],
          workingDirectory: ws.path,
          environment: {kZfaAllowJitEnv: ''},
        );

        expect(result.exitCode, 0, reason: 'stderr: ${result.stderr}');
        expect(result.stdout as String, contains('PASS_WITH_GAPS'));
      },
      timeout: const Timeout(Duration(minutes: 10)),
    );
  });
}

Directory _gitRepo({Directory? parent}) {
  final repo = Directory(
    parent == null
        ? Directory.systemTemp.createTempSync('zfa-cli-git-').path
        : p.join(parent.path, 'repo'),
  )..createSync(recursive: true);
  _git(repo, ['init', '-q', '-b', 'main']);
  _git(repo, ['config', 'user.email', 'test@example.com']);
  _git(repo, ['config', 'user.name', 'Test']);
  _write(repo, 'README.md', '# fixture\n');
  _commit(repo, 'chore: init');
  return repo;
}

String _git(Directory repo, List<String> args) {
  final r = Process.runSync('git', args, workingDirectory: repo.path);
  if (r.exitCode != 0) {
    throw StateError('git ${args.join(' ')} failed: ${r.stderr}');
  }
  return r.stdout as String;
}

String _commit(Directory repo, String message) {
  _git(repo, ['add', '-A']);
  _git(repo, ['commit', '-q', '-m', message]);
  return _git(repo, ['rev-parse', '--short', 'HEAD']).trim();
}

void _write(Directory repo, String path, String body) {
  File(p.join(repo.path, path))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(body);
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

BinaryStaleness quietStaleness() => _QuietStaleness();

void _copyTree(Directory src, String dest) {
  for (final e in src.listSync(recursive: true)) {
    final rel = p.relative(e.path, from: src.path);
    final target = p.join(dest, rel);
    if (e is Directory) {
      Directory(target).createSync(recursive: true);
    } else if (e is File) {
      File(target)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(e.readAsStringSync());
    }
  }
}
