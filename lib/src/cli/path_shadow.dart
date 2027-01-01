/// PATH-shadowing detection for the `zfa` CLI (issue #130).
///
/// The trap: `dart pub global activate zuraffa_codegen` installs the `zfa`
/// executable into `~/.pub-cache/bin`, but a retired `zuraffa` v7 already owns
/// a `zfa` shim in `~/.local/bin`. Whichever directory comes first on `PATH`
/// wins, so an operator typing `zfa` silently runs v7 with no warning from pub
/// and none from the tool.
///
/// [PathShadow] resolves every `zfa` on `PATH` in order. The first one that is
/// not the running executable is a shadow; [warning] names it and [fixLine]
/// tells the operator how to clear it. The detection is a pure function of the
/// environment and the running executable, so a test simulates a shadowing
/// binary by pointing `PATH` at a temp directory.
///
/// Whose `zfa` a candidate is comes from the header `dart pub global activate`
/// stamps on the shim (`# Package:` / `# Version:`) — a file read, not a
/// `--version` subprocess — because every activation writes into the ONE shared
/// `~/.pub-cache/bin`, so the header is the only place the owner is recorded
/// (issue #224). A shim naming this package at the running version IS this
/// tool; one naming it at another version is a stale activation and is reported
/// as such; the subprocess probe stays as the fallback for a compiled binary,
/// which carries no header.
///
/// Because detection reaches a finding by two routes, the remedy
/// ([fixLine]) is derived from the finding rather than printed as one fixed
/// sentence: only a pub-installed shim can be cleared by pub, while a compiled
/// binary has to be moved, disabled or aliased away.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'process_manager.dart';
import '../version.dart';

part 'path_shadow.zorphy.dart';

/// The package this tool publishes its `zfa` executable under.
///
/// A global-activation shim whose header names it runs THIS tool, so it must
/// never be reported as a shadow: that healthy install is the case the probe
/// is asked about most, and a false warning there would be worse than none.
const String zfaPackageName = 'zuraffa_codegen';

/// How much of a candidate file is read to find the pub shim header.
///
/// A global-activation shim is a ~600-byte shell script while a compiled `zfa`
/// binary is megabytes, so the cap keeps the probe from slurping a binary it
/// can only fall back to executing.
const int _shimHeaderBytes = 4096;

/// How long the `--version` probe may run before it is abandoned.
///
/// The probe executes a file this tool does not own, so it can block for any
/// reason the file likes (a wrapper waiting on the network, a shim whose `dart`
/// bootstrap stalls). `zfa --version` is a command other tooling calls in a
/// loop, so an unbounded spawn would hang the caller forever; a probe that
/// overruns degrades to a finding with no version, exactly as a missing binary
/// does (issue #224).
const Duration _probeTimeout = Duration(seconds: 5);

final RegExp _shimPackageLine = RegExp(
  r'^#\s*Package:\s*(\S+)\s*$',
  multiLine: true,
);

final RegExp _shimVersionLine = RegExp(
  r'^#\s*Version:\s*(\S+)\s*$',
  multiLine: true,
);

/// The verdict of one PATH-shadow probe.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `ShadowFinding`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $ShadowFinding {
  /// A shadow at [path] owned by [package] at [version], when known.
  const $ShadowFinding({required this.path, this.package, this.version});

  /// The shadowing `zfa` that resolves first on `PATH`.
  final String path;

  /// The package that owns the shadow (e.g. `zuraffa`), when known.
  final String? package;

  /// The shadow's version, when known (e.g. `7.6.1`).
  final String? version;
}

/// Resolves the `zfa` on `PATH` and reports a shadow when it is not this tool.
class PathShadow {
  PathShadow({
    Map<String, String>? environment,
    ZfaProcessManager? processManager,
    this.shadowedPackage,
    this.shadowedVersion,
    this.probeTimeout = _probeTimeout,
  }) : _environment = environment ?? Platform.environment,
       _processManager = processManager ?? kLocalZfaProcessManager;

  final Map<String, String> _environment;

  /// The seam the `--version` probe runs through, so a test observes the probe
  /// without a real shadowing binary on `PATH`.
  final ZfaProcessManager _processManager;

  /// How long one `--version` probe may run before it is abandoned.
  ///
  /// A seam rather than a constant only so a test can prove the degradation
  /// without waiting [_probeTimeout]; production never passes it.
  final Duration probeTimeout;

  /// The package the shadow belongs to, named in the warning when known.
  ///
  /// Left null by default: the first `zfa` on `PATH` is not necessarily the
  /// retired `zuraffa` v7, so naming a package we have not confirmed would
  /// misattribute the shadow. When null, [detect] tries to read the owner from
  /// the shadow itself and the warning falls back to a version-agnostic line.
  final String? shadowedPackage;

