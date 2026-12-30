/// The compiled-child contract for every `zfa` subprocess (the no-JIT
/// policy).
///
/// Spawning `dart <path>/bin/zfa.dart` pays the Dart VM front-end plus a
/// full-package JIT compile before the child runs a single command. So when
/// the driver is running from source, the source is compiled ONCE with
/// `dart build cli` into the bundle
/// `<sourceRoot>/.dart_tool/zfa_cli_bin/zfa_exe/` and every child spawns
/// `<slot>/bin/<entrypoint>` instead.
///
/// `dart build cli` (by design over `dart compile exe`) supports build hooks:
/// `zuraffa_core` reaches `sqlite3`, whose native-asset `hook/build.dart`
/// makes `dart compile exe` refuse the build in Dart 3.14. The build is still
/// AOT — the bundle binary is the same AOT executable — but it also carries
/// the native shared libraries beside it.
///
/// Failures are LOUD: a compile that cannot happen throws
/// [ZfaCompilationException] rather than degrading to a JIT spawn. The one
/// escape hatch is `ZFA_ALLOW_JIT=1`, read per call, for environments that
/// genuinely cannot run `dart build cli`.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../core/errors/zfa_misuse_error.dart';
import 'process_manager.dart';

/// The explicit JIT escape hatch. Exactly `1` downgrades a `.dart`
/// entrypoint to a VM spawn (with one warning line); anything else keeps
/// the compiled-child policy. Default off.
const String kZfaAllowJitEnv = 'ZFA_ALLOW_JIT';

/// Timeout scale for subprocess budgets. Missing, unparsable, non-finite or
/// below-1.0 values read as 1.0 — the scale only ever RELAXES a budget.
const String kZfaTimeoutScaleEnv = 'ZFA_TEST_TIMEOUT_SCALE';

/// Base compile budget before the scale is applied. A cold `dart build cli`
/// bundle for this package runs build hooks and takes minutes, not seconds.
const Duration kZfaCompileBaseTimeout = Duration(minutes: 5);

/// Directory (relative to the source root) holding the compiled entrypoint
/// and its build lock.
const List<String> kZfaBinaryCacheDir = ['.dart_tool', 'zfa_cli_bin'];

/// Directory name of the cached compiled entrypoint bundle.
const String kZfaBinaryName = 'zfa_exe';

/// File name of the advisory build lock inside the cache directory.
const String kZfaBuildLockName = 'build.lock';

/// A compile that could not produce a usable artifact.
///
/// Carries everything needed to reproduce by hand; there is deliberately no
/// fallback to a JIT spawn.
class ZfaCompilationException implements Exception {
  ZfaCompilationException({
    required this.reason,
    required this.command,
    required this.exitCode,
    this.stderrTail = '',
  });

  /// Why the compile was refused (failed, timed out, wrote no artifact).
  final String reason;

  /// The exact command line that was attempted.
  final String command;

  /// The compile child's exit code (`-1` for a deadline kill).
  final int exitCode;

  /// The last few lines of the compiler's output, so the real diagnostic is
  /// visible instead of a megabyte of progress spam.
  final String stderrTail;

  @override
  String toString() {
    final tail = stderrTail.trimRight();
    return 'ZfaCompilationException: $reason (exit $exitCode)\n'
        '  command: $command'
        '${tail.isEmpty ? '' : '\n  stderr:\n$tail'}';
  }
}

/// Resolution and AOT compilation of the zfa entrypoint.
///
/// The surface is static and side-effect free apart from the cache it
/// writes: the one static counter below is per-isolate (Dart statics are not
/// shared across isolates) and only uniquifies temp-directory names, so
/// parallel test files and nested CLI runs contend only through the on-disk
/// build lock.
abstract final class ZfaExecutable {
  /// Monotonic counter folded into [attemptId] alongside the PID and the
  /// microsecond timestamp. Isolates share a PID, so two attempts can stamp
  /// the same microsecond and previously collided on the temp directory name
  /// (issue #2088).
  static int _attemptCounter = 0;

  /// Whether [path] names a Dart SOURCE entrypoint. Anything else — a
  /// compiled executable, a snapshot, a scripted fake bin — spawns directly.
  static bool isDartScript(String path) => path.endsWith('.dart');

