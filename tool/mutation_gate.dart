/// `mutation_gate` — the up-front TDD + mutation gate CLI.
///
/// Modes:
///   * `--check-tdd-pairing [--all]` — pair every changed (or, with `--all`,
///     every) non-generated `lib/src/**.dart` file with an asserting
///     `test/**_test.dart`.
///   * `--config <report.xml> [--strict]` — grade an existing `mutation_test`
///     report (real xunit or the compact seeded shape) and, under `--strict`,
///     exit non-zero unless the kill rate is 100% (`survivedCount == 0` and
///     `timeoutCount == 0`).
///   * `--run <mutation-test.config.xml> [--strict]` — run the real
///     `dart run mutation_test <config> --format xunit`, then grade the report
///     it writes. `--strict` propagates the kill-rate verdict to the exit code.
///   * `--scope <mutation-scope.xml> [--strict] [--shard <i>/<n>]` — the
///     self-contained `src/mutation` gate: apply each textual mutant itself, run
///     the scope's own `<test-command>`, and under `--strict` fail unless no
///     mutant survived. Independent of the `mutation_test` tool above.
///   * `--emit-shard-config <i>/<n> <out.xml> [--scope <in.xml>]` — write shard
///     `i` of `n` as its own scope manifest and exit. The scope's files are
///     sorted and entry `k` belongs to shard `k % n` (the zorphy rule), so a CI
///     shard job sweeps exactly what the gate partitions.
///   * `--list-scope [--scope <in.xml>]` — print the scope's resolved, sorted
///     files, one per line, so CI can prove the shards' union IS the scope.
///
/// Exit code is 0 only when the requested gate passes.
///
/// The fleet's gate MODEL — scope parsing, shard partition and manifest
/// emission, report grading — is published as `zuraffa_mutation_gate`, and
/// `zorphy` / `zuraffa_core` run it through a thin adapter. This repo has not
/// converged yet for a format reason, stated in AGENTS.md: the manifest here is
/// a `mutation_test` recipe (`<mutation-test><targets>`) while the package
/// serves a `<mutations><files>` sweep config, so convergence is a package
/// feature (expand `<targets>`, carry `<test-command>`), not a rewrite here.
/// Until it lands this file is the declared exception: it must not grow.
library;

import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_report.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_runner.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/tdd_pairing_auditor.dart';

Future<void> main(List<String> args) async {
  final repoRoot = _findRepoRoot(Directory.current);

  if (args.contains('--check-tdd-pairing')) {
    exit(await _checkPairing(repoRoot, all: args.contains('--all')));
  }

  final run = _option(args, '--run');
  if (run != null) {
    exit(await _runAndGrade(repoRoot, run, strict: args.contains('--strict')));
  }

  final config = _option(args, '--config');
  if (config != null) {
    exit(_gradeConfig(repoRoot, config, strict: args.contains('--strict')));
  }

  final emit = _option(args, '--emit-shard-config');
  if (emit != null) {
    final out = _optionAfter(args, '--emit-shard-config');
    if (out == null) {
      stderr.writeln(
        'usage: mutation_gate --emit-shard-config <i>/<n> <out.xml> '
        '[--scope <in.xml>]',
      );
      exit(64);
    }
    exit(
      _emitShardConfig(
        repoRoot,
        spec: emit,
        out: out,
        scope: _option(args, '--scope') ?? _defaultScope,
      ),
    );
  }

  if (args.contains('--list-scope')) {
    exit(
      _listScope(repoRoot, scope: _option(args, '--scope') ?? _defaultScope),
    );
  }

  final scope = _option(args, '--scope');
  final shardArg = _option(args, '--shard');
  if (scope == null && shardArg != null) {
    stderr.writeln(
      'mutation_gate: --shard <i>/<n> requires --scope <mutation-scope.xml> '
      '(a shard without a scope would silently run a full unsharded sweep)',
    );
    exit(64);
  }
  if (scope != null) {
    ShardSpec? shard;
    if (shardArg != null) {
      try {
        shard = parseShardSpec(shardArg);
      } on ShardSpecError catch (e) {
        stderr.writeln('mutation_gate: ${e.message}');
        exit(64);
      }
    }
    exit(
      _runScope(
        repoRoot,
        scope,
        strict: args.contains('--strict'),
        shard: shard,
      ),
    );
  }

  stderr.writeln(
    'usage: mutation_gate --check-tdd-pairing [--all] '
    '| --config <report.xml> [--strict] '
    '| --run <mutation-test.config.xml> [--strict] '
    '| --scope <mutation-scope.xml> [--strict] [--shard <i>/<n>] '
    '| --emit-shard-config <i>/<n> <out.xml> [--scope <in.xml>] '
    '| --list-scope [--scope <in.xml>]',
  );
  exit(64);
}

