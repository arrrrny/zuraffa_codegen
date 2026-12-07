/// `DiPlugin` — the v8 two-axis dependency-injection emitter.
///
/// For every [EntityDescriptor] it plans an `<entity>_module.dart` that:
///
///  * registers `<Entity>.descriptor` in a [ZfaTypeRegistry] (the AOT
///    reflection seam every generic container resolves metadata through), and
///  * binds `<Entity>Repository` to its data source on two axes — a
///    `Remote<Entity>DataSource` / `Local<Entity>DataSource` pair by default,
///    or a `Mock<Entity>DataSource` when [mockFirst] is set (the mock world).
///
/// A configured [capabilities] list additionally plans a `<capability>_module`
/// binding `<Capability>Service` to `<Driver><Capability>Provider`, and wires
/// declarative [ZfaReaction] rules onto a [ZfaReactionBus]. Emission is 100%
/// `package:code_builder` (zero `StringBuffer`) and deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// One capability service the DI module binds to a provider.
class CapabilityBinding {
  /// The clean capability name, e.g. `'Pricing'`.
  final String name;

  /// The driver prefix the provider is named after, e.g. `'Stripe'`.
  final String driver;

  /// Creates a capability binding.
  const CapabilityBinding({required this.name, this.driver = 'Default'});

  /// The `<Capability>Service` contract name.
  String get serviceName => '${name}Service';

  /// The `<Driver><Capability>Provider` implementation name.
  String get providerName => '$driver${name}Provider';

  /// The `Mock<Capability>Provider` the test/preview world binds.
  String get mockProviderName => 'Mock${name}Provider';

  /// The snake_case module stem.
  String get snakeName => _snake(name);

  static String _snake(String pascal) {
    final chars = <String>[];
    for (var i = 0; i < pascal.length; i++) {
      final char = pascal[i];
      final code = char.codeUnitAt(0);
      if (i > 0 && code >= 0x41 && code <= 0x5A) chars.add('_');
      chars.add(char.toLowerCase());
    }
    return chars.join();
  }
}

/// The two-axis DI emitter.
final class DiPlugin extends ZuraffaCodegenPlugin {
  /// Creates a DI plugin for [entities] and optional [capabilities].
  DiPlugin({
    required this.entities,
    this.capabilities = const [],
    this.mockFirst = false,
  });

  /// The entities to emit `<entity>_module.dart` for.
  final List<EntityDescriptor> entities;

  /// The capability services to bind to providers.
  final List<CapabilityBinding> capabilities;

  /// Bind repositories to the mock data source (the mock/test world).
  final bool mockFirst;

  @override
  String get id => 'di';

  @override
  String get name => 'v8 DI emitter';

  @override
  Set<Capability> get provides => {Capability.di};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path: 'lib/src/di/${entity.snakeName}_module.dart',
          spec: _entityModule(entity),
        ),
      for (final capability in capabilities)
        generatedFile(
          path: 'lib/src/di/${capability.snakeName}_module.dart',
          spec: _capabilityModule(capability),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _entityModule(EntityDescriptor entity) {
    final registryBody = method(
      name: 'register${entity.name}Module',
      returns: refer('void'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'registry'
            ..type = core('ZfaTypeRegistry'),
        ),
      ],
      body: 'registry.register<${entity.name}>(${entity.descriptorName});',
    );

    // The repository binds to the remote + local axes by default (offline-first
    // pair), or to the single mock axis when mockFirst is set. The non-mock path
    // must NOT carry the mock data source — production DI would otherwise be
    // forced to build a `Mock<Entity>DataSource` the body never uses.
    final bindBody = mockFirst
        ? 'return ${entity.repositoryName}(dataSource);'
        : 'return ${entity.repositoryName}(remote, local);';
    final bindParameters = <Parameter>[];
    if (mockFirst) {
      bindParameters.add(
        Parameter(
          (b) => b
            ..name = 'dataSource'
            ..type = refer(entity.mockDataSourceName),
        ),
      );
    } else {
      bindParameters
        ..add(
          Parameter(
            (b) => b
              ..name = 'remote'
              ..type = refer(entity.remoteDataSourceName),
          ),
        )
        ..add(
          Parameter(
            (b) => b
              ..name = 'local'
              ..type = refer(entity.localDataSourceName),
          ),
        );
    }

    final bindMethod = Method((b) {
      b.name = 'bind${entity.name}Repository';
      b.returns = refer(entity.repositoryName);
      b.requiredParameters.addAll(bindParameters);
      b.body = Code(bindBody);
    });

    return Library((b) {
      // The `ZfaTypeRegistry` directive is not declared here: the emitter's
      // allocator already emits it for the parameter type below, so naming it a
      // second time produced a directive whose deletion changed nothing.
      b.directives.add(
        Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
      );
      b.body.add(
        finalClass(
          name: '${entity.name}Module',
          methods: [registryBody, bindMethod],
        ),
      );
    });
  }

  Library _capabilityModule(CapabilityBinding capability) {
    final provider = mockFirst
        ? capability.mockProviderName
        : capability.providerName;
    final bindMethod = method(
      name: 'bind${capability.name}Service',
      returns: refer(capability.serviceName),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'provider'
            ..type = refer(provider),
        ),
      ],
      body: 'return provider;',
    );

    final reactionBody =
        'bus.onSuccess<${capability.name}Intent, ${capability.name}Result, '
        '${capability.name}Intent>('
        'reactionId: \'${capability.snakeName}_then\', '
        'toIntent: (intent, result) => intent);';

    final reactionMethod = method(
      name: 'wire${capability.name}Reactions',
      returns: refer('void'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'bus'
            ..type = core('ZfaReactionBus'),
        ),
      ],
      body: reactionBody,
    );

    return Library((b) {
      b.directives.add(
        Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
      );
      b.body.add(
        finalClass(
          name: '${capability.name}Module',
          methods: [bindMethod, reactionMethod],
        ),
      );
    });
  }
}
