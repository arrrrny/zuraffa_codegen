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
///  * `4` version skew (a receipt pinned to a different generator version,
///  major or prerelease).
///
/// The precedence is boundary > missing > skew > drift > clean, so the most
/// actionable structural failure wins. Every non-clean report ends with a
/// `--> fix:` line. Retained proof.v1 records (`command`/`repro`/`files`, no
/// proof.v2 `artifact`/`sha256`) are history every receipt phase skips, not
/// drift.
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

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'boundary_hygiene_auditor.dart';
import 'proof_diagnostic.dart';
import 'proof_chain_visitors.dart';
import 'receipt_verifier.dart';
import '../version.dart';

part 'proof_chain_runner.zorphy.dart';
part 'proof_chain_models.dart';

/// Runs the proof.v2 boundary + receipt gates over a tree.
final class ProofChainRunner {
  /// Creates a runner over [root].
  const ProofChainRunner({
    required this.root,
    this.expectedMajor = '8',
    this.expectedVersion,
    this.strict = false,
  });

  /// The source tree to verify.
  final String root;

  /// The generator major line named in the skew fix hint, e.g. `'8'`.
  ///
  /// The version a receipt is graded against is the full [expectedVersion] or
  /// [packageVersion]; this major labels the line a regeneration must land on.
  final String expectedMajor;

  /// The full generator version every receipt must pin exactly.
  ///
  /// Defaults to [packageVersion]: a receipt is pinned to the exact generator
  /// build that wrote the artifact, so a same-major different prerelease
  /// (`8.0.0-dev.1` under `8.0.0-dev.71`) is skew too, not only a different
  /// major. Pass [expectedVersion] to grade against a different full version.
  final String? expectedVersion;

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

  /// Audits Dart [source] for `ZFA009` durable task `extractIdentity`
  /// invariants on `ZfaTask(...)` instantiations.
  ///
  /// The single-source seam the use-case emitter and a generator's
  /// pre-publish self-check use: it needs no tree, only the text about to be
  /// written and the path it will be attributed to.
  List<ProofDiagnostic> auditDurableIdentitySource(
    String source, {
    required String filePath,
  }) {
    final normalizedPath = p.normalize(filePath);
    final parseResult = parseString(
      content: source,
      path: normalizedPath,
      throwIfDiagnostics: false,
    );

    final diagnostics = <ProofDiagnostic>[];
    final visitor = DurableIdentityAstVisitor(
      filePath: normalizedPath,
      lineInfo: parseResult.lineInfo,
      diagnostics: diagnostics,
    );
    parseResult.unit.visitChildren(visitor);

    diagnostics.sort(ProofReport.compareDiagnostics);
    return List<ProofDiagnostic>.unmodifiable(diagnostics);
  }

  /// Runs the boundary auditor and the receipt verifier over [projectRoot] and
  /// answers with a typed [ProofReport].
  ///
  /// This is the diagnostics form of [run]: one shared walk ([_walkChain])
  /// feeds both, so the two surfaces cannot drift. The chain is the boundary
  /// audit (generated `.zfa.dart` / `.zorphy.dart` parts stay exempt), then
  /// the receipt phases in precedence order — missing > skew > drift — with
  /// the same exit codes [run] reports. Every finding is a [ProofDiagnostic]
  /// with its severity and exact location, so a caller renders or serializes
  /// it ([ProofReport.toJson]) instead of parsing a report string.
  ///
  /// The receipt phases report one synthetic diagnostic per offending
  /// artifact under its phase code ([receiptMissingCode], [receiptSkewCode]
  /// or [receiptDriftCode]), carrying the phase's `--> fix:` hint.
  /// [ProofReport.passed] is true only for a clean run.
  Future<ProofReport> runReport({
    required String projectRoot,
    bool strict = false,
  }) async {
    final normalizedRoot = p.normalize(p.absolute(projectRoot));
    final chain = _walkChain(root: normalizedRoot, strict: strict);
    final diagnostics = <ProofDiagnostic>[
      for (final v in chain.boundary) v.toDiagnostic(strict: strict),
      for (final w in chain.warnings) w.toDiagnostic(strict: strict),
      ...chain.receiptDiagnostics,
    ]..sort(ProofReport.compareDiagnostics);
    return ProofReport(
      projectRoot: normalizedRoot,
      strict: strict,
      passed: chain.exitCode == exitClean,
      exitCode: chain.exitCode,
      diagnostics: diagnostics,
    );
  }

