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
      expect(operation.content, contains('final class UiNodeDescriptor'));
    });

    test('emits a deterministic, valid, code_builder-only schema', () {
      final source = VocabularySchemaExporter(registry: registry).emit();
      expect(source, contains('final class UiNodeDescriptor'));
      expect(
        source,
        contains(
          'const UiNodeDescriptor(this.contractId, this.kind, this.bindings);',
        ),
      );
      expect(source, contains("'zfa.button': UiNodeDescriptor("));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
      expect(
        VocabularySchemaExporter(registry: registry).emit(),
        equals(source),
      );
    });

    test('emits a concrete final UiNodeDescriptor and never instantiates an '
        'abstract class (issue #2208)', () {
      final source = VocabularySchemaExporter(registry: registry).emit();
      expect(source, contains('final class UiNodeDescriptor'));
      expect(source, isNot(contains('abstract class')));
      expect(source, isNot(contains(r'$UiNode(')));
      expect(source, contains('const UiNodeDescriptor('));
      expect(source, contains("'zfa.button': UiNodeDescriptor("));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('escapes dollar signs and backslashes in emitted literals via '
        'SpecLibrary.dartStringLiteral (issue #2208)', () {
      final registry = UiNodeRegistry(
        nodes: [
          UiNodeContract(
            contractId: 'a\$b', // value: a$b
            kind: 'k',
            bindings: ['a\\b'], // value contains a backslash
          ),
        ],
      );
      final source = VocabularySchemaExporter(registry: registry).emit();
      // dartStringLiteral escapes backslash-first, then $, so the emitted
      // literals cannot terminate, interpolate, or mis-escape; reverting to
      // code_builder's literalString would leave a bare $ and a raw \.
      expect(source, contains(r'a\$b'));
      expect(source, contains(r'a\\b'));
      expect(parseString(content: source).errors, isEmpty);
    });
  });
}
