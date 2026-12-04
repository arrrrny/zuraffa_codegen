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
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// The verdict of one PATH-shadow probe.
class ShadowFinding {
  const ShadowFinding({
    required this.path,
    required this.package,
    required this.version,
  });

  /// The shadowing `zfa` that resolves first on `PATH`.
  final String path;

  /// The package that owns the shadow (e.g. `zuraffa`).
  final String package;

  /// The shadow's version, when known (e.g. `7.6.1`).
  final String version;
}

/// Resolves the `zfa` on `PATH` and reports a shadow when it is not this tool.
class PathShadow {
  PathShadow({
    Map<String, String>? environment,
    this.shadowedPackage = 'zuraffa',
    this.shadowedVersion = '7.6.1',
  }) : _environment = environment ?? Platform.environment;

  final Map<String, String> _environment;

  /// The package the shadow belongs to, named in the warning.
  final String shadowedPackage;

  /// The shadow's version, named in the warning.
  final String shadowedVersion;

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
    return ShadowFinding(
      path: first,
      package: shadowedPackage,
      version: shadowedVersion,
    );
  }

  /// Whether [candidate] is the currently running executable.
  bool _isThisExecutable(String candidate) {
    final running = Platform.resolvedExecutable;
    if (running.isEmpty) return false;
    if (p.equals(candidate, running)) return true;
    try {
      return p.canonicalize(candidate) == p.canonicalize(running);
    } on Object {
      return false;
    }
  }

  /// The one-line operator warning, or null when nothing shadows this tool.
  String? get warning {
    final finding = detect();
    if (finding == null) return null;
    return 'warn: `zfa` resolves to a different package '
        '($shadowedPackage $shadowedVersion) at ${finding.path}';
  }

  /// The machine-actionable fix line printed under a shadow warning.
  static const String fixLine =
      '--> fix: deactivate the v7 generator '
      '(`dart pub global deactivate zuraffa`) or put ~/.pub-cache/bin first';
}
