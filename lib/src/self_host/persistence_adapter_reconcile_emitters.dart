part of 'persistence_adapter_mutation_emitters.dart';

extension PersistenceAdapterReconcileEmitters on PersistenceFactoryTarget {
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
        '  // Keyed by the canonical digest, not the raw key: a composite Map\n'
        '  // key compares by identity, so a re-read twin would never match and\n'
        '  // every composite row would be treated as phantom (#2219).\n'
        '  final durableKeys = <String>{};\n'
        '  for (final raw in await _rows.rows(typeName)) {\n'
        '    final decoded = ${coreTarget ? '' : 'await '}_store.decode<ZorphyEntityBase<Object?>>(\n'
        '      descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '    switch (decoded) {\n'
        '      case Ok(: final value):\n'
        '        durable.add(value);\n'
        '        durableKeys.add(zfaPrincipalKeyDigest(descriptor, descriptor.zfaPrincipalKeyOf(value)));\n'
        '      case Err():\n'
        '        // Preflight: a row that fails strict decode is not an absent\n'
        '        // durable row — stop before the mirror is mutated so the\n'
        '        // deletion loop cannot drop a row that still exists.\n'
        '        return false;\n'
        '    }\n'
        '  }\n'
        '  // Digest every mirror key before mutating: an unaddressable key throws\n'
        '  // here, before the deletion loop, so the bucket is left untouched and\n'
        '  // the method answers false.\n'
        '  final staleKeys = <String, Object>{};\n'
        '  for (final stale in _store.readAll<ZorphyEntityBase<Object?>>(descriptor)) {\n'
        '    final key = descriptor.zfaPrincipalKeyOf(stale);\n'
        '    staleKeys[zfaPrincipalKeyDigest(descriptor, key)] = key;\n'
        '  }\n'
        '  for (final entry in staleKeys.entries) {\n'
        '    if (!durableKeys.contains(entry.key)) {\n'
        '      _store.delete<ZorphyEntityBase<Object?>>(descriptor, entry.value);\n'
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
  /// ones. A row that will not strict-decode is rejected by the snapshot, not
  /// skipped: a rollback that cannot represent a row must fail the batch
  /// before it can erase it (issue #2704).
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
        '          // A row that will not strict-decode is not representable in\n'
        '          // the rollback snapshot; reject the batch instead of erasing\n'
        '          // it on restore (issue #2704).\n'
        '          throw AppFailure.storage(\n'
        '            message: \'cannot snapshot a row that fails strict decode\',\n'
        '            code: \'store.snapshot.undecodable\',\n'
        '          );\n'
        '      }\n'
        '    }\n'
        '    snapshot[typeName] = byKey;\n'
        '  }\n'
        '  return snapshot;',
      ),
  );

  /// Restores ONLY the rows [written] by the failed flush: a key the snapshot
  /// holds is put back to its captured raw row, a key the snapshot does not
  /// hold is erased. Keys the flush did not write — including another adapter's
  /// acknowledged row in a shared directory — are left untouched, so a failed
  /// flush cannot erase a concurrent writer's committed row (issue #2704).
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
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'written'
            ..type = refer('Map<String, Set<Object>>'),
        ),
      )
      ..docs.add(
        '/// Restores the rows [written] by the failed flush to their captured\n'
        '/// durable rows (issue #2704).',
      )
      ..body = Code(
        'for (final typeEntry in written.entries) {\n'
        '  final typeName = typeEntry.key;\n'
        '  final byKey = snapshot[typeName];\n'
        '  final descriptor = _store.registry.require(typeName);\n'
        '  for (final key in typeEntry.value) {\n'
        '    if (byKey != null && byKey.containsKey(key)) {\n'
        '      await _rows.put(typeName, zfaPrincipalKeyDigest(descriptor, key), byKey[key]!);\n'
        '    } else {\n'
        '      await _rows.erase(typeName, zfaPrincipalKeyDigest(descriptor, key));\n'
        '    }\n'
        '  }\n'
        '}',
      ),
  );
}
