/// The CRUD surface of the persistent adapter emitters: the adapter, the
/// durable wrapper and the delegating constructors.
///
/// The member emitters that sit beside the constructors — the descriptor
/// accessor, the read/readAll queries, the upsert/patch mutation arms and the
/// lifecycle `dispose`/`notify` — are owned by the
/// `persistence_adapter_core_emitters.dart` part of
/// `persistence_adapter_emitters.dart`. One owner per member on the shared
/// `PersistenceFactory` is what keeps unqualified extension-member access
/// unambiguous (#1929).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// The default bound `dispose` gives the in-flight mutation chain.
const String disposeTimeoutDefault = 'const Duration(seconds: 30)';

extension PersistenceAdapterCrudEmitters on PersistenceFactory {
  /// The constructor of an adapter: the store port and descriptor, plus the
  /// rows driver and the dispose bound on a mechanism-backed one.
  Constructor adapterConstructor(PersistenceMechanism mechanism) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    return Constructor(
      (c) => c
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'store'
              ..type = refer('ZfaStore', zuraffaCoreUrl),
          ),
          Parameter(
            (p) => p
              ..name = 'descriptor'
              ..type = refer('ZorphyEntityDescriptor<T>', zorphyAnnotationUrl),
          ),
        ])
        ..optionalParameters.addAll([
          if (persistent)
            Parameter(
              (p) => p
                ..name = 'rows'
                ..named = true
                ..required = true
                ..type = refer('PersistentStoreRows', rowsImport),
            ),
          if (persistent)
            Parameter(
              (p) => p
                ..name = 'disposeTimeout'
                ..named = true
                ..type = refer('Duration')
                ..defaultTo = const Code(disposeTimeoutDefault),
            ),
        ])
        ..initializers.addAll([
          refer('_store').assign(refer('store')).code,
          refer('_descriptor').assign(refer('descriptor')).code,
          if (persistent) refer('_rows').assign(refer('rows')).code,
          if (persistent)
            refer('_disposeTimeout').assign(refer('disposeTimeout')).code,
        ]),
    );
  }

  /// The constructor of a durable wrapper: every parameter is a super formal
  /// forwarding to [persistentAdapterClass], so the wrapper declares nothing
  /// of its own and carries no forwarding initializer (issue #1281).
  Constructor wrapperConstructor() => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'store'
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..toSuper = true,
        ),
      ])
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'rows'
            ..named = true
            ..required = true
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'disposeTimeout'
            ..named = true
            ..toSuper = true
            ..defaultTo = const Code(disposeTimeoutDefault),
        ),
      ]),
  );

  /// The root constructor: a pure forwarding constructor. The adapter state
  /// and the helpers live in the private `_PersistentStoreState` base in the
  /// part, so the root declares no fields and forwards every argument with
  /// `toSuper` (zuraffa_codegen#2598 single-public-root shape). The super
  /// formals are deliberately untyped: a type on a super formal is redundant
  /// (the type comes from the superclass constructor) and fires the consumer's
  /// `type_init_formals` lint, which red the emitted zuara facade
  /// (zuraffa_codegen#1916).
  Constructor adapterDelegatingConstructor() => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'store'
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..toSuper = true,
        ),
      ])
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'rows'
            ..named = true
            ..required = true
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'disposeTimeout'
            ..named = true
            ..defaultTo = const Code(disposeTimeoutDefault)
            ..toSuper = true,
        ),
      ]),
  );
}
