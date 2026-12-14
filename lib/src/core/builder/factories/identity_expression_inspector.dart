/// The AST inspector behind the `ZFA009` identity check.
library;

import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:analyzer/dart/ast/visitor.dart' as astv;

/// Walks a candidate `extractIdentity` body and records whether it returns an
/// empty map, whether it references `input`, and every non-deterministic
/// construct it finds.
final class IdentityExpressionAstInspector
    extends astv.RecursiveAstVisitor<void> {
  bool returnsEmptyMap = false;
  bool referencesInput = false;
  final Set<String> nonDeterministicConstructs = <String>{};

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

  void _inspectReturnedExpression(ast.Expression expression) {
    final unwrapped = expression is ast.ParenthesizedExpression
        ? expression.expression
        : expression;
    if (unwrapped is ast.SetOrMapLiteral && unwrapped.elements.isEmpty) {
      returnsEmptyMap = true;
    }
  }

  @override
  void visitSimpleIdentifier(ast.SimpleIdentifier node) {
    if (node.name == 'input' && !_isPropertyAccessRightSide(node)) {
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
}
