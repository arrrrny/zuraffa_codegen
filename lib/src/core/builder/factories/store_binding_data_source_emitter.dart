part of 'store_binding_factory.dart';

extension StoreBindingDataSourceEmitter on StoreBindingFactory {
  /// The `<Entity>Repository` implementation answered by a store adapter.
  ///
  /// [sync] adds the outbox axis: every write enqueues the change it applied
  /// under the context's trace id. An update enqueues
  /// `<Entity>Patch.diff(prior, next)`; a create enqueues the entity's own wire
  /// decoded as a patch (`<Entity>Patch.fromWire(next.toWire())`), because
  /// there is no prior row to diff against. A write that changed nothing
  /// enqueues nothing. When the enqueue fails the adapter write is rolled back
  /// (a created row is deleted, an updated one reverted by inverting the delta
  /// against the prior row), and a rollback that itself fails is folded into
  /// the returned error as a `CompositeAbortFailure`. The rollback is best
  /// effort: a row another writer created between the read and the patch has
  /// no pre-image to invert, so the `Err` then reports the enqueue failure
  /// with the delta still applied.
  ///
  /// A delete still enqueues nothing: the outbox carries `ZorphyPatch`es and
  /// the kernel has no tombstone patch form, so a plane removal cannot be
  /// expressed through it (zuraffa_codegen#411).
  Class dataSource(
    String entityType, {
    bool sync = false,
    EntityKey key = const EntityKey.scalar(),
    String? coreVersion,
  }) {
    final patchType = '${entityType}Patch';
    return Class(
      (b) => b
        ..name = 'Store${entityType}DataSource'
        ..modifier = ClassModifier.final$
        ..implements.add(refer('${entityType}Repository'))
        ..docs.add(
          '/// The store-bound `$entityType` repository: every read and write\n'
          '/// answers through a `ZfaStoreAdapter<$entityType>`, so the app\n'
          '/// chooses the mechanism and the repository never names one.',
        )
        ..constructors.add(_constructor(entityType, sync: sync, key: key))
        ..fields.addAll([
          Field(
            (f) => f
              ..name = 'adapter'
              ..modifier = FieldModifier.final$
              ..type = refer('ZfaStoreAdapter<$entityType>'),
          ),
          if (sync)
            Field(
              (f) => f
                ..name = 'outbox'
                ..modifier = FieldModifier.final$
                ..type = refer('ZfaSyncOutbox<$entityType, ${key.type}>?'),
            ),
          Field(
            (f) => f
              ..name = '_changes'
              ..modifier = FieldModifier.final$
              ..type = refer('StreamController<void>')
              ..assignment = const Code('StreamController<void>.broadcast()'),
          ),
        ])
        ..methods.addAll([
          pointRead(entityType, key: key),
          query(entityType),
          watch(entityType),
          save(entityType, patchType, sync: sync, key: key),
          patch(entityType, sync: sync, key: key, coreVersion: coreVersion),
          compareAndSet(entityType, key: key),
          _delete(entityType, key: key),
          if (key.composite) _storeKey(key),
          _snapshot(entityType),
          notify(),
          dispose(),
        ]),
    );
  }

  /// The constructor: the adapter is the only mechanism seam.
  ///
  /// The outbox is a named optional so a `--sync` data source is still
  /// constructible without one — a read-only host wires the adapter alone.
  Constructor _constructor(
    String entityType, {
    required bool sync,
    EntityKey key = const EntityKey.scalar(),
  }) => Constructor(
    (c) => c
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'adapter'
            ..toThis = true,
        ),
      )
      ..optionalParameters.addAll([
        if (sync)
          Parameter(
            (p) => p
              ..name = 'outbox'
              ..named = true
              ..toThis = true,
          ),
      ]),
  );
}
