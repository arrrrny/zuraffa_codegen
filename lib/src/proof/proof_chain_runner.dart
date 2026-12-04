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
///
/// [ProofChainRunner.strict] decides how `ZFA009` (deterministic durable task
/// identity) is graded. It is the newest rule and lands on trees that predate
/// it, so by default its findings are reported as **warnings** that do not
/// change the verdict; under `strict: true` (the `zfa proof check --strict`
/// gate) they are boundary violations like every other rule. Every other rule
/// is always a violation.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'boundary_hygiene_auditor.dart';
import 'receipt_verifier.dart';

/// One parsed receipt.
class ProofReceipt {
  /// Creates a receipt from [json] read at [receiptPath].
  factory ProofReceipt.fromJson(Map<String, Object?> json, String receiptPath) {
    return ProofReceipt._(
      artifact: json['artifact'] as String? ?? '',
      sha256: json['sha256'] as String? ?? '',
      version: json['version'] as String?,
      receiptPath: receiptPath,
    );
  }

  const ProofReceipt._({
    required this.artifact,
    required this.sha256,
    required this.version,
    required this.receiptPath,
  });

  /// The artifact path the receipt pins, repo-relative.
  final String artifact;

  /// The pinned lowercase hex SHA-256.
  final String sha256;

  /// The generator version the receipt was written under, when present.
  final String? version;

  /// The receipt file's path, relative to [ProofChainRunner.root].
  final String receiptPath;
}

/// The verdict of one proof-chain run.
class ProofChainResult {
  /// Creates a verdict.
  const ProofChainResult({
    required this.exitCode,
    required this.report,
    this.warnings = const <BoundaryViolation>[],
    this.violations = const <BoundaryViolation>[],
  });

  /// The proof exit code (see [ProofChainRunner]).
  final int exitCode;

  /// The human-readable report, ending with a `--> fix:` line when non-clean.
  final String report;

  /// The boundary findings that fail the verdict, in the auditor's
  /// `(path, code, message)` order. Empty unless [exitCode] is the boundary
  /// code, and never overlapping [warnings].
  final List<BoundaryViolation> violations;

  /// The `ZFA009` findings graded as warnings by a non-strict run, in the
  /// auditor's `(path, code, message)` order. Always empty under
  /// [ProofChainRunner.strict], where they are violations instead.
  final List<BoundaryViolation> warnings;

  /// True when the tree is clean (exit `0`).
  bool get ok => exitCode == ProofChainRunner.exitClean;
}

/// Runs the proof.v2 boundary + receipt gates over a tree.
final class ProofChainRunner {
  /// Creates a runner over [root].
  const ProofChainRunner({
    required this.root,
    this.expectedMajor = '8',
    this.strict = false,
  });

  /// The source tree to verify.
  final String root;

  /// The generator major every receipt must match, e.g. `'8'`.
  final String expectedMajor;

  /// Whether `ZFA009` findings fail the run instead of being warned about.
  final bool strict;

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

  /// The rule [strict] grades: hard violation when strict, warning otherwise.
  static const BoundaryRule strictRule = BoundaryRule.durableTaskIdentity;

  /// Whether [violation] fails the run under this runner's [strict] setting.
  bool isViolation(BoundaryViolation violation) =>
      strict || violation.rule != strictRule;

  /// The findings of this run that fail the verdict, in auditor order.
  ///
  /// Exposed so a caller rendering the verdict elsewhere (the `doctor`
  /// command, an editor integration) grades `ZFA009` exactly as the chain
  /// does instead of re-deriving the rule.
  List<BoundaryViolation> violationsOf(List<BoundaryViolation> findings) =>
      findings.where(isViolation).toList(growable: false);

  /// Runs the boundary auditor and the receipt verifier.
  ProofChainResult run() {
    final findings = BoundaryHygieneAuditor(root: root).audit();
    final warnings = findings
        .where((finding) => !isViolation(finding))
        .toList();
    final boundary = findings.where(isViolation).toList();
    if (boundary.isNotEmpty) {
      final lines = <String>['proof: boundary violation(s):'];
      for (final v in boundary) {
        lines.add('  ${v.reportLine}');
      }
      return ProofChainResult(
        exitCode: exitBoundary,
        report: '${lines.join('\n')}\n',
        warnings: warnings,
        violations: List<BoundaryViolation>.unmodifiable(boundary),
      );
    }

    final receipts = _readReceipts();
    final generated = _generatedArtifacts();

    final missing = <String>[];
    for (final artifact in generated) {
      if (!receipts.containsKey(artifact)) missing.add(artifact);
    }
    if (missing.isNotEmpty) {
      missing.sort();
      final lines = <String>['proof: missing receipt(s):'];
      for (final artifact in missing) {
        lines.add('  $artifact');
      }
      lines.add(
        '--> fix: regenerate the artifact so its .zfa/receipts entry is written',
      );
      return ProofChainResult(
        exitCode: exitMissingReceipt,
        report: '${lines.join('\n')}\n',
        warnings: warnings,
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
      final lines = <String>['proof: version skew:'];
      for (final artifact in skew) {
        lines.add('  $artifact');
      }
      lines.add(
        '--> fix: regenerate with the matching zuraffa_codegen $expectedMajor.x '
        'line',
      );
      return ProofChainResult(
        exitCode: exitVersionSkew,
        report: '${lines.join('\n')}\n',
        warnings: warnings,
      );
    }

    final drifted = <String>[];
    final verifier = ReceiptVerifier(root: root);
    for (final receiptFile in _receiptFiles()) {
      final check = verifier.check(receiptFile.path);
      if (check.ok) continue;
      final artifact = receipts[check.artifact]?.artifact;
      drifted.add(
        artifact != null && artifact.isNotEmpty
            ? artifact
            : p.relative(receiptFile.path, from: root),
      );
    }
    if (drifted.isNotEmpty) {
      drifted.sort();
      final lines = <String>['proof: receipt drift:'];
      for (final artifact in drifted) {
        lines.add('  $artifact');
      }
      lines.add('--> fix: regenerate the artifact to restore its digest');
      return ProofChainResult(
        exitCode: exitDrift,
        report: '${lines.join('\n')}\n',
        warnings: warnings,
      );
    }

    return ProofChainResult(
      exitCode: exitClean,
      report: 'proof: OK (receipts clean, no boundary violations)',
      warnings: warnings,
    );
  }

  /// Every `*.json` receipt file under `.zfa/receipts/`, unsorted.
  List<File> _receiptFiles() {
    final dir = Directory(p.join(root, '.zfa', 'receipts'));
    if (!dir.existsSync()) return <File>[];
    final files = <File>[];
    for (final entity in dir.listSync()) {
      if (entity is File && entity.path.endsWith('.json')) files.add(entity);
    }
    return files;
  }

  /// Parses the receipts keyed by artifact, skipping any that are unreadable.
  ///
  /// A malformed receipt is not a parse failure here: [ReceiptVerifier] reports
  /// it as actionable drift in the drift phase, so this only collects the
  /// well-formed receipts the missing/skew phases need.
  Map<String, ProofReceipt> _readReceipts() {
    final receipts = <String, ProofReceipt>{};
    for (final file in _receiptFiles()) {
      final Object? decoded;
      try {
        decoded = jsonDecode(file.readAsStringSync());
      } on FormatException {
        continue;
      }
      if (decoded is! Map) continue;
      final receipt = ProofReceipt.fromJson(
        decoded.map((k, v) => MapEntry('$k', v)),
        p.relative(file.path, from: root),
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
