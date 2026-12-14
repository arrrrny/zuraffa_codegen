import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/identity_expression_inspector.dart';

/// Inspects [expression] as the body of a one-parameter `extractIdentity`.
IdentityExpressionAstInspector inspect(String expression) {
  final parsed = parseString(
    content: 'Map<String, Object?> _identity(dynamic input) => $expression;',
    throwIfDiagnostics: false,
  );
  final body = parsed.unit.declarations
      .whereType<FunctionDeclaration>()
      .first
      .functionExpression
      .body;
  final inspector = IdentityExpressionAstInspector();
  body.accept(inspector);
  return inspector;
}

void main() {
  group('IdentityExpressionAstInspector', () {
    test('records that an input-derived map references input', () {
      final inspector = inspect("{'id': input.id}");
      expect(inspector.referencesInput, isTrue);
      expect(inspector.returnsEmptyMap, isFalse);
    });

    test('flags an empty identity map', () {
      final inspector = inspect('{}');
      expect(inspector.returnsEmptyMap, isTrue);
      expect(inspector.referencesInput, isFalse);
    });

    test('a property named input on the right side is not a reference', () {
      final inspector = inspect("{'id': other.input}");
      expect(inspector.referencesInput, isFalse);
    });

    test('a bare input identifier is a reference', () {
      final inspector = inspect("{'id': input}");
      expect(inspector.referencesInput, isTrue);
    });
  });
}
