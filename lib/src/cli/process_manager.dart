/// The one process-spawn seam for this package (zuraffa_codegen#159).
///
/// Every subprocess the generator launches — `dart pub get`, `dart analyze`,
/// `git rev-parse`, the mutation gate's test command, an external plugin — goes
/// through a [ZfaProcessManager]. Before this file existed each caller reached
/// for `dart:io`'s process spawners directly, so every test of a spawn path
/// either really spawned `dart` (slow, machine-dependent) or was not written
/// at all.
///
/// **Provenance.** The interface follows the *shape* of `package:process` 5.0.6
/// (`dart-lang/tools`): an abstract manager with `run` / `runSync` / `start` /
/// `canRun`, a local implementation over `dart:io`, and a result value type.
/// The dependency is deliberately NOT taken: `package:process` is 683 lines
/// across 5 files and imports `file` (5,512) and `platform` (2,471) — ~8,700
/// transitive lines, including the pluggable filesystem `zuraffa_core`
/// declined in favour of its own seam. This is a clean-room port of the shape
/// in roughly a hundred lines, so a future reader can compare the two APIs
/// directly.
///
/// **No tree kill.** `package:process` offers `killPid` with process-group
/// teardown. `dart:io` cannot `setpgid`, so [ZfaProcess.kill] reaps **the child
/// pid only** — a grandchild keeps running. A caller that needs a whole process
/// tree torn down goes through `scripts/bounded-command.sh`, which owns its
/// process group, never through this seam.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// The finished outcome of one child process.
final class ZfaProcessResult {
  const ZfaProcessResult({
    required this.exitCode,
    this.stdout = '',
    this.stderr = '',
  });

  /// The child's exit code.
  ///
  /// A child killed by a signal reports the negated signal number (`-15` for
  /// SIGTERM), exactly as `dart:io` reports it — never `-1`.
  final int exitCode;

  /// Everything the child wrote to stdout, decoded as UTF-8.
  final String stdout;

  /// Everything the child wrote to stderr, decoded as UTF-8.
  final String stderr;
}

/// A child process this package started, as data.
///
/// A value type rather than a `dart:io` `Process`, so a fake can stand in for a
/// real child: [stdout] / [stderr] are byte streams, [exitCode] settles once,
/// [writeLine] appends one line to the child's stdin and flushes it, and [kill]
/// terminates the child pid (never a process tree — see the library doc).
final class ZfaProcess {
  const ZfaProcess({
    required this.pid,
    required this.stdout,
    required this.stderr,
    required this.exitCode,
    required this.writeLine,
    required this.closeStdin,
    required this.kill,
  });

  /// The child's process id.
  final int pid;

  /// The child's standard output.
  final Stream<List<int>> stdout;

  /// The child's standard error.
  final Stream<List<int>> stderr;

  /// The exit code, once the child has exited.
  final Future<int> exitCode;

  /// Writes [line] to the child's stdin followed by a newline, then flushes.
  final Future<void> Function(String line) writeLine;

  /// Closes the child's stdin, signalling EOF.
  final Future<void> Function() closeStdin;

  /// Terminates the child pid. A grandchild survives: `dart:io` cannot
  /// `setpgid`, so tree teardown belongs to `scripts/bounded-command.sh`.
  final void Function() kill;
}

/// Starts and observes child processes.
///
/// Inject this instead of calling `dart:io`'s `Process` directly: the whole
/// spawn surface then runs under a fake in tests and under
/// [LocalZfaProcessManager] in production.
///
/// The `dart:io` contract that survives the seam: [run] and [runSync] throw
/// [ProcessException] when the executable cannot be started at all, exactly as
/// `dart:io` answers a child that cannot be launched, so a caller that already
/// catches it keeps working.
abstract interface class ZfaProcessManager {
  /// Runs [executable] to completion and captures its output.
  ///
  /// With [timeout] set, a child that has not exited by then is killed
  /// (SIGTERM, then SIGKILL after a short grace) and a [TimeoutException] is
  /// thrown. The default `null` waits forever, exactly as before the
  /// parameter existed.
  Future<ZfaProcessResult> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    Duration? timeout,
  });

  /// [run], blocking the calling isolate until the child exits.
  ZfaProcessResult runSync(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  });

  /// Starts [executable] and hands back the live child for a protocol exchange
  /// over its stdio (an external plugin's JSON-RPC, for instance).
  Future<ZfaProcess> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  });

  /// Whether [executable] is startable: an absolute or relative path naming an
  /// executable regular file, or a bare name found on `PATH`.
  ///
  /// On POSIX a file counts only when it carries an execute bit; Windows has no
  /// execute bit, so existence is the answer there. An empty `PATH` entry means
  /// the current directory, exactly as `which` reads it.
  ///
  /// Best effort and advisory — it answers for the shapes this package spawns
  /// (`dart`, `flutter`, `git`, a plugin binary). It does not consult
  /// `PATHEXT` on Windows, because nothing here spawns an extension-less
  /// Windows script.
  bool canRun(String executable);
}

/// The real manager: the only place in this package that touches `dart:io`'s
/// process spawners — `run`, `runSync` and `start`.
final class LocalZfaProcessManager implements ZfaProcessManager {
  const LocalZfaProcessManager();

  /// The decoder for every child's output, on every path: UTF-8 with malformed
  /// bytes replaced, never thrown.
  ///
  /// `Process.run` decodes with the host's [systemEncoding] by default, so the
  /// same child answered a different string depending only on whether a
  /// timeout was passed. Both paths decode explicitly instead, and the answer
  /// no longer depends on the host locale.
  static const Encoding _outputEncoding = Utf8Codec(allowMalformed: true);

