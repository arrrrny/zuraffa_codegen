import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';

import '../support/zuraffa_core_gate.dart';

/// End-to-end acceptance gate for issue #62: a scaffolded app compiles and
/// passes `zfa verify`.
///
/// `zfa init` writes the app, then the real [verifyCommand] (no fake runner)
/// gates it with `dart pub get` + `dart analyze` + `dart test`. The scaffold's
/// `zuraffa_core` dependency resolves against the line this generator
/// resolved, never the registry (issue #405): a release commit bumps the
/// package version before the line is hosted, and this gate must still run.
void main() {
  test('a scaffolded app compiles and passes zfa verify', () async {
    final roots = resolvedLayerLineRoots();
    if (roots == null) {
      fail(
        'zuraffa / zuraffa_core not resolvable from package_config.json — the '
        'end-to-end verify gate is the PR\'s headline acceptance criterion '
        'and must actually run, not skip',
      );
    }
    final processes = _OverrideBeforePubGet(kLocalZfaProcessManager, roots);

    final temp = Directory.systemTemp.createTempSync('zfa_e2e_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    // 1. Scaffold the app with the real init command.
    final initOut = StringBuffer();
    final initErr = StringBuffer();
    final initCode = await initCommand(processManager: processes).run([
      'demo_app',
    ], CliRunContext(stdout: initOut, stderr: initErr, cwd: temp.path));
    expect(initCode, 0, reason: 'init failed:\n$initErr');

    final appDir = Directory('${temp.path}/demo_app');

    // 2. init already ran `dart pub get` + `dart run build_runner build`, so the
    //    generated zorphy part exists and the app analyzes clean. The pubspec
    //    resolves zuraffa_core against the resolved line, with no git source.
    final pubspec = loadYaml(
      File('${appDir.path}/pubspec.yaml').readAsStringSync(),
    ) as YamlMap;
    final dependencies = pubspec['dependencies'] as YamlMap;
    final devDependencies = pubspec['dev_dependencies'] as YamlMap;
    expect(
      dependencies.containsKey('zorphy'),
      isFalse,
      reason:
          'the scaffolded app must not ship the zorphy builder in its '
          'runtime dependencies (issue #733)',
    );
    expect(devDependencies['zorphy'], isNotNull);
    expect(dependencies['zorphy_annotation'], isNotNull);

    // 3. Run the real gate.
    final verifyOut = StringBuffer();
    final verifyErr = StringBuffer();
    final verifyCode = await verifyCommand(processManager: processes).run(
      [],
      CliRunContext(stdout: verifyOut, stderr: verifyErr, cwd: appDir.path),
    );

    expect(
      verifyCode,
      0,
      reason:
          'zfa verify failed on the scaffolded app:\n'
          '$verifyOut\n$verifyErr',
    );
    expect(verifyOut.toString(), contains('verify passed'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// Injects the resolved `zuraffa` / `zuraffa_core` overrides into a scaffolded
/// app before its first `dart pub get`, then delegates to [inner].
///
/// The scaffold emitter writes the pubspec and resolves it in one command, so
/// the override has to land between the two: this seam is that moment. Later
/// `pub get` calls (from `zfa verify`) see the overrides already in the file.
final class _OverrideBeforePubGet implements ZfaProcessManager {
  _OverrideBeforePubGet(this.inner, this.roots);

  final ZfaProcessManager inner;
  final ({Directory zuraffa, Directory zuraffaCore}) roots;

  void _prepare(String? workingDirectory, List<String> arguments) {
    if (workingDirectory == null) return;
    if (arguments.length < 2 ||
        arguments[0] != 'pub' ||
        arguments[1] != 'get') {
      return;
    }
    overrideLayerLine(
      Directory(workingDirectory),
      zuraffaRoot: roots.zuraffa,
      zuraffaCoreRoot: roots.zuraffaCore,
    );
    _overrideHostedZorphyAnnotation(Directory(workingDirectory));
  }

  /// The zorphy-5 migration shim (issue #2682): the path-overridden zuraffa
  /// fixture (8.0.0-dev.72) still declares the zorphy-3 annotation line while
  /// the scaffolded app pins `zorphy_annotation: ^5.0.0` — force the
  /// annotation package graph-wide, hosted, matching the root pubspec shim.
  /// Idempotent: an existing `zorphy_annotation` override is left alone.
  void _overrideHostedZorphyAnnotation(Directory project) {
    final pubspec = File('${project.path}/pubspec.yaml');
    final source = pubspec.readAsStringSync();
    final document = loadYaml(source);
    final overrides = document is YamlMap
        ? document['dependency_overrides']
        : null;
    if (overrides is YamlMap && overrides['zorphy_annotation'] != null) return;
    final entry = '  zorphy_annotation: ^5.0.0\n';
    final header = RegExp(
      r'^dependency_overrides:[ \t]*$',
      multiLine: true,
    ).firstMatch(source);
    if (header == null) {
      final separator = source.endsWith('\n') ? '' : '\n';
      pubspec.writeAsStringSync(
        '$source${separator}dependency_overrides:\n$entry',
      );
      return;
    }
    final insertAt = source.indexOf('\n', header.end) + 1;
    pubspec.writeAsStringSync(
      '${source.substring(0, insertAt)}$entry${source.substring(insertAt)}',
    );
  }

  @override
  Future<ZfaProcessResult> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    Duration? timeout,
  }) {
    _prepare(workingDirectory, arguments);
    return inner.run(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
      timeout: timeout,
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
  }) {
    _prepare(workingDirectory, arguments);
    return inner.runSync(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
    );
  }

  @override
  Future<ZfaProcess> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) {
    _prepare(workingDirectory, arguments);
    return inner.start(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
    );
  }

  @override
  bool canRun(String executable) => inner.canRun(executable);
}
