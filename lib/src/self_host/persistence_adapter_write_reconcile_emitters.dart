part of 'persistence_adapter_mutation_emitters.dart';

/// The reconciliation surface of the adapter emitters: the flush, the
/// mirror-to-durable reconciliation (whole and per bucket), the pre-batch
/// durable snapshot, and its restore.
///
/// `_flush` writes every applied entry in staged order (a delete erases the
/// row the entry names); `_reconcileMirrorToDurable` / `_reconcileBucketToDurable`
/// re-read the durable rows and re-mirror them, reporting whether the mirror
/// was restored; `_snapshotTouchedDurable` captures the pre-batch durable rows
/// and `_restoreDurableSnapshot` puts them back when a flush fails mid-row.
/// All of them are best effort and answer false on an unexpected throw so the
/// caller still answers the batch failure it saw.

extension PersistenceAdapterWriteReconcileEmitters on PersistenceFactory {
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