/// The scope manifest a shard selector reads when `--scope` is not given.
const _defaultScope = 'mutation-scope.xml';

/// Write shard [spec] of the scope as its own manifest, so CI sweeps exactly the
/// slice the gate partitions — the two agree by construction.
int _emitShardConfig(
  String repoRoot, {
  required String spec,
  required String out,
  required String scope,
}) {
  final ShardSpec shard;
  try {
    shard = parseShardSpec(spec);
  } on ShardSpecError catch (e) {
    stderr.writeln('mutation_gate: ${e.message}');
    return 64;
  }
  final MutationConfig config;
  try {
    config = _readScope(repoRoot, scope);
  } on MutationConfigError catch (e) {
    stderr.writeln('invalid scope: ${e.message}');
    return 65;
  }
  final List<String> files;
  try {
    files = resolveScopeFiles(repoRoot: repoRoot, config: config);
  } on MutationConfigError catch (e) {
    stderr.writeln('invalid scope: ${e.message}');
    return 65;
  }
  final owned = shardScopeFiles(files, shard: shard);
  if (owned.isEmpty) {
    stderr.writeln(
      'mutation_gate: FAIL — shard ${shard.index}/${shard.count} owns zero '
      'scope files ($scope has ${files.length}).',
    );
    return 1;
  }
  final outPath = p.isAbsolute(out) ? out : p.join(repoRoot, out);
  File(outPath).writeAsStringSync(
    renderShardConfig(config: config, shard: shard, files: owned),
  );
  stdout.writeln(
    'mutation_gate: shard ${shard.index}/${shard.count} config written to '
    '$out (${owned.length}/${files.length} file(s))',
  );
  return 0;
}

/// Print the scope's resolved files, one per line — the CI aggregator's
/// reference for "the union of the shards IS the scope".
int _listScope(String repoRoot, {required String scope}) {
  final MutationConfig config;
  final List<String> files;
  try {
    config = _readScope(repoRoot, scope);
    files = resolveScopeFiles(repoRoot: repoRoot, config: config);
  } on MutationConfigError catch (e) {
    stderr.writeln('invalid scope: ${e.message}');
    return 65;
  }
  if (files.isEmpty) {
    stderr.writeln('mutation_gate: FAIL — scope $scope resolves to no files.');
    return 1;
  }
  for (final file in files) {
    stdout.writeln(file);
  }
  return 0;
}

/// Read and parse a scope manifest, failing closed when it is missing.
MutationConfig _readScope(String repoRoot, String scope) {
  final path = p.isAbsolute(scope) ? scope : p.join(repoRoot, scope);
  final file = File(path);
  if (!file.existsSync()) {
    throw MutationConfigError('scope not found: $scope');
  }
  return parseMutationConfig(file.readAsStringSync());
}

/// The self-contained `src/mutation` gate: apply each textual mutant and run
/// the scope's own `<test-command>`, independent of the `mutation_test` tool.
int _runScope(
  String repoRoot,
  String scope, {
  required bool strict,
  ShardSpec? shard,
}) {
  final path = p.isAbsolute(scope) ? scope : p.join(repoRoot, scope);
  if (!File(path).existsSync()) {
    stderr.writeln('scope not found: $scope');
    return 66;
  }
  final MutationConfig config;
  final List<String> files;
  try {
    config = _readScope(repoRoot, scope);
    files = resolveScopeFiles(repoRoot: repoRoot, config: config);
  } on MutationConfigError catch (e) {
    stderr.writeln('invalid scope: ${e.message}');
    return 65;
  }

  var scoped = config;
  if (shard != null) {
    final owned = shardScopeFiles(files, shard: shard);
    if (owned.isEmpty) {
      stderr.writeln(
        'mutation_gate: FAIL — shard ${shard.index}/${shard.count} owns zero '
        'scope files ($scope has ${files.length}).',
      );
      return 1;
    }
    stdout.writeln(
      'mutation_gate: shard ${shard.index}/${shard.count} owns '
      '${owned.length}/${files.length} file(s)',
    );
    // The shard becomes the scope: it mutates and pairs exactly its own slice.
    scoped = MutationConfig(
      targetDirs: const [],
      targetFiles: owned,
      testCommand: config.testCommand,
    );
  }

  final report = runMutationGate(
    repoRoot: repoRoot,
    config: scoped,
    sourceDirs: [...scoped.targetDirs, ...scoped.targetFiles],
  );
  stdout.writeln(
    'mutation_gate: total=${report.total} survived=${report.survived}',
  );
  for (final s in report.survivors) {
    stdout.writeln('  SURVIVED $s');
  }
  if (!report.pairing.ok) {
    stdout.writeln(
      'mutation_gate: unpaired sources: ${report.pairing.unpaired.join(', ')}',
    );
  }
  if (strict && !report.strictOk) {
    stderr.writeln('mutation_gate: STRICT FAILED');
    return 1;
  }
  stdout.writeln('mutation_gate: PASS');
  return 0;
}

