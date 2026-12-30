part of 'persistence_adapter_mutation_emitters.dart';

extension PersistenceAdapterWriteEmitters on PersistenceFactory {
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
      '        try {\n'
      '          await _flush(value);\n'
      '        } on Object catch (error, stackTrace) {\n'
      '          // Reconcile the mirror to the durable rows BEFORE notifying, so watchers\n'
      '          // observe the reconciled mirror, then answer the failure (zuraffa_codegen#1912).\n'
      '          // Reconciliation reports its own outcome: emit the normal snapshot only\n'
      '          // when the mirror was actually restored, so a failed reconciliation\n'
      '          // never publishes the un-reconciled batch as committed.\n'
      '          if (await _reconcileMirrorToDurable()) {\n'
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

  /// Reconciles the in-memory mirror to the durable rows for this adapter's
  /// entity type: re-reads the driver's rows and re-mirrors them, so entries
  /// that already flushed stay and entries that did not revert. Best effort —
  /// the caller still answers the batch failure it saw (zuraffa_codegen#1912).
  Method reconcileMirrorToDurableMethod({bool coreTarget = false}) => Method(
    (m) => m
      ..name = '_reconcileMirrorToDurable'
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Reconciles the mirror to the durable rows for this entity type:\n'
        '/// re-reads the driver and re-mirrors them, keeping flushed entries\n'
        '/// and reverting un-flushed ones. Reports whether the mirror was\n'
        '/// restored. Every row is strict-decoded in a preflight BEFORE the\n'
        '/// mirror is touched: a decode failure is not an absent durable row,\n'
        '/// so the method answers false without mutating the mirror (the\n'
        '/// deletion loop must not drop a row that still exists). Any other\n'
        '/// failure also answers false, so the caller can suppress the normal\n'
        '/// snapshot notification instead of publishing a stale mirror\n'
        '/// (zuraffa_codegen#1912). Best effort — the caller still answers the\n'
        '/// batch failure it saw.',
      )
      ..body = Code(
        'try {\n'
        '  final durable = <T>[];\n'
        '  final durableKeys = <Object>{};\n'
        '  for (final raw in await _rows.rows(_descriptor.typeName)) {\n'
        '    final decoded = ${coreTarget ? '' : 'await '}_store.decode<T>(\n'
        '      _descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '    switch (decoded) {\n'
        '      case Ok(: final value):\n'
        '        durable.add(value);\n'
        '        durableKeys.add(_descriptor.zfaPrincipalKeyOf(value));\n'
        '      case Err():\n'
        '        // Preflight: a row that fails strict decode is not an absent\n'
        '        // durable row — stop before the mirror is mutated so the\n'
        '        // deletion loop cannot drop a row that still exists.\n'
        '        return false;\n'
        '    }\n'
        '  }\n'
        '  for (final stale in _store.readAll<T>(_descriptor)) {\n'
        '    final key = _descriptor.zfaPrincipalKeyOf(stale);\n'
        '    if (!durableKeys.contains(key)) {\n'
        '      _store.delete<T>(_descriptor, key);\n'
        '    }\n'
        '  }\n'
        '  for (final entity in durable) {\n'
        '    _store.upsert<T>(_descriptor, entity);\n'
        '  }\n'
        '  return true;\n'
        '} on Object catch (_) {\n'
        '  // Best effort: the caller still answers the batch failure it saw.\n'
        '  return false;\n'
        '}',
      ),
  );
}