  /// The argv for a zfa child: `[entry, ...args]` for a compiled entrypoint
  /// and a [StateError] for a source one, except under the escape hatch,
  /// where the VM prefix is allowed.
  static List<String> commandFor(
    String entry,
    List<String> args, {
    Map<String, String>? environment,
  }) {
    if (!isDartScript(entry)) return [entry, ...args];
    final env = environment ?? Platform.environment;
    if (env[kZfaAllowJitEnv] == '1') return ['dart', entry, ...args];
    throw ZfaMisuseError(
      'refusing to spawn the zfa CLI in JIT mode: "$entry" is a Dart source '
      'entrypoint and no compiled artifact was used',
      fixHint:
          'resolve the entrypoint through ZfaExecutable.ensureCompiled, or set '
          '$kZfaAllowJitEnv=1 in a degraded environment that cannot run '
          '`dart build cli`',
    );
  }

  /// Resolve [candidate] to a spawnable entrypoint.
  ///
  /// * a non-`.dart` candidate is returned unchanged;
  /// * a `.dart` candidate under [kZfaAllowJitEnv] is returned unchanged
  ///   after one warning line;
  /// * otherwise the candidate is compiled (once) into a `dart build cli`
  ///   bundle under `<sourceRoot>/.dart_tool/zfa_cli_bin/` and that bundle's
  ///   executable is returned.
  ///
  /// A compile that fails, times out or writes nothing throws
  /// [ZfaCompilationException]. [processManager] and [environment] are the
  /// seams: a test injects a fake manager and never invokes `dart build cli`.
  static Future<String> ensureCompiled(
    String candidate, {
    String? sourceRoot,
    ZfaProcessManager? processManager,
    Map<String, String>? environment,
    Duration? compileTimeout,
  }) async {
    if (!isDartScript(candidate)) return candidate;
    final env = environment ?? Platform.environment;
    if (env[kZfaAllowJitEnv] == '1') {
      stderr.writeln(
        '⚠️  $kZfaAllowJitEnv=1 — spawning $candidate through the Dart VM '
        '(JIT); the no-JIT policy requires a compiled zfa.',
      );
      return candidate;
    }
    final root =
        sourceRoot ?? sourceRootOf(candidate) ?? _anchorDirOf(candidate);
    return _compileCached(
      candidate: candidate,
      sourceRoot: root,
      processManager: processManager ?? kLocalZfaProcessManager,
      environment: env,
      compileTimeout: compileTimeout,
    );
  }

  /// The source root that anchors [candidate]'s compile cache, or null when
  /// the candidate sits inside no Dart package.
  ///
  /// A canonical `<root>/bin/zfa.dart` (or `bin/zuraffa.dart`) resolves to
  /// `<root>`; any other `.dart` candidate resolves to the nearest ancestor
  /// that holds a `pubspec.yaml`, so an explicit `--zfa-bin` override is
  /// compiled against its own package rather than a guessed root.
  static String? sourceRootOf(String candidate) {
    final normalized = p.normalize(candidate);
    final base = p.basename(normalized);
    if (base == 'zfa.dart' || base == 'zuraffa.dart') {
      final dir = p.dirname(normalized);
      if (p.basename(dir) == 'bin') return p.dirname(dir);
    }
    return _packageRootAbove(normalized);
  }

  /// The last-resort anchor for a `.dart` candidate with no package above
  /// it: a standalone script is still compiled, against its own directory.
  static String _anchorDirOf(String candidate) =>
      p.dirname(p.absolute(p.normalize(candidate)));

  /// The nearest ancestor of [candidate] carrying a `pubspec.yaml`.
  static String? _packageRootAbove(String candidate) {
    var dir = p.dirname(p.absolute(p.normalize(candidate)));
    while (true) {
      if (File(p.join(dir, 'pubspec.yaml')).existsSync()) return dir;
      final parent = p.dirname(dir);
      if (parent == dir) return null;
      dir = parent;
    }
  }

  /// Whether [candidate] is the canonical package entrypoint of
  /// [sourceRoot] — the one shape that shares the [kZfaBinaryName] slot.
  static bool _isCanonicalEntrypoint(String candidate, String sourceRoot) {
    final normalized = p.normalize(candidate);
    if (p.dirname(normalized) != p.normalize(p.join(sourceRoot, 'bin'))) {
      return false;
    }
    final base = p.basename(normalized);
    return base == 'zfa.dart' || base == 'zuraffa.dart';
  }

  /// A short, stable digest of [text] (FNV-1a, 8 hex chars) so each
  /// non-canonical entrypoint gets its own cache slot without pulling a
  /// crypto package into a pure service.
  static String _shortDigest(String text) {
    // Computed with BigInt so the literals stay representable under
    // dart2js, and rendered as unsigned hex.
    var hash = BigInt.parse('cbf29ce484222325', radix: 16);
    final prime = BigInt.parse('100000001b3', radix: 16);
    final mask = BigInt.parse('ffffffffffffffff', radix: 16);
    for (final unit in text.codeUnits) {
      hash ^= BigInt.from(unit);
      hash = (hash * prime) & mask;
    }
    return hash.toRadixString(16).padLeft(16, '0').substring(0, 8);
  }

