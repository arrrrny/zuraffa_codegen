import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  group('EntityPlugin value hierarchies (issue #306)', () {
    test(
      'emits a multi-level @ZorphyValue hierarchy into ONE library at a '
      'caller-chosen path, with discriminator and explicitSubTypes',
      () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'UiNode',
              archetype: ZorphyArchetype.value,
              path: 'lib/src/ast/ui_node.dart',
              discriminator: 'nodeType',
              explicitSubTypes: const ['LayoutUiNode', 'DisplayUiNode'],
              fields: const [PatternField(name: 'contractId', type: 'String')],
            ),
            EntitySpec(
              name: 'LayoutUiNode',
              archetype: ZorphyArchetype.value,
              path: 'lib/src/ast/ui_node.dart',
              implementsType: 'UiNode',
              fields: const [
                PatternField(name: 'children', type: 'List<UiNode>'),
              ],
            ),
            EntitySpec(
              name: 'StackUiNode',
              archetype: ZorphyArchetype.value,
              path: 'lib/src/ast/ui_node.dart',
              implementsType: 'LayoutUiNode',
              fields: const [PatternField(name: 'depth', type: 'int')],
            ),
          ],
        );

        final plan = await plugin.plan(context());

        expect(plan.operations, hasLength(1));
        final content = plan.operations.single.content!;
        expect(plan.operations.single.path, 'lib/src/ast/ui_node.dart');
        expect(content, contains("part 'ui_node.zorphy.dart';"));
        expect(
          content,
          allOf(
            contains('@ZorphyValue('),
            contains("discriminator: 'nodeType',"),
            contains('explicitSubTypes: [\$LayoutUiNode, \$DisplayUiNode],'),
          ),
        );
        expect(content, contains('abstract class \$UiNode'));
        expect(
          content,
          contains('abstract class \$LayoutUiNode implements \$UiNode'),
        );
        expect(
          content,
          contains('abstract class \$StackUiNode implements \$LayoutUiNode'),
        );
        expect(content, contains('String get contractId;'));
        expect(content, contains('List<UiNode> get children;'));
        expect(content, contains('int get depth;'));
      },
    );

    test('emits @ZorphyEntity at a caller-chosen path', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'UiScreenDocument',
            principalKey: ['screenId'],
            path: 'lib/src/ast/ui_screen_document.dart',
            fields: const [
              PatternField(name: 'screenId', type: 'String'),
              PatternField(name: 'title', type: 'String'),
            ],
          ),
        ],
      );

      final plan = await plugin.plan(context());

      final operation = plan.operations.singleWhere(
        (operation) => operation.path == 'lib/src/ast/ui_screen_document.dart',
      );
      expect(plan.operations.map((operation) => operation.path), [
        'lib/src/ast/ui_screen_document.dart',
        'test/ast/ui_screen_document_test.dart',
      ]);
      final content = operation.content!;
      expect(content, contains('@ZorphyEntity(principalKey: #screenId)'));
      expect(content, contains("part 'ui_screen_document.zorphy.dart';"));
      expect(content, contains('abstract class \$UiScreenDocument'));
    });

    test('keeps the legacy default path and flat emission untouched', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'User',
            principalKey: ['id'],
            fields: const [PatternField(name: 'id', type: 'String')],
          ),
        ],
      );

      final plan = await plugin.plan(context());

      expect(plan.operations.map((operation) => operation.path), [
        'lib/src/domain/entities/user/user.dart',
        'test/domain/entities/user/user_test.dart',
      ]);
      final content = plan.operations.first.content!;
      expect(content, contains('@ZorphyEntity(principalKey: #id)'));
      expect(content, contains("part 'user.zorphy.dart';"));
    });

    test('does not emit a principalKey for a value archetype', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Money',
            archetype: ZorphyArchetype.value,
            fields: const [PatternField(name: 'cents', type: 'int')],
          ),
        ],
      );

      final content = (await plugin.plan(context())).operations.single.content!;
      expect(content, contains('@ZorphyValue()'));
      expect(content, isNot(contains('principalKey')));
    });

    test('emits every hierarchy node beside its ROOT when a branch overrides '
        'the path', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'UiNode',
            archetype: ZorphyArchetype.value,
            path: 'lib/src/ast/ui_node.dart',
            fields: const [PatternField(name: 'contractId', type: 'String')],
          ),
          EntitySpec(
            name: 'LayoutUiNode',
            archetype: ZorphyArchetype.value,
            path: 'lib/src/ast/layout_ui_node.dart',
            implementsType: 'UiNode',
          ),
        ],
      );

      final plan = await plugin.plan(context());

      expect(plan.operations, hasLength(1));
      expect(plan.operations.single.path, 'lib/src/ast/ui_node.dart');
      expect(plan.operations.single.content, contains('class \$LayoutUiNode'));
    });

    test('keeps a hierarchy together at the root legacy path when no path '
        'is chosen', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'UiNode',
            archetype: ZorphyArchetype.value,
            fields: const [PatternField(name: 'contractId', type: 'String')],
          ),
          EntitySpec(
            name: 'LayoutUiNode',
            archetype: ZorphyArchetype.value,
            implementsType: 'UiNode',
          ),
        ],
      );

      final plan = await plugin.plan(context());

      expect(plan.operations, hasLength(1));
      expect(
        plan.operations.single.path,
        'lib/src/domain/entities/ui_node/ui_node.dart',
      );
    });

    test(
      'omits explicitSubTypes on a union, which does not accept it',
      () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'Shape',
              archetype: ZorphyArchetype.union,
              discriminator: 'shapeKind',
              explicitSubTypes: const ['Circle'],
            ),
          ],
        );

        final content = (await plugin.plan(context()))
            .operations
            .single
            .content!;

        expect(content, contains("@ZorphyUnion(discriminator: 'shapeKind')"));
        expect(content, isNot(contains('explicitSubTypes')));
      },
    );

    test('groups entities by path and preserves declaration order', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'A',
            path: 'lib/src/ast/a.dart',
            fields: const [PatternField(name: 'x', type: 'int')],
          ),
          EntitySpec(
            name: 'B',
            path: 'lib/src/ast/b.dart',
            fields: const [PatternField(name: 'y', type: 'int')],
          ),
          EntitySpec(
            name: 'C',
            path: 'lib/src/ast/a.dart',
            fields: const [PatternField(name: 'z', type: 'int')],
          ),
        ],
      );

      final plan = await plugin.plan(context());
      expect(plan.operations.map((op) => op.path), [
        'lib/src/ast/a.dart',
        'test/ast/a_test.dart',
        'lib/src/ast/b.dart',
        'test/ast/b_test.dart',
      ]);
      final a = plan.operations.first.content!;
      expect(a.indexOf('class \$A'), lessThan(a.indexOf('class \$C')));
    });
  });
}
