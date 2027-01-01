import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the entity emitter (issue #2099).
///
/// The entity plugin emits a zorphy archetype per `EntitySpec` through its real
/// `plan` path. Two cases: an entity with an intent (happy) and an entity with
/// an empty intent list (edge — the empty list).
void main() {
  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — entity with an intent emits the archetype', () async {
    await recordGoldenPlan(
      plugin: 'entity',
      caseName: 'happy',
      emit: () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'User',
              principalKey: ['id'],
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
        return (await plugin.plan(context())).operations;
      },
    );
  });

  test('edge — entity with an empty intent list', () async {
    await recordGoldenPlan(
      plugin: 'entity',
      caseName: 'edge',
      emit: () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'Order',
              principalKey: ['id'],
              fields: const [
                PatternField(name: 'id', type: 'String'),
                PatternField(name: 'title', type: 'String'),
              ],
              intents: const [],
            ),
          ],
        );
        return (await plugin.plan(context())).operations;
      },
    );
  });
}