  /// Runs the boundary auditor and the receipt verifier.
  ///
  /// The text form of [runReport]: the same walk, rendered as the report a
  /// terminal prints. Boundary findings keep the auditor's `reportLine`; the
  /// receipt phases are grouped under one heading each.
  ProofChainResult run() {
    final chain = _walkChain(root: root, strict: strict);
    if (chain.exitCode == exitBoundary) {
      final lines = <String>['proof: boundary violation(s):'];
      for (final v in chain.boundary) {
        lines.add('  ${v.reportLine}');
      }
      return ProofChainResult(
        exitCode: exitBoundary,
        report: '${lines.join('\n')}\n',
        warnings: chain.warnings,
        violations: List<BoundaryViolation>.unmodifiable(chain.boundary),
      );
    }

    if (chain.receiptDiagnostics.isNotEmpty) {
      final heading = switch (chain.exitCode) {
        exitMissingReceipt => 'proof: missing receipt(s):',
        exitVersionSkew => 'proof: version skew:',
        _ => 'proof: receipt drift:',
      };
      final lines = <String>[heading];
      for (final diagnostic in chain.receiptDiagnostics) {
        lines.add('  ${diagnostic.filePath}');
      }
      lines.add(chain.receiptDiagnostics.first.fixHint);
      return ProofChainResult(
        exitCode: chain.exitCode,
        report: '${lines.join('\n')}\n',
        warnings: chain.warnings,
      );
    }

    return ProofChainResult(
      exitCode: exitClean,
      report: 'proof: OK (receipts clean, no boundary violations)',
      warnings: chain.warnings,
    );
  }

  /// The wire codes of the synthetic diagnostics the receipt phases report.
  ///
  /// One code per phase, so a consumer filters `ZFA_RECEIPT_*` and tells the
  /// phases apart without parsing a message. They sit outside the `ZFA0NN`
  /// numeric family on purpose: a receipt finding is a proof-chain phase, not
  /// a boundary rule, and a consumer matching a boundary rule code must never
  /// mistake one for a boundary violation.
  static const String receiptMissingCode = 'ZFA_RECEIPT_MISSING';
  static const String receiptSkewCode = 'ZFA_RECEIPT_SKEW';
  static const String receiptDriftCode = 'ZFA_RECEIPT_DRIFT';

