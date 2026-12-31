// zci-manifest-check: ignore-file — migration scenario — writes the v7 symbol fixture the migrate command codemods
/// Scenarios for REQ-16 through REQ-20: CLI framework & scaffolding,
/// `tdd_verify` library barrels, and offline CLI subprocess verification for
/// `zfa`, `zfa_codegen`, and `tdd_verify`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/tdd_verify.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

import 'support.dart';

/// REQ-16: CLI framework, process manager, scaffolding, staleness & causal
/// formatting.
Future<void> verifyReq16CliFrameworkAndScaffolding() async {
  // Wire CliRunner with exported commands.
  final runner = CliRunner()
    ..add(catalogCommand(registry: zfaDefaultRegistry()))
    ..add(appCommand())
    ..add(initCommand())
    ..add(makeCommand())
    ..add(verifyCommand())
    ..add(selfHostCommand());
  check(runner.commandNames.contains('catalog'), 'catalog registered');
  checkEq(runner.commandNames.length, 6, 'all 6 exported commands registered');

  // ExitProtocol & CliUsageException.
  checkEq(
    ExitProtocol.canonicalize(ExitProtocol.legacyUsage),
    ExitProtocol.usage,
    'ExitProtocol canonicalizes legacy 64 -> 2',
  );
  check(
    ExitProtocol.fixLine('re-run').startsWith('--> fix:'),
    'ExitProtocol.fixLine prefix',
  );
  final usageErr = CliUsageException('bad flag');
  check(usageErr.toString().contains('bad flag'), 'CliUsageException');

  // Run catalog --json through CliRunner in memory.
  final outBuf = StringBuffer();
  final errBuf = StringBuffer();
  final code = await runner.run(
    const ['catalog', '--json'],
    out: outBuf,
    err: errBuf,
  );
  checkEq(code, ExitProtocol.success, 'in-process catalog --json exits 0');
  check(
    (jsonDecode(outBuf.toString()) as Map<String, Object?>).containsKey(
      'plugins',
    ),
    'in-process catalog output parses as JSON',
  );

  // Scaffolding helpers.
  check(isValidAppName('my_app'), 'my_app valid');
  check(!isValidAppName('123-bad'), '123-bad rejected');
  check(!isValidAppName('MyApp'), 'MyApp rejected');
  checkEq(seedEntity, 'Workout', 'seedEntity');
  check(seedChainYaml.contains(seedEntity), 'seedChainYaml references seed');
  checkEq(
    scaffoldZorphyConstraint,
    packageZorphyConstraint,
    'scaffoldZorphyConstraint matches packageZorphyConstraint',
  );
  final List<ScaffoldFile> files = scaffoldFiles('demo_app');
  check(
    files.any((f) => f.path == 'pubspec.yaml'),
    'scaffoldFiles includes pubspec.yaml',
  );

  // Process manager & executable resolvers.
  final ZfaProcessManager pm = kLocalZfaProcessManager;
  check(pm is LocalZfaProcessManager, 'default manager is local');
  final dartExe = resolveDartExecutable();
  check(dartExe.isNotEmpty, 'resolveDartExecutable non-empty');
  check(resolveFlutterExecutable().isNotEmpty, 'resolveFlutterExecutable');
  await withTempDir('zfa_req16_proj_', (dir) async {
    File(p.join(dir.path, 'pubspec.yaml')).writeAsStringSync('''
name: sample_flutter
dependencies:
  flutter:
    sdk: flutter
''');
    check(isFlutterProject(dir.path), 'isFlutterProject detects flutter SDK');
  });

  // Binary staleness report & verdict.
  checkEq(zfaBuildCommitMarker, 'zfa.build_commit', 'zfaBuildCommitMarker');
  check(isVmExecutableName('dart'), 'dart is VM executable');
  check(!isVmExecutableName('zfa'), 'zfa is not VM executable');
  const fresh = StalenessReport(
    binaryDir: '/bin',
    buildCommit: 'abcdef123456',
    checkoutRoot: '/repo',
    checkoutHead: 'abcdef123456',
  );
  check(!fresh.isStale && fresh.warning == null, 'fresh report not stale');
  const stale = StalenessReport(
    binaryDir: '/bin',
    buildCommit: '111111111111',
    checkoutRoot: '/repo',
    checkoutHead: '222222222222',
  );
  check(stale.isStale && stale.warning != null, 'stale report warns');
  const skipped = StalenessProbeResult(
    skipReason: StalenessSkipReason.sourceRun,
  );
  check(skipped.isSkipped, 'StalenessProbeResult.isSkipped');
  final probed = await BinaryStaleness().probeDetailed();
  check(probed.isSkipped || probed.report != null, 'BinaryStaleness probe');

  // CausalFailureFormatter on bare stack trace.
  final formatted = const CausalFailureFormatter().format(StackTrace.current);
  check(formatted != null && formatted.isNotEmpty, 'CausalFailureFormatter');

  // ZfaExecutable & compilation constants.
  checkEq(kZfaAllowJitEnv, 'ZFA_ALLOW_JIT', 'kZfaAllowJitEnv');
  checkEq(kZfaTimeoutScaleEnv, 'ZFA_TEST_TIMEOUT_SCALE', 'kZfaTimeoutScaleEnv');
  check(kZfaCompileBaseTimeout.inSeconds > 0, 'kZfaCompileBaseTimeout');
  check(kZfaBinaryCacheDir.isNotEmpty, 'kZfaBinaryCacheDir');
  checkEq(kZfaBinaryName, 'zfa_exe', 'kZfaBinaryName');
  checkEq(kZfaBuildLockName, 'build.lock', 'kZfaBuildLockName');
  check(ZfaExecutable.isDartScript('bin/zfa.dart'), 'isDartScript true');
  check(!ZfaExecutable.isDartScript('/bin/zfa'), 'isDartScript false');
  checkEq(
    ZfaExecutable.commandFor(
      'bin/zfa.dart',
      const ['--version'],
      environment: const {kZfaAllowJitEnv: '1'},
    ).first,
    'dart',
    'commandFor honors ZFA_ALLOW_JIT=1',
  );
  final compileErr = ZfaCompilationException(
    reason: 'simulated failure',
    command: 'dart compile exe bin/zfa.dart',
    exitCode: 1,
  );
  check(
    compileErr.toString().contains('simulated failure'),
    'ZfaCompilationException.toString',
  );
}

