import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/composite_scaffolder.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/payload_validator.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart';

/// `zfa skin` / `--ui` vocabulary authority (ZCG-010 / issue #44).
///
/// The contract under test:
///
///  * [UiNodeRegistry] is the in-memory authority over the v8 polymorphic
///    `UiNode` contracts: it indexes every node by its `contractId` and
///    rejects a duplicate id, so a skin can resolve a node by contract.
///  * [UiPayloadValidator] checks a binding payload against the registry: a
///    binding URI must name a known scheme (`store:`, `ui:`, `domain:`) and a
///    `visibleWhen` expression must parse, otherwise the payload is invalid.
///  * [VocabularySchemaExporter] emits the registry as a deterministic
///    `package:code_builder` schema library — one `UiNodeDescriptor` per
///    contract — with zero `StringBuffer` and no Flutter import.
///  * [CompositeScaffolder] emits a composite scaffold that composes child
///    contract nodes into one surface, again 100% `code_builder`.
void main() {
  group('UiNodeRegistry — authority', () {
    test('indexes nodes by contractId and resolves them', () {
      final registry = UiNodeRegistry(
        nodes: [
          const UiNodeContract(contractId: 'zfa.button', kind: 'button'),
          const UiNodeContract(contractId: 'zfa.card', kind: 'card'),
        ],
      );

      expect(registry.contractIds, ['zfa.button', 'zfa.card']);
      expect(registry.resolve('zfa.card')?.kind, 'card');
      expect(registry.resolve('zfa.missing'), isNull);
    });

    test('rejects a duplicate contractId', () {
      expect(
        () => UiNodeRegistry(
          nodes: [
            const UiNodeContract(contractId: 'zfa.button', kind: 'button'),
            const UiNodeContract(contractId: 'zfa.button', kind: 'button'),
          ],
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('an empty registry resolves nothing', () {
      final registry = UiNodeRegistry();
      expect(registry.contractIds, isEmpty);
      expect(registry.resolve('zfa.button'), isNull);
    });
  });

  group('UiPayloadValidator — binding + visibility', () {
    final registry = UiNodeRegistry(
      nodes: [const UiNodeContract(contractId: 'zfa.button', kind: 'button')],
    );

    test('accepts a known binding scheme', () {
      final result = UiPayloadValidator(registry: registry).validate(
        const UiPayload(
          contractId: 'zfa.button',
          binding: 'store:user.name',
          visibleWhen: 'user.isLoggedIn',
        ),
      );

      expect(result.valid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('rejects an unknown binding scheme', () {
      final result = UiPayloadValidator(registry: registry).validate(
        const UiPayload(contractId: 'zfa.button', binding: 'bogus:user.name'),
      );

      expect(result.valid, isFalse);
      expect(result.errors, contains(contains('binding')));
    });

    test('rejects an unknown contractId', () {
      final result = UiPayloadValidator(registry: registry)
          .validate(const UiPayload(contractId: 'zfa.unknown'));

      expect(result.valid, isFalse);
      expect(result.errors, contains(contains('contractId')));
    });

    test('rejects a malformed visibleWhen expression', () {
      final result = UiPayloadValidator(registry: registry).validate(
        const UiPayload(contractId: 'zfa.button', visibleWhen: 'user.('),
      );

      expect(result.valid, isFalse);
      expect(result.errors, contains(contains('visibleWhen')));
    });
  });

  group('VocabularySchemaExporter — code_builder emission', () {
    final registry = UiNodeRegistry(
      nodes: [
        const UiNodeContract(
          contractId: 'zfa.button',
          kind: 'button',
          bindings: ['store:enabled', 'ui:label'],
        ),
      ],
    );

    test(
      'emits one UiNodeDescriptor descriptor per contract, deterministically',
      () {
        final source = VocabularySchemaExporter(registry: registry).emit();

        expect(source, contains('final class UiNodeDescriptor'));
        expect(source, contains("'zfa.button': UiNodeDescriptor("));
        expect(source, contains("'store:enabled'"));
        expect(source, isNot(contains('StringBuffer')));
        expect(
          VocabularySchemaExporter(registry: registry).emit(),
          equals(source),
        );
        expect(parseString(content: source).errors, isEmpty);
      },
    );

    test('does not import Flutter or nochterm', () {
      final source = VocabularySchemaExporter(registry: registry).emit();

      expect(source, isNot(contains('package:flutter')));
      expect(source, isNot(contains('nocterm')));
    });

    test('plans the schema file under lib/src/skin', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await VocabularySchemaExporter(registry: registry)
          .plan(generation);

      expect(plan.operations.map((o) => o.path), [
        'lib/src/skin/ui_vocabulary_schema.dart',
      ]);
    });
  });

  group('CompositeScaffolder — code_builder emission', () {
    test('emits a composite surface composing child contracts', () {
      final source = CompositeScaffolder(
        name: 'LoginSurface',
        children: const ['zfa.button', 'zfa.input'],
      ).emit();

      expect(source, contains('class LoginSurface'));
      expect(source, contains("'zfa.button'"));
      expect(source, contains("'zfa.input'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('is deterministic', () {
      final a = CompositeScaffolder(
        name: 'LoginSurface',
        children: const ['zfa.button'],
      ).emit();
      final b = CompositeScaffolder(
        name: 'LoginSurface',
        children: const ['zfa.button'],
      ).emit();
      expect(a, equals(b));
    });

    test('provides the ui capability and depends on nothing', () {
      final scaffolder = CompositeScaffolder(name: 'S', children: const []);
      expect(scaffolder.id, 'skin.composite');
      expect(scaffolder.provides, contains(Capability.ui));
      expect(scaffolder.dependsOn, isEmpty);
    });
  });
}
