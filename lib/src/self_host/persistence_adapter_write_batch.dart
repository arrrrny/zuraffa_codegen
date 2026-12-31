part of 'persistence_adapter_mutation_emitters.dart';

/// The batch, flush, reconciliation, snapshot and restore arms of the
/// persistence adapter write emitters: the bulk `batch` commit with its
/// durable flush and rollback, the flush, the mirror reconciliation,
/// and the pre-batch snapshot/restore (zuraffa_codegen#2279, #1912).
extension PersistenceAdapterWriteBatchEmitters on PersistenceFactory {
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
        '  if (entry.kind == ZfaStoreMutationKind.delete) {\n'
        '    await _rows.erase(entry.typeName, entry.key);\n'
        '    continue;\n'
        '  }\n'
        '  final entity = entry.entity;\n'
        '  if (entity == null) continue;\n'
        '  await _rows.put(\n'
        '    entry.typeName,\n'
        '    entry.key,\n'
        '    _store.registry.require(entry.typeName).toWire(entity),\n'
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
        '    if (!byKey.containsKey(key)) await _rows.erase(typeName, key);\n'
        '  }\n'
        '  for (final keyed in byKey.entries) {\n'
        '    await _rows.put(typeName, keyed.key, keyed.value);\n'
        '  }\n'
        '}',
      ),
  );
}
