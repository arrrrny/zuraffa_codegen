import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart';

/// Mirror test for `vocabulary_schema_exporter.dart` (TDD pairing, ZCG-010).
void main() {
  final registry = UiNodeRegistry(
    nodes: const [
      UiNodeContract(
        contractId: 'zfa.button',
        kind: 'button',
        bindings: ['store:enabled'],
      ),
    ],
  );

  group('VocabularySchemaExporter', () {
    test('emits a deterministic, valid, code_builder-only schema', () {
      final source = VocabularySchemaExporter(registry: registry).emit();
      expect(source, contains('abstract class \$UiNode'));
      expect(
        source,
        contains('const \$UiNode(this.contractId, this.kind, this.bindings);'),
      );
      expect(source, contains("'zfa.button': \$UiNode("));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
      expect(
        VocabularySchemaExporter(registry: registry).emit(),
        equals(source),
      );
    });
  });
}
