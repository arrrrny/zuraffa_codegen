/// `DiPlugin` — the v8 two-axis dependency-injection emitter.
///
/// For every [EntityDescriptor] it plans an `<entity>_module.dart` that
/// registers `<Entity>.descriptor` in a [ZfaTypeRegistry] (the AOT reflection
/// seam every generic container resolves metadata through), and binds
/// `<Entity>Repository` only when that contract exists in the tree.
///
/// A configured [capabilities] list additionally plans a `<capability>_module`
/// binding `<Capability>Service` to `<Driver><Capability>Provider`, and wires
/// declarative [ZfaReaction] rules onto a [ZfaReactionBus]. Emission is 100%
/// `package:code_builder` (zero `StringBuffer`) and deterministic.
///
/// The module never names an artifact no step generated: the `Remote` / `Local`
/// data-source axes are gone because no v8 emitter produces those types, and
/// the abstract repository contract cannot be constructed from data sources
/// (zuraffa_codegen#500).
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

  /// Bind capability services to their mock providers (the mock/test world).
  ///
  /// Entity modules are unaffected: their one binding takes the generated
  /// repository contract, so there is no data-source axis to swap.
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
          spec: _entityModule(entity, context),
        ),
      for (final capability in capabilities)
        generatedFile(
          path: 'lib/src/di/${capability.snakeName}_module.dart',
          spec: _capabilityModule(capability),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _entityModule(EntityDescriptor entity, GenerationContext context) {
    final entityImport =
        '../domain/entities/${entity.snakeName}/${entity.snakeName}.dart';
    final repositoryImport =
        '../domain/repositories/${entity.snakeName}_repository.dart';
    final repositoryPath =
        'lib/src/domain/repositories/${entity.snakeName}_repository.dart';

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
      // `ZfaTypeRegistry.register` takes the descriptor itself; it declares no
      // type parameter (zuraffa_codegen#500).
      body: 'registry.register(${entity.descriptorName});',
    );

    final methods = <Method>[registryBody];
    // The repository contract is abstract: there is nothing to construct from
    // data sources, and no step of this run may have written it at all. Bind it
    // only when the tree (or an earlier step of this same run) carries it, and
    // take the implementation the caller already resolved.
    if (_artifactExists(context, repositoryPath)) {
      methods.add(
        Method((b) {
          b.name = 'bind${entity.name}Repository';
          b.returns = refer(entity.repositoryName);
          b.requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'repository'
                ..type = refer(entity.repositoryName),
            ),
          );
          b.body = Code('return repository;');
        }),
      );
    }

    return Library((b) {
      b.directives.add(Directive.import(entityImport));
      if (methods.length > 1) {
        b.directives.add(Directive.import(repositoryImport));
      }
      b.body.add(finalClass(name: '${entity.name}Module', methods: methods));
    });
  }

  /// Whether [path] exists on disk or was planned by an earlier step of this
  /// same make run (a plugin plans before the transaction commits).
  bool _artifactExists(GenerationContext context, String path) =>
      context.fileSystem.existsSync(path) ||
      (context.store
              .getOrNull<Set<String>>(plannedOutputPathsKey)
              ?.contains(path) ??
          false);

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