  /// Walks the full chain once: boundary > missing > skew > drift > clean.
  ///
  /// The single implementation both [runReport] and [run] render, so the two
  /// surfaces cannot drift. [root] is taken explicitly so [runReport] can pass
  /// its normalized `projectRoot`; [strict] decides how `ZFA009` is graded.
  _ChainOutcome _walkChain({required String root, required bool strict}) {
    final findings = BoundaryHygieneAuditor(root: root).audit();

    // Graded with THIS walk's `strict`, never the constructor field: the
    // field is only the default `run()` passes, and a `runReport(strict: true)`
    // over a non-strict runner must still fail on a ZFA009 warning.
    bool isViolationUnder(BoundaryViolation finding) =>
        strict || finding.rule != strictRule;
    final warnings = findings.where((f) => !isViolationUnder(f)).toList();
    final boundary = findings.where(isViolationUnder).toList();
    if (boundary.isNotEmpty) {
      return _ChainOutcome(
        exitCode: exitBoundary,
        boundary: boundary,
        warnings: warnings,
        receiptDiagnostics: const <ProofDiagnostic>[],
      );
    }

    final parsed = _readReceipts();
    final generated = _generatedArtifacts();

    final missing = <String>[];
    for (final artifact in generated) {
      if (parsed.receipts.containsKey(artifact)) continue;
      // A receipt file that exists but did not parse or shape is drift, not
      // a missing receipt (#2036): the artifact is pinned by something on
      // disk, it is just unreadable. Only an absent receipt file is missing.
      final receiptPath = ReceiptWriter.receiptPathFor(artifact);
      if (File(p.join(root, receiptPath)).existsSync()) continue;
      missing.add(artifact);
    }
    if (missing.isNotEmpty) {
      missing.sort();
      return _ChainOutcome(
        exitCode: exitMissingReceipt,
        boundary: const <BoundaryViolation>[],
        warnings: warnings,
        receiptDiagnostics: <ProofDiagnostic>[
          for (final artifact in missing)
            ProofDiagnostic.fromTrusted(
              code: receiptMissingCode,
              severity: ProofSeverity.error,
              filePath: artifact,
              line: 0,
              column: 0,
              message: 'missing receipt for generated artifact',
              fixHint:
                  '--> fix: delete the artifact, then regenerate it, so its '
                  '.zfa/receipts entry is written (a reused artifact keeps its '
                  'existing bytes and gets no receipt)',
            ),
        ],
      );
    }

    final expected = Version.parse(expectedVersion ?? packageVersion);
    final skewed = <ProofDiagnostic>[];
    for (final receipt in parsed.receipts.values) {
      final version = receipt.version;
      // A receipt with no pinned version carries no skew to grade.
      if (version == null) continue;
      final parsed = _tryParseVersion(version);
      // An unparseable version is skew, not clean: it cannot be proven to
      // match the generator that is checking. A same-major different
      // prerelease is skew too — the comparison is the full version, not
      // the major line (#2036).
      if (parsed != null && parsed == expected) continue;
      skewed.add(
        ProofDiagnostic.fromTrusted(
          code: receiptSkewCode,
          severity: ProofSeverity.error,
          filePath: receipt.artifact,
          line: 0,
          column: 0,
          message: parsed == null
              ? 'receipt version "$version" is not a valid semver'
              : 'receipt version $version does not match the generator version '
                    '$expected',
          fixHint:
              '--> fix: regenerate with the matching zuraffa_codegen '
              '$expectedMajor.x line',
        ),
      );
    }
    if (skewed.isNotEmpty) {
      skewed.sort((a, b) => a.filePath.compareTo(b.filePath));
      return _ChainOutcome(
        exitCode: exitVersionSkew,
        boundary: const <BoundaryViolation>[],
        warnings: warnings,
        receiptDiagnostics: List<ProofDiagnostic>.unmodifiable(skewed),
      );
    }

    final drifted = <String>[];
    final verifier = ReceiptVerifier(root: root);
    // The drift phase grades the entries the single pass already decoded:
    // each receipt file was read and jsonDecode'd exactly once, in
    // _readReceipts, so nothing is re-read or re-decoded here (#2308).
    for (final entry in parsed.files) {
      final check = entry.malformed
          ? ReceiptCheck.fromTrusted(
              artifact: entry.file.path,
              ok: false,
              reason: 'receipt is not valid JSON',
            )
          : verifier.checkParsed(entry.decoded, entry.file.path);
      if (check.ok) continue;
      final artifact = parsed.receipts[check.artifact]?.artifact;
      drifted.add(
        artifact != null && artifact.isNotEmpty
            ? artifact
            : ReceiptWriter.normalizeArtifact(
                p.relative(entry.file.path, from: root),
              ),
      );
    }
    if (drifted.isNotEmpty) {
      drifted.sort();
      return _ChainOutcome(
        exitCode: exitDrift,
        boundary: const <BoundaryViolation>[],
        warnings: warnings,
        receiptDiagnostics: <ProofDiagnostic>[
          for (final artifact in drifted)
            ProofDiagnostic.fromTrusted(
              code: receiptDriftCode,
              severity: ProofSeverity.error,
              filePath: artifact,
              line: 0,
              column: 0,
              message: 'receipt digest no longer matches its artifact',
              fixHint: '--> fix: regenerate the artifact to restore its digest',
            ),
        ],
      );
    }

    return _ChainOutcome(
      exitCode: exitClean,
      boundary: const <BoundaryViolation>[],
      warnings: warnings,
      receiptDiagnostics: const <ProofDiagnostic>[],
    );
  }

  /// Every `*.json` receipt file under `.zfa/receipts/`, unsorted.
  List<File> _receiptFiles() {
    final dir = Directory(p.join(root, ReceiptWriter.receiptDirectory));
    if (!dir.existsSync()) return <File>[];
    final files = <File>[];
    for (final entity in dir.listSync()) {
      if (entity is File && entity.path.endsWith('.json')) files.add(entity);
    }
    return files;
  }

