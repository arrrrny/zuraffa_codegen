/// `DiPlugin` — the v8 two-axis dependency-injection emitter.
///
/// For every [EntityDescriptor] it plans an `<entity>_module.dart` that
/// registers `<Entity>.descriptor` in a [ZfaTypeRegistry] (the AOT reflection
/// seam every generic container resolves metadata through), and one
/// `app_composition.dart` holding the compile-time composition root: the
/// `ZuraffaBootstrap`, every planned module and the repository ports the tree
/// actually carries, constructor-injected with no service locator.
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
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/naming.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
part 'di_plugin_helpers.dart';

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
  String get snakeName => snakeCase(name);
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
    _rejectNameCollisions();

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

    // The shared composition is created the first time and updated after, so a
    // sequential re-run merges the earlier modules instead of re-creating the
    // path the transaction would reject; a composition already staged by a
    // sibling step in this same run is not re-staged (the transaction rejects
    // one path twice), and its merged content is carried in the store
    // (arrrrny/zuraffa_codegen#2207).
    final diskContent = context.fileSystem.existsSync(_compositionPath)
        ? context.fileSystem.readSync(_compositionPath)
        : null;
    final stagedInRun =
        context.store
            .getOrNull<Set<String>>(plannedOutputPathsKey)
            ?.contains(_compositionPath) ??
        false;
    final previous =
        diskContent ??
        (stagedInRun
            ? context.store.getOrNull<String>(_compositionContentKey)
            : null);
    final composition = CodeBuilderFactory.emit(
      _appComposition(context, previous),
    );
    if (diskContent != null) {
      operations.add(
        FileOperation.update(
          path: _compositionPath,
          content: composition,
          previousContent: diskContent,
        ),
      );
    } else if (!stagedInRun) {
      operations.add(
        FileOperation.create(path: _compositionPath, content: composition),
      );
    }
    // Carry the composed content forward so a sibling step in the same run
    // merges into it instead of staging a second operation on the shared path.
    context.store.set(_compositionContentKey, composition);

    return GenerationPlan(operations: operations);
  }

  static const String _compositionPath = 'lib/src/di/app_composition.dart';

  /// Store key carrying the composition content an earlier step of this run
  /// staged, so a sibling step merges into it instead of re-creating the path.
  static const String _compositionContentKey = 'di.appCompositionContent';

  /// Rejects an entity/capability name collision: two modules would share a
  /// path and a class name, emitting a duplicate file and a duplicate field in
  /// the composition (arrrrny/zuraffa_codegen#2207).
  void _rejectNameCollisions() {
    final owners = <String, String>{};
    void claim(String path, String owner) {
      final prior = owners[path];
      if (prior != null) {
        throw ZfaMisuseError(
          'DI module collision: "$prior" and "$owner" both emit $path',
          fixHint:
              'Rename one of the colliding entities/capabilities so their '
              'module stems differ, then re-run.',
        );
      }
      owners[path] = owner;
    }

    for (final entity in entities) {
      claim('lib/src/di/${entity.snakeName}_module.dart', entity.name);
    }
    for (final capability in capabilities) {
      claim('lib/src/di/${capability.snakeName}_module.dart', capability.name);
    }
  }

  Library _entityModule(EntityDescriptor entity) {
    final entityImport =
        '../domain/entities/${entity.snakeName}/${entity.snakeName}.dart';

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

    return Library((b) {
      b.directives.add(Directive.import(entityImport));
      b.body.add(
        finalClass(
          name: '${entity.name}Module',
          methods: <Method>[registryBody],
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

    /// The reaction wiring for the capability, emitted as a valid call to the
    /// kernel's real signature `onSuccess<I, O>(toIntent, {reactionId})`:
    /// two type arguments, the pass-through callback positional, and the stable
    /// id named. The previous emission passed three type arguments, a
    /// nonexistent `toIntent:` named parameter, no service/provider imports and
    /// an unused facade alias, so the generated module did not compile
    /// (arrrrny/zuraffa_codegen#2207).
    final reactionBody =
        'bus.onSuccess<${capability.name}Intent, ${capability.name}Result>('
        '(intent, result) => intent, '
        "reactionId: '${capability.snakeName}_then');";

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
      // The kernel runtime comes from the Layer 3 facade, unaliased: the
      // generated body names `ZfaReactionBus` directly and the old `as zfa`
      // alias was unused (an analyzer failure under --fatal-infos).
      b.directives.add(Directive.import('package:zuraffa/zuraffa.dart'));
      // The service contract and the driver provider the binding and the
      // reaction reference, by the paths the provider/service plugins emit.
      b.directives.add(
        Directive.import(
          '../domain/services/${snakeCase('${capability.name}Service')}.dart',
        ),
      );
      b.directives.add(
        Directive.import(
          '../data/providers/'
          '${snakeCase('${capability.driver}${capability.name}Provider')}.dart',
        ),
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
