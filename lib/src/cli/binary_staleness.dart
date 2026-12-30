/// Stale-installed-binary detection for the `zfa` CLI.
///
/// The trap this closes: `~/.local/bin/zfa` is a compiled snapshot. After a
/// generator fix in a checkout, every shell `zfa …` call kept reproducing
/// the OLD bug because the snapshot predated the fix.
///
/// The install records the source commit in `<install-dir>/zfa.build_commit`.
/// A probe compares that marker against the enclosing worktree's
/// `git rev-parse HEAD` and surfaces ONE warning line when they differ.
///
/// Silence rules — never warn on unknowable input: a source/VM run has no
/// installed binary, a missing marker proves nothing, a cwd outside a
/// worktree has no HEAD, and a worktree without commits resolves no HEAD.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'process_manager.dart';

part 'binary_staleness.zorphy.dart';

/// Marker file written next to the installed binary at build time.
const String zfaBuildCommitMarker = 'zfa.build_commit';

/// Whether [basename] names a Dart VM executable rather than a compiled
/// binary: any `dart*` name and the `flutter_tester` harness.
///
/// Shared so the staleness probe and [_ZfaExecutable]'s reuse probe cannot
/// silently diverge when a new VM shape appears.
bool isVmExecutableName(String basename) {
  final base = basename.toLowerCase();
  return base.startsWith('dart') || base == 'flutter_tester';
}

/// Why a staleness probe produced no report.
enum StalenessSkipReason { sourceRun, noMarker, noCheckout, noHead }

/// The verdict of one staleness probe.
@ZorphyValue()
class $StalenessReport {
  const $StalenessReport({
    required this.binaryDir,
    required this.buildCommit,
    required this.checkoutRoot,
    required this.checkoutHead,
  });

  /// Directory holding the running (installed) binary.
  final String binaryDir;

  /// Commit recorded at build time.
  final String buildCommit;

  /// Nearest enclosing worktree this probe walked up to.
  final String checkoutRoot;

  /// `git rev-parse HEAD` of that worktree.
  final String checkoutHead;
}

/// The derived verdict of a [StalenessReport].
extension StalenessReportVerdict on StalenessReport {
  /// Whether the installed binary predates the worktree's HEAD.
  bool get isStale =>
      buildCommit.isNotEmpty &&
      checkoutHead.isNotEmpty &&
      buildCommit != checkoutHead;

  /// The ONE-line operator warning, or null when not stale.
  String? get warning {
    if (!isStale) return null;
    return '⚠️ installed zfa (${BinaryStaleness.shortCommit(buildCommit)}) is '
        'older than this checkout '
        '(${BinaryStaleness.shortCommit(checkoutHead)}) — rebuild the binary';
  }
}

/// A detailed probe result: either a [report] or a [skipReason].
class StalenessProbeResult {
  const StalenessProbeResult({this.report, this.skipReason});

  final StalenessReport? report;
  final StalenessSkipReason? skipReason;

  bool get isSkipped => report == null && skipReason != null;
}

/// Probes the running process for a stale installed binary.
class BinaryStaleness {
  BinaryStaleness({String? binaryDir, ZfaProcessManager? processManager})
    : _explicitBinaryDir = binaryDir,
      _processManager = processManager ?? kLocalZfaProcessManager;

  /// Test seam: pretend the process is an installed binary in this
  /// directory instead of deriving it from the running executable.
  final String? _explicitBinaryDir;
  final ZfaProcessManager _processManager;

  /// The directory holding the installed binary, or null when the process
  /// is a VM shape (a source run, `dart test`, a pub-global snapshot).
  String? get binaryDir {
    final explicit = _explicitBinaryDir;
    if (explicit != null) return explicit;
    final exe = Platform.resolvedExecutable;
    if (isVmExecutableName(p.basename(exe))) return null;
    return p.dirname(exe);
  }

  /// The recorded build commit, or null when the marker is missing,
  /// unreadable or empty.
  String? readBuildCommit(String? binDir) {
    if (binDir == null) return null;
    try {
      final file = File(p.join(binDir, zfaBuildCommitMarker));
      if (!file.existsSync()) return null;
      final commit = file.readAsStringSync().trim();
      return commit.isEmpty ? null : commit;
    } on IOException {
      return null;
    }
  }

