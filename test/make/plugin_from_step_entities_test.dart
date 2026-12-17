import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

/// Pairing test for the entity spec parsing (AGENTS.md rule 11): the entity
/// fields a step can carry, and the root the plugin resolves against.
void main() {
  test('a step carries the entity imports list and the project root', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'entity',
        target: 'ImportProbe',
        spec: const {
          'archetype': 'value',
          'fields': {'state': 'NavigationState'},
          'imports': ['../navigation_state/navigation_state.dart'],
        },
      ),
      root: '/tmp/shop_app',
    ) as EntityPlugin;

    expect(plugin.root, '/tmp/shop_app');
    expect(plugin.entities.single.imports, [
      '../navigation_state/navigation_state.dart',
    ]);
  });

  test('schemaVersion and migrateWireName reach the entity spec', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'entity',
        target: 'Profile',
        spec: const {
          'fields': {'id': 'String'},
          'schemaVersion': 2,
          'migrateWireName': 'ProfileV1',
        },
      ),
    ) as EntityPlugin;

    expect(plugin.entities.single.schemaVersion, 2);
    expect(plugin.entities.single.migrateWireName, 'ProfileV1');
  });

  test('a composite principal key is a list of field names', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'entity',
        target: 'Listing',
        spec: const {
          'fields': {'sellerId': 'String', 'sku': 'String'},
          'principalKey': ['sellerId', 'sku'],
        },
      ),
    ) as EntityPlugin;

    expect(plugin.entities.single.principalKey, ['sellerId', 'sku']);
  });

  test('a malformed imports list is refused', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'ImportProbe',
          spec: const {'imports': 'not-a-list'},
        ),
      ),
      throwsA(anything),
    );
  });
}
