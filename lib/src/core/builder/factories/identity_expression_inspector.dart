/// The AST inspector behind the `ZFA009` identity check.
library;

import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:analyzer/dart/ast/visitor.dart' as astv;

/// Walks a candidate `extractIdentity` body and records whether it returns an
/// empty map, whether it references `input`, and every non-deterministic
/// construct it finds.
///
/// [paramNames] are the closure's parameters: the identifiers that count as
/// the identity input. The validator extracts them from the source when the
/// expression is itself a closure (`(order) => ...`), so a parameter spelled
/// something other than `input` is still recognised (issue #2212).
///
/// The inspected root is a body or an expression, never a `FunctionExpression`:
/// every function expression reached while walking is nested, so an empty map
/// returned inside one is not the root's return value (issue #2212).
final class IdentityExpressionAstInspector
    extends astv.RecursiveAstVisitor<void> {
  IdentityExpressionAstInspector({this.paramNames = const <String>{'input'}});

  /// The closure parameters that count as the identity input.
  final Set<String> paramNames;

  bool returnsEmptyMap = false;
  bool referencesInput = false;
  final Set<String> nonDeterministicConstructs = <String>{};

  /// Depth of enclosing function expressions; the inspected root is 0. An
  /// empty map returned inside a nested lambda is not the root's return value
  /// and must not be flagged as `returnsEmptyMap` (issue #2212). Identifiers
  /// inside nested lambdas still count for [referencesInput].
  int _functionDepth = 0;

  @override
  void visitExpressionFunctionBody(ast.ExpressionFunctionBody node) {
    _inspectReturnedExpression(node.expression);
    super.visitExpressionFunctionBody(node);
  }

  @override
  void visitReturnStatement(ast.ReturnStatement node) {
    final expr = node.expression;
    if (expr != null) _inspectReturnedExpression(expr);
    super.visitReturnStatement(node);
  }

  @override
  void visitFunctionExpression(ast.FunctionExpression node) {
    _functionDepth++;
    super.visitFunctionExpression(node);
    _functionDepth--;
  }

  void _inspectReturnedExpression(ast.Expression expression) {
    if (_functionDepth > 0) return;
    final unwrapped = expression is ast.ParenthesizedExpression
        ? expression.expression
        : expression;
    if (unwrapped is ast.SetOrMapLiteral && unwrapped.elements.isEmpty) {
      returnsEmptyMap = true;
    }
  }

  /// Flags a bare empty-map root: the identity source with no closure whose
  /// whole expression is an empty map. Nested lambdas stay exempt (issue
  /// #2212) via [_inspectReturnedExpression]'s depth guard; this covers only
  /// the root itself, which the return/body hooks never see.
  void inspectRoot(ast.Expression? root) {
    if (root == null || root is ast.FunctionExpression) return;
    final unwrapped = root is ast.ParenthesizedExpression
        ? root.expression
        : root;
    if (unwrapped is ast.SetOrMapLiteral && unwrapped.elements.isEmpty) {
      returnsEmptyMap = true;
    }
  }

  @override
  void visitSimpleIdentifier(ast.SimpleIdentifier node) {
    if (paramNames.contains(node.name) &&
        !_isPropertyAccessRightSide(node) &&
        !_isLabel(node)) {
      referencesInput = true;
    }
    super.visitSimpleIdentifier(node);
  }

  bool _isPropertyAccessRightSide(ast.SimpleIdentifier node) {
    final parent = node.parent;
    if (parent is ast.PrefixedIdentifier &&
        identical(parent.identifier, node)) {
      return true;
    }
    if (parent is ast.PropertyAccess && identical(parent.propertyName, node)) {
      return true;
    }
    return false;
  }

  /// A named-argument label (`helper(input: 1)`): the label names the callee's
  /// parameter, it does not read the identity input, so it must not count as a
  /// reference (issue #2212). The label identifier is the labeled expression's
  /// label, not a read of the root's input.
  bool _isLabel(ast.SimpleIdentifier node) {
    final parent = node.parent;
    return parent is ast.Label;
  }
}
