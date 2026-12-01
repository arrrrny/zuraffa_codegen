/// The unified proof.v2 receipt verifier (ZCG-013 / issue #47).
///
/// [ProofChainRunner] ties the proof.v2 gates into one verdict. It runs the
/// [BoundaryHygieneAuditor] over the tree and verifies every
/// `.zfa/receipts/*.json` artifact's SHA-256 digest against the file it names,
/// then maps the outcome onto the proof exit codes:
///
///  * `0` clean,
///  * `1` drift (a receipt digest no longer matches its artifact),
///  * `2` boundary / axis violation,
///  * `3` missing receipt (a generated artifact with no receipt),
///  * `4` version skew (a receipt pinned to a different generator major).
///
/// The precedence is boundary > missing > skew > drift > clean, so the most
/// actionable structural failure wins. Every non-clean report ends with a
/// `--> fix:` line.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'boundary_hygiene_auditor.dart';

/// One parsed receipt.
class ProofReceipt {
  /// Creates a receipt from [json].
  factory ProofReceipt.fromJson(Map<String, Object?> json) {
    return ProofReceipt._(
      artifact: json['artifact'] as String? ?? '',
      sha256: json['sha256'] as String? ?? '',
      version: json['version'] as String?,
    );
  }

  const ProofReceipt._({
    required this.artifact,
    required this.sha256,
    required this.version,
  });

  /// The artifact path the receipt pins, repo-relative.
  final String artifact;

  /// The pinned lowercase hex SHA-256.
  final String sha256;

  /// The generator version the receipt was written under, when present.
  final String? version;
}

/// The verdict of one proof-chain run.
class ProofChainResult {
  /// Creates a verdict.
  const ProofChainResult({required this.exitCode, required this.report});

  /// The proof exit code (see [ProofChainRunner]).
  final int exitCode;

  /// The human-readable report, ending with a `--> fix:` line when non-clean.
  final String report;

  /// True when the tree is clean (exit `0`).
  bool get ok => exitCode == ProofChainRunner.exitClean;
}

/// Runs the proof.v2 boundary + receipt gates over a tree.
final class ProofChainRunner {
  /// Creates a runner over [root].
  const ProofChainRunner({required this.root, this.expectedMajor = '8'});

  /// The source tree to verify.
  final String root;

  /// The generator major every receipt must match, e.g. `'8'`.
  final String expectedMajor;

  /// Exit `0` — clean.
  static const int exitClean = 0;

  /// Exit `1` — receipt drift.
  static const int exitDrift = 1;

  /// Exit `2` — boundary / axis violation.
  static const int exitBoundary = 2;

  /// Exit `3` — missing receipt.
  static const int exitMissingReceipt = 3;

  /// Exit `4` — version skew.
  static const int exitVersionSkew = 4;

  /// Runs the boundary auditor and the receipt verifier.
  ProofChainResult run() {
    final boundary = BoundaryHygieneAuditor(root: root).audit();
    if (boundary.isNotEmpty) {
      final buf = StringBuffer('proof: boundary violation(s):\n');
      for (final v in boundary) {
        buf.writeln('  ${v.reportLine}');
      }
      return ProofChainResult(exitCode: exitBoundary, report: buf.toString());
    }

    final receipts = _readReceipts();
    final generated = _generatedArtifacts();

    final missing = <String>[];
    for (final artifact in generated) {
      if (!receipts.containsKey(artifact)) missing.add(artifact);
    }
    if (missing.isNotEmpty) {
      missing.sort();
      final buf = StringBuffer('proof: missing receipt(s):\n');
      for (final artifact in missing) {
        buf.writeln('  $artifact');
      }
      buf.writeln(
        '--> fix: regenerate the artifact so its .zfa/receipts entry is written',
      );
      return ProofChainResult(
        exitCode: exitMissingReceipt,
        report: buf.toString(),
      );
    }

    final skew = <String>[];
    for (final receipt in receipts.values) {
      final version = receipt.version;
      if (version != null && !_majorMatches(version)) {
        skew.add(receipt.artifact);
      }
    }
    if (skew.isNotEmpty) {
      skew.sort();
      final buf = StringBuffer('proof: version skew:\n');
      for (final artifact in skew) {
        buf.writeln('  $artifact');
      }
      buf.writeln(
        '--> fix: regenerate with the matching zuraffa_codegen $expectedMajor.x '
        'line',
      );
      return ProofChainResult(
        exitCode: exitVersionSkew,
        report: buf.toString(),
      );
    }

    final drifted = <String>[];
    for (final receipt in receipts.values) {
      final file = File(p.join(root, receipt.artifact));
      if (!file.existsSync()) {
        drifted.add(receipt.artifact);
        continue;
      }
      final actual = sha256.convert(file.readAsBytesSync()).toString();
      if (actual != receipt.sha256) drifted.add(receipt.artifact);
    }
    if (drifted.isNotEmpty) {
      drifted.sort();
      final buf = StringBuffer('proof: receipt drift:\n');
      for (final artifact in drifted) {
        buf.writeln('  $artifact');
      }
      buf.writeln('--> fix: regenerate the artifact to restore its digest');
      return ProofChainResult(exitCode: exitDrift, report: buf.toString());
    }

    return const ProofChainResult(
      exitCode: exitClean,
      report: 'proof: OK (receipts clean, no boundary violations)',
    );
  }

  Map<String, ProofReceipt> _readReceipts() {
    final dir = Directory(p.join(root, '.zfa', 'receipts'));
    final receipts = <String, ProofReceipt>{};
    if (!dir.existsSync()) return receipts;
    for (final entity in dir.listSync()) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      final decoded = jsonDecode(entity.readAsStringSync());
      if (decoded is! Map) continue;
      final receipt = ProofReceipt.fromJson(
        decoded.map((k, v) => MapEntry('$k', v)),
      );
      if (receipt.artifact.isNotEmpty) receipts[receipt.artifact] = receipt;
    }
    return receipts;
  }

  /// Every `*.zfa.dart` artifact under `lib/`, repo-relative and sorted.
  List<String> _generatedArtifacts() {
    final libDir = Directory(p.join(root, 'lib'));
    final artifacts = <String>[];
    if (!libDir.existsSync()) return artifacts;
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.zfa.dart')) continue;
      artifacts.add(p.relative(entity.path, from: root));
    }
    artifacts.sort();
    return artifacts;
  }

  bool _majorMatches(String version) {
    final major = version.split('.').first;
    return major == expectedMajor;
  }
}
