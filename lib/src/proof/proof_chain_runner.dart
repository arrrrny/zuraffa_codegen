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
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'boundary_hygiene_auditor.dart';
import 'identity_determinism.dart';
import 'proof_diagnostic.dart';
import 'receipt_verifier.dart';

part 'proof_chain_runner.zorphy.dart';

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
  return ProofReceipt.fromTrusted(
    artifact: json['artifact'] as String? ?? '',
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
    final visitor = _DurableIdentityAstVisitor(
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

    final receipts = _readReceipts();
    final generated = _generatedArtifacts();

    final missing = <String>[];
    for (final artifact in generated) {
      if (!receipts.containsKey(artifact)) missing.add(artifact);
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

    final skew = <String>[];
    for (final receipt in receipts.values) {
      final version = receipt.version;
      if (version != null && !_majorMatches(version)) {
        skew.add(receipt.artifact);
      }
    }
    if (skew.isNotEmpty) {
      skew.sort();
      return _ChainOutcome(
        exitCode: exitVersionSkew,
        boundary: const <BoundaryViolation>[],
        warnings: warnings,
        receiptDiagnostics: <ProofDiagnostic>[
          for (final artifact in skew)
            ProofDiagnostic.fromTrusted(
              code: receiptSkewCode,
              severity: ProofSeverity.error,
              filePath: artifact,
              line: 0,
              column: 0,
              message: 'receipt is pinned to a different generator major',
              fixHint:
                  '--> fix: regenerate with the matching zuraffa_codegen '
                  '$expectedMajor.x line',
            ),
        ],
      );
    }

    final drifted = <String>[];
    final verifier = ReceiptVerifier(root: root);
    for (final receiptFile in _receiptFiles()) {
      // A retained proof.v1 record is history, not drift: it carries
      // `command`/`repro`/`files` and no proof.v2 `artifact`/`sha256`, so the
      // digest verifier has nothing to check it against.
      if (_isLegacyReceipt(receiptFile)) continue;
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

  /// Whether [file] is a retained proof.v1 record.
  ///
  /// A proof.v1 receipt is a JSON object carrying the legacy
  /// `command`/`repro`/`files` fields and no proof.v2 top-level
  /// `artifact`/`sha256`. It documents a superseded generator major and is
  /// kept for traceability, so the drift phase skips it. Anything else that
  /// is not the proof.v2 shape stays actionable drift: a malformed file, or
  /// a receipt that names an artifact but no digest, is still reported.
  bool _isLegacyReceipt(File file) {
    final Object? decoded;
    try {
      decoded = jsonDecode(file.readAsStringSync());
    } on FormatException {
      return false;
    }
    return _isLegacyJson(decoded);
  }

  /// Whether [decoded] is the proof.v1 shape [_isLegacyReceipt] recognizes.
  ///
  /// Split out so [_readReceipts] grades a file from the JSON it already
  /// decoded instead of reading it a second time.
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

  /// Parses the receipts keyed by artifact, skipping any that are unreadable
  /// or retained proof.v1 records.
  ///
  /// A malformed receipt is not a parse failure here: [ReceiptVerifier] reports
  /// it as actionable drift in the drift phase, so this only collects the
  /// well-formed receipts the missing/skew phases need. A proof.v1 record is
  /// history: its `version` (when present) names a superseded generator major,
  /// so grading it in the skew phase would fail a tree whose v2 receipts are
  /// clean (zuraffa_codegen#727).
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
      if (_isLegacyJson(decoded)) continue;
      final receipt = proofReceiptFromJson(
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
      if (entity is! File ||
          !entity.path.endsWith(ReceiptWriter.generatedArtifactSuffix)) {
        continue;
      }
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

  /// The receipt-phase artifacts in walk order, for the text renderer.
  List<String> get receiptArtifacts => [
    for (final d in receiptDiagnostics) d.filePath,
  ];
}

/// Reports `ZFA009` on every `ZfaTask(...)` creation in a unit: a missing
/// `extractIdentity`, an empty identity map, a non-deterministic construct, or
/// an identity that never reads its own input parameter.
final class _DurableIdentityAstVisitor extends RecursiveAstVisitor<void> {
  const _DurableIdentityAstVisitor({
    required this.filePath,
    required this.lineInfo,
    required this.diagnostics,
  });

  final String filePath;
  final LineInfo lineInfo;
  final List<ProofDiagnostic> diagnostics;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme == 'ZfaTask') {
      _auditZfaTaskCreation(node.argumentList, node.offset);
    }
    super.visitInstanceCreationExpression(node);
  }

  // A bare `ZfaTask(...)` call (no `const`/`new`) parses as a
  // MethodInvocation, not an InstanceCreationExpression — the same shape the
  // boundary auditor handles — so it must be audited here too or a non-const
  // task would pass the pre-publish self-check unexamined.
  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null && node.methodName.name == 'ZfaTask') {
      _auditZfaTaskCreation(node.argumentList, node.offset);
    }
    super.visitMethodInvocation(node);
  }

  void _auditZfaTaskCreation(ArgumentList argumentList, int nodeOffset) {
    final loc = lineInfo.getLocation(nodeOffset);
    NamedArgument? extractIdentityArg;
    for (final arg in argumentList.arguments) {
      if (arg is NamedArgument && arg.name.lexeme == 'extractIdentity') {
        extractIdentityArg = arg;
        break;
      }
    }

    if (extractIdentityArg == null) {
      diagnostics.add(
        ProofDiagnostic.fromTrusted(
          code: 'ZFA009',
          severity: ProofSeverity.error,
          filePath: filePath,
          line: loc.lineNumber,
          column: loc.columnNumber,
          message: 'Durable `ZfaTask` is missing required `extractIdentity`.',
          fixHint: '--> fix: supply `extractIdentity: (input) => <String, Object?>{\'id\': input.id}` derived deterministically from `input`.',
        ),
      );
      return;
    }

    final expr = extractIdentityArg.argumentExpression;
    final argLoc = lineInfo.getLocation(extractIdentityArg.offset);
    final inspector = _ExtractIdentityBodyInspector();
    expr.accept(inspector);

    // Non-determinism is decided by the single shared ZFA009 detector, so the
    // source seam, the boundary auditor and the usecase emitter cannot drift.
    inspector.nonDeterministicConstructs.addAll(
      scanIdentityDeterminism(
        expr,
        intentParamNames: inspector.parameterNames,
      ).map((finding) => finding.token),
    );

    if (inspector.returnsEmptyMap) {
      diagnostics.add(
        _zfa009(
          argLoc,
          'Durable `ZfaTask.extractIdentity` returns an empty map; task '
              'identity must be non-empty.',
          '--> fix: return a non-empty `Map<String, Object?>` keyed by '
              'immutable identity fields from `input`.',
        ),
      );
      return;
    }

    if (inspector.nonDeterministicConstructs.isNotEmpty) {
      final constructs = inspector.nonDeterministicConstructs.join(', ');
      diagnostics.add(
        _zfa009(
          argLoc,
          'Durable `ZfaTask.extractIdentity` uses non-deterministic '
              'construct(s): $constructs.',
          '--> fix: compute `extractIdentity` deterministically from immutable '
              '`input` fields without `DateTime.now()`, `Random()`, `Uuid`, `Ulid`, '
              '`Stopwatch`, or `Object.hash*()`.',
        ),
      );
      return;
    }

    final paramNames = inspector.parameterNames;
    if (paramNames.isNotEmpty && !inspector.referencesAnyParameter) {
      diagnostics.add(
        _zfa009(
          argLoc,
          'Durable `ZfaTask.extractIdentity` does not reference its input '
              'parameter (${paramNames.join(', ')}) and produces a static identity.',
          '--> fix: read immutable fields from `${paramNames.first}` (e.g., '
              '`${paramNames.first}.id`) inside `extractIdentity`.',
        ),
      );
    }
  }

  ProofDiagnostic _zfa009(CharacterLocation at, String message, String fix) {
    return ProofDiagnostic.fromTrusted(
      code: 'ZFA009',
      severity: ProofSeverity.error,
      filePath: filePath,
      line: at.lineNumber,
      column: at.columnNumber,
      message: message,
      fixHint: fix,
    );
  }
}

