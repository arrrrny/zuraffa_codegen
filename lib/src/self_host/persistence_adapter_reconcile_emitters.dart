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
        '    if (!await _reconcileBucketToDurable(typeName)) {\n'
        '      return false;\n'
        '    }\n'
        '  }\n'
        '  return true;\n'
        '} on Object catch (_) {\n'
        '  // Best effort: the caller still answers the batch failure it saw.\n'
        '  return false;\n'
        '}',
      ),
  );

  /// Reconciles the mirror to the pre-batch SNAPSHOT for every bucket in
  /// [typeNames], re-reading the snapshot and re-mirroring it. Unlike
  /// [_reconcileMirrorToDurable] this targets the snapshot, not the live
  /// durable, so it is safe to run when the durable restore FAILED: the
  /// unrestored durable still holds the flushed prefix, and reconciling the
  /// mirror to it would re-promote the rejected batch (#2713). Reconciling
  /// to the snapshot instead always leaves the mirror at the pre-batch state
  /// and never re-promotes it (zuraffa_codegen#2756 finding 9). Best effort.
  Method reconcileMirrorToSnapshotMethod({bool coreTarget = false}) => Method(
    (m) => m
      ..name = '_reconcileMirrorToSnapshot'
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'snapshot'
            ..type = refer('Map<String, Map<Object, Map<String, Object?>>>'),
        ),
        Parameter(
          (p) => p
            ..name = 'typeNames'
            ..type = refer('Set<String>'),
        ),
      ])
      ..body = Code(
        'try {\n'
        '  for (final typeName in typeNames) {\n'
        '    if (!await _reconcileBucketToSnapshot(\n'
        '      typeName,\n'
        '      snapshot[typeName] ?? const <Object, Map<String, Object?>>{},\n'
        '    )) {\n'
        '      return false;\n'
        '    }\n'
        '  }\n'
        '  return true;\n'
        '} on Object catch (_) {\n'
        '  // Best effort: the caller still answers the batch failure it saw.\n'
        '  return false;\n'
        '}',
      ),
  );

  /// Reconciles ONE bucket [typeName] to its snapshot rows: strict-decodes
  /// every snapshot row in a preflight BEFORE the mirror is touched, deletes
  /// mirror rows with no snapshot counterpart and re-upserts the snapshot
  /// ones. Best effort.
  Method reconcileBucketToSnapshotMethod({bool coreTarget = false}) => Method(
    (m) => m
      ..name = '_reconcileBucketToSnapshot'
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'typeName'
            ..type = refer('String'),
        ),
        Parameter(
          (p) => p
            ..name = 'snapshotBucket'
            ..type = refer('Map<Object, Map<String, Object?>>'),
        ),
      ])
      ..body = Code(
        'try {\n'
        '  final descriptor = _store.registry.require(typeName);\n'
        '  final snapshotDigests = <String>{};\n'
        '  final snapshotEntities = <String, ZorphyEntityBase<Object?>>{};\n'
        '  for (final entry in snapshotBucket.entries) {\n'
        '    final digest = zfaPrincipalKeyDigest(descriptor, entry.key);\n'
        '    snapshotDigests.add(digest);\n'
        '    final decoded = ${coreTarget ? '' : 'await '}_store.decode<ZorphyEntityBase<Object?>>(\n'
        '      descriptor, entry.value, mode: ZorphyWireMode.strict);\n'
        '    switch (decoded) {\n'
        '      case Ok(: final value):\n'
        '        snapshotEntities[digest] = value;\n'
        '      case Err():\n'
        '        // Preflight: a snapshot row that fails strict decode is not an\n'
        '        // absent mirror row — stop before the mirror is mutated.\n'
        '        return false;\n'
        '    }\n'
        '  }\n'
        '  final staleKeys = <String, Object>{};\n'
        '  for (final stale in _store.readAll<ZorphyEntityBase<Object?>>(descriptor)) {\n'
        '    final key = descriptor.zfaPrincipalKeyOf(stale);\n'
        '    staleKeys[zfaPrincipalKeyDigest(descriptor, key)] = key;\n'
        '  }\n'
        '  for (final entry in staleKeys.entries) {\n'
        '    if (!snapshotDigests.contains(entry.key)) {\n'
        '      _store.delete<ZorphyEntityBase<Object?>>(descriptor, entry.value);\n'
        '    }\n'
        '  }\n'
        '  for (final entity in snapshotEntities.values) {\n'
        '    _store.upsert<ZorphyEntityBase<Object?>>(descriptor, entity);\n'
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
  /// state (zuraffa_codegen#2279). Best effort; reports whether the restore
  /// fully succeeded so the caller gates the mirror reconcile on the restore
  /// result (zuraffa_codegen#2713): a failed restore is not reconciled.
  Method restoreDurableSnapshotMethod() => Method(
    (m) => m
      ..name = '_restoreDurableSnapshot'
      ..returns = refer('Future<bool>')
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
        '/// undoing the partial writes of a failed flush (zuraffa_codegen#2279).\n'
        '/// Reports whether the restore fully succeeded so the caller can gate the\n'
        '/// mirror reconcile on it (zuraffa_codegen#2713): a failed restore is not\n'
        '/// reconciled or published. Best effort — it answers false instead of\n'
        '/// rethrowing.',
      )
      ..body = Code(
        'try {\n'
        '  for (final entry in snapshot.entries) {\n'
        '    final typeName = entry.key;\n'
        '    final byKey = entry.value;\n'
        '    final descriptor = _store.registry.require(typeName);\n'
        '    final currentKeys = <Object>{};\n'
        '    for (final raw in await _rows.rows(typeName)) {\n'
        '      final decoded = await _store.decode<ZorphyEntityBase<Object?>>(\n'
        '        descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '      if (decoded case Ok(: final value)) {\n'
        '        currentKeys.add(descriptor.zfaPrincipalKeyOf(value));\n'
        '      }\n'
        '    }\n'
        '    // Membership by the canonical digest (issue #2219): a composite Map\n'
        '    // key compares by identity, so the snapshot is matched by digest, not\n'
        '    // raw key. Rows are stored under the canonical principal-key text (#2714).\n'
        '    final snapshotDigests = <String>{};\n'
        '    for (final key in byKey.keys) {\n'
        '      snapshotDigests.add(zfaPrincipalKeyDigest(descriptor, key));\n'
        '    }\n'
        '    for (final key in currentKeys) {\n'
        '      if (!snapshotDigests.contains(zfaPrincipalKeyDigest(descriptor, key))) {\n'
        '        await _rows.erase(\n'
        '          typeName,\n'
        '          zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor, key)),\n'
        '        );\n'
        '      }\n'
        '    }\n'
        '    for (final keyed in byKey.entries) {\n'
        '      await _rows.put(\n'
        '        typeName,\n'
        '        zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor, keyed.key)),\n'
        '        keyed.value,\n'
        '      );\n'
        '    }\n'
        '  }\n'
        '  return true;\n'
        '} on Object catch (_) {\n'
        '  // Best effort: report the restore as unsuccessful so the caller does not\n'
        '  // reconcile or publish from a durable that is not fully restored (#2713).\n'
        '  return false;\n'
        '}',
      ),
  );
}
