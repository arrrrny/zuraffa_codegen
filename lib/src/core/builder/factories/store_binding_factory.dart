/// Builds the store-binding specs: the `<Entity>Repository` implementation that
/// answers through a `ZfaStoreAdapter<T>`, and the DI registration that binds
/// the entity's descriptor and resolves the generated persistence adapter
/// (zuraffa_codegen#231).
///
/// The gap this closes: `zfa make` emitted a repository *contract* and nothing
/// that bound it to the v8 store, so every consumer app hand-wrote the glue
/// between "I declared an entity" and "its data lives in a `ZfaStore`, is
/// persisted by a generated adapter, and syncs through the outbox".
///
/// Three axes, each independent:
///
///  * the data source takes `ZfaStoreAdapter<T>` — never a concrete datasource,
///    so `ZFA005` stays satisfied and the app chooses the mechanism;
///  * `ZfaStoreAdapter<T>` carries `read` / `readAll` / `decode` / `upsert` /
///    `patch` / `compareAndSet` / `delete`. `query` / `watch` / `load` are the
///    *generated adapter's* extras (`SqliteStoreDataSource`,
///    `FileWalStoreDataSource`), so the registration unit calls `load()` on
///    the concrete adapter it constructs while the data source answers `query`
///    from the store-bound `ZfaQuery` it is handed;
///  * every write reports through `Result`, and a missing row is
///    `AppFailure.notFound(code: 'store.missing')` — never a throw.
library;

import 'package:code_builder/code_builder.dart';

import '../shared/entity_key.dart';
import '../shared/zfa_references.dart';

/// The persistence mechanism a `--persistence=<name>` axis selects.
///
/// The names are the flag's values, and each one names a store adapter the
/// emitted `zuraffa` facade exports (ZCG-011), so the registration resolves a
/// real class rather than a name this generator invented.
enum StorePersistence {
  /// `SqliteStoreDataSource<T>` — durable rows behind the sqlite driver.
  sqlite('SqliteStoreDataSource', requiresRows: true),

  /// `FileWalStoreDataSource<T>` — durable rows behind the append-only WAL.
  fileWal('FileWalStoreDataSource', requiresRows: true),

  /// `InMemoryStoreDataSource<T>` — reactive, process-lifetime only.
  inMemory('InMemoryStoreDataSource', requiresRows: false);

  const StorePersistence(this.adapterClassName, {required this.requiresRows});

  /// The adapter class the registration constructs.
  final String adapterClassName;

  /// Whether the adapter needs a `PersistentStoreRows` driver.
  ///
  /// The two durable mechanisms read and write wire maps through the seam; the
  /// in-memory one keeps them in its store and has nothing to persist.
  final bool requiresRows;

  /// Parses a `--persistence=<name>` value.
  ///
  /// An unknown name is a `FormatException` — the CLI maps it onto a usage
  /// error — never a silently defaulted mechanism: a wrong persistence choice
  /// is a data-loss bug, not a cosmetic default.
  static StorePersistence parse(String value) {
    for (final mechanism in values) {
      if (mechanism.name == value) return mechanism;
    }
    throw FormatException(
      'unknown persistence "$value" (expected '
      '${values.map((mechanism) => mechanism.name).join(', ')})',
    );
  }
}

