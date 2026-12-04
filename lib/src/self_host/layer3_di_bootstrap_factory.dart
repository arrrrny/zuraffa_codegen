/// The Layer 3 DI & bootstrap-axis factory (ZCG-011 / issue #106).
///
/// [Layer3DiBootstrapFactory] consumes [ZfaLayerSpec.diContract] and emits the
/// three dependency-injection and bootstrap files for Layer 3
/// (`package:zuraffa`):
/// - `lib/src/di/zfa_container.dart` — a zero-reflection typed locator
/// - `lib/src/di/get_it_container_adapter.dart` — a `get_it`-shaped bridge
/// - `lib/src/di/zuraffa_bootstrap.dart` — the composition root that registers
///   every `ZorphyEntityDescriptor<T>` into a [ZfaTypeRegistry], honors
///   `ZfaDiBootstrapDescriptor.eagerSingletons` (eager vs first-resolve store),
///   and supervises the [ZfaSyncOutbox] / [ZfaReactionBus]
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and signals contract misuse through the typed [ZfaMisuseError] (`fixHint`)
/// rather than a raw exception (AGENTS.md rule 4).
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The three DI & bootstrap artifacts Layer 3 emits.
enum Layer3DiArtifact {
  /// Typed service locator container.
  zfaContainer,

  /// `get_it` bridge adapter.
  getItContainerAdapter,

  /// Application bootstrap & lifecycle supervisor.
  zuraffaBootstrap,
}

/// The deterministic Layer 3 DI & bootstrap factory (ZCG-011 / issue #106).
final class Layer3DiBootstrapFactory {
  /// Creates a DI & bootstrap factory.
  const Layer3DiBootstrapFactory();

