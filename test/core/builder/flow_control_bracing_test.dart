import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:analyzer/dart/ast/visitor.dart' as ast_vis;

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

/// Collects every flow-control statement whose body is a single non-block
/// statement — the shape the `curly_braces_in_flow_control_structures` lint
/// rejects. An empty list means the scanned source is clean.
///
/// `ForStatement` covers classic `for` as well as for-in/for-of (analyzer 14
/// models those with `ForEachParts` on the same node), so one check covers all
/// of them. Collection elements (`ForElement`) are deliberately not matched —
/// they are not statements and must never be braced.
class _UnbracedFlowCollector extends ast_vis.RecursiveAstVisitor<void> {
  final List<String> found = <String>[];

  static bool _needsBrace(ast.Statement body) =>
      body is! ast.Block && body is! ast.EmptyStatement;

  @override
  void visitIfStatement(ast.IfStatement node) {
    if (_needsBrace(node.thenStatement)) found.add('if.then');
    final else_ = node.elseStatement;
    // An `else if` chain is a nested IfStatement, not a plain body; its own
    // then is visited separately, so the chain itself is not flagged here.
    if (else_ != null && _needsBrace(else_) && else_ is! ast.IfStatement) {
      found.add('if.else');
    }
    super.visitIfStatement(node);
  }

  @override
  void visitForStatement(ast.ForStatement node) {
    if (_needsBrace(node.body)) found.add('for.body');
    super.visitForStatement(node);
  }

  @override
  void visitWhileStatement(ast.WhileStatement node) {
    if (_needsBrace(node.body)) found.add('while.body');
    super.visitWhileStatement(node);
  }

  @override
  void visitDoStatement(ast.DoStatement node) {
    if (_needsBrace(node.body)) found.add('do.body');
    super.visitDoStatement(node);
  }
}

/// Counts collection elements (`for`-in/for-of as collection elements) so a
/// regression that turns one into a block is caught.
class _CollectionElementCollector extends ast_vis.RecursiveAstVisitor<void> {
  int forElements = 0;

  @override
  void visitForElement(ast.ForElement node) {
    forElements++;
    super.visitForElement(node);
  }
}

/// Result of scanning emitted source: null when it does not parse (syntax
/// error), else the unbraced flow-control bodies and the collection-element
/// count.
typedef _Scan = ({List<String> unbraced, int forElements})?;

_Scan _inspect(String source) {
  final result = parseString(content: source, throwIfDiagnostics: false);
  if (result.errors.isNotEmpty) return null;
  final flow = _UnbracedFlowCollector()..visitCompilationUnit(result.unit);
  final elements = _CollectionElementCollector()
    ..visitCompilationUnit(result.unit);
  return (unbraced: flow.found, forElements: elements.forElements);
}

Library libraryWith(String body, {String name = 'demo'}) => Library(
  (b) => b
    ..name = '${name}_lib'
    ..body.add(
      Method(
        (m) => m
          ..name = name
          ..returns = refer('void')
          ..body = Code(body),
      ),
    ),
);

void main() {
  group('collector sanity', () {
    test('detects an unbraced if in a raw source (traversal works)', () {
      final result = _inspect('void f() { if (x) y; }');
      expect(result, isNotNull);
      expect(result!.unbraced, contains('if.then'));
    });

    test(
      'does not flag a collection-for element or a braced block as unbraced',
      () {
        final result = _inspect(
          'void f() { final x = [for (final e in l) e]; if (c) { y; } }',
        );
        expect(result, isNotNull);
        expect(result!.unbraced, isEmpty);
        expect(result.forElements, greaterThan(0));
      },
    );
  });

  group('CodeBuilderFactory.emit braces single-statement flow control (issue #2668)', () {
    test(
      'braces unbraced single-statement if/for/while in emitted method bodies',
      () {
        final emitted = CodeBuilderFactory.emit(
          libraryWith(
            'if (x) return 1;\n'
            'for (final e in list) use(e);\n'
            'while (c) tick();',
          ),
        );
        final result = _inspect(emitted);
        expect(
          result,
          isNotNull,
          reason: 'emitted output does not parse:\n$emitted',
        );
        expect(
          result!.unbraced,
          isEmpty,
          reason:
              'emitted output still contains unbraced single-statement '
              'flow control: ${result.unbraced}\n--- emitted ---\n$emitted',
        );
      },
    );

    test(
      'does not brace collection-for elements or rewrite string literals',
      () {
        final emitted = CodeBuilderFactory.emit(
          libraryWith(
            'final items = <int>[for (final e in list) e.use(),];\n'
            "const marker = 'if (x) return 1;';\n",
            name: 'coll',
          ),
        );
        final result = _inspect(emitted);
        expect(
          result,
          isNotNull,
          reason:
              'emitted source does not parse (possible over-bracing):\n'
              '$emitted',
        );
        // The collection-for is still a collection element, not a block.
        expect(
          result!.forElements,
          greaterThan(0),
          reason:
              'the collection-for element was turned into a block — '
              'over-bracing corruption\n--- emitted ---\n$emitted',
        );
        // The string literal sentinel is preserved verbatim.
        expect(
          emitted,
          contains("'if (x) return 1;'"),
          reason:
              'a string literal containing unbraced control text was '
              'rewritten\n--- emitted ---\n$emitted',
        );
        expect(
          result.unbraced,
          isEmpty,
          reason: 'unexpected unbraced flow: ${result.unbraced}',
        );
      },
    );

    test('does not brace collection if-elements or for-elements', () {
      final emitted = CodeBuilderFactory.emit(
        libraryWith(
          'final ids = <String>[\n'
          '  for (final n in nodes) if (n.visible) n.id,\n'
          '  for (final y in ys) y,\n'
          '  if (flag) head,\n'
          '];\n',
          name: 'ifelem',
        ),
      );
      final result = _inspect(emitted);
      expect(
        result,
        isNotNull,
        reason:
            'emitted source does not parse (possible over-bracing):\n'
            '$emitted',
      );
      expect(
        emitted,
        contains(RegExp(r'if\s*\(\s*n\.visible\s*\)\s*n\.id,')),
        reason:
            'a collection if-element was braced — corruption\n'
            '--- emitted ---\n$emitted',
      );
      expect(
        emitted,
        contains(
          RegExp(
            r'for\s*\(\s*final n in nodes\)\s*if\s*\(\s*n\.visible\s*\)\s*n\.id,',
          ),
        ),
        reason:
            'a collection for-element was braced — corruption\n'
            '--- emitted ---\n$emitted',
      );
      expect(result!.forElements, greaterThan(0));
      expect(result.unbraced, isEmpty);
    });

    test(
      'is deterministic and does not double-brace already-braced output',
      () {
        Library alreadyBraced() => libraryWith(
          'if (x) {\n  return 1;\n}\nfor (final e in list) {\n  use(e);\n}',
          name: 'braced',
        );
        final first = CodeBuilderFactory.emit(alreadyBraced());
        final second = CodeBuilderFactory.emit(alreadyBraced());
        expect(second, first, reason: 'emit is not deterministic');
        expect(
          first,
          isNot(contains('{{')),
          reason: 'already-braced output was double-braced',
        );
        final result = _inspect(first);
        expect(result, isNotNull);
        expect(result!.unbraced, isEmpty);
      },
    );
  });
}