/// Builds the store-bound data source and its DI registration.
abstract final class StoreBindingFactory {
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
  static Class dataSource(
    String entityType, {
    bool sync = false,
    EntityKey key = const EntityKey.scalar(),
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
          patch(entityType, sync: sync, key: key),
          compareAndSet(entityType, key: key),
          _delete(entityType, key: key),
          if (key.composite) _storeKey(key),
          _snapshot(entityType),
          notify(),
          dispose(),
        ]),
    );
  }

  /// The `register<Entity>` DI unit that binds the descriptor and keeps the
  /// generated [mechanism] adapter on the container.
  ///
  /// The durable mechanisms hydrate the persisted rows with the adapter's own
  /// `load()` and fold a failed hydration through `Result`: a registration that
  /// silently serves an empty store is the failure this artifact exists to
  /// prevent, and a throw would be the one failure channel the epic forbids.
  ///
  /// An adapter a previous registration (or `run(storeAdapters:)`) already
  /// hydrated is REUSED, never rebuilt: two adapters over one set of rows is
  /// the defect zuraffa_codegen#393 closes.
  ///
  /// [sync] threads the outbox axis through the registration: the unit takes an
  /// optional `ZfaSyncOutbox<Entity, keyType>` (the principal-key type, never
  /// `Object`) and registers it on the container. When none is supplied the
  /// outbox is built from the container's outbox storage and the generated
  /// `<Entity>OutboxCodec`, so an app that wires itself through the
  /// registration never hand-writes the codec glue.
  static Method registration(
    String entityType,
    StorePersistence mechanism, {
    bool sync = false,
    EntityKey key = const EntityKey.scalar(),
  }) {
    final arguments = mechanism.requiresRows
        ? 'container.requireStore(), $entityType.descriptor, rows: rows'
        : 'container.requireStore(), $entityType.descriptor';
    final adapterLines = <String>[
      'final adapter = ${mechanism.adapterClassName}<$entityType>(',
      '  $arguments',
      ');',
      if (mechanism.requiresRows) ...[
        'final hydrated = await adapter.load();',
        'final failure = hydrated.errorOrNull;',
        'if (failure != null) {',
        '  return Result<void, AppFailure>.err(failure);',
        '}',
      ],
      'container.registerStoreAdapter(adapter);',
    ];
    final lines = <String>[
      'container.registry.register($entityType.descriptor);',
      'if (container.storeAdapter<$entityType>($entityType.descriptor) == '
          'null) {',
      for (final line in adapterLines) '  $line',
      '}',
      if (sync) ...[
        'final syncOutbox = outbox ??',
        '    ZfaSyncOutbox<$entityType, ${key.type}>(',
        '      storage: container.outboxStorage,',
        '      codec: const ${entityType}OutboxCodec(),',
        '    );',
        'container.registerSyncOutbox($entityType.descriptor, syncOutbox);',
      ],
      if (mechanism.requiresRows) 'return Result<void, AppFailure>.ok(null);',
    ];
    // A list joined with newlines, not a StringBuffer: AGENTS rule 2 bans
    // StringBuffer anywhere under lib/ (code_builder is the only emitter), and
    // the join reproduces exactly the bytes the buffer accumulated.
    final docs = <String>[
      '/// Registers `$entityType` with [container]: the descriptor is bound and\n'
          '/// its `${mechanism.adapterClassName}<$entityType>` adapter is resolved\n'
          '/// once and kept on the container.\n'
          '///\n'
          '/// An adapter a previous registration (or `run(storeAdapters:)`)\n'
          '/// already hydrated is reused, never rebuilt.',
      if (mechanism.requiresRows)
        '///\n'
            '/// A failed hydration is returned as an `Err`, never thrown.',
      if (sync)
        '///\n'
            '/// The optional `outbox` enables the sync axis: it is registered on\n'
            '/// the container, and built from the generated\n'
            '/// `${entityType}OutboxCodec` when the caller supplies none.',
    ].join('\n');
    return Method(
      (b) => b
        ..name = 'register$entityType'
        ..returns = refer(
          mechanism.requiresRows ? 'Future<Result<void, AppFailure>>' : 'void',
        )
        ..modifier = mechanism.requiresRows ? MethodModifier.async : null
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'container'
              ..type = refer('ZfaContainer'),
          ),
        )
        ..optionalParameters.addAll([
          if (mechanism.requiresRows)
            Parameter(
              (p) => p
                ..name = 'rows'
                ..named = true
                ..required = true
                ..type = refer('PersistentStoreRows'),
            ),
          if (sync)
            Parameter(
              (p) => p
                ..name = 'outbox'
                ..named = true
                ..type = refer('ZfaSyncOutbox<$entityType, ${key.type}>?'),
            ),
        ])
        ..docs.add(docs.toString())
        ..body = Code(lines.join('\n')),
    );
  }

  /// The `<Entity>OutboxCodec` the sync axis binds an outbox with.
  ///
  /// It is a const-constructible tear-off bag: the key codec is the
  /// descriptor's own canonical principal-key codec and the patch codec is the
  /// generated `<Entity>Patch.fromWire` / `ZorphyPatch.toWire` pair, so neither
  /// half is hand-written wire logic.
  static Class outboxCodec(String entityType, EntityKey key) {
    final patchType = '${entityType}Patch';
    final codecType = 'ZfaOutboxCodec<$entityType, ${key.type}>';
    return Class(
      (b) => b
        ..name = '${entityType}OutboxCodec'
        ..modifier = ClassModifier.final$
        ..implements.add(refer(codecType))
        ..docs.add(
          '/// The outbox codec for `$entityType`: the descriptor\'s canonical\n'
          '/// principal-key codec and the generated `$patchType` wire codec,\n'
          '/// bound once so an outbox carries no hand-written key or patch\n'
          '/// logic.',
        )
        ..constructors.add(
          Constructor(
            (c) => c
              ..constant = true
              ..docs.add(
                '/// Creates the codec. It holds no state: every member is a\n'
                '/// generated tear-off.',
              ),
          ),
        )
        ..fields.add(
          Field(
            (f) => f
              ..name = '_codec'
              ..modifier = FieldModifier.final$
              ..static = true
              ..type = refer(codecType)
              ..assignment = Code(
                'zfaDescriptorOutboxCodec<$entityType, ${key.type}>(\n'
                '  $entityType.descriptor,\n'
                '  patchFromWire: $patchType.fromWire,\n'
                ')',
              ),
          ),
        )
        ..methods.addAll([
          Method(
            (m) => m
              ..name = 'encodeKey'
              ..annotations.add(refer('override'))
              ..returns = refer('Map<String, Object?>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'key'
                    ..type = refer(key.type),
                ),
              )
              ..body = const Code('return _codec.encodeKey(key);'),
          ),
          Method(
            (m) => m
              ..name = 'encodePatch'
              ..annotations.add(refer('override'))
              ..returns = refer('Map<String, Object?>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'patch'
                    ..type = refer('ZorphyPatch<$entityType>'),
                ),
              )
              ..body = const Code('return _codec.encodePatch(patch);'),
          ),
          Method(
            (m) => m
              ..name = 'decodeKey'
              ..annotations.add(refer('override'))
              ..returns = refer('ZorphyBoundaryResult<${key.type}>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'wire'
                    ..type = refer('Map<String, Object?>'),
                ),
              )
              ..body = const Code('return _codec.decodeKey(wire);'),
          ),
          Method(
            (m) => m
              ..name = 'decodePatch'
              ..annotations.add(refer('override'))
              ..returns = refer(
                'ZorphyBoundaryResult<ZorphyPatch<$entityType>>',
              )
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'wire'
                    ..type = refer('Map<String, Object?>'),
                ),
              )
              ..body = const Code('return _codec.decodePatch(wire);'),
          ),
        ]),
    );
  }

  /// The point read: the adapter read, folded onto `Result`.
  ///
  /// For a composite key the parameter is the entity's whole key record, and
  /// the store is addressed with its components map — the shape a written row
  /// is keyed by ([ZfaStoreAdapter] digests `Map<String, Object?>` keys, and
  /// refuses a record).
  static Method pointRead(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) {
    final argument = key.composite ? '_storeKey(id)' : 'id';
    return Method(
      (b) => b
        ..name = key.readName
        ..returns = ZfaReferences.future(ZfaReferences.result(entityType))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'id'
              ..type = refer(key.type),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          'final result = await adapter.read($argument);\n'
          'switch (result) {\n'
          '  case Ok(:final value):\n'
          '    if (value != null) {\n'
          '      return Result<$entityType, AppFailure>.ok(value);\n'
          '    }\n'
          '    return Result<$entityType, AppFailure>.err(\n'
          '      AppFailure.notFound(\n'
          "        message: 'No $entityType is stored under \$id',\n"
          "        code: 'store.missing',\n"
          '      ),\n'
          '    );\n'
          '  case Err(:final failure):\n'
          '    return Result<$entityType, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// The components map a composite key record addresses the store with.
  ///
  /// A record has no canonical key form, so it is destructured into the same
  /// `Map<String, Object?>` the descriptor's `encodeKey` produces for a written
  /// row; a partial key cannot even reach this method (the record type requires
  /// every named field).
  static Method _storeKey(EntityKey key) => Method(
    (b) => b
      ..name = '_storeKey'
      ..returns = refer('Map<String, Object?>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer(key.type),
        ),
      )
      ..body = Code(
        'return <String, Object?>{\n'
        '${key.components.map((component) => "  '$component': key.$component,\n").join()}'
        '};',
      ),
  );

  /// The `query` method: the store-bound query the contract hands in.
  static Method query(String entityType) => Method(
    (b) => b
      ..name = 'query'
      ..returns = ZfaReferences.future(
        ZfaReferences.result('List<$entityType>'),
      )
      ..modifier = MethodModifier.async
      ..annotations.add(refer('override'))
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = ZfaReferences.zfaQuery(entityType),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = ZfaReferences.zfaContext(),
        ),
      ])
      ..body = const Code('return _snapshot(query);'),
  );

  /// The `watch` method: the snapshot on listen, and again after every write
  /// this data source performs.
  static Method watch(String entityType) => Method(
    (b) => b
      ..name = 'watch'
      ..returns = ZfaReferences.stream(
        ZfaReferences.result('List<$entityType>'),
      )
      ..annotations.add(refer('override'))
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = ZfaReferences.zfaQuery(entityType),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = ZfaReferences.zfaContext(),
        ),
      ])
      ..body = Code(
        'final controller = '
        'StreamController<Result<List<$entityType>, AppFailure>>();\n'
        'late final StreamSubscription<void> subscription;\n'
        'controller.onListen = () {\n'
        '  subscription = _changes.stream.listen(\n'
        '    (_) => controller.add(_snapshot(query)),\n'
        '    onDone: () {\n'
        '      controller.close();\n'
        '    },\n'
        '  );\n'
        '  controller.add(_snapshot(query));\n'
        '};\n'
        'controller.onCancel = () => subscription.cancel();\n'
        'return controller.stream;',
      ),
  );

  /// The `save` method: upsert, then (with `--sync`) the outbox delta.
  static Method save(
    String entityType,
    String patchType, {
    required bool sync,
    EntityKey key = const EntityKey.scalar(),
  }) {
    final previous = sync
        ? 'final previous = await adapter.read(key);\n'
              'final $entityType? prior;\n'
              'switch (previous) {\n'
              '  case Ok(:final value):\n'
              '    prior = value;\n'
              '  case Err(:final failure):\n'
              '    return Result<$entityType, AppFailure>.err(failure);\n'
              '}\n'
        : '';
    final enqueue = sync
        ? 'final outbox = this.outbox;\n'
              'if (outbox != null) {\n'
              '  try {\n'
              '    final patch = prior == null\n'
              '        ? $patchType.fromWire(value.toWire()).getOrThrow()\n'
              '        : $patchType.diff(prior, value);\n'
              '    if (patch.isNotEmpty) {\n'
              '      await outbox.enqueue(\n'
              // The descriptor answers the principal key as `Object`; the
              // entity's own key type is the one the outbox is generic over,
              // so this is the one narrowing.
              '        key as ${key.type},\n'
              '        patch,\n'
              '        requestId: ctx.traceId,\n'
              '        context: ctx,\n'
              '      );\n'
              '    }\n'
              '  } on Object catch (error, stackTrace) {\n'
              // The compensating write answers a Result too: a rollback that
              // fails must not be reported as a clean undo. It is folded into
              // the returned error as a composite abort carrying both.
              '    final rollback = prior == null\n'
              '        ? await adapter.delete(key)\n'
              '        : await adapter.upsert(prior);\n'
              '    _notify();\n'
              '    final failure = AppFailure.from(error, stackTrace);\n'
              '    if (rollback case Err(failure: final rollbackFailure)) {\n'
              '      return Result<$entityType, AppFailure>.err(\n'
              '        AppFailure.compositeAbort(\n'
              '          message: '
              "'enqueue failed and the local rollback failed',\n"
              '          failures: [failure, rollbackFailure],\n'
              '          attemptedCompensations: 1,\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    return Result<$entityType, AppFailure>.err(failure);\n'
              '  }\n'
              '}\n'
        : '';
    return Method(
      (b) => b
        ..name = 'save'
        ..returns = ZfaReferences.future(ZfaReferences.result(entityType))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'entity'
              ..type = refer(entityType),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          '${sync ? 'final key = $entityType.descriptor.zfaPrincipalKeyOf(entity);\n' : ''}'
          '$previous'
          'final saved = await adapter.upsert(entity);\n'
          'switch (saved) {\n'
          '  case Ok(:final value):\n'
          '$enqueue'
          '    _notify();\n'
          '    return Result<$entityType, AppFailure>.ok(value);\n'
          '  case Err(:final failure):\n'
          '    return Result<$entityType, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// The `patch` method: the adapter applies the delta, and `--sync` queues
  /// that same delta when it changed anything.
  ///
  /// The prior row is read first so a failed enqueue can revert it by
  /// inverting the delta: the adapter write happens before the outbox write,
  /// and an `Err` must not leave the local row changed with nothing queued.
  ///
  /// The outbox entry must target the row `adapter.patch(id, delta)` actually
  /// patched: a delta that moves the principal key would otherwise enqueue
  /// under the post-patch key, which no peer holds. Reading the row first
  /// keeps the queued entry on the pre-patch key.
  static Method patch(
    String entityType, {
    required bool sync,
    EntityKey key = const EntityKey.scalar(),
  }) {
    // The adapter addresses a row by the canonical components map: a composite
    // record is destructured once, and every adapter call in this method uses
    // the same value.
    final keyVar = key.composite ? 'storeKey' : 'id';
    final normalize = key.composite ? 'final storeKey = _storeKey(id);\n' : '';
    final prior = sync
        ? 'final previous = await adapter.read($keyVar);\n'
              'final $entityType? prior;\n'
              'switch (previous) {\n'
              '  case Ok(:final value):\n'
              '    prior = value;\n'
              '  case Err(:final failure):\n'
              '    return Result<$entityType, AppFailure>.err(failure);\n'
              '}\n'
        : '';
    final enqueue = sync
        ? 'final outbox = this.outbox;\n'
              'if (outbox != null && delta.isNotEmpty) {\n'
              '  try {\n'
              '    final key = '
              '$entityType.descriptor.zfaPrincipalKeyOf(prior ?? value) '
              'as ${key.type};\n'
              '    await outbox.enqueue(\n'
              '      key,\n'
              '      delta,\n'
              '      requestId: ctx.traceId,\n'
              '      context: ctx,\n'
              '    );\n'
              '  } on Object catch (error, stackTrace) {\n'
              // Surgical undo: inverting the delta against the prior row
              // reverts only the fields this patch set, so a concurrent write
              // to any other field survives. A row another writer created
              // between the read and the patch has no pre-image to invert and
              // deleting it would destroy that writer\'s fields, so it is left
              // alone and the failure is reported as-is.
              '    Result<$entityType, AppFailure>? rollback;\n'
              '    if (prior != null) {\n'
              '      rollback = await adapter.patch($keyVar, delta.invert(prior));\n'
              '    }\n'
              '    _notify();\n'
              '    final failure = AppFailure.from(error, stackTrace);\n'
              '    if (rollback case Err(failure: final rollbackFailure)) {\n'
              '      return Result<$entityType, AppFailure>.err(\n'
              '        AppFailure.compositeAbort(\n'
              '          message: '
              "'enqueue failed and the local rollback failed',\n"
              '          failures: [failure, rollbackFailure],\n'
              '          attemptedCompensations: 1,\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    return Result<$entityType, AppFailure>.err(failure);\n'
              '  }\n'
              '}\n'
        : '';
    return Method(
      (b) => b
        ..name = 'patch'
        ..returns = ZfaReferences.future(ZfaReferences.result(entityType))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'id'
              ..type = refer(key.type),
          ),
          Parameter(
            (p) => p
              ..name = 'delta'
              ..type = ZfaReferences.zorphyPatch(entityType),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          '$normalize'
          '$prior'
          'final result = await adapter.patch($keyVar, delta);\n'
          'switch (result) {\n'
          '  case Ok(:final value):\n'
          '$enqueue'
          '    _notify();\n'
          '    return Result<$entityType, AppFailure>.ok(value);\n'
          '  case Err(:final failure):\n'
          '    return Result<$entityType, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// The `compareAndSet` method: the adapter's one atomic conditional write.
  ///
  /// The predicate and the builder run inside the adapter's atomic section,
  /// which is atomic per isolate: racing calls in one process serialize on the
  /// event loop and never both win. The durable adapters mirror the write
  /// after the swap (an in-process read/check/upsert, then a persist), so the
  /// kernel's cross-process guarantee is NOT yet delivered there
  /// (zuraffa_storage#18) and the emitted doc must not promise it. Only a
  /// written replacement wakes the watchers: a refused swap answers `Ok(null)`
  /// and changed nothing.
  ///
  /// The write is not mirrored through the outbox: the pre-image the sync axis
  /// would diff against is only observable inside the adapter's atomic
  /// section, so a claim is a local atomic mutation, not a synced one.
  static Method compareAndSet(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) {
    final argument = key.composite ? '_storeKey(id)' : 'id';
    return Method(
      (b) => b
        ..name = 'compareAndSet'
        ..returns = ZfaReferences.future(ZfaReferences.result('$entityType?'))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..docs.add(
          '/// Atomically swaps the row under [id] when [predicate] accepts it.\n'
          '///\n'
          '/// A local mutation: the swap is NOT enqueued on the sync outbox\n'
          '/// (the pre-image is only observable inside the adapter\'s atomic\n'
          '/// section), so it does not propagate to a remote. Durable\n'
          '/// adapters are atomic per process, not across processes\n'
          '/// (zuraffa_storage#18).',
        )
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'id'
              ..type = refer(key.type),
          ),
          Parameter(
            (p) => p
              ..name = 'predicate'
              ..type = refer('bool Function($entityType? current)'),
          ),
          Parameter(
            (p) => p
              ..name = 'next'
              ..type = refer('$entityType Function($entityType? current)'),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          'final result = await adapter.compareAndSet('
          '$argument, predicate, next);\n'
          'switch (result) {\n'
          '  case Ok(:final value):\n'
          '    if (value != null) {\n'
          '      _notify();\n'
          '    }\n'
          '    return Result<$entityType?, AppFailure>.ok(value);\n'
          '  case Err(:final failure):\n'
          '    return Result<$entityType?, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// Notifies every live `watch` subscription.
  static Method notify() => Method(
    (b) => b
      ..name = '_notify'
      ..returns = refer('void')
      ..body = const Code(
        'if (_changes.isClosed) return;\n'
        '_changes.add(null);',
      ),
  );

  /// Closes the mutation stream; a disposed data source serves no watchers.
  static Method dispose() => Method(
    (b) => b
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..body = const Code('return _changes.close();'),
  );

  /// The constructor: the adapter is the only mechanism seam.
  ///
  /// The outbox is a named optional so a `--sync` data source is still
  /// constructible without one — a read-only host wires the adapter alone.
  static Constructor _constructor(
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

  /// The `delete` method: the adapter removes the row and reports the outcome.
  static Method _delete(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) {
    final argument = key.composite ? '_storeKey(id)' : 'id';
    return Method(
      (b) => b
        ..name = 'delete'
        ..returns = ZfaReferences.future(ZfaReferences.result('void'))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'id'
              ..type = refer(key.type),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          'final result = await adapter.delete($argument);\n'
          'switch (result) {\n'
          '  case Ok():\n'
          '    _notify();\n'
          '    return Result<void, AppFailure>.ok(null);\n'
          '  case Err(:final failure):\n'
          '    return Result<void, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// The one place a query is evaluated, so `query` and `watch` cannot drift.
  static Method _snapshot(String entityType) => Method(
    (b) => b
      ..name = '_snapshot'
      ..returns = ZfaReferences.result('List<$entityType>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = ZfaReferences.zfaQuery(entityType),
        ),
      )
      ..body = Code(
        'try {\n'
        '  return Result<List<$entityType>, AppFailure>.ok(query.all());\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<List<$entityType>, AppFailure>.err(\n'
        '    AppFailure.from(error, stackTrace),\n'
        '  );\n'
        '}',
      ),
  );
}
