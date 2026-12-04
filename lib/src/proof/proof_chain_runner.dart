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

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;

import 'boundary_hygiene_auditor.dart';
import 'proof_diagnostic.dart';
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

  /// Runs the boundary auditor and the receipt verifier over [projectRoot] and
  /// answers with a typed [ProofReport].
  ///
  /// This is the diagnostics form of [run]: the same auditor, the same
  /// `--> fix:` hints and the same `ZFA009`-under-[strict] grading, but every
  /// finding is a [ProofDiagnostic] with its severity and exact location, so a
  /// caller renders or serializes it ([ProofReport.toJson]) instead of parsing
  /// a report string. [ProofReport.passed] is decided by severities alone —
  /// any error fails, and under [strict] any warning fails too.
  Future<ProofReport> runReport({
    required String projectRoot,
    bool strict = false,
  }) async {
    final normalizedRoot = p.normalize(p.absolute(projectRoot));
    final libDir = Directory(p.join(normalizedRoot, 'lib'));
    if (!await libDir.exists()) {
      return ProofReport(
        projectRoot: normalizedRoot,
        strict: strict,
        passed: true,
        diagnostics: const <ProofDiagnostic>[],
      );
    }

    final diagnostics = <ProofDiagnostic>[
      ...await BoundaryHygieneAuditor(
        root: normalizedRoot,
      ).auditDirectory(libDir, strict: strict),
    ]..sort(ProofReport.compareDiagnostics);

    final hasErrors = diagnostics.any((d) => d.severity == ProofSeverity.error);
    final hasWarnings = diagnostics.any(
      (d) => d.severity == ProofSeverity.warning,
    );
    return ProofReport(
      projectRoot: normalizedRoot,
      strict: strict,
      passed: !hasErrors && (!strict || !hasWarnings),
      diagnostics: diagnostics,
      exitCode: hasErrors
          ? exitBoundary
          : (strict && hasWarnings)
          ? exitBoundary
          : exitClean,
    );
  }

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
      _auditZfaTaskCreation(node);
    }
    super.visitInstanceCreationExpression(node);
  }

  void _auditZfaTaskCreation(InstanceCreationExpression node) {
    final loc = lineInfo.getLocation(node.offset);
    NamedArgument? extractIdentityArg;
    for (final arg in node.argumentList.arguments) {
      if (arg is NamedArgument && arg.name.lexeme == 'extractIdentity') {
        extractIdentityArg = arg;
        break;
      }
    }

    if (extractIdentityArg == null) {
      diagnostics.add(
        ProofDiagnostic(
          code: 'ZFA009',
          severity: ProofSeverity.error,
          filePath: filePath,
          line: loc.lineNumber,
          column: loc.columnNumber,
          message: 'Durable `ZfaTask` is missing required `extractIdentity`.',
          fixHint:
              '--> fix: supply `extractIdentity: (input) => <String, Object?>{\'id\': input.id}` derived deterministically from `input`.',
        ),
      );
      return;
    }

    final expr = extractIdentityArg.argumentExpression;
    final argLoc = lineInfo.getLocation(extractIdentityArg.offset);
    final inspector = _ExtractIdentityBodyInspector();
    expr.accept(inspector);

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
    return ProofDiagnostic(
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
final class _ExtractIdentityBodyInspector extends RecursiveAstVisitor<void> {
  static const Set<String> _nonDeterministicSymbols = <String>{
    'Random',
    'Uuid',
    'Ulid',
    'Stopwatch',
  };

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
    if (_nonDeterministicSymbols.contains(node.name)) {
      nonDeterministicConstructs.add(node.name);
    }
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final targetSource = node.target?.toSource();
    final methodName = node.methodName.name;

    if (targetSource == 'DateTime' &&
        (methodName == 'now' || methodName == 'timestamp')) {
      nonDeterministicConstructs.add('DateTime.$methodName');
    } else if (targetSource == 'Object' &&
        (methodName == 'hash' ||
            methodName == 'hashAll' ||
            methodName == 'hashAllUnordered')) {
      nonDeterministicConstructs.add('Object.$methodName');
    } else if (_nonDeterministicSymbols.contains(methodName)) {
      nonDeterministicConstructs.add(methodName);
    }

    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (_nonDeterministicSymbols.contains(typeName)) {
      nonDeterministicConstructs.add(typeName);
    }
    super.visitInstanceCreationExpression(node);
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