/// REQ-17: `tdd_verify` library barrel & part models.
Future<void> verifyReq17TddVerifyLibrary() async {
  final Modifiers mods = parseModifiers(const ['quick', '--no-tasks']);
  check(mods.quick && mods.noTasks && !mods.deep, 'parseModifiers');
  checkEq(tddWaiverPath, '.zfa/tdd-waiver.txt', 'tddWaiverPath');
  check(
    dartTestAsserts("void main() { test('x', () { expect(1, 1); }); }"),
    'dartTestAsserts detects expect()',
  );
  check(
    !dartTestAsserts("void main() { test('empty', () {}); }"),
    'dartTestAsserts rejects empty test body',
  );

  // Model construction (Behavior, Cycle, Finding, Mutant, BranchFileAudit,
  // BranchAudit, Verification, Verdict, Evidence, BranchEvidence).
  const Behavior behavior = (
    id: 'B1',
    text: 'works',
    traces: 'AC-1',
    kind: 'unit',
    state: 'DONE',
    test: 'test/sample_test.dart',
    component: 'sample',
  );
  const Cycle cycle = (id: 'B1', hasRed: true, redFailure: 'expected 1');
  const Finding finding = (severity: 'LOW', text: 'note', evidence: 'tasks.md');
  const Mutant mutant = (
    mutant: 'm1',
    behavior: 'B1',
    survived: false,
    judgment: 'killed',
  );
  const fileAudit = BranchFileAudit(
    source: 'lib/src/sample.dart',
    test: 'test/sample_test.dart',
    sourceCommit: 'bbb',
    testCommit: 'aaa',
    evidence: BranchEvidence.testFirst,
  );
  const branchAudit = BranchAudit(
    base: 'origin/master',
    head: 'HEAD',
    files: [fileAudit],
  );
  checkEq(branchAudit.verdict, Verdict.pass, 'BranchAudit testFirst pass');
  check(branchAudit.evidenceLine.contains('PASS'), 'BranchAudit.evidenceLine');
  final verification = Verification(
    Verdict.pass,
    'ok',
    'feat',
    'abc',
    const [behavior],
    const {'B1': Evidence.proven},
    const [finding],
    const [mutant],
    'lib/src',
    true,
    1,
    1,
    'pass',
    const [],
  );
  checkEq(verification.count(Evidence.proven), 1, 'Verification.count');
  checkEq(cycle.hasRed, true, 'Cycle.hasRed');

  // Run runAudit on synthetic passing and failing feature dirs.
  await withTempDir('zfa_req17_', (dir) async {
    checkEq(findRepoRoot(dir), dir.path, 'findRepoRoot falls back cleanly');
    File(p.join(dir.path, '.specify', 'memory', 'tdd-profile.md'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('stack: dart\n');
    File(p.join(dir.path, 'test', 'sample_test.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        "void main() { test('ok', () { expect(1, 1); }); }\n",
      );
    final passFeat = Directory(p.join(dir.path, 'specs', 'pass'))
      ..createSync(recursive: true);
    File(p.join(passFeat.path, 'tdd', 'test-list.md'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| B1 | sample works | AC-1 | unit | DONE | test/sample_test.dart |
''');
    File(p.join(passFeat.path, 'tdd', 'cycle-log.md')).writeAsStringSync('''
## Cycle 1: B1
- red: expected 1 got 2
- green: pass
''');
    final passVer = runAudit(
      repoRoot: dir.path,
      featureDir: passFeat.path,
      modifiers: mods,
      writeReport: false,
      writeTasks: false,
    );
    check(
      passVer.verdict != Verdict.fail,
      'passing feature does not fail (${passVer.verdict.label}: ${passVer.reason})',
    );

    final failFeat = Directory(p.join(dir.path, 'specs', 'fail'))
      ..createSync(recursive: true);
    File(p.join(failFeat.path, 'tdd', 'test-list.md'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| B1 | missing red | AC-1 | unit | DONE | test/missing_test.dart |
''');
    final failVer = runAudit(
      repoRoot: dir.path,
      featureDir: failFeat.path,
      modifiers: mods,
      writeReport: false,
      writeTasks: false,
    );
    checkEq(failVer.verdict, Verdict.fail, 'missing evidence yields FAIL');

    // runBranchAudit outside a git repo throws ZfaMisuseError cleanly.
    checkThrows<ZfaMisuseError>(
      () => runBranchAudit(repoRoot: dir.path),
      'runBranchAudit outside git throws ZfaMisuseError',
    );
  });
}

final Map<String, String> _compiledCache = {};

/// Compiles a CLI entrypoint to a reusable kernel snapshot (`.dill`) once per
/// run so repeated subprocess checks execute fast without re-JITing analyzer.
Future<String> _compileKernel(String scriptRelPath) async {
  final cached = _compiledCache[scriptRelPath];
  if (cached != null && File(cached).existsSync()) return cached;
  final dir = Directory.systemTemp.createTempSync('zfa_cli_dill_');
  final scriptAbs = p.normalize(p.join(Directory.current.path, scriptRelPath));
  final outPath = p.join(
    dir.path,
    '${p.basenameWithoutExtension(scriptAbs)}.dill',
  );
  final result = await Process.run(Platform.resolvedExecutable, [
    'compile',
    'kernel',
    scriptAbs,
    '-o',
    outPath,
  ]).timeout(const Duration(seconds: 120));
  if (result.exitCode != 0) {
    fail(
      'failed to compile $scriptRelPath (exit ${result.exitCode}): '
      '${result.stderr}',
    );
  }
  _compiledCache[scriptRelPath] = outPath;
  return outPath;
}

Future<ProcessResult> _runCompiled(
  String compiledPath,
  List<String> args, {
  String? workingDirectory,
  String? stdinData,
  Duration timeout = const Duration(seconds: 30),
}) async {
  if (stdinData == null) {
    return Process.run(Platform.resolvedExecutable, [
      compiledPath,
      ...args,
    ], workingDirectory: workingDirectory).timeout(timeout);
  }
  final process = await Process.start(Platform.resolvedExecutable, [
    compiledPath,
    ...args,
  ], workingDirectory: workingDirectory);
  final outFuture = process.stdout.transform(utf8.decoder).join();
  final errFuture = process.stderr.transform(utf8.decoder).join();
  process.stdin.write(stdinData);
  await process.stdin.close();
  final code = await process.exitCode.timeout(
    timeout,
    onTimeout: () {
      process.kill();
      throw TimeoutException('subprocess hung after ${timeout.inSeconds}s');
    },
  );
  return ProcessResult(process.pid, code, await outFuture, await errFuture);
}

/// Removes temporary kernel snapshots created for CLI subprocess REQs.
void cleanupCompiledCliCache() {
  for (final path in _compiledCache.values) {
    final parent = File(path).parent;
    if (parent.existsSync()) parent.deleteSync(recursive: true);
  }
  _compiledCache.clear();
}

/// REQ-18: Core CLI subprocess workflow (`bin/zfa.dart`).
Future<void> verifyReq18CoreCliSubprocess(ZfaCatalog expectedCatalog) async {
  final zfaDill = await _compileKernel('../bin/zfa.dart');
  await withTempDir('zfa_req18_', (dir) async {
    final version = await _runCompiled(zfaDill, const [
      '--version',
    ], workingDirectory: dir.path);
    checkEq(version.exitCode, 0, 'zfa --version exit 0');
    check(
      '${version.stdout}'.contains(packageVersion),
      'zfa --version reports $packageVersion',
    );

    final help = await _runCompiled(zfaDill, const [
      '--help',
    ], workingDirectory: dir.path);
    checkEq(help.exitCode, 0, 'zfa --help exit 0');

    final catalogRes = await _runCompiled(zfaDill, const [
      'catalog',
      '--json',
    ], workingDirectory: dir.path);
    checkEq(catalogRes.exitCode, 0, 'zfa catalog --json exit 0');
    final cliCatalog =
        jsonDecode('${catalogRes.stdout}') as Map<String, Object?>;
    checkEq(
      (cliCatalog['contractIds'] as List<Object?>).join(','),
      expectedCatalog.contractIds.join(','),
      'CLI catalog contractIds match REQ-01',
    );

    // Real offline entity migrate + make --dry-run.
    final projDir = Directory(p.join(dir.path, 'proj'))
      ..createSync(recursive: true);
    File(p.join(projDir.path, 'pubspec.yaml')).writeAsStringSync('''
name: cli_demo
environment:
  sdk: ^3.14.0
''');
    final migrateEntity = await _runCompiled(zfaDill, const [
      'entity',
      'migrate',
      'Product',
      '--from',
      '1',
      '--to',
      '2',
    ], workingDirectory: projDir.path);
    checkEq(migrateEntity.exitCode, 0, 'zfa entity migrate exits 0');
    check(
      File(p.join(projDir.path, 'lib', 'migrations', 'product_migrate.dart'))
          .existsSync(),
      'product_migrate.dart written',
    );
    final makeDry = await _runCompiled(zfaDill, const [
      'make',
      'entity:Widget',
      '--dry-run',
    ], workingDirectory: projDir.path);
    checkEq(makeDry.exitCode, 0, 'zfa make --dry-run exits 0');

    for (final sub in const ['entity', 'make', 'app', 'verify', 'init']) {
      final subHelp = await _runCompiled(zfaDill, [
        sub,
        '--help',
      ], workingDirectory: dir.path);
      checkEq(subHelp.exitCode, 0, 'zfa $sub --help exit 0');
    }

    final badCmd = await _runCompiled(zfaDill, const [
      'nonexistent_subcommand_xyz',
    ], workingDirectory: dir.path);
    checkEq(badCmd.exitCode, 2, 'unknown subcommand exits 2');
  });
}

/// REQ-19: Secondary CLI subcommands (`proof`, `doctor`, `audit`, `migrate`,
/// `plugin`, `self-host`, `mcp`, `tdd`, `test`).
Future<void> verifyReq19SecondaryCliSubcommands() async {
  final zfaDill = await _compileKernel('../bin/zfa.dart');
  try {
    await withTempDir('zfa_req19_', (dir) async {
      final cleanDir = Directory(p.join(dir.path, 'clean', 'lib', 'src'))
        ..createSync(recursive: true);
      File(p.join(cleanDir.path, 'ok.dart')).writeAsStringSync('int x = 1;\n');
      final cleanProof = await _runCompiled(zfaDill, [
        '-C',
        p.join(dir.path, 'clean'),
        'proof',
        'boundary',
      ], workingDirectory: dir.path);
      checkEq(cleanProof.exitCode, 0, 'proof boundary clean exits 0');

      final dirtyDir = Directory(p.join(dir.path, 'dirty', 'lib', 'src'))
        ..createSync(recursive: true);
      File(p.join(dirtyDir.path, 'bad.dart')).writeAsStringSync('''
// ignore: unused_local_variable
final class Bad {
  Map<String, Object?> toWire() => const {};
}
''');
      final dirtyProof = await _runCompiled(zfaDill, [
        '-C',
        p.join(dir.path, 'dirty'),
        'proof',
        'boundary',
      ], workingDirectory: dir.path);
      check(dirtyProof.exitCode != 0, 'proof boundary dirty exits non-zero');

      // Real offline plugin create + migrate v7-to-v8 dry-run.
      final pluginDir = Directory(p.join(dir.path, 'plugin_ws'))
        ..createSync(recursive: true);
      final pluginCreate = await _runCompiled(zfaDill, [
        'plugin',
        'create',
        '--name',
        'share',
        '--output',
        pluginDir.path,
      ], workingDirectory: dir.path);
      checkEq(pluginCreate.exitCode, 0, 'zfa plugin create exits 0');

      final v7Dir = Directory(p.join(dir.path, 'v7_app'))
        ..createSync(recursive: true);
      File(p.join(v7Dir.path, 'legacy.dart'))
          .writeAsStringSync('void f(CancelToken token) {}\n');
      final migrateRes = await _runCompiled(zfaDill, [
        'migrate',
        'v7-to-v8',
        '--path',
        v7Dir.path,
      ], workingDirectory: dir.path);
      check(
        migrateRes.exitCode == 0 || migrateRes.exitCode == 3,
        'zfa migrate v7-to-v8 exits 0 or 3 (got ${migrateRes.exitCode})',
      );

      for (final args in const [
        ['proof', 'skew', '--help'],
        ['doctor', '--help'],
        ['audit', '--help'],
        ['migrate', 'v7-to-v8', '--help'],
        ['self-host', '--help'],
        ['tdd', '--help'],
        ['test', '--help'],
      ]) {
        final res = await _runCompiled(
          zfaDill,
          args,
          workingDirectory: dir.path,
        );
        checkEq(res.exitCode, 0, 'zfa ${args.join(' ')} exit 0');
      }

      // MCP stdio initialize + tools/list + clean EOF exit.
      final mcpPayload = [
        jsonEncode({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'initialize',
          'params': {'protocolVersion': kZfaMcpProtocolVersion},
        }),
        jsonEncode({'jsonrpc': '2.0', 'id': 2, 'method': 'tools/list'}),
        '',
      ].join('\n');
      final mcpRes = await _runCompiled(
        zfaDill,
        const ['mcp'],
        workingDirectory: dir.path,
        stdinData: mcpPayload,
      );
      checkEq(mcpRes.exitCode, 0, 'zfa mcp exits 0 on stdin EOF');
      final mcpOut = '${mcpRes.stdout}';
      check(
        mcpOut.contains(kZfaMcpProtocolVersion) &&
            mcpOut.contains('zuraffa_catalog'),
        'zfa mcp answers initialize and tools/list',
      );
    });
  } finally {
    cleanupCompiledCliCache();
  }
}

/// REQ-20: Standalone `bin/tdd_verify.dart` subprocess.
Future<void> verifyReq20StandaloneTddVerifyCli() async {
  final tddDill = await _compileKernel('../bin/tdd_verify.dart');
  try {
    // Zero args -> usage exit (ExitProtocol.usage = 2) + usage on stderr.
    final noArgs = await _runCompiled(tddDill, const []);
    checkEq(noArgs.exitCode, 2, 'tdd_verify with no args exits 2 (usage)');
    check(
      '${noArgs.stderr}'.contains('usage: tdd_verify'),
      'tdd_verify prints usage on stderr',
    );

    await withTempDir('zfa_req20_', (dir) async {
      File(p.join(dir.path, '.specify', 'memory', 'tdd-profile.md'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('stack: dart\n');
      File(p.join(dir.path, 'test', 'ok_test.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          "void main() { test('ok', () { expect(1, 1); }); }\n",
        );

      final passFeat = Directory(p.join(dir.path, 'feat_pass'))
        ..createSync(recursive: true);
      File(p.join(passFeat.path, 'tdd', 'test-list.md'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| B1 | ok | AC-1 | unit | DONE | test/ok_test.dart |
''');
      File(p.join(passFeat.path, 'tdd', 'cycle-log.md')).writeAsStringSync('''
## Cycle 1: B1
- red: boom
- green: ok
''');
      final passRes = await _runCompiled(tddDill, [
        passFeat.path,
        '--no-tasks',
      ], workingDirectory: dir.path);
      checkEq(passRes.exitCode, 0, 'tdd_verify passing feature exits 0');

      final failFeat = Directory(p.join(dir.path, 'feat_fail'))
        ..createSync(recursive: true);
      File(p.join(failFeat.path, 'tdd', 'test-list.md'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| B1 | bad | AC-1 | unit | DONE | test/missing_test.dart |
''');
      final failRes = await _runCompiled(tddDill, [
        failFeat.path,
        '--no-tasks',
      ], workingDirectory: dir.path);
      checkEq(failRes.exitCode, 1, 'tdd_verify failing feature exits 1');
      check(
        '${failRes.stdout}'.startsWith('FAIL:'),
        'tdd_verify prints FAIL: verdict label',
      );
    });
  } finally {
    cleanupCompiledCliCache();
  }
}