  /// Whether [decoded] is the proof.v1 shape the drift phase treats as
  /// history.
  ///
  /// Split out so the single pass grades every file from the JSON it already
  /// decoded instead of reading it a second time (issue #2308).
  bool _isLegacyJson(Object? decoded) {
    if (decoded is! Map) return false;
    final artifact = decoded['artifact'];
    final digest = decoded['sha256'];
    final declaresProofV2 =
        artifact is String &&
        artifact.isNotEmpty &&
        digest is String &&
        digest.isNotEmpty;
    if (declaresProofV2) return false;
    return decoded.containsKey('command') ||
        decoded.containsKey('repro') ||
        decoded.containsKey('files');
  }

  /// Parses every receipt file exactly once: the in-memory receipts keyed by
  /// artifact for the missing/skew phases, and the decoded entries the drift
  /// phase grades through [ReceiptVerifier.checkParsed].
  ///
  /// A malformed receipt is not a parse failure here — the drift phase reports
  /// it as actionable drift — and a proof.v1 record is history: its `version`
  /// (when present) names a superseded generator major, so grading it in the
  /// skew phase would fail a tree whose v2 receipts are clean
  /// (zuraffa_codegen#727), and the drift phase skips it too. Both decisions
  /// are made from the one decode (issue #2308).
  _ReceiptPass _readReceipts() {
    final receipts = <String, ProofReceipt>{};
    final files = <_DecodedReceipt>[];
    for (final file in _receiptFiles()) {
      final Object? decoded;
      try {
        decoded = jsonDecode(file.readAsStringSync());
      } on FormatException {
        files.add(_DecodedReceipt.malformed(file));
        continue;
      }
      if (decoded is! Map) {
        // Valid JSON that is not an object: the drift phase grades it as
        // drift; it has no artifact key to be usefully keyed by.
        files.add(_DecodedReceipt.parsed(file, decoded));
        continue;
      }
      if (_isLegacyJson(decoded)) continue;
      final receipt = proofReceiptFromJson(
        decoded.map((k, v) => MapEntry('$k', v)),
        ReceiptWriter.normalizeArtifact(p.relative(file.path, from: root)),
      );
      if (receipt.artifact.isNotEmpty) receipts[receipt.artifact] = receipt;
      files.add(_DecodedReceipt.parsed(file, decoded));
    }
    return (receipts: receipts, files: files);
  }

  /// Every `*.zfa.dart` artifact under `lib/`, repo-relative and sorted.
  List<String> _generatedArtifacts() {
    final libDir = Directory(p.join(root, 'lib'));
    final artifacts = <String>[];
    if (!libDir.existsSync()) return artifacts;
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File ||
          !entity.path.endsWith(ReceiptWriter.generatedArtifactSuffix)) {
        continue;
      }
      artifacts.add(
        ReceiptWriter.normalizeArtifact(p.relative(entity.path, from: root)),
      );
    }
    artifacts.sort();
    return artifacts;
  }

  /// Parses [version] as a [Version], or null when it is not valid semver.
  Version? _tryParseVersion(String version) {
    try {
      return Version.parse(version);
    } on FormatException {
      return null;
    }
  }
}

/// The result of the single receipt pass: the in-memory receipts keyed by
/// artifact for the missing/skew phases and one decoded entry per receipt
/// file (malformed JSON included) for the drift phase.
typedef _ReceiptPass = ({
  Map<String, ProofReceipt> receipts,
  List<_DecodedReceipt> files,
});

/// One receipt file from the single pass: its decoded JSON, or the parse
/// failure when the bytes are not valid JSON.
final class _DecodedReceipt {
  const _DecodedReceipt.parsed(this.file, this.decoded) : malformed = false;

  const _DecodedReceipt.malformed(this.file) : decoded = null, malformed = true;

  /// The receipt file, for its path in verdicts and drift reporting.
  final File file;

  /// The decoded JSON, or null when [malformed].
  final Object? decoded;

  /// True when the bytes are not valid JSON.
  final bool malformed;
}

/// The structured verdict of one chain walk: what [runReport] serializes
/// and [run] renders as text, produced once so neither can drift.
final class _ChainOutcome {
  const _ChainOutcome({
    required this.exitCode,
    required this.boundary,
    required this.warnings,
    required this.receiptDiagnostics,
  });

  final int exitCode;
  final List<BoundaryViolation> boundary;
  final List<BoundaryViolation> warnings;
  final List<ProofDiagnostic> receiptDiagnostics;
}
