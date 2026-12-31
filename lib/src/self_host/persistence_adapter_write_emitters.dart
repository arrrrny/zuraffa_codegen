part of 'persistence_adapter_mutation_emitters.dart';

extension PersistenceAdapterWriteEmitters on PersistenceFactoryTarget {
  /// The per-key mutation chain every mechanism-backed mutator of a key
  /// (`upsert`, `patch`, `compareAndSet`, `delete`) runs through.
  ///
  /// A durable write suspends, and a mutation that suspends can be overtaken
  /// by a newer one for the same key: the older write then publishes over the
  /// newer value. Chaining per principal key keeps each key's mutations in
  /// issue order without serializing unrelated keys; a bulk mutation is
  /// ordered through [_serializedAll] instead.
  Method serializedMethod() => Method(
    (m) => m
      ..name = '_serialized'
      ..returns = refer('Future<R>')
      ..types.add(refer('R'))
      ..docs.add(
        '/// Runs [body] after every mutation already issued for [key] (and\n'
        '/// every bulk mutation) settled. A mutation issued on a disposed\n'
        '/// adapter is refused.\n',
      )
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'body'
            ..type = refer('Future<R> Function()'),
        ),
      ])
      ..body = Code(
        'if (_disposed) {\n'
        '  throw ZfaMisuseError(\n'
        "    'the adapter is disposed',\n"
        "    fixHint: 'dispose the adapter after its last mutation, then open a new one',\n"
        '  );\n'
        '}\n'
        'final String identity;\n'
        'try {\n'
        '  identity = zfaPrincipalKeyDigest(_descriptor, key);\n'
        '} on Object {\n'
        '  // An unaddressable key: [body] refuses it exactly as before, and no\n'
        '  // mutation of it can ever be durable, so there is nothing to order.\n'
        '  return body();\n'
        '}\n'
        'final previous = Future.wait<void>(<Future<void>>[\n'
        '  _mutations[identity] ?? Future<void>.value(),\n'
        '  _barrier,\n'
        ']);\n'
        'final result = previous.then((_) => body());\n'
        'final tail = result.then<void>((_) {}, onError: (Object _) {});\n'
        '_mutations[identity] = tail;\n'
        'unawaited(tail.whenComplete(() {\n'
        '  if (identical(_mutations[identity], tail)) {\n'
        '    unawaited(_mutations.remove(identity));\n'
        '  }\n'
        '}));\n'
        'return result;',
      ),
  );

  /// The bulk mutation chain `batch` and `load` run through.
  ///
  /// They touch an arbitrary set of keys (a batch) or the whole mirror (a
  /// load), so a per-key chain cannot order them: they wait for every
  /// mutation already issued, and every later mutation waits for them.
  Method serializedAllMethod() => Method(
    (m) => m
      ..name = '_serializedAll'
      ..returns = refer('Future<R>')
      ..types.add(refer('R'))
      ..docs.add(
        '/// Runs [body] after every mutation already issued settled, and\n'
        '/// holds later mutations until it does.\n',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'body'
            ..type = refer('Future<R> Function()'),
        ),
      )
      ..body = Code(
        'if (_disposed) {\n'
        '  throw ZfaMisuseError(\n'
        "    'the adapter is disposed',\n"
        "    fixHint: 'dispose the adapter after its last mutation, then open a new one',\n"
        '  );\n'
        '}\n'
        'final previous = Future.wait<void>(<Future<void>>[\n'
        '  _barrier,\n'
        '  ..._mutations.values,\n'
        ']);\n'
        'final result = previous.then((_) => body());\n'
        'final tail = result.then<void>((_) {}, onError: (Object _) {});\n'
        '_barrier = tail;\n'
        'unawaited(tail.whenComplete(() {\n'
        '  if (identical(_barrier, tail)) {\n'
        '    _barrier = Future<void>.value();\n'
        '  }\n'
        '}));\n'
        'return result;',
      ),
  );

  /// The real write path (issue #192): the entity is serialized through the
  /// descriptor's wire codec and handed to the mechanism's rows driver, so an
  /// `upsert` that reported success survives the process.
  ///
  /// The key is preflighted through the store's own canonicalization
  /// (`zfaPrincipalKeyDigest`) before it is handed to the driver: the store
  /// buckets a row by that digest and refuses a kind with no canonical form,
  /// so a row written first would survive the refusal, unreadable forever.
  Method persistWriteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = '_persist'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'entity'
            ..type = refer('T'),
        ),
      )
      ..docs.add('/// Persists [entity] through the mechanism\'s rows driver.')
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'final key = _descriptor.zfaPrincipalKeyOf(entity);\n'
              '// The rows driver buckets a row by this digest and refuses a key\n'
              '// kind it has no canonical form for, so refuse it before the row\n'
              '// is written — and persist UNDER the digest, not the raw key: a raw\n'
              '// DateTime/Enum/Map key cannot be jsonEncoded into the WAL or\n'
              '// re-encodes to a different slot for a reordered Map.\n'
              'final keyDigest = zfaPrincipalKeyDigest(_descriptor, key);\n'
              'await _rows.put(\n'
              '  _descriptor.typeName,\n'
              '  keyDigest,\n'
              '  _descriptor.toWire(entity),\n'
              ');',
        PersistenceMechanism.inMemory => 'await Future<void>.value();',
      }),
  );

  /// The `delete` arm of [emitAdapter].
  ///
  /// The in-memory arm notifies *after* the removal and wraps it, like the
  /// mechanism-backed arm below (review #193): a watcher woken before the
  /// removal re-reads the pre-delete state and emits the entity that is about
  /// to disappear, and an unwrapped `_store.delete` escape is an unhandled
  /// throw out of a method declared `Future<Result<bool, AppFailure>>`.
  Method deleteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'delete'
      ..returns = refer('Future<Result<bool, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
      )
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.inMemory =>
          'try {\n'
              '  final removed = _store.delete<T>(_descriptor, key);\n'
              '  _notify();\n'
              '  return Result<bool, AppFailure>.ok(removed);\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<bool, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'delete failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.delete.failed\',\n'
              '    ),\n'
              '  );\n'
              '}',
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'try {\n'
              '  return await _serialized(key, () async {\n'
              '    final keyDigest = zfaPrincipalKeyDigest(_descriptor, key);\n'
              '    await _rows.erase(_descriptor.typeName, keyDigest);\n'
              '    final removed = _store.delete<T>(_descriptor, key);\n'
              '    _notify();\n'
              '    return Result<bool, AppFailure>.ok(removed);\n'
              '  });\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<bool, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'delete failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.delete.failed\',\n'
              '    ),\n'
              '  );\n'
              '}',
      }),
  );

  /// The `batch` arm of [emitAdapter] — the kernel's `ZfaStoreAdapter.batch`
  /// (ZFC-012), which the four adapters owed and none implemented.
  ///
  /// The store's own `batchResult` is the unit: it stages every write, applies
  /// the whole set as ONE change, and answers the typed failure that names
  /// every rejected operation — so an `Err` here means nothing was applied,
  /// and the caller never re-derives what the commit applied.
  /// A mechanism-backed adapter then flushes exactly the entries the commit
  /// reports, with the commit and the flush ordered as one bulk mutation
  /// ([serializedAllMethod]): a batch touches an arbitrary set of keys, so it
  /// cannot ride the per-key chain, and a patch of one of those keys landing
  /// between the commit and the flush would leave disk and RAM disagreeing.
  ///
  /// Both throws fold into a typed `Result.err`: a callback that throws before
  /// committing (the store discards its staging and rethrows what it caught)
  /// and a refused backing write both leave the method declared
  /// `Future<Result<ZfaStoreMutation, AppFailure>>` answering a `Result`.
  Method batchMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'batch'
      ..returns = refer(
        'Future<Result<ZfaStoreMutation, AppFailure>>',
        zuraffaCoreUrl,
      )
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Applies [mutations] as one store change, then persists exactly '
        'the writes the commit reports.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'mutations'
            ..type = refer('void Function(ZfaStoreBatch batch)'),
        ),
      )
      ..body = Code(
        mechanism == PersistenceMechanism.inMemory
            ? _inMemoryBatchBody
            : _persistentBatchBody,
      ),
  );

  /// The `batch` body of the in-memory adapter: the store commit is the whole
  /// operation, and it is already atomic.
  static const String _inMemoryBatchBody =
      'final Result<ZfaStoreMutation, AppFailure> applied;\n'
      'try {\n'
      '  applied = _store.batchResult(mutations);\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<ZfaStoreMutation, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: \'batch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
      '      code: \'store.batch.failed\',\n'
      '    ),\n'
      '  );\n'
      '}\n'
      'switch (applied) {\n'
      '  case Err(: final failure):\n'
      '    return Result<ZfaStoreMutation, AppFailure>.err(failure);\n'
      '  case Ok(: final value):\n'
      '    _notify();\n'
      '    return Result<ZfaStoreMutation, AppFailure>.ok(value);\n'
      '}';

  /// The `batch` body of a mechanism-backed adapter: the commit and the
  /// durable flush of exactly what it applied, as one bulk mutation.
  ///
  /// The flush is one rows write per entry, so a mid-batch failure can leave
  /// earlier rows on disk (#2279). Before flushing, the touched buckets'
  /// durable rows are snapshotted; on failure they are restored and EVERY
  /// touched bucket is reconciled from the restored durable, so a failed batch
  /// leaves the mirror and the durable storage at the pre-batch state instead
  /// of promoting the flushed prefix and orphaning the sibling buckets.
  static const String _persistentBatchBody =
      'try {\n'
      '  return await _serializedAll(() async {\n'
      '    final Result<ZfaStoreMutation, AppFailure> applied;\n'
      '    try {\n'
      '      applied = _store.batchResult(mutations);\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<ZfaStoreMutation, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: \'batch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
      '          code: \'store.batch.failed\',\n'
      '        ),\n'
      '      );\n'
      '    }\n'
      '    switch (applied) {\n'
      '      case Err(: final failure):\n'
      '        return Result<ZfaStoreMutation, AppFailure>.err(failure);\n'
      '      case Ok(: final value):\n'
      '        // #2279: snapshot the touched buckets before the per-row flush so\n'
      '        // a mid-batch failure can restore them, and reconcile EVERY\n'
      '        // touched bucket — not just this adapter\'s own type.\n'
      '        final touchedTypeNames = <String>{};\n'
      '        for (final entry in value.entries) {\n'
      '          touchedTypeNames.add(entry.typeName);\n'
      '        }\n'
      '        final snapshot = await _snapshotTouchedDurable(value);\n'
      '        try {\n'
      '          await _flush(value);\n'
      '        } on Object catch (error, stackTrace) {\n'
      '          // Restore the pre-batch durable rows, then reconcile every\n'
      '          // touched bucket from them, so neither the flushed prefix nor\n'
      '          // the un-flushed sibling entries survive in the mirror or on\n'
      '          // disk. Reconciliation reports its own outcome: emit the normal\n'
      '          // snapshot only when the mirror was actually restored, so a\n'
      '          // failed reconciliation never publishes the unreconciled batch\n'
      '          // as committed (zuraffa_codegen#1912, #2279).\n'
      '          await _restoreDurableSnapshot(snapshot);\n'
      '          if (await _reconcileMirrorToDurable(touchedTypeNames)) {\n'
      '            _notify();\n'
      '          }\n'
      '          return Result<ZfaStoreMutation, AppFailure>.err(\n'
      '            AppFailure.storage(\n'
      '              message: \'batch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
      '              code: \'store.batch.failed\',\n'
      '            ),\n'
      '          );\n'
      '        }\n'
      '        _notify();\n'
      '        return Result<ZfaStoreMutation, AppFailure>.ok(value);\n'
      '    }\n'
      '  });\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<ZfaStoreMutation, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: \'batch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
      '      code: \'store.batch.failed\',\n'
      '    ),\n'
      '  );\n'
      '}';

  /// The flush a mechanism-backed `batch` runs after the commit: one rows write
  /// per applied entry, resolved through the store's own registry so a batch
  /// that spans entity types persists every one of them — the write is keyed by
  /// the entry's `typeName`, never by this adapter's descriptor alone.
  ///
  /// A delete has no entity to encode, so it erases the row the entry names.
  Method flushMethod() => Method(
    (m) => m
      ..name = '_flush'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Persists every write [mutation] applied, in staged order.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'mutation'
            ..type = refer('ZfaStoreMutation', zuraffaCoreUrl),
        ),
      )
      ..body = Code(
        'for (final entry in mutation.entries) {\n'
        '  final descriptor = _store.registry.require(entry.typeName);\n'
        '  if (entry.kind == ZfaStoreMutationKind.delete) {\n'
        '    await _rows.erase(\n'
        '      entry.typeName,\n'
        '      zfaPrincipalKeyDigest(descriptor, entry.key),\n'
        '    );\n'
        '    continue;\n'
        '  }\n'
        '  final entity = entry.entity;\n'
        '  if (entity == null) continue;\n'
        '  await _rows.put(\n'
        '    entry.typeName,\n'
        '    zfaPrincipalKeyDigest(descriptor, entry.key),\n'
        '    descriptor.toWire(entity),\n'
        '  );\n'
        '}',
      ),
  );

  /// Reconciles the mirror to the durable rows for every bucket in [typeNames],
  /// not only this adapter's own entity type: a batch that spans entity types
  /// must revert every bucket it committed, or the sibling buckets stay
  /// phantom after a failed flush (zuraffa_codegen#2279). Reports whether the
  /// mirror was restored; a per-bucket decode failure is not an absent durable
  /// row, so the method answers false without mutating that bucket. Best
  /// effort — the caller still answers the batch failure it saw.
  Method reconcileMirrorToDurableMethod({bool coreTarget = false}) => Method(
    (m) => m
      ..name = '_reconcileMirrorToDurable'
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'typeNames'
            ..type = refer('Set<String>'),
        ),
      )
      ..docs.add(
        '/// Reconciles the mirror to the durable rows for every bucket in\n'
        '/// [typeNames], re-reading each driver and re-mirroring it. Any other\n'
        '/// failure also answers false, so the caller can suppress the normal\n'
        '/// snapshot notification instead of publishing a stale mirror\n'
        '/// (zuraffa_codegen#1912, #2279). Best effort — the caller still\n'
        '/// answers the batch failure it saw.',
      )
      ..body = Code(
        'try {\n'
        '  for (final typeName in typeNames) {\n'
        '    if (!await _reconcileBucketToDurable(typeName)) return false;\n'
        '  }\n'
        '  return true;\n'
        '} on Object catch (_) {\n'
        '  // Best effort: the caller still answers the batch failure it saw.\n'
        '  return false;\n'
        '}',
      ),
  );

  /// Reconciles ONE bucket [typeName]: re-reads its durable rows, strict-decodes
  /// them in a preflight BEFORE the mirror is touched, deletes mirror rows with
  /// no durable counterpart and re-upserts the durable ones. Best effort.
  Method reconcileBucketToDurableMethod({bool coreTarget = false}) => Method(
    (m) => m
      ..name = '_reconcileBucketToDurable'
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'typeName'
            ..type = refer('String'),
        ),
      )
      ..body = Code(
        'try {\n'
        '  final descriptor = _store.registry.require(typeName);\n'
        '  final durable = <ZorphyEntityBase<Object?>>[];\n'
        '  final durableKeys = <Object>{};\n'
        '  for (final raw in await _rows.rows(typeName)) {\n'
        '    final decoded = ${coreTarget ? '' : 'await '}_store.decode<ZorphyEntityBase<Object?>>(\n'
        '      descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '    switch (decoded) {\n'
        '      case Ok(: final value):\n'
        '        durable.add(value);\n'
        '        durableKeys.add(descriptor.zfaPrincipalKeyOf(value));\n'
        '      case Err():\n'
        '        // Preflight: a row that fails strict decode is not an absent\n'
        '        // durable row — stop before the mirror is mutated so the\n'
        '        // deletion loop cannot drop a row that still exists.\n'
        '        return false;\n'
        '    }\n'
        '  }\n'
        '  for (final stale in _store.readAll<ZorphyEntityBase<Object?>>(descriptor)) {\n'
        '    final key = descriptor.zfaPrincipalKeyOf(stale);\n'
        '    if (!durableKeys.contains(key)) {\n'
        '      _store.delete<ZorphyEntityBase<Object?>>(descriptor, key);\n'
        '    }\n'
        '  }\n'
        '  for (final entity in durable) {\n'
        '    _store.upsert<ZorphyEntityBase<Object?>>(descriptor, entity);\n'
        '  }\n'
        '  return true;\n'
        '} on Object catch (_) {\n'
        '  // Best effort: the caller still answers the batch failure it saw.\n'
        '  return false;\n'
        '}',
      ),
  );

  /// Snapshots the durable rows of every bucket [mutation] touches, keyed by
  /// principal key, so [_restoreDurableSnapshot] can put the buckets back to
  /// their pre-batch state when the flush fails mid-row (zuraffa_codegen#2279).
  /// The commit is in-memory only, so the durable rows here are the pre-batch
  /// ones. A row that will not strict-decode is skipped in the snapshot; the
  /// restore still erases it if it reappears, and the reconcile reports.
  Method snapshotTouchedDurableMethod() => Method(
    (m) => m
      ..name = '_snapshotTouchedDurable'
      ..returns = refer(
        'Future<Map<String, Map<Object, Map<String, Object?>>>>',
      )
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'mutation'
            ..type = refer('ZfaStoreMutation', zuraffaCoreUrl),
        ),
      )
      ..docs.add(
        '/// Snapshots the durable rows of every bucket [mutation] touches, keyed\n'
        '/// by principal key, so a failed flush can be undone (zuraffa_codegen#2279).',
      )
      ..body = Code(
        'final typeNames = <String>{};\n'
        '  for (final entry in mutation.entries) {\n'
        '    typeNames.add(entry.typeName);\n'
        '  }\n'
        '  final snapshot = <String, Map<Object, Map<String, Object?>>>{};\n'
        '  for (final typeName in typeNames) {\n'
        '    final descriptor = _store.registry.require(typeName);\n'
        '    final byKey = <Object, Map<String, Object?>>{};\n'
        '    for (final raw in await _rows.rows(typeName)) {\n'
        '      final decoded = await _store.decode<ZorphyEntityBase<Object?>>(\n'
        '        descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '      switch (decoded) {\n'
        '        case Ok(: final value):\n'
        '          byKey[descriptor.zfaPrincipalKeyOf(value)] = raw;\n'
        '        case Err():\n'
        '          continue;\n'
        '      }\n'
        '    }\n'
        '    snapshot[typeName] = byKey;\n'
        '  }\n'
        '  return snapshot;',
      ),
  );

  /// Restores every bucket in [snapshot] to its captured durable rows: erases
  /// the rows the failed flush wrote that the snapshot did not hold and
  /// re-writes the captured rows, so the buckets return to their pre-batch
  /// state (zuraffa_codegen#2279). Best effort; the caller reconciles the
  /// mirror from the restored durable regardless.
  Method restoreDurableSnapshotMethod() => Method(
    (m) => m
      ..name = '_restoreDurableSnapshot'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'snapshot'
            ..type = refer('Map<String, Map<Object, Map<String, Object?>>>'),
        ),
      )
      ..docs.add(
        '/// Restores every bucket in [snapshot] to its captured durable rows,\n'
        '/// undoing the partial writes of a failed flush (zuraffa_codegen#2279).',
      )
      ..body = Code(
        'for (final entry in snapshot.entries) {\n'
        '  final typeName = entry.key;\n'
        '  final byKey = entry.value;\n'
        '  final descriptor = _store.registry.require(typeName);\n'
        '  final currentKeys = <Object>{};\n'
        '  for (final raw in await _rows.rows(typeName)) {\n'
        '    final decoded = await _store.decode<ZorphyEntityBase<Object?>>(\n'
        '      descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '    if (decoded case Ok(: final value)) {\n'
        '      currentKeys.add(descriptor.zfaPrincipalKeyOf(value));\n'
        '    }\n'
        '  }\n'
        '  for (final key in currentKeys) {\n'
        '    if (!byKey.containsKey(key)) await _rows.erase(typeName, zfaPrincipalKeyDigest(descriptor, key));\n'
        '  }\n'
        '  for (final keyed in byKey.entries) {\n'
        '    await _rows.put(typeName, zfaPrincipalKeyDigest(descriptor, keyed.key), keyed.value);\n'
        '  }\n'
        '}',
      ),
  );
}
