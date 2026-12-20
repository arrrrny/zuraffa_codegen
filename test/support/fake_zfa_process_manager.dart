import 'dart:async';

import 'package:zuraffa_codegen/src/cli/process_manager.dart';

/// One recorded call a [FakeZfaProcessManager] answered.
typedef ZfaInvocation = ({
  String executable,
  List<String> arguments,
  String? workingDirectory,
  Map<String, String>? environment,
  bool includeParentEnvironment,
  bool runInShell,
  Duration? timeout,
});

/// Answers one [FakeZfaProcessManager] call.
///
/// Return a [ZfaProcessResult] for an ordinary child, or throw a
/// `ProcessException` to reproduce an executable that cannot be started at all
/// (the `dart:io` contract the seam preserves).
typedef FakeZfaRun = FutureOr<ZfaProcessResult> Function(
  String executable,
  List<String> arguments,
  String? workingDirectory,
);

/// Builds the live child a scripted [FakeZfaProcessManager.start] hands back.
typedef FakeZfaStart = FutureOr<ZfaProcess> Function(
  String executable,
  List<String> arguments,
  String? workingDirectory,
);

/// A [ZfaProcessManager] that spawns nothing.
///
/// Scripted per command through [onRun] / [onRunSync] / [onStart], and it
/// records every call in [invocations] — argv, working directory, environment
/// and the shell flags — so a test can assert exactly what was handed to a
/// child. Unscripted calls answer
/// [defaultExitCode] with empty output, which is the "every step succeeds"
/// baseline the compiles-clean gate starts from.
final class FakeZfaProcessManager implements ZfaProcessManager {
  FakeZfaProcessManager({
    this.onRun,
    this.onRunSync,
    this.onStart,
    this.defaultExitCode = 0,
    Map<String, bool> runnable = const {},
    this.defaultCanRun = true,
  }) : _runnable = runnable;

  /// A fake where every command succeeds and canRun answers [defaultCanRun].
  FakeZfaProcessManager.succeeding({this.defaultCanRun = true})
    : onRun = null,
      onRunSync = null,
      onStart = null,
      defaultExitCode = 0,
      _runnable = const {};

  /// Answers [run]; null means "succeed with [defaultExitCode]".
  final FakeZfaRun? onRun;

  /// Answers [runSync]; null falls back to [onRun], then to
  /// [defaultExitCode].
  final FakeZfaRun? onRunSync;

  /// Answers [start]; null is a programming error — a test that starts a live
  /// child must script it.
  final FakeZfaStart? onStart;

  /// The exit code an unscripted [run] / [runSync] answers.
  final int defaultExitCode;

  /// What [canRun] answers for a name it was given explicitly.
  final Map<String, bool> _runnable;

  /// What [canRun] answers for a name absent from [_runnable].
  final bool defaultCanRun;

  /// Every call this fake answered, in call order.
  final List<ZfaInvocation> invocations = [];

  /// The argv of every recorded call — `[executable, ...arguments]`.
  List<List<String>> get commands => [
    for (final call in invocations) [call.executable, ...call.arguments],
  ];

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
    invocations.add((
      executable: executable,
      arguments: List<String>.unmodifiable(arguments),
      workingDirectory: workingDirectory,
      environment: environment == null
          ? null
          : Map<String, String>.unmodifiable(environment),
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
      timeout: timeout,
    ));
    final handler = onRun;
    if (handler == null) {
      return ZfaProcessResult(exitCode: defaultExitCode);
    }
    return handler(executable, arguments, workingDirectory);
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
    invocations.add((
      executable: executable,
      arguments: List<String>.unmodifiable(arguments),
      workingDirectory: workingDirectory,
      environment: environment == null
          ? null
          : Map<String, String>.unmodifiable(environment),
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
      timeout: null,
    ));
    final handler = onRunSync ?? onRun;
    if (handler == null) {
      return ZfaProcessResult(exitCode: defaultExitCode);
    }
    final answer = handler(executable, arguments, workingDirectory);
    if (answer is ZfaProcessResult) return answer;
    throw StateError(
      'FakeZfaProcessManager.runSync needs a synchronous answer; script '
      'onRunSync with a plain ZfaProcessResult',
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
  }) async {
    invocations.add((
      executable: executable,
      arguments: List<String>.unmodifiable(arguments),
      workingDirectory: workingDirectory,
      environment: environment == null
          ? null
          : Map<String, String>.unmodifiable(environment),
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
      timeout: null,
    ));
    final handler = onStart;
    if (handler == null) {
      throw StateError(
        'FakeZfaProcessManager.start is not scripted: pass onStart to hand '
        'back a ZfaProcess',
      );
    }
    return handler(executable, arguments, workingDirectory);
  }

  @override
  bool canRun(String executable) => _runnable[executable] ?? defaultCanRun;
}
