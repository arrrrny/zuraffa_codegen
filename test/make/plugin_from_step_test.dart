import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

/// `pluginFromStep` is the adapter between a [MakeStep] and a concrete plugin
/// (zuraffa_codegen#124). An unknown or unwired plugin must fail loudly with
/// exit `2`, never plan nothing and report success (#126).
void main() {
  group('pluginFromStep', () {
    test('builds an entity plugin for entity:Product', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'entity', target: 'Product'),
      );
      expect(plugin.id, 'entity');
    });

    test('builds a repository plugin for repository:Product', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'repository', target: 'Product'),
      );
      expect(plugin.id, 'repository');
    });

    test('builds a usecase plugin from a fully specified step', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {
            'identityFields': ['id'],
            'phases': [
              {
                'name': 'run',
                'inputType': 'UpdateProductIntent',
                'outputType': 'Product',
                'serviceField': '_service',
                'executeMethod': 'run',
              },
            ],
          },
        ),
      );
      expect(plugin.id, 'usecase');
    });

    test('parses an explicit replaySafe: true through the make spec', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Counter',
          spec: const {
            'fields': {'id': 'String'},
            'intents': [
              {'name': 'Ping', 'replaySafe': true},
            ],
          },
        ),
      ) as EntityPlugin;
      final intent = plugin.entities.single.intents.single;
      expect(intent.name, 'Ping');
      expect(intent.replaySafe, isTrue);
    });

    test('parses a @ZorphyValue hierarchy from the make spec (issue #306)', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'UiNode',
          spec: const {
            'archetype': 'value',
            'path': 'lib/src/ast/ui_node.dart',
            'discriminator': 'nodeType',
            'explicitSubTypes': ['LayoutUiNode'],
            'fields': {'contractId': 'String'},
            'hierarchy': [
              {
                'name': 'LayoutUiNode',
                'implements': 'UiNode',
                'fields': {'children': 'List<UiNode>'},
              },
              {'name': 'StackUiNode', 'implements': 'LayoutUiNode'},
            ],
          },
        ),
      ) as EntityPlugin;

      expect(plugin.entities, hasLength(3));
      final root = plugin.entities.first;
      expect(root.name, 'UiNode');
      expect(root.archetype, ZorphyArchetype.value);
      expect(root.path, 'lib/src/ast/ui_node.dart');
      expect(root.discriminator, 'nodeType');
      expect(root.explicitSubTypes, ['LayoutUiNode']);

      final intermediate = plugin.entities[1];
      expect(intermediate.path, 'lib/src/ast/ui_node.dart');
      expect(intermediate.implementsType, 'UiNode');
      expect(intermediate.archetype, ZorphyArchetype.value);

      final leaf = plugin.entities[2];
      expect(leaf.name, 'StackUiNode');
      expect(leaf.implementsType, 'LayoutUiNode');
      expect(leaf.fields, isEmpty);
    });

    test('defaults replaySafe to false when the make spec omits it', () {
      final plugin = pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Counter',
          spec: const {
            'fields': {'id': 'String'},
            'intents': [
              {'name': 'Ping'},
            ],
          },
        ),
      ) as EntityPlugin;
      expect(plugin.entities.single.intents.single.replaySafe, isFalse);
    });

    test('builds a state plugin for state:Product', () {
      final plugin = pluginFromStep(
        MakeStep(plugin: 'state', target: 'Product'),
      );
      expect(plugin.id, 'state');
    });

    test('builds a di plugin for di:Product', () {
      final plugin = pluginFromStep(MakeStep(plugin: 'di', target: 'Product'));
      expect(plugin.id, 'di');
    });

    test('throws when a di step has no target', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'di')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('needs a target'),
          ),
        ),
      );
    });

    test('throws when an unwired plugin is named', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'mystery', target: 'Product')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('not wired'),
          ),
        ),
      );
    });

    test('throws when a single-target plugin has no target', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'repository')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('needs a target'),
          ),
        ),
      );
    });
  });

  group('defaultSpecFor', () {
    test('gives an entity step a usable default payload', () {
      final spec = defaultSpecFor(
        MakeStep(plugin: 'entity', target: 'Product'),
      );
      expect(spec['principalKey'], 'id');
      expect(spec['fields'], isA<Map>());
    });

    test('is empty for an unknown plugin', () {
      expect(
        defaultSpecFor(MakeStep(plugin: 'mystery', target: 'Thing')),
        isEmpty,
      );
    });
  });

  group('synthesizedSpecFor', () {
    test('gives a closure-synthesized usecase a complete durable spec', () {
      final spec = synthesizedSpecFor(
        MakeStep(plugin: 'usecase', target: 'Product'),
      );
      expect(spec['outputType'], 'Product');
      expect(spec['identityFields'], isA<List>());
      expect(spec['phases'], isA<List>());
    });

    test('defers to defaultSpecFor for a non-usecase plugin', () {
      final spec = synthesizedSpecFor(
        MakeStep(plugin: 'entity', target: 'Product'),
      );
      expect(spec['fields'], isA<Map>());
    });
  });

  group('dependencyTargetFor', () {
    test('uses the usecase outputType for a synthesized entity', () {
      final target = dependencyTargetFor(
        providerId: 'entity',
        step: MakeStep(
          plugin: 'usecase',
          target: 'UpdateProduct',
          spec: const {'outputType': 'Product'},
        ),
      );
      expect(target, 'Product');
    });

    test('falls back to the step target when no outputType is declared', () {
      final target = dependencyTargetFor(
        providerId: 'entity',
        step: MakeStep(plugin: 'usecase', target: 'UpdateProduct'),
      );
      expect(target, 'UpdateProduct');
    });

    test('forwards the step target for a non-entity provider', () {
      final target = dependencyTargetFor(
        providerId: 'repository',
        step: MakeStep(plugin: 'usecase', target: 'UpdateProduct'),
      );
      expect(target, 'UpdateProduct');
    });
  });
}