  /// How long a killed child gets between the polite SIGTERM and SIGKILL.
  static const Duration _killGrace = Duration(seconds: 2);

  /// How long the pipes get to reach EOF once the child has exited.
  ///
  /// A grandchild that inherited stdout/stderr keeps the write end open after
  /// the child is gone, so the stream never closes. The bytes read so far are
  /// kept either way; only the wait for EOF is bounded.
  static const Duration _drainGrace = Duration(seconds: 5);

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
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
    );
    // `Process.run` closes the child's stdin; a started child that reads stdin
    // would otherwise wait forever for input nobody sends.
    unawaited(process.stdin.close().catchError((Object _) {}));
    final stdoutCapture = _PipeCapture(process.stdout);
    final stderrCapture = _PipeCapture(process.stderr);
    final int exitCode;
    try {
      exitCode = timeout == null
          ? await process.exitCode
          : await process.exitCode.timeout(timeout);
    } on TimeoutException {
      await _kill(process);
      // The pipes may never close (a grandchild holds them) and nobody will
      // read them: release them instead of draining.
      await stdoutCapture.cancel();
      await stderrCapture.cancel();
      throw TimeoutException(
        '"$executable" did not exit within ${timeout!.inMilliseconds}ms',
        timeout,
      );
    }
    final drained = await Future.wait([stdoutCapture.done, stderrCapture.done])
        .then((_) => true)
        .timeout(_drainGrace, onTimeout: () => false);
    if (!drained) {
      await stdoutCapture.cancel();
      await stderrCapture.cancel();
    }
    return ZfaProcessResult(
      exitCode: exitCode,
      stdout: stdoutCapture.text,
      stderr: stderrCapture.text,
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
    final result = Process.runSync(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
      stdoutEncoding: _outputEncoding,
      stderrEncoding: _outputEncoding,
    );
    return _resultOf(result);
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
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
    );
    return ZfaProcess(
      pid: process.pid,
      stdout: process.stdout,
      stderr: process.stderr,
      exitCode: process.exitCode,
      writeLine: (line) async {
        process.stdin.writeln(line);
        await process.stdin.flush();
      },
      closeStdin: () => process.stdin.close(),
      kill: process.kill,
    );
  }

  @override
  bool canRun(String executable) {
    if (executable.isEmpty) return false;
    if (p.isAbsolute(executable) || p.split(executable).length > 1) {
      return _isRunnableFile(executable);
    }
    final path = Platform.environment['PATH'] ?? '';
    for (final entry in path.split(Platform.isWindows ? ';' : ':')) {
      // POSIX: an empty PATH entry is the current directory.
      if (_isRunnableFile(p.join(entry.isEmpty ? '.' : entry, executable))) {
        return true;
      }
    }
    return false;
  }

  /// A regular file this process may execute; Windows answers on existence
  /// alone because it has no execute bit.
  static bool _isRunnableFile(String path) {
    final stat = File(path).statSync();
    if (stat.type != FileSystemEntityType.file) return false;
    return Platform.isWindows || stat.mode & 0x49 != 0; // 0o111
  }

  /// Terminates [process] and waits for it to be reaped.
  ///
  /// [Process.kill] alone is SIGTERM (TerminateProcess on Windows), and the
  /// wait after it is unbounded: a child that traps or ignores SIGTERM would
  /// keep `exitCode` pending forever and the timeout would never surface as a
  /// [TimeoutException]. The grace is bounded, then SIGKILL settles it.
  static Future<void> _kill(Process process) async {
    process.kill();
    try {
      await process.exitCode.timeout(_killGrace);
    } on TimeoutException {
      process.kill(ProcessSignal.sigkill);
      await process.exitCode;
    }
  }

  static ZfaProcessResult _resultOf(ProcessResult result) => ZfaProcessResult(
    exitCode: result.exitCode,
    stdout: '${result.stdout}',
    stderr: '${result.stderr}',
  );
}

/// The manager every caller falls back to when no seam was injected.
///
/// One instance, so the package has exactly one `LocalZfaProcessManager`
/// construction site and a test can assert that the production default is the
/// real one.
const ZfaProcessManager kLocalZfaProcessManager = LocalZfaProcessManager();

/// Drains one child pipe into memory while keeping the partial text readable.
///
/// A plain `stream.join()` future cannot be cancelled and carries no partial
/// answer: a pipe held open by a grandchild would hang the caller and lose
/// everything already read. This keeps the decoded text so far and exposes a
/// cancellable subscription instead.
final class _PipeCapture {
  _PipeCapture(Stream<List<int>> stream) {
    _subscription = stream
        .transform(LocalZfaProcessManager._outputEncoding.decoder)
        .listen(
          _buffer.write,
          onError: (Object _) => _finish(),
          onDone: _finish,
          cancelOnError: true,
        );
  }

  final StringBuffer _buffer = StringBuffer();
  final Completer<void> _done = Completer<void>();
  late final StreamSubscription<String> _subscription;

  /// Everything decoded so far.
  String get text => _buffer.toString();

  /// Settles when the pipe reaches EOF, errors, or the capture is cancelled.
  Future<void> get done => _done.future;

  /// Stops reading. The pipe itself may stay open in a grandchild.
  Future<void> cancel() async {
    await _subscription.cancel();
    _finish();
  }

  void _finish() {
    if (!_done.isCompleted) _done.complete();
  }
}
