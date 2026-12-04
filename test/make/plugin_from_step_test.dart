import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';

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

    test('throws when an unwired plugin is named', () {
      expect(
        () => pluginFromStep(MakeStep(plugin: 'state', target: 'Product')),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.toString(),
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
            (e) => e.toString(),
            'message',
            contains('needs a target'),
          ),
        ),
      );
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

    test('falls back to the step target for a non-entity provider', () {
      final target = dependencyTargetFor(
        providerId: 'repository',
        step: MakeStep(plugin: 'usecase', target: 'UpdateProduct'),
      );
      expect(target, 'UpdateProduct');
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
  });
}
