/// The AST visitors behind the proof chain's `ZFA009` source seam.
///
/// Split out of `proof_chain_runner.dart` (module-size ceiling): they walk one
/// parsed unit and are independent of the chain's receipt/verdict bookkeeping.
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import 'identity_determinism.dart';
import 'proof_diagnostic.dart';

/// Reports `ZFA009` on every `ZfaTask(...)` creation in a unit: a missing
/// `extractIdentity`, an empty identity map, a non-deterministic construct, or
/// an identity that never reads its own input parameter.
final class DurableIdentityAstVisitor extends RecursiveAstVisitor<void> {
  const DurableIdentityAstVisitor({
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
    final inspector = ExtractIdentityBodyInspector();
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
final class ExtractIdentityBodyInspector extends RecursiveAstVisitor<void> {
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