  /// Compile [candidate] into the shared cache, reusing a fresh artifact.
  static Future<String> _compileCached({
    required String candidate,
    required String sourceRoot,
    required ZfaProcessManager processManager,
    required Map<String, String> environment,
    Duration? compileTimeout,
  }) async {
    final cacheDir = Directory(
      p.join(sourceRoot, p.joinAll(kZfaBinaryCacheDir)),
    );
    final slotName = _isCanonicalEntrypoint(candidate, sourceRoot)
        ? kZfaBinaryName
        : '${kZfaBinaryName}_${_shortDigest(p.normalize(candidate))}';
    final artifactStem = p.basenameWithoutExtension(p.normalize(candidate));
    // Windows appends .exe to the AOT binary name (issue #2088).
    final binaryName = Platform.isWindows ? '$artifactStem.exe' : artifactStem;
    final slotDir = Directory(p.join(cacheDir.path, slotName));
    final exePath = p.join(slotDir.path, 'bin', binaryName);
    final exeFile = File(exePath);

    if (exeFile.existsSync() && !_isStale(exeFile, candidate, sourceRoot)) {
      return exePath;
    }

    await cacheDir.create(recursive: true);

    // Serialize the build across every process sharing this cache; renaming
    // the finished bundle into place is what keeps a partial bundle from
    // being exec'd.
    RandomAccessFile? lock;
    try {
      lock = await _acquireLock(File(p.join(cacheDir.path, kZfaBuildLockName)));
      if (exeFile.existsSync() && !_isStale(exeFile, candidate, sourceRoot)) {
        return exePath;
      }

      // One attempt directory per compile: isolates in one test process share
      // the PID, so the advisory file lock does not serialize them, and a
      // shared output directory would let one attempt delete the other's
      // in-progress bundle. The leaf keeps the `$slotName.tmp` name.
      final attemptId =
          '${pid}_${DateTime.now().microsecondsSinceEpoch}_${_attemptCounter++}';
      final attemptDir = Directory(
        p.join(cacheDir.path, '$slotName.attempt_$attemptId'),
      );
      final tmpDir = Directory(p.join(attemptDir.path, '$slotName.tmp'));

      final argv = [
        'dart',
        'build',
        'cli',
        '--target',
        candidate,
        '--output',
        tmpDir.path,
      ];
      final budget = _compileTimeout(environment, override: compileTimeout);
      final ZfaProcessResult result;
      ZfaProcess? child;
      try {
        // `Process.run` cannot terminate its child when the future times out,
        // so a slow compile leaked `dart build cli` and raced the temp-dir
        // cleanup. A live child can be killed, and its exit awaited.
        child = await processManager.start(
          argv.first,
          argv.skip(1).toList(),
          workingDirectory: sourceRoot,
        );
        final stdoutText = child.stdout.transform(utf8.decoder).join();
        final stderrText = child.stderr.transform(utf8.decoder).join();
        final exitCode = await child.exitCode.timeout(budget);
        result = ZfaProcessResult(
          exitCode: exitCode,
          stdout: await stdoutText,
          stderr: await stderrText,
        );
      } on TimeoutException {
        final timedOut = child;
        if (timedOut != null) {
          timedOut.kill();
          // Wait for the child to actually die before deleting the directory
          // it was writing, so it cannot recreate or keep writing to it.
          try {
            await timedOut.exitCode.timeout(const Duration(seconds: 5));
          } on TimeoutException {
            // It ignored the kill; the host reaps the pid eventually.
          }
        }
        _deleteQuietly(attemptDir);
        throw ZfaCompilationException(
          reason:
              'dart build cli exceeded its '
              '${budget.inMilliseconds}ms budget (raise it '
              'with $kZfaTimeoutScaleEnv)',
          command: argv.join(' '),
          exitCode: -1,
        );
      }

      if (result.exitCode != 0) {
        _deleteQuietly(attemptDir);
        throw ZfaCompilationException(
          reason: 'dart build cli failed',
          command: argv.join(' '),
          exitCode: result.exitCode,
          stderrTail: _tail(
            result.stderr.trim().isEmpty ? result.stdout : result.stderr,
          ),
        );
      }
      final builtDir = Directory(p.join(tmpDir.path, 'bundle'));
      final builtExe = File(p.join(builtDir.path, 'bin', binaryName));
      if (!builtExe.existsSync()) {
        _deleteQuietly(attemptDir);
        throw ZfaCompilationException(
          reason:
              'dart build cli reported success but wrote no artifact at '
              '"${builtExe.path}"',
          command: argv.join(' '),
          exitCode: 0,
          stderrTail: _tail(result.stderr),
        );
      }
      // Swap the finished bundle into the slot. The previous slot is moved
      // aside first so the replacement is a directory rename, not a merge
      // into stale files, and a failure mid-swap leaves the old bundle under
      // `.old` instead of half-deleted.
      final oldDir = Directory(
        p.join(cacheDir.path, '$slotName.old_$attemptId'),
      );
      if (FileSystemEntity.isFileSync(slotDir.path)) {
        // A pre-bundle cache entry (a bare `dart compile exe` binary) sits at
        // the slot path; it is stale by definition and must not block the
        // directory rename.
        File(slotDir.path).deleteSync();
      } else if (slotDir.existsSync()) {
        try {
          slotDir.renameSync(oldDir.path);
        } on FileSystemException {
          // Another isolate swapped the slot first; its bundle is as fresh.
        }
      }
      try {
        builtDir.renameSync(slotDir.path);
      } on Object {
        if (oldDir.existsSync() && !slotDir.existsSync()) {
          // The swap failed after the previous bundle was moved aside. Put it
          // back so a failed swap never leaves the cache without a bundle at
          // the slot path (issue #2088); the new compile did not land, so the
          // failure still surfaces.
          oldDir.renameSync(slotDir.path);
          rethrow;
        }
        if (!exeFile.existsSync()) rethrow;
        // A concurrent writer won the slot; keep its bundle and drop ours.
        _deleteQuietly(builtDir);
      }
      _deleteQuietly(oldDir);
      _deleteQuietly(attemptDir);
      return exePath;
    } finally {
      await lock?.close();
    }
  }

