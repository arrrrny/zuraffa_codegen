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
/// (issue #224). A shim naming this package IS this tool; the subprocess probe
/// stays as the fallback for a compiled binary, which carries no header.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'process_manager.dart';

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
  }) : _environment = environment ?? Platform.environment,
       _processManager = processManager ?? kLocalZfaProcessManager;

  final Map<String, String> _environment;

  /// The seam the `--version` probe runs through, so a test observes the probe
  /// without a real shadowing binary on `PATH`.
  final ZfaProcessManager _processManager;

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

  /// The first `zfa` resolvable on `PATH`, or null when none exists.
  String? get firstZfa {
    for (final dir in pathEntries) {
      final candidate = p.join(dir, 'zfa');
      if (File(candidate).existsSync()) return candidate;
    }
    return null;
  }

  /// The shadow finding, or null when `zfa` resolves to this running tool.
  ShadowFinding? detect() {
    final first = firstZfa;
    if (first == null) return null;
    if (_isThisExecutable(first)) return null;
    final header = _shimHeader(first);
    // A shim owned by this package IS this tool: `dart pub global activate`
    // writes every executable into the one shared `~/.pub-cache/bin`, so a
    // healthy install resolves to a shim whose payload is this very CLI.
    if (header?.package == zfaPackageName) return null;
    final package = shadowedPackage ?? header?.package ?? _probePackage(first);
    final version = shadowedVersion ?? header?.version ?? _probeVersion(first);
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
  ({String? package, String? version})? _shimHeader(String path) {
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

  /// Reads the shadow's owning package from its `--version` output, when it
  /// prints the `zuraffa_codegen <v>` / `<package> <v>` shape. Returns null
  /// when the probe fails or the output is not recognisable, so the warning
  /// degrades to a version-agnostic line rather than asserting a wrong owner.
  String? _probePackage(String path) {
    final match = _versionProbe(path);
    if (match == null) return null;
    final package = match.group(1)?.trim();
    return (package == null || package.isEmpty) ? null : package;
  }

  /// Reads the shadow's version from its `--version` output, when known.
  String? _probeVersion(String path) {
    final match = _versionProbe(path);
    if (match == null) return null;
    final version = match.group(2)?.trim();
    return (version == null || version.isEmpty) ? null : version;
  }

  /// Runs `<path> --version` once and matches `<name> <version>` on the first
  /// non-empty line. Returns null on any failure (missing binary, non-zero
  /// exit, timeout, unrecognised output).
  RegExpMatch? _versionProbe(String path) {
    try {
      final result = _processManager.runSync(path, const [
        '--version',
      ], runInShell: true);
      if (result.exitCode != 0) return null;
      final output = result.stdout;
      for (final line in output.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        final match = RegExp(r'^(\S+)\s+(\S+)$').firstMatch(trimmed);
        if (match != null) return match;
      }
    } on Object {
      return null;
    }
    return null;
  }

  /// The one-line operator warning, or null when nothing shadows this tool.
  String? get warning {
    final finding = detect();
    if (finding == null) return null;
    final owner = [
      finding.package,
      finding.version,
    ].where((part) => part != null && part.isNotEmpty).join(' ');
    final described = owner.isEmpty
        ? 'a different package'
        : 'a different package ($owner)';
    return 'warn: `zfa` resolves to $described at ${finding.path}';
  }

  /// The machine-actionable fix line printed under a shadow warning.
  static const String fixLine =
      '--> fix: deactivate the v7 generator '
      '(`dart pub global deactivate zuraffa`) or put ~/.pub-cache/bin first';
}
