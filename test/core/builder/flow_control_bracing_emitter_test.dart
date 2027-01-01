import 'package:test/test.dart';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:analyzer/dart/ast/visitor.dart' as ast_vis;

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Collects every flow-control statement whose body is a single non-block
/// statement — the shape `curly_braces_in_flow_control_structures` rejects.
class _UnbracedFlowCollector extends ast_vis.RecursiveAstVisitor<void> {
  final List<String> found = <String>[];

  static bool _needsBrace(ast.Statement body) =>
      body is! ast.Block && body is! ast.EmptyStatement;

  @override
  void visitIfStatement(ast.IfStatement node) {
    if (_needsBrace(node.thenStatement)) found.add('if.then');
    final else_ = node.elseStatement;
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

/// null when the source does not parse; else the unbraced flow bodies.
List<String>? _unbraced(String source) {
  final result = parseString(content: source, throwIfDiagnostics: false);
  if (result.errors.isNotEmpty) return null;
  final flow = _UnbracedFlowCollector()..visitCompilationUnit(result.unit);
  return flow.found;
}

void main() {
  group('persistence emitter output is brace-normalized (issue #2668)', () {
    test('every emitted persistence file has no unbraced single-statement flow', () {
      // PersistenceFactory emits the adapter root + the store_internals part
      // through the _emitPart path (issue #2598), which used to skip the
      // brace-normalizing funnel and keep `if (!byKey.containsKey(key)) await …`
      // unbraced. The whole emission must come out brace-clean.
      final operations = PersistenceFactory().emit(coreVersion: '8.0.0-dev.76');
      expect(operations, isNotEmpty);
      final dartFiles = <String>[
        for (final op in operations)
          if (op.path.endsWith('.dart') && op.content != null) op.content!,
      ];
      expect(dartFiles, isNotEmpty, reason: 'no Dart files emitted');

      for (final content in dartFiles) {
        final unbraced = _unbraced(content);
        expect(
          unbraced,
          isNotNull,
          reason:
              'an emitted persistence file does not parse '
              '(possible over-bracing):\n${content.substring(0, content.length > 2000 ? 2000 : content.length)}',
        );
        expect(
          unbraced,
          isEmpty,
          reason:
              'an emitted persistence file still contains unbraced '
              'single-statement flow control — the _emitPart bypass was not '
              'fixed\n--- file ---\n$content',
        );
      }
    });
  });
}