Future<int> _checkPairing(String repoRoot, {required bool all}) async {
  final auditor = TddPairingAuditor(repoRoot: repoRoot);
  final result = all
      ? auditor.auditAll()
      : auditor.auditChanged(changed: await _changedFiles(repoRoot));

  if (result.ok) {
    stdout.writeln('TDD pairing: PASS (${result.checked} file(s) checked)');
    return 0;
  }
  stderr.writeln('TDD pairing: FAIL (${result.findings.length} violation(s))');
  for (final f in result.findings) {
    stderr.writeln('  [${f.severity.name}] ${f.source}: ${f.message}');
  }
  return 1;
}

int _gradeConfig(String repoRoot, String config, {required bool strict}) {
  final path = p.isAbsolute(config) ? config : p.join(repoRoot, config);
  final evaluation = MutationGateRunner.evaluateFile(path);
  stdout.write(MutationGateReport.render(evaluation.report));
  if (!strict) return 0;
  return evaluation.exitCode;
}

/// Run the real `mutation_test` against [config] and grade the xunit report it
/// writes into a private output directory.
Future<int> _runAndGrade(
  String repoRoot,
  String config, {
  required bool strict,
}) async {
  final configPath = p.isAbsolute(config) ? config : p.join(repoRoot, config);
  final outDir = Directory.systemTemp.createTempSync('zfa-mutgate-out-');
  try {
    // Bound the outer run: the config's own `<command timeout>` covers each
    // inner `dart test`, not this process, so a cold runner mutating many files
    // could otherwise hang until the job's wall-clock budget (finding #4).
    ProcessResult r;
    try {
      r = await Process.run('dart', [
        'run',
        'mutation_test',
        configPath,
        '--format',
        'xunit',
        '--output',
        outDir.path,
      ], workingDirectory: repoRoot).timeout(_runTimeout);
    } on TimeoutException {
      stderr.writeln(
        'mutation_gate: mutation_test run exceeded ${_runTimeout.inMinutes}m',
      );
      return 1;
    }
    stdout.write(r.stdout);
    stderr.write(r.stderr);

    final report = _findReport(outDir);
    if (report == null) {
      stderr.writeln('mutation_gate: no xunit report produced');
      return 1;
    }
    final evaluation = MutationGateRunner.evaluateFile(report.path);
    stdout.write(MutationGateReport.render(evaluation.report));
    // A non-zero tool exit (below-threshold run) fails the gate in both modes;
    // without `--strict` the kill-rate verdict is advisory, the tool exit is not.
    if (r.exitCode != 0) return 1;
    if (!strict) return 0;
    return evaluation.exitCode;
  } finally {
    if (outDir.existsSync()) outDir.deleteSync(recursive: true);
  }
}

/// Upper bound on a single `mutation_test` run (finding #4).
const _runTimeout = Duration(minutes: 30);

File? _findReport(Directory dir) {
  for (final e in dir.listSync(recursive: true)) {
    if (e is File && e.path.endsWith('.xunit.xml')) return e;
  }
  return null;
}

/// The repo-relative paths changed against `origin/master` (falling back to
/// `HEAD`), so the default pairing mode mirrors `git diff --name-only`.
Future<List<String>> _changedFiles(String repoRoot) async {
  final base = await _git(repoRoot, ['rev-parse', '--verify', 'origin/master']);
  final range = base.isNotEmpty ? 'origin/master' : 'HEAD';
  final out = await _git(repoRoot, ['diff', '--name-only', range]);
  return out
      .split('\n')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

Future<String> _git(String root, List<String> args) async {
  try {
    final r = await Process.run('git', args, workingDirectory: root);
    return r.stdout.toString();
  } on ProcessException {
    return '';
  }
}

String? _option(List<String> args, String name) {
  final i = args.indexOf(name);
  if (i < 0 || i + 1 >= args.length) return null;
  return args[i + 1];
}

/// The argument two slots after [name] — the trailing `<out.xml>` of
/// `--emit-shard-config <i>/<n> <out.xml>`.
String? _optionAfter(List<String> args, String name) {
  final i = args.indexOf(name);
  if (i < 0 || i + 2 >= args.length) return null;
  return args[i + 2];
}

/// Walk upward from [start] to the nearest ancestor holding a `pubspec.yaml`.
String _findRepoRoot(Directory start) {
  var dir = start;
  while (true) {
    if (File(p.join(dir.path, 'pubspec.yaml')).existsSync()) return dir.path;
    final parent = dir.parent;
    if (parent.path == dir.path) return start.path;
    dir = parent;
  }
}
