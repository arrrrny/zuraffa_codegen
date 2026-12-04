import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

/// The adapter between a [MakeStep] and a concrete plugin (zuraffa_codegen#124).
///
/// `zfaDefaultRegistry()` registers every emitter with empty inputs; a step
/// carries a target and a payload. These pin the wiring: each known plugin id
/// builds its plugin, an unknown id fails loudly with exit `2`, and the
/// type-aware dependency target never forwards a use case's own target as its
/// entity.
void main() {
  group('pluginFromStep', () {
    test('builds an entity plugin for entity:Product', () {
      final plugin = pluginFromStep(parseStepToken('entity:Product'));
      expect(plugin, isA<EntityPlugin>());
    });

    test('builds a repository plugin for repository:Product', () {
      final plugin = pluginFromStep(parseStepToken('repository:Product'));
      expect(plugin, isA<RepositoryPlugin>());
    });

    test('builds a use case plugin from a fully specified step', () {
      final step = MakeStep(
        plugin: 'usecase',
        target: 'UpdateProduct',
        spec: {
          'identityFields': const ['id'],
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
      );
      expect(pluginFromStep(step), isA<UseCasePlugin>());
    });

    test('throws a usage error for an unwired plugin', () {
      expect(
        () => pluginFromStep(parseStepToken('state:Product')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('is not wired for `make` yet'),
          ),
        ),
      );
    });

    test('throws a usage error when a single-target plugin has no target', () {
      expect(
        () => pluginFromStep(parseStepToken('repository')),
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
    test('gives an entity a principal key and an id field', () {
      final spec = defaultSpecFor(parseStepToken('entity:Product'));
      expect(spec['principalKey'], 'id');
      expect(spec['fields'], {'id': 'String'});
    });

    test('is empty for an unknown plugin', () {
      expect(defaultSpecFor(parseStepToken('mystery:Thing')), isEmpty);
    });
  });

  group('dependencyTargetFor', () {
    test('uses the use case outputType as the entity target', () {
      final step = MakeStep(
        plugin: 'usecase',
        target: 'UpdateProduct',
        spec: {'outputType': 'Product'},
      );
      expect(dependencyTargetFor(providerId: 'entity', step: step), 'Product');
    });

    test('falls back to the step target when no outputType is declared', () {
      final step = MakeStep(plugin: 'usecase', target: 'UpdateProduct');
      expect(
        dependencyTargetFor(providerId: 'entity', step: step),
        'UpdateProduct',
      );
    });

    test('forwards the step target for a non-entity provider', () {
      final step = MakeStep(plugin: 'usecase', target: 'UpdateProduct');
      expect(
        dependencyTargetFor(providerId: 'repository', step: step),
        'UpdateProduct',
      );
    });
  });
}