  /// The shadow's version, named in the warning when known.
  final String? shadowedVersion;

  /// The `PATH` separator for this platform.
  static String get _separator => Platform.isWindows ? ';' : ':';

  /// Every `PATH` entry, in order, empties dropped.
  List<String> get pathEntries {
    final raw = _environment['PATH'] ?? _environment['Path'] ?? '';
    return raw.split(_separator).where((e) => e.isNotEmpty).toList();
  }

  /// The first executable `zfa` resolvable on `PATH`, or null when none
  /// exists.
  ///
  /// A candidate has to be runnable to count: on POSIX that is the execute
  /// bit (`mode & 0x49` — owner, group or other), so a non-executable `zfa`
  /// is not a shadow; Windows resolves `zfa` through executable extensions
  /// instead of a POSIX mode bit, so it probes `zfa.exe`, `zfa.bat`,
  /// `zfa.cmd`, then the bare `zfa`.
  String? get firstZfa {
    final names = Platform.isWindows
        ? const <String>['zfa.exe', 'zfa.bat', 'zfa.cmd', 'zfa']
        : const <String>['zfa'];
    for (final dir in pathEntries) {
      for (final name in names) {
        final candidate = p.join(dir, name);
        if (_isExecutableZfa(candidate)) return candidate;
      }
    }
    return null;
  }

  /// Whether [candidate] is a runnable `zfa`: on POSIX an execute bit is
  /// set, on Windows any probed executable extension is present.
  static bool _isExecutableZfa(String candidate) {
    if (!File(candidate).existsSync()) return false;
    if (Platform.isWindows) return true;
    try {
      final mode = File(candidate).statSync().mode;
      return (mode & 0x49) != 0;
    } on FileSystemException {
      // Vanished between the existence check and the stat — not a candidate.
      return false;
    }
  }

  /// The shadow finding, or null when `zfa` resolves to this running tool.
  ///
  /// Asynchronous because the `--version` fallback spawns the candidate and a
  /// spawn this tool does not own has to be bounded — `Process.runSync` cannot
  /// time out, so the probe goes through the async seam.
  Future<ShadowFinding?> detect() async {
    final first = firstZfa;
    if (first == null) return null;
    if (_isThisExecutable(first)) return null;
    final header = _readShimHeader(first);
    // A shim owned by this package IS this tool — but only when it is the SAME
    // build. `~/.pub-cache/bin/zfa` left at an older activation while the
    // running tool is a dev checkout (`dart run bin/zfa.dart`) or a newer
    // compiled binary means typing `zfa` still runs the older generator, so a
    // version we can read and disagree with is reported instead of swallowed
    // (issue #130's silence).
    if (header?.package == zfaPackageName) {
      if (header?.version == packageVersion) return null;
      return ShadowFinding.fromTrusted(
        path: first,
        package: zfaPackageName,
        version: header?.version,
      );
    }
    // ONE probe spawn for the whole detection: it used to run twice (once for
    // the owner, once for the version), doubling the cost of a compiled-binary
    // shadow, and only when the file itself did not answer.
    final needsProbe =
        (shadowedPackage ?? header?.package) == null ||
        (shadowedVersion ?? header?.version) == null;
    final probed = needsProbe ? await _versionProbe(first) : null;
    final package = shadowedPackage ?? header?.package ?? _packageOf(probed);
    final version = shadowedVersion ?? header?.version ?? _versionOf(probed);
    return ShadowFinding.fromTrusted(
      path: first,
      package: package,
      version: version,
    );
  }

  /// Whether [candidate] is the currently running executable.
  ///
  /// Under `dart run bin/zfa.dart` (and `dart pub global run`) the running
  /// executable is the Dart VM, not the `zfa` script, so [Platform.script] —
  /// the resolved snapshot or source the VM loaded — is the only handle that
  /// matches the on-PATH shim. Compare both so a dev-mode self hit is not
  /// reported as a shadow (which would make `doctor --strict` exit 3 falsely).
  bool _isThisExecutable(String candidate) {
    final running = Platform.resolvedExecutable;
    if (running.isNotEmpty) {
      if (p.equals(candidate, running)) return true;
      try {
        if (p.canonicalize(candidate) == p.canonicalize(running)) return true;
      } on Object {
        // fall through to the script comparison
      }
    }
    final script = Platform.script;
    if (script.isScheme('file')) {
      final scriptPath = script.toFilePath();
      if (p.equals(candidate, scriptPath)) return true;
      try {
        if (p.canonicalize(candidate) == p.canonicalize(scriptPath)) {
          return true;
        }
      } on Object {
        return false;
      }
    }
    return false;
  }