  /// Nearest enclosing directory whose `pubspec.yaml` declares this tool's
  /// package name — `zuraffa` (the v7 lineage) or `zuraffa_codegen` (this
  /// package) — or null when there is none.
  static String? findCheckout(String startDir) {
    var dir = Directory(startDir);
    while (true) {
      final pubspec = File(p.join(dir.path, 'pubspec.yaml'));
      if (pubspec.existsSync()) {
        try {
          if (_isZfaPackageName(pubspec.readAsStringSync())) {
            return dir.path;
          }
        } on IOException {
          // Unreadable pubspec — keep walking up.
        } on YamlException {
          // Malformed pubspec — keep walking up.
        }
      }
      final parentPath = dir.parent.path;
      if (parentPath == dir.path) return null;
      dir = Directory(parentPath);
    }
  }

  /// Whether [pubspecYaml] declares `zuraffa` or `zuraffa_codegen` as the
  /// package name, parsed with [loadYaml] so quotes, comments and block
  /// scalars do not change the answer.
  static bool _isZfaPackageName(String pubspecYaml) {
    final decoded = loadYaml(pubspecYaml);
    if (decoded is! YamlMap) return false;
    final name = decoded['name'];
    return name is String && (name == 'zuraffa' || name == 'zuraffa_codegen');
  }

  /// `git rev-parse HEAD` in [checkoutDir], or null when unresolvable.
  ///
  /// Every failure is silent: the warning is advisory and must never break
  /// the invocation.
  Future<String?> checkoutHead(String checkoutDir) async {
    try {
      final result = await _processManager.run('git', [
        'rev-parse',
        'HEAD',
      ], workingDirectory: checkoutDir);
      if (result.exitCode != 0) return null;
      final head = result.stdout.trim();
      return head.isEmpty ? null : head;
    } on Object {
      return null;
    }
  }

  /// The staleness report for [cwd], or null when any input is unknowable.
  Future<StalenessReport?> probe({String? cwd}) async {
    final binDir = binaryDir;
    if (binDir == null) return null;
    final buildCommit = readBuildCommit(binDir);
    if (buildCommit == null) return null;
    final checkout = findCheckout(cwd ?? Directory.current.path);
    if (checkout == null) return null;
    final head = await checkoutHead(checkout);
    if (head == null) return null;
    return StalenessReport(
      binaryDir: binDir,
      buildCommit: buildCommit,
      checkoutRoot: checkout,
      checkoutHead: head,
    );
  }

  /// The warning for [cwd], or null when not provably stale.
  Future<String?> warningFor({String? cwd}) async =>
      (await probe(cwd: cwd))?.warning;

  /// Like [probe], but also reports WHY there is no report.
  Future<StalenessProbeResult> probeDetailed({String? cwd}) async {
    final binDir = binaryDir;
    if (binDir == null) {
      return const StalenessProbeResult(
        skipReason: StalenessSkipReason.sourceRun,
      );
    }
    final buildCommit = readBuildCommit(binDir);
    if (buildCommit == null) {
      return const StalenessProbeResult(
        skipReason: StalenessSkipReason.noMarker,
      );
    }
    final checkout = findCheckout(cwd ?? Directory.current.path);
    if (checkout == null) {
      return const StalenessProbeResult(
        skipReason: StalenessSkipReason.noCheckout,
      );
    }
    final head = await checkoutHead(checkout);
    if (head == null) {
      return const StalenessProbeResult(skipReason: StalenessSkipReason.noHead);
    }
    return StalenessProbeResult(
      report: StalenessReport(
        binaryDir: binDir,
        buildCommit: buildCommit,
        checkoutRoot: checkout,
        checkoutHead: head,
      ),
    );
  }

  /// Short form for operator-facing messages.
  static String shortCommit(String commit) =>
      commit.length <= 12 ? commit : commit.substring(0, 12);
}
