/// The compiled-child contract for every `zfa` subprocess (the no-JIT
/// policy).
///
/// Spawning `dart <path>/bin/zfa.dart` pays the Dart VM front-end plus a
/// full-package JIT compile before the child runs a single command. So when
/// the driver is running from source, the source is built ONCE into
/// `<sourceRoot>/.dart_tool/zfa_cli_bin/` and every child spawns that
/// artifact instead.
///
/// Package entrypoints build as a CLI bundle through `dart build cli` (the
/// only compiler path that supports packages with native-asset build hooks,
/// such as `sqlite3`); a standalone `.dart` script with no enclosing package
/// has no hooks and still builds with `dart compile exe`.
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

/// Base build budget before the scale is applied.
const Duration kZfaCompileBaseTimeout = Duration(seconds: 300);

/// Directory (relative to the source root) holding the built entrypoint
/// and its build lock.
const List<String> kZfaBinaryCacheDir = ['.dart_tool', 'zfa_cli_bin'];

/// Slot name of the cached compiled entrypoint.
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
/// writes: no process-global mutable state, so parallel test files and
/// nested CLI runs contend only through the on-disk build lock.
abstract final class ZfaExecutable {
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
  /// * otherwise the candidate is AOT compiled (once) into
  ///   `<sourceRoot>/.dart_tool/zfa_cli_bin/` and that artifact is returned.
  ///
  /// A compile that fails, times out or writes nothing throws
  /// [ZfaCompilationException]. [processManager] and [environment] are the
  /// seams: a test injects a fake manager and never invokes the compiler.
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

  /// The executable name `dart build cli` emits for [candidate] inside the
  /// bundle's `bin/` directory.
  static String _bundleExecutableName(String candidate) {
    final stem = p.basenameWithoutExtension(candidate);
    return Platform.isWindows ? '$stem.exe' : stem;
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
    final slotDir = p.join(cacheDir.path, slotName);
    final buildsBundle = File(p.join(sourceRoot, 'pubspec.yaml')).existsSync();
    final artifactPath = buildsBundle
        ? p.join(slotDir, 'bin', _bundleExecutableName(candidate))
        : slotDir;
    final artifactFile = File(artifactPath);

    if (artifactFile.existsSync() &&
        !_isStale(artifactFile, candidate, sourceRoot)) {
      return artifactPath;
    }

    await cacheDir.create(recursive: true);

    // Serialize the build across every process sharing this cache; the
    // atomic rename below is what keeps a partial artifact from being exec'd.
    RandomAccessFile? lock;
    try {
      lock = await _acquireLock(File(p.join(cacheDir.path, kZfaBuildLockName)));
      if (artifactFile.existsSync() &&
          !_isStale(artifactFile, candidate, sourceRoot)) {
        return artifactPath;
      }

      // Advisory file locks are per-process on POSIX, so two isolates in one
      // VM can enter this section together; a per-attempt temp path keeps
      // their builds from writing over each other.
      final tmpPath = p.join(
        cacheDir.path,
        '$slotName.tmp.$pid.${DateTime.now().microsecondsSinceEpoch}',
      );
      _deletePathQuietly(tmpPath);

      final argv = buildsBundle
          ? ['dart', 'build', 'cli', '-t', candidate, '-o', tmpPath]
          : ['dart', 'compile', 'exe', candidate, '--output', tmpPath];
      final toolName = buildsBundle ? 'dart build cli' : 'dart compile exe';
      final builtArtifact = buildsBundle
          ? p.join(tmpPath, 'bundle', 'bin', _bundleExecutableName(candidate))
          : tmpPath;
      final budget = _compileTimeout(environment, override: compileTimeout);
      final ZfaProcessResult result;
      ZfaProcess? child;
      try {
        // `Process.run` cannot terminate its child when the future times out,
        // so a slow build leaked the compiler and raced the temp-path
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
          // Wait for the child to actually die before deleting what it was
          // writing, so it cannot recreate or keep writing to it.
          try {
            await timedOut.exitCode.timeout(const Duration(seconds: 5));
          } on TimeoutException {
            // It ignored the kill; the host reaps the pid eventually.
          }
        }
        _deletePathQuietly(tmpPath);
        throw ZfaCompilationException(
          reason:
              '$toolName exceeded its '
              '${budget.inMilliseconds}ms budget (raise it '
              'with $kZfaTimeoutScaleEnv)',
          command: argv.join(' '),
          exitCode: -1,
        );
      }

      if (result.exitCode != 0) {
        _deletePathQuietly(tmpPath);
        throw ZfaCompilationException(
          reason: '$toolName failed',
          command: argv.join(' '),
          exitCode: result.exitCode,
          stderrTail: _tail(
            result.stderr.trim().isEmpty ? result.stdout : result.stderr,
          ),
        );
      }
      if (!File(builtArtifact).existsSync()) {
        _deletePathQuietly(tmpPath);
        throw ZfaCompilationException(
          reason:
              '$toolName reported success but wrote no artifact at '
              '"$builtArtifact"',
          command: argv.join(' '),
          exitCode: 0,
          stderrTail: _tail(result.stderr),
        );
      }
      if (artifactFile.existsSync() &&
          !_isStale(artifactFile, candidate, sourceRoot)) {
        _deletePathQuietly(tmpPath);
        return artifactPath;
      }
      _installArtifact(
        tmpPath: tmpPath,
        slotDir: slotDir,
        bundle: buildsBundle,
      );
      return artifactPath;
    } finally {
      await lock?.close();
    }
  }

  /// Replace [slotDir] with the freshly built artifact under [tmpPath].
  ///
  /// A bundled build moves the whole `bundle/` directory into place so the
  /// executable keeps its sibling `lib/` native libraries; a standalone build
  /// renames the single executable file.
  static void _installArtifact({
    required String tmpPath,
    required String slotDir,
    required bool bundle,
  }) {
    _deletePathQuietly(slotDir);
    if (bundle) {
      Directory(p.join(tmpPath, 'bundle')).renameSync(slotDir);
      _deletePathQuietly(tmpPath);
    } else {
      File(tmpPath).renameSync(slotDir);
    }
  }

  /// True when the cached binary is older than the entrypoint, the source
  /// root's `pubspec.yaml`/`pubspec.lock`, or any file under its `lib/` —
  /// i.e. the binary no longer reflects this tree.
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
    final libDir = Directory(p.join(sourceRoot, 'lib'));
    if (libDir.existsSync()) {
      for (final entity in libDir.listSync(recursive: true)) {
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

  static void _deletePathQuietly(String path) {
    try {
      final type = FileSystemEntity.typeSync(path);
      if (type == FileSystemEntityType.notFound) return;
      if (type == FileSystemEntityType.directory) {
        Directory(path).deleteSync(recursive: true);
      } else {
        File(path).deleteSync();
      }
    } on IOException {
      // Best effort: the build already failed (or is being replaced), and the
      // exception the caller sees names the real problem.
    }
  }

  /// The last [lines] lines of [text].
  static String _tail(String text, {int lines = 20}) {
    final all = text.trimRight().split('\n');
    if (all.length <= lines) return all.join('\n');
    return all.sublist(all.length - lines).join('\n');
  }
}