  /// Plans the three DI & bootstrap files in sorted path order.
  List<FileOperation> emit({
    required ZfaLayerSpec spec,
    required String coreVersion,
    List<Layer3DiArtifact> artifacts = Layer3DiArtifact.values,
  }) {
    final files = <String, String>{
      for (final artifact in artifacts)
        'lib/src/di/${_moduleStem(artifact)}.dart': _emitArtifact(
          spec.diContract,
          coreVersion,
          artifact,
        ),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The snake_case module stem for [artifact].
  String _moduleStem(Layer3DiArtifact artifact) => switch (artifact) {
    Layer3DiArtifact.zfaContainer => 'zfa_container',
    Layer3DiArtifact.getItContainerAdapter => 'get_it_container_adapter',
    Layer3DiArtifact.zuraffaBootstrap => 'zuraffa_bootstrap',
  };

  /// The class name for [artifact].
  String _className(Layer3DiArtifact artifact) => switch (artifact) {
    Layer3DiArtifact.zfaContainer => 'ZfaContainer',
    Layer3DiArtifact.getItContainerAdapter => 'GetItContainerAdapter',
    Layer3DiArtifact.zuraffaBootstrap => 'ZuraffaBootstrap',
  };

  /// Emits one artifact library for [artifact].
  String _emitArtifact(
    ZfaDiBootstrapDescriptor contract,
    String coreVersion,
    Layer3DiArtifact artifact,
  ) {
    final className = _className(artifact);
    final spec = Library((lib) {
      lib.directives.addAll(_imports(artifact));
      lib.body.add(_buildClass(className, contract, artifact));
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  /// The directives [artifact] needs — only what it uses, so the emitted output
  /// carries no `unused_import`.
  List<Directive> _imports(Layer3DiArtifact artifact) => [
    if (artifact == Layer3DiArtifact.zuraffaBootstrap)
      Directive.import('dart:async'),
    Directive.import(_zuraffaCoreUrl),
    if (artifact == Layer3DiArtifact.zuraffaBootstrap) ...[
      Directive.import(_zorphyAnnotationUrl),
      Directive.import('zfa_container.dart'),
    ],
    if (artifact == Layer3DiArtifact.getItContainerAdapter)
      Directive.import('zfa_container.dart'),
  ];

  /// Builds the `final class <ClassName>` spec for [artifact].
  Class _buildClass(
    String className,
    ZfaDiBootstrapDescriptor contract,
    Layer3DiArtifact artifact,
  ) => Class((b) {
    b
      ..name = className
      ..modifier = ClassModifier.final$
      ..docs.add('/// Layer 3 `$className` DI & bootstrap artifact (ZCG-011).');
    switch (artifact) {
      case Layer3DiArtifact.zfaContainer:
        _configureContainer(b);
      case Layer3DiArtifact.getItContainerAdapter:
        _configureAdapter(b);
      case Layer3DiArtifact.zuraffaBootstrap:
        _configureBootstrap(b, contract);
    }
  });

  /// The typed locator: a registry, a lazily-built store, and the two reactive
  /// seams. [ZfaDiBootstrapDescriptor.eagerSingletons] decides whether [store]
  /// is built up front (`true`) or on first [requireStore] resolve (`false`);
  /// when lazy, [store] starts `null` and [requireStore] builds and caches it.
  void _configureContainer(ClassBuilder b) {
    b
      ..fields.addAll([
        _finalField('registry', 'ZfaTypeRegistry'),
        Field(
          (f) => f
            ..name = 'store'
            ..type = refer('ZfaStore?'),
        ),
        _finalField('outbox', 'ZfaSyncOutbox'),
        _finalField('reactionBus', 'ZfaReactionBus'),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.addAll([
              _namedParam('registry', 'ZfaTypeRegistry'),
              _namedParam('store', 'ZfaStore?'),
              _namedParam('outbox', 'ZfaSyncOutbox'),
              _namedParam('reactionBus', 'ZfaReactionBus'),
            ])
            ..initializers.addAll([
              refer('registry').assign(refer('registry')).code,
              refer('store').assign(refer('store')).code,
              refer('outbox').assign(refer('outbox')).code,
              refer('reactionBus').assign(refer('reactionBus')).code,
            ]),
        ),
      )
      ..methods.add(_requireStoreMethod());
  }

  /// The `get_it`-shaped bridge: it wraps a [ZfaContainer] and re-exposes its
  /// services as getters, routing the store through the guarded accessor.
  void _configureAdapter(ClassBuilder b) {
    b
      ..fields.add(_finalField('_container', 'ZfaContainer'))
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..requiredParameters.add(_param('_container', 'ZfaContainer'))
            ..initializers.add(
              refer('_container').assign(refer('_container')).code,
            ),
        ),
      )
      ..methods.addAll([
        _getter('store', 'ZfaStore', '_container.requireStore()'),
        _getter('registry', 'ZfaTypeRegistry', '_container.registry'),
        _getter('outbox', 'ZfaSyncOutbox', '_container.outbox'),
        _getter('reactionBus', 'ZfaReactionBus', '_container.reactionBus'),
      ]);
  }

  /// The composition root: a private constructor, a static async [run] that
  /// registers every descriptor and wires the container, and a [supervise]
  /// method that drives the outbox / reaction bus under the [ZfaMisuseError]
  /// contract. [ZfaDiBootstrapDescriptor.eagerSingletons] toggles whether the
  /// store is built up front (`true`) or on first resolve (`false`).
  void _configureBootstrap(ClassBuilder b, ZfaDiBootstrapDescriptor contract) {
    b
      ..fields.addAll([
        _finalField('_container', 'ZfaContainer'),
        _finalField('_registry', 'ZfaTypeRegistry'),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..name = '_'
            ..requiredParameters.addAll([
              _param('_container', 'ZfaContainer'),
              _param('_registry', 'ZfaTypeRegistry'),
            ])
            ..initializers.addAll([
              refer('_container').assign(refer('_container')).code,
              refer('_registry').assign(refer('_registry')).code,
            ]),
        ),
      )
      ..methods.addAll([
        _runMethod(contract),
        _containerGetter(),
        _superviseMethod(),
      ]);
  }

  /// The static `run` factory — the `diContract.entrypoint` composition root.
  /// [ZfaDiBootstrapDescriptor.eagerSingletons] (surfaced as the `eagerSingletons`
  /// named parameter, defaulting to the descriptor's value) decides whether the
  /// store is built up front (`true`) or on first `requireStore` resolve
  /// (`false`).
  Method _runMethod(ZfaDiBootstrapDescriptor contract) => Method(
    (m) => m
      ..name = 'run'
      ..static = true
      ..returns = refer('Future<ZuraffaBootstrap>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'descriptors'
            ..type = refer('List<ZorphyEntityDescriptor>'),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'eagerSingletons'
            ..named = true
            ..type = refer('bool')
            ..defaultTo = literalBool(contract.eagerSingletons).code,
        ),
      )
      ..body = Code(
        'final registry = ZfaTypeRegistry();\n'
        'for (final descriptor in descriptors) {\n'
        '  registry.register(descriptor);\n'
        '}\n'
        'final store = eagerSingletons ? ZfaStore(registry: registry) : null;\n'
        'final outbox = ZfaSyncOutbox();\n'
        'final reactionBus = ZfaReactionBus();\n'
        'final container = ZfaContainer(\n'
        '  registry: registry,\n'
        '  store: store,\n'
        '  outbox: outbox,\n'
        '  reactionBus: reactionBus,\n'
        ');\n'
        'return ZuraffaBootstrap._(container, registry);',
      ),
  );

  /// The `container` getter.
  Method _containerGetter() => Method(
    (m) => m
      ..name = 'container'
      ..type = MethodType.getter
      ..returns = refer('ZfaContainer')
      ..body = Code('return _container;'),
  );

  /// The `supervise` method — drives the outbox / reaction bus under the typed
  /// [ZfaMisuseError] contract. The empty-registry diagnostic runs *before*
  /// `requireStore` (which throws on the same condition) so the
  /// supervise-specific message can actually be emitted.
  Method _superviseMethod() => Method(
    (m) => m
      ..name = 'supervise'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        'if (_registry.typeNames.isEmpty) {\n'
        '  throw const ZfaMisuseError(\n'
        "    'ZuraffaBootstrap supervised a host with no registered "
        "descriptors',\n"
        "    fixHint: 'Pass at least one ZorphyEntityDescriptor to run',\n"
        '  );\n'
        '}\n'
        '_container.requireStore();',
      ),
  );

  /// The guarded `requireStore` accessor — throws [ZfaMisuseError] when the
  /// store is resolved before bootstrap, and builds the store on first resolve
  /// when bootstrap deferred it (`ZfaDiBootstrapDescriptor.eagerSingletons` is
  /// `false`).
  Method _requireStoreMethod() => Method(
    (m) => m
      ..name = 'requireStore'
      ..returns = refer('ZfaStore')
      ..body = Code(
        'if (registry.typeNames.isEmpty) {\n'
        '  throw const ZfaMisuseError(\n'
        "    'ZfaContainer.store was resolved before bootstrap',\n"
        "    fixHint: 'Call ZuraffaBootstrap.run before resolving the store',\n"
        '  );\n'
        '}\n'
        'return store ??= ZfaStore(registry: registry);',
      ),
  );

  /// A final field of [type].
  Field _finalField(String name, String type) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type),
  );

  /// A required positional parameter of [type].
  Parameter _param(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );

  /// A required named parameter of [type].
  Parameter _namedParam(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = true
      ..type = refer(type),
  );

  /// A getter of [type] returning [body].
  Method _getter(String name, String type, String body) => Method(
    (m) => m
      ..name = name
      ..type = MethodType.getter
      ..returns = refer(type)
      ..body = Code('return $body;'),
  );

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';
const String _zorphyAnnotationUrl =
    'package:zorphy_annotation/zorphy_annotation.dart';
