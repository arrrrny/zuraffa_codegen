part of 'proof_chain_runner.dart';

/// One parsed receipt.
@ZorphyValue()
class $ProofReceipt {
  const $ProofReceipt({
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

/// Reads a [ProofReceipt] from [json] read at [receiptPath].
ProofReceipt proofReceiptFromJson(
  Map<String, Object?> json,
  String receiptPath,
) {
  final rawArtifact = json['artifact'] as String? ?? '';
  return ProofReceipt.fromTrusted(
    // An absent artifact stays empty; a present one folds to POSIX so the
    // proof chain pairs it with the normalized generated-artifact keys
    // (zuraffa_codegen#2293).
    artifact: rawArtifact.isEmpty
        ? ''
        : ReceiptWriter.normalizeArtifact(rawArtifact),
    sha256: json['sha256'] as String? ?? '',
    version: json['version'] as String?,
    receiptPath: receiptPath,
  );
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