  /// True when the cached binary is older than the entrypoint, the source
  /// root's `pubspec.yaml`/`pubspec.lock`, or any file under its `lib/`,
  /// `bin/` or `hook/` — i.e. the binary no longer reflects this tree.
  static bool _isStale(File exeFile, String candidate, String sourceRoot) {
    final builtAt = exeFile.lastModifiedSync();
    for (final path in [
      candidate,
      p.join(sourceRoot, 'pubspec.yaml'),
      p.join(sourceRoot, 'pubspec.lock'),
    ]) {
      final file = File(path);
      if (file.existsSync() && file.lastModifiedSync().isAfter(builtAt)) {
        return true;
      }
    }
    for (final dir in ['lib', 'bin', 'hook']) {
      final dirPath = p.join(sourceRoot, dir);
      if (!Directory(dirPath).existsSync()) continue;
      for (final entity in Directory(dirPath).listSync(recursive: true)) {
        if (entity is File && entity.lastModifiedSync().isAfter(builtAt)) {
          return true;
        }
      }
    }
    return false;
  }

  /// The compile budget: [kZfaCompileBaseTimeout] scaled by
  /// [kZfaTimeoutScaleEnv]. Garbage values read as 1.0.
  static Duration _compileTimeout(
    Map<String, String> environment, {
    Duration? override,
  }) {
    if (override != null) return override;
    final raw = environment[kZfaTimeoutScaleEnv]?.trim();
    final parsed = raw == null ? null : double.tryParse(raw);
    final scale = (parsed == null || !parsed.isFinite || parsed < 1.0)
        ? 1.0
        : parsed;
    return Duration(
      milliseconds: (kZfaCompileBaseTimeout.inMilliseconds * scale).round(),
    );
  }

  /// Acquire an exclusive advisory lock on [lockFile] so the lock dies with
  /// the process instead of needing cleanup after a crash.
  static Future<RandomAccessFile> _acquireLock(File lockFile) async {
    final deadline = DateTime.now().add(const Duration(minutes: 5));
    while (true) {
      RandomAccessFile? file;
      try {
        file = await lockFile.open(mode: FileMode.write);
        file.lockSync();
        return file;
      } on Object {
        await file?.close();
        if (DateTime.now().isAfter(deadline)) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  }

  static void _deleteQuietly(FileSystemEntity entity) {
    try {
      if (entity.existsSync()) entity.deleteSync(recursive: true);
    } on IOException {
      // Best effort: the compile already failed, and the exception below is
      // the report the caller acts on.
    }
  }

  /// The last [lines] lines of [text].
  static String _tail(String text, {int lines = 20}) {
    final all = text.trimRight().split('\n');
    if (all.length <= lines) return all.join('\n');
    return all.sublist(all.length - lines).join('\n');
  }
}
