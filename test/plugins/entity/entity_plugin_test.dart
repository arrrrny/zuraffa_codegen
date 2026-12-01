import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final plugin = EntityPlugin(
    entities: [
      EntitySpec(
        name: 'User',
        principalKey: 'id',
        fields: const [
          PatternField(name: 'id', type: 'String'),
          PatternField(name: 'name', type: 'String'),
        ],
        intents: [
          IntentSpec(
            name: 'CreateUser',
            fields: const [PatternField(name: 'name', type: 'String')],
          ),
        ],
      ),
    ],
  );

  test('provides the entity capability', () {
    expect(plugin.id, 'entity');
    expect(plugin.provides, {Capability.entity});
  });

  test(
    'emits the entity contract with @ZorphyEntity and the principal key',
    () async {
      final plan = await plugin.plan(context());
      final op = plan.operations.single;
      expect(op.path, 'lib/src/domain/entities/user/user.dart');
      final content = op.content!;
      expect(content, contains('@ZorphyEntity(principalKey: #id)'));
      expect(content, contains('abstract class User'));
      expect(content, contains('this.id'));
      expect(content, contains('final String id'));
      expect(content, contains('final String name'));
    },
  );

  test(
    'emits @ZorphyIntent command types, never legacy v2 or .zorphy.dart parts',
    () async {
      final content = (await plugin.plan(context())).operations.single.content!;
      expect(content, contains('@ZorphyIntent'));
      expect(content, contains('abstract class CreateUser'));
      expect(content, isNot(contains('@Zorphy(')));
      expect(content, isNot(contains('.zorphy.dart')));
    },
  );

  test('an empty entity list plans no operations', () async {
    final plan = await EntityPlugin(entities: const []).plan(context());
    expect(plan.operations, isEmpty);
  });

  test('emission is deterministic', () async {
    final first = (await plugin.plan(context())).operations.single.content;
    final second = (await plugin.plan(context())).operations.single.content;
    expect(first, equals(second));
  });
}
