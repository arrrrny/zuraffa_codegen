part of 'di_bootstrap_factory.dart';

/// Shared builder helpers behind [DiBootstrapFactory]'s container emitters,
/// extracted so the emitter extension stays under the 500-line ceiling
/// (chore #1936). Each is a pure `code_builder` value constructor or a literal
/// body fragment; none emits on its own.

/// The body of the guarded `requireStore` accessor: throws [ZfaMisuseError]
/// when the store is resolved before bootstrap, defers to the parent scope for
/// profile children, and otherwise builds and caches the root store.
List<String> _requireStoreBody() => [
  'if (registry.typeNames.isEmpty) {',
  '  throw const ZfaMisuseError(',
  "    'ZfaContainer.store was resolved before bootstrap',",
  "    fixHint: 'Call ZuraffaBootstrap.run before resolving the store',",
  '  );',
  '}',
  'final existing = store;',
  'if (existing != null) {',
  '  return existing;',
  '}',
  'final parent = this.parent;',
  'if (parent != null) {',
  '  // A profile child never owns a store: the root store is the',
  '  // family one.',
  '  return parent.requireStore();',
  '}',
  'return _store = ZfaStore(registry: registry);',
];

/// The `T` type parameter of the general service registry.
TypeReference _objectTypeParameter() => TypeReference(
  (t) => t
    ..symbol = 'T'
    ..bound = refer('Object'),
);

/// The `T` type parameter every container registration/resolve method
/// carries, bounded by [bound].
///
/// The default is `ZorphyEntityBase<Object?>`, the bound
/// `ZfaStoreAdapter<T>` itself declares: a raw `ZorphyEntityBase` reads as
/// `ZorphyEntityBase<dynamic>` and is not strict-raw-type clean
/// (zuraffa_codegen#1225).
TypeReference _entityTypeParameter({
  String bound = 'ZorphyEntityBase<Object?>',
}) => TypeReference(
  (t) => t
    ..symbol = 'T'
    ..bound = refer(bound),
);

/// The principal-key type parameter `K` of the sync-outbox methods.
TypeReference _keyTypeParameter() => TypeReference((t) => t..symbol = 'K');

extension _RuntimeTail on DiBootstrapFactory {
  Method _startSyncWorkerMethod() => Method(
    (m) => m
      ..name = 'startSyncWorker'
      ..types.add(
        TypeReference(
          (t) => t
            ..symbol = 'T'
            ..bound = refer('ZorphyEntityBase<K>'),
        ),
      )
      ..types.add(refer('K'))
      ..returns = refer('Result<ZfaSyncWorker<T, K>, AppFailure>')
      ..requiredParameters.addAll(<Parameter>[
        _param('outbox', 'ZfaSyncOutbox<T, K>'),
        _param('clock', 'ClockService'),
      ])
      ..optionalParameters.add(
        Parameter((p) {
          p
            ..name = 'policy'
            ..named = true
            ..type = refer('ZfaSyncDrainPolicy')
            ..defaultTo = Code('const ZfaSyncDrainPolicy.manual()');
        }),
      )
      ..body = Code(_startSyncWorkerBody().join('\n')),
  );

  List<String> _startSyncWorkerBody() => [
    'final transport = syncTransport;',
    'if (transport is! ZfaSyncTransport<T, K>) {',
    '  return Err<ZfaSyncWorker<T, K>, AppFailure>(',
    '    AppFailure.policyDenied(',
    "      message: 'No ZfaSyncTransport<T, K> configured for this outbox',",
    "      code: 'sync.transport_missing',",
    '    ),',
    '  );',
    '}',
    'return Ok<ZfaSyncWorker<T, K>, AppFailure>(',
    '  ZfaSyncWorker<T, K>(',
    '    outbox: outbox,',
    '    clock: clock,',
    '    transport: transport,',
    '    policy: policy,',
    '  ),',
    ');',
  ];
}

extension _ModuleStem on DiBootstrapFactory {
  String _moduleStem(DiArtifact artifact) => switch (artifact) {
    DiArtifact.zfaContainer => 'zfa_container',
    DiArtifact.zuraffaBootstrap => 'zuraffa_bootstrap',
  };
}