/// Walks one `extractIdentity` closure and records what it returns and reads.
///
/// Non-determinism itself is decided by the shared [scanIdentityDeterminism]
/// detector (the same one the boundary auditor and the usecase emitter use), so
/// this inspector only tracks the source-seam concerns: the closure's parameter
/// names, whether it returns an empty map, and whether it references its input.
final class _ExtractIdentityBodyInspector extends RecursiveAstVisitor<void> {
  final Set<String> parameterNames = <String>{};
  bool returnsEmptyMap = false;
  bool referencesAnyParameter = false;
  final Set<String> nonDeterministicConstructs = <String>{};

  @override
  void visitFunctionExpression(FunctionExpression node) {
    final params = node.parameters?.parameters;
    if (params != null) {
      for (final param in params) {
        final name = param.name?.lexeme;
        if (name != null && name.isNotEmpty && name != '_') {
          parameterNames.add(name);
        }
      }
    }
    super.visitFunctionExpression(node);
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    _checkReturnedExpression(node.expression);
    super.visitExpressionFunctionBody(node);
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    final expr = node.expression;
    if (expr != null) _checkReturnedExpression(expr);
    super.visitReturnStatement(node);
  }

  void _checkReturnedExpression(Expression expression) {
    final unwrapped = expression is ParenthesizedExpression
        ? expression.expression
        : expression;
    if (unwrapped is SetOrMapLiteral && unwrapped.elements.isEmpty) {
      returnsEmptyMap = true;
    }
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (parameterNames.contains(node.name) &&
        !_isPropertyAccessRightSide(node)) {
      referencesAnyParameter = true;
    }
    super.visitSimpleIdentifier(node);
  }

  bool _isPropertyAccessRightSide(SimpleIdentifier node) {
    final parent = node.parent;
    if (parent is PrefixedIdentifier && identical(parent.identifier, node)) {
      return true;
    }
    if (parent is PropertyAccess && identical(parent.propertyName, node)) {
      return true;
    }
    return false;
  }
}
