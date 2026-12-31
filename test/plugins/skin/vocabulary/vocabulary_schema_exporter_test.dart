import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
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
    test('plan() writes the emitted schema to the curated path', () async {
      // `emit()` is asserted below; `plan()` is the seam the pipeline calls, and
      // a mutant in its FileOperation arguments leaves the same `emit()` output
      // written to nothing (or to nowhere).
      final plan = await VocabularySchemaExporter(registry: registry)
          .plan(GenerationContext.create());

      final operation = plan.operations.single;
      expect(operation.path, 'lib/src/skin/ui_vocabulary_schema.dart');
      expect(operation.content, contains(r'abstract class $UiNode'));
    });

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

    test(
      'emits a concrete final UiNodeDescriptor and never instantiates an '
      'abstract class (issue #2208)',
      () {
        final source = VocabularySchemaExporter(registry: registry).emit();
        expect(source, contains('final class UiNodeDescriptor'));
        expect(source, isNot(contains('abstract class')));
        expect(source, isNot(contains(r'$UiNode(')));
        expect(source, contains('const UiNodeDescriptor('));
        expect(source, contains("'zfa.button': UiNodeDescriptor("));
        expect(parseString(content: source).errors, isEmpty);
      },
    );
  });
}
