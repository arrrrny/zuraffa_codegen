part of 'persistence_adapter_mutation_emitters.dart';

/// The `batch` / `_flush` arms of the emitted adapter and the two batch
/// bodies they run — split out of `PersistenceAdapterWriteEmitters` when the
/// write emitters crossed the 500-line module ceiling (#2497).
extension PersistenceAdapterBatchEmitters on PersistenceFactory {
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
      "      message: 'batch failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.batch.failed',\n"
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
      "          message: 'batch failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "          code: 'store.batch.failed',\n"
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
      "              message: 'batch failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "              code: 'store.batch.failed',\n"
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
      "      message: 'batch failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.batch.failed',\n"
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
}
