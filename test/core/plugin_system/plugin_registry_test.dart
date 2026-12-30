import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_lifecycle.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';

/// A plugin whose only interesting property is its capability graph.
class FakePlugin implements ZuraffaCodegenPlugin {
  FakePlugin(
    this.id, {
    this.providesCapabilities = const {},
    this.dependsOnCapabilities = const {},
  });

  @override
  final String id;

  final Set<Capability> providesCapabilities;
  final Set<Capability> dependsOnCapabilities;

  @override
  String get name => id;

  @override
  Set<Capability> get provides => providesCapabilities;

  @override
  Set<Capability> get dependsOn => dependsOnCapabilities;

  @override
  Future<ValidationResult> validate(PluginContext context) async =>
      ValidationResult.success();

  @override
  Future<GenerationPlan> plan(GenerationContext context) async =>
      const GenerationPlan();

  @override
  Future<void> generate(GenerationContext context) async {}

  @override
  Future<ValidationResult> verify(GenerationContext context) async =>
      ValidationResult.success();
}

void main() {
  group('PluginRegistry ordering', () {
    test('sorts providers before consumers', () {
      final entity = FakePlugin(
        'entity',
        providesCapabilities: {Capability.entity},
      );
      final usecase = FakePlugin(
        'usecase',
        providesCapabilities: {Capability.usecase},
        dependsOnCapabilities: {Capability.entity},
      );
      final di = FakePlugin(
        'di',
        providesCapabilities: {Capability.di},
        dependsOnCapabilities: {Capability.usecase},
      );
      final registry = PluginRegistry()..registerAll([di, usecase, entity]);

      expect(registry.ordered().map((p) => p.id), ['entity', 'usecase', 'di']);
    });

    test('orders independent plugins by id, not registration order', () {
      final a = FakePlugin('a', providesCapabilities: {Capability.entity});
      final b = FakePlugin('b', providesCapabilities: {Capability.ui});
      final registry = PluginRegistry()..registerAll([b, a]);

      // secondarySort (plugin id) is the tie-break, so independent plugins
      // come out id-sorted regardless of the order they were registered in.
      expect(registry.ordered().map((p) => p.id), ['a', 'b']);
    });

    test('is byte-identical across a shuffled insertion order', () {
      // Independent plugins registered in two different orders must yield the
      // same execution order (the id tie-break, never insertion order).
      final forward = PluginRegistry()
        ..registerAll([
          FakePlugin('alpha', providesCapabilities: {Capability.entity}),
          FakePlugin('bravo', providesCapabilities: {Capability.ui}),
          FakePlugin('charlie', providesCapabilities: {Capability.route}),
        ]);
      final shuffled = PluginRegistry()
        ..registerAll([
          FakePlugin('charlie', providesCapabilities: {Capability.route}),
          FakePlugin('alpha', providesCapabilities: {Capability.entity}),
          FakePlugin('bravo', providesCapabilities: {Capability.ui}),
        ]);

      final forwardOrder = forward.ordered().map((p) => p.id).toList();
      final shuffledOrder = shuffled.ordered().map((p) => p.id).toList();
      expect(shuffledOrder, forwardOrder);
      expect(forwardOrder, ['alpha', 'bravo', 'charlie']);

      // Two runs over the same registry are identical too.
      expect(forward.ordered().map((p) => p.id).toList(), forwardOrder);
    });

    test('reports a cycle instead of overflowing', () {
      final a = FakePlugin(
        'a',
        providesCapabilities: {Capability.entity},
        dependsOnCapabilities: {Capability.ui},
      );
      final b = FakePlugin(
        'b',
        providesCapabilities: {Capability.ui},
        dependsOnCapabilities: {Capability.entity},
      );
      final registry = PluginRegistry()..registerAll([a, b]);

      expect(
        () => registry.ordered(),
        throwsA(
          isA<PluginCycleException>().having(
            (e) => e.pluginIds,
            'pluginIds',
            containsAll(['a', 'b']),
          ),
        ),
      );
    });

    test('a 2-cycle reports exactly the two members of the cycle', () {
      final a = FakePlugin(
        'a',
        providesCapabilities: {Capability.entity},
        dependsOnCapabilities: {Capability.ui},
      );
      final b = FakePlugin(
        'b',
        providesCapabilities: {Capability.ui},
        dependsOnCapabilities: {Capability.entity},
      );
      final registry = PluginRegistry()..registerAll([a, b]);

      expect(
        () => registry.ordered(),
        throwsA(
          isA<PluginCycleException>().having(
            (e) => e.pluginIds.toSet(),
            'pluginIds',
            {'a', 'b'},
          ),
        ),
      );
    });

    test('a 3-cycle reports exactly the three members of the cycle', () {
      final a = FakePlugin(
        'a',
        providesCapabilities: {Capability.entity},
        dependsOnCapabilities: {Capability.ui},
      );
      final b = FakePlugin(
        'b',
        providesCapabilities: {Capability.ui},
        dependsOnCapabilities: {Capability.route},
      );
      final c = FakePlugin(
        'c',
        providesCapabilities: {Capability.route},
        dependsOnCapabilities: {Capability.entity},
      );
      final registry = PluginRegistry()..registerAll([a, b, c]);

      expect(
        () => registry.ordered(),
        throwsA(
          isA<PluginCycleException>()
              .having((e) => e.pluginIds.toSet(), 'pluginIds', {'a', 'b', 'c'})
              .having((e) => e.pluginIds.length, 'length', 3),
        ),
      );
    });

    test('a cycle with an external lead-in reports only the cycle members', () {
      // a -> b -> c -> b: the cycle is b <-> c and 'a' only leads into it.
      // PluginCycleException must not carry 'a'.
      final a = FakePlugin(
        'a',
        providesCapabilities: {Capability.entity},
        dependsOnCapabilities: {Capability.ui},
      );
      final b = FakePlugin(
        'b',
        providesCapabilities: {Capability.ui},
        dependsOnCapabilities: {Capability.route},
      );
      final c = FakePlugin(
        'c',
        providesCapabilities: {Capability.route},
        dependsOnCapabilities: {Capability.ui},
      );
      final registry = PluginRegistry()..registerAll([a, b, c]);

      expect(
        () => registry.ordered(),
        throwsA(
          isA<PluginCycleException>()
              .having((e) => e.pluginIds.toSet(), 'pluginIds', {'b', 'c'})
              .having((e) => e.pluginIds.length, 'length', 2),
        ),
      );
    });

    test(
      'a consumer of two capabilities from one provider is ordered after it',
      () {
        // The provider supplies two capabilities and the consumer needs both,
        // so one provider would otherwise be pushed into the dependent's edge
        // list twice. The order must still be provider-then-consumer, once.
        final provider = FakePlugin(
          'provider',
          providesCapabilities: {Capability.entity, Capability.route},
        );
        final consumer = FakePlugin(
          'consumer',
          dependsOnCapabilities: {Capability.entity, Capability.route},
        );
        final registry = PluginRegistry()..registerAll([consumer, provider]);

        expect(registry.ordered().map((p) => p.id), ['provider', 'consumer']);
      },
    );

    test('reports a dependency no plugin provides', () {
      final plugin = FakePlugin(
        'di',
        providesCapabilities: {Capability.di},
        dependsOnCapabilities: {Capability.repository},
      );
      final registry = PluginRegistry()..register(plugin);

      expect(
        () => registry.ordered(),
        throwsA(
          isA<MissingCapabilityException>()
              .having((e) => e.pluginId, 'pluginId', 'di')
              .having((e) => e.capability, 'capability', Capability.repository),
        ),
      );
    });
  });

  group('PluginRegistry registration', () {
    test('rejects a duplicate id', () {
      final registry = PluginRegistry()..register(FakePlugin('a'));
      expect(
        () => registry.register(FakePlugin('a')),
        throwsA(isA<DuplicatePluginException>()),
      );
    });

    test('rejects an empty plugin id', () {
      final registry = PluginRegistry();
      expect(
        () => registry.register(FakePlugin('')),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('plugin id must not be empty'),
          ),
        ),
      );
    });

    test('rejects a whitespace-only plugin id', () {
      final registry = PluginRegistry();
      expect(
        () => registry.register(FakePlugin('   ')),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects two plugins providing one capability', () {
      final registry = PluginRegistry()
        ..register(FakePlugin('a', providesCapabilities: {Capability.entity}));
      expect(
        () => registry.register(
          FakePlugin('b', providesCapabilities: {Capability.entity}),
        ),
        throwsA(isA<CapabilityConflictException>()),
      );
    });

    test('allows several providers of the shared ui capability', () {
      final registry = PluginRegistry()
        ..register(FakePlugin('a', providesCapabilities: {Capability.ui}))
        ..register(FakePlugin('b', providesCapabilities: {Capability.ui}));

      expect(registry.capabilities, contains(Capability.ui));
      expect(registry.plugins.map((p) => p.id), ['a', 'b']);
    });

    test('orders a dependent after every provider of a shared capability', () {
      final registry = PluginRegistry()
        ..registerAll([
          FakePlugin('consumer', dependsOnCapabilities: {Capability.ui}),
          FakePlugin('a', providesCapabilities: {Capability.ui}),
          FakePlugin('b', providesCapabilities: {Capability.ui}),
        ]);

      final order = registry.ordered().map((p) => p.id).toList();
      expect(order.indexOf('consumer'), greaterThan(order.indexOf('a')));
      expect(order.indexOf('consumer'), greaterThan(order.indexOf('b')));
    });

    test('exposes plugins, capabilities and lookup', () {
      final entity = FakePlugin(
        'entity',
        providesCapabilities: {Capability.entity},
      );
      final registry = PluginRegistry()..register(entity);

      expect(registry.plugins, [entity]);
      expect(registry.getById('entity'), entity);
      expect(registry.getById('missing'), isNull);
      expect(registry.capabilities, {Capability.entity});
    });
  });

  group('PluginRegistry.registerAll atomicity', () {
    test('rolls back when the batch repeats an id', () {
      final registry = PluginRegistry();
      expect(
        () => registry.registerAll([FakePlugin('a'), FakePlugin('a')]),
        throwsA(isA<DuplicatePluginException>()),
      );
      expect(registry.plugins, isEmpty);
      expect(registry.getById('a'), isNull);
    });

    test('rolls back when the batch conflicts on an exclusive capability', () {
      final registry = PluginRegistry();
      expect(
        () => registry.registerAll([
          FakePlugin('a', providesCapabilities: {Capability.entity}),
          FakePlugin('b', providesCapabilities: {Capability.entity}),
        ]),
        throwsA(isA<CapabilityConflictException>()),
      );
      expect(registry.plugins, isEmpty);
      expect(registry.getById('a'), isNull);
    });

    test('rolls back when the batch carries an empty id', () {
      final registry = PluginRegistry();
      expect(
        () => registry.registerAll([FakePlugin('a'), FakePlugin('')]),
        throwsA(isA<ArgumentError>()),
      );
      expect(registry.plugins, isEmpty);
      expect(registry.getById('a'), isNull);
    });

    test('rolls back when a later entry conflicts with an earlier one', () {
      final registry = PluginRegistry()
        ..register(
          FakePlugin('first', providesCapabilities: {Capability.entity}),
        );
      expect(
        () => registry.registerAll([
          FakePlugin('second', providesCapabilities: {Capability.ui}),
          FakePlugin('third', providesCapabilities: {Capability.entity}),
        ]),
        throwsA(isA<CapabilityConflictException>()),
      );
      // only the pre-existing plugin survives; nothing from the batch committed
      expect(registry.plugins.map((p) => p.id), ['first']);
    });
  });

  group('PluginRegistry.validateAll', () {
    test('merges every plugin failure into one verdict', () async {
      final first = _FailingPlugin('a', ['missing config']);
      final second = _FailingPlugin('b', ['bad template']);
      final registry = PluginRegistry()..registerAll([first, second]);

      final result = await registry.validateAll(_generation());

      expect(result.isValid, isFalse);
      expect(result.reasons, containsAll(['missing config', 'bad template']));
    });

    test('passes when every plugin validates', () async {
      final registry = PluginRegistry()
        ..register(FakePlugin('a', providesCapabilities: {Capability.entity}));

      expect((await registry.validateAll(_generation())).isValid, isTrue);
    });
  });

  group('ValidationResult', () {
    test('failure carries every reason, unmodifiable', () {
      final result = ValidationResult.failure(['one', 'two'], 'summary');
      expect(result.isValid, isFalse);
      expect(result.reasons, ['one', 'two']);
      expect(result.message, 'summary');
      expect(() => result.reasons.add('three'), throwsUnsupportedError);
    });

    test('merge keeps every reason from both sides', () {
      final merged = ValidationResult.failure(['a'])
          .merge(ValidationResult.failure(['b']));
      expect(merged.reasons, ['a', 'b']);
    });

    test('merge of two successes stays valid', () {
      final merged = ValidationResult.success('one')
          .merge(ValidationResult.success());
      expect(merged.isValid, isTrue);
      expect(merged.message, 'one');
    });

    test('a success merged with a failure is a failure', () {
      final merged = ValidationResult.success().merge(
        ValidationResult.failure(['b']),
      );
      expect(merged.isValid, isFalse);
      expect(merged.reasons, ['b']);
    });
  });
}

class _FailingPlugin extends FakePlugin {
  _FailingPlugin(super.id, this.reasons);

  final List<String> reasons;

  @override
  Future<ValidationResult> validate(PluginContext context) async =>
      ValidationResult.failure(reasons);
}

GenerationContext _generation() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());