  /// The owner a global-activation shim declares in its header, when the
  /// candidate is one.
  ///
  /// `dart pub global activate` writes EVERY executable into the one shared
  /// `~/.pub-cache/bin` and stamps each with `# Package:` / `# Version:` lines,
  /// so the header — not a `--version` subprocess — is the cheap, side-effect
  /// free answer to "whose `zfa` is this?". Returns null for anything that is
  /// not a shim (a compiled binary, an unreadable file), leaving the caller on
  /// the `--version` probe.
  ///
  /// Static because [fixLine] derives a remedy from a finding alone, and the
  /// file's own header is what decides whether pub can clear it.
  static ({String? package, String? version})? _readShimHeader(String path) {
    RandomAccessFile? handle;
    try {
      handle = File(path).openSync();
      if (handle.lengthSync() > _shimHeaderBytes) return null;
      final text = utf8.decode(
        handle.readSync(_shimHeaderBytes),
        allowMalformed: true,
      );
      final package = _shimPackageLine.firstMatch(text)?.group(1);
      if (package == null) return null;
      return (
        package: package,
        version: _shimVersionLine.firstMatch(text)?.group(1),
      );
    } on FileSystemException {
      return null;
    } finally {
      try {
        handle?.closeSync();
      } on FileSystemException {
        // A handle that could not close is already past its last read.
      }
    }
  }

  /// The package named on a recognised `--version` line, when known.
  ///
  /// Paired with [_versionOf] so one probe answer feeds both halves of a
  /// finding: the old shape called the probe once per half, spawning a
  /// compiled shadow twice for one `detect()`.
  static String? _packageOf(RegExpMatch? match) {
    final package = match?.group(1)?.trim();
    return (package == null || package.isEmpty) ? null : package;
  }

  /// The version named on a recognised `--version` line, when known.
  static String? _versionOf(RegExpMatch? match) {
    final version = match?.group(2)?.trim();
    return (version == null || version.isEmpty) ? null : version;
  }

  /// Runs `<path> --version` once and matches `<name> <version>` on the first
  /// non-empty line. Returns null on any failure (missing binary, non-zero
  /// exit, timeout, unrecognised output).
  Future<RegExpMatch?> _versionProbe(String path) async {
    try {
      final result = await _processManager
          .run(path, const ['--version'], runInShell: true)
          .timeout(probeTimeout);
      if (result.exitCode != 0) return null;
      for (final line in result.stdout.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        final match = RegExp(r'^(\S+)\s+(\S+)$').firstMatch(trimmed);
        if (match != null) return match;
      }
    } on Object {
      // Includes the timeout above: a probe that does not answer in time is a
      // probe that told us nothing, not a failure of this command.
      return null;
    }
    return null;
  }

  /// The one-line operator warning, or null when nothing shadows this tool.
  Future<String?> get warning async {
    final finding = await detect();
    return finding == null ? null : warningFor(finding);
  }

  /// [warning] for an already-detected [finding].
  ///
  /// Separate from [detect] so a caller that also prints [fixLine] probes the
  /// shadow exactly once instead of three times.
  static String warningFor(ShadowFinding finding) {
    final owner = [
      finding.package,
      finding.version,
    ].where((part) => part != null && part.isNotEmpty).join(' ');
    // Owned by THIS package but at another version: the honest warning is the
    // build skew, not a "different package" claim.
    if (finding.package == zfaPackageName) {
      return 'warn: `zfa` resolves to ${owner.isEmpty ? zfaPackageName : owner} '
          'at ${finding.path}, not this $zfaPackageName $packageVersion';
    }
    final described = owner.isEmpty
        ? 'a different package'
        : 'a different package ($owner)';
    return 'warn: `zfa` resolves to $described at ${finding.path}';
  }

  /// The machine-actionable fix line printed under [warning], derived from the
  /// finding instead of a fixed sentence (issue #224 review).
  ///
  /// Detection reaches a finding by two routes and only one of them is pub's:
  ///
  /// - a global-activation **shim** lives in the one shared `~/.pub-cache/bin`
  ///   that `dart pub global` owns, so deactivating its package really does
  ///   remove it;
  /// - a **compiled binary** (`~/.local/bin/zfa`) carries no header and pub
  ///   never wrote it, so `dart pub global deactivate` is a no-op there and
  ///   reordering `PATH` may land on another foreign shim — the file itself is
  ///   the only thing that can be moved, disabled or aliased away.
  static String fixLine(ShadowFinding finding) {
    final owner = _readShimHeader(finding.path)?.package;
    if (owner != null) {
      return '--> fix: dart pub global deactivate $owner, or activate the '
          'build you mean to run, then re-check `which -a zfa`';
    }
    return '--> fix: ${finding.path} is not a pub install — remove it, '
        'chmod -x it, or alias it away';
  }
}
