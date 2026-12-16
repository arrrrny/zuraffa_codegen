/// The adapter mutation emitters: the serialized write chain — `upsert`,
/// `patch`, the rows write with its store-key preflight, the per-key and bulk
/// chains those ride, and the `delete` / `batch` / `flush` arms (split out of
/// `PersistenceFactory`).
///
/// The adapter class and its read surface stay in
/// `persistence_adapter_emitters.dart`. Every durable write here is ordered
/// through [_serialized] or [_serializedAll]; `_flush` is the one member that
/// does not ride a chain of its own, because a `batch` runs it inside that
/// section.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';

extension PersistenceAdapterMutationEmitters on PersistenceFactory {
  Method upsertWriteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'upsert'
      ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'entity'
            ..type = refer('T'),
        ),
      )
      ..body = Code(
        'try {\n'
        '${mechanism == PersistenceMechanism.inMemory ? _inMemoryUpsertBlock : _persistentUpsertBlock}'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<T, AppFailure>.err(\n'
        '    AppFailure.storage(\n'
        '      message: \'upsert failed: \${AppFailure.from(error, stackTrace).message}\',\n'
        '      code: \'store.upsert.unsupported\',\n'
        '    ),\n'
        '  );\n'
        '}',
      ),
  );

  /// The `upsert` write of the in-memory adapter: no durable write to order
  /// against, so the store mutation is the whole body.
  static const String _inMemoryUpsertBlock =
      '  _store.upsert<T>(_descriptor, entity);\n'
      '  _notify();\n'
      '  return Result<T, AppFailure>.ok(entity);\n';

  /// The `upsert` write of a mechanism-backed adapter: persist first, then
  /// publish, with the whole section serialized per principal key so a newer
  /// mutation of the same key cannot land between the two.
  static const String _persistentUpsertBlock =
      '  return await _serialized(\n'
      '    _descriptor.zfaPrincipalKeyOf(entity),\n'
      '    () async {\n'
      '      await _persist(entity);\n'
      '      _store.upsert<T>(_descriptor, entity);\n'
      '      _notify();\n'
      '      return Result<T, AppFailure>.ok(entity);\n'
      '    },\n'
      '  );\n';

  /// The `patch` arm of [emitAdapter].
  ///
  /// A mechanism-backed adapter never publishes a patch before its durable
  /// write succeeds: the patched entity is computed from the pre-image, the
  /// row is persisted, and only then does the store apply the patch and
  /// notify. A refused durable write therefore leaves the in-memory value
  /// exactly as a newer successful mutation left it, with no stale pre-image
  /// to restore over it. The read-persist-publish section is serialized per
  /// principal key ([serializedMethod]), so a concurrent mutation of the
  /// same key cannot land in the middle of it.
  ///
  /// Every arm answers a typed `Result`, never an unhandled throw out of a
  /// method declared `Future<Result<T, AppFailure>>`.
  Method patchWriteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'patch'
      ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'patch'
            ..type = refer('ZorphyPatch<T>', zorphyAnnotationUrl),
        ),
      ])
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.inMemory =>
          'final T? next;\n'
              'try {\n'
              '  next = _store.patch<T>(_descriptor, key, patch);\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<T, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.patch.invalid\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'if (next == null) {\n'
              '  return Result<T, AppFailure>.err(\n'
              '    AppFailure.notFound(\n'
              '      message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
              '      code: \'store.missing\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              '_notify();\n'
              'return Result<T, AppFailure>.ok(next);',
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'try {\n'
              '  return await _serialized(key, () async {\n'
              '    final T? previous = _store.read<T>(_descriptor, key);\n'
              '    if (previous == null) {\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.notFound(\n'
              '          message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
              '          code: \'store.missing\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    final T next;\n'
              '    try {\n'
              '      next = _descriptor.applyPatch(previous, patch);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.patch.invalid\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    try {\n'
              '      await _persist(next);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      // Nothing was published: the store still holds whatever the\n'
              '      // last successful mutation left, so there is no pre-image to\n'
              '      // restore over a newer write.\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.patch.failed\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    final T? published;\n'
              '    try {\n'
              '      published = _store.patch<T>(_descriptor, key, patch);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      // The durable row is already committed: reconcile it to the\n'
              '      // mirror instead of leaving disk ahead of RAM.\n'
              '      await _reconcilePatch(key, next);\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.patch.invalid\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    if (published == null) {\n'
              '      // The mirror no longer holds the entity: drop the row this\n'
              '      // patch just wrote rather than leave an entity on disk that\n'
              '      // the mirror lost.\n'
              '      await _reconcilePatch(key, next);\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.notFound(\n'
              '          message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
              '          code: \'store.missing\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    if (published != next) {\n'
              '      // The mirror moved under the durable write (a bulk mutation\n'
              '      // landed): make the row agree with what was published, never\n'
              '      // report [next] as a success.\n'
              '      await _persist(published);\n'
              '    }\n'
              '    _notify();\n'
              '    return Result<T, AppFailure>.ok(published);\n'
              '  });\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<T, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.patch.invalid\',\n'
              '    ),\n'
              '  );\n'
              '}',
      }),
  );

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
        '  throw AppFailure.storage(\n'
        '    message: \'the adapter is disposed --> fix: open a new store '
        'instead of reusing a disposed one\',\n'
        '    code: \'store.disposed\',\n'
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
        '    _mutations.remove(identity);\n'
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
        '  throw AppFailure.storage(\n'
        '    message: \'the adapter is disposed --> fix: open a new store '
        'instead of reusing a disposed one\',\n'
        '    code: \'store.disposed\',\n'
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
              '// The store buckets by this digest and refuses a key kind it has\n'
              '// no canonical form for, so refuse it before the row is written:\n'
              '// a persisted row under such a key can never be read back.\n'
              'zfaPrincipalKeyDigest(_descriptor, key);\n'
              'await _rows.put(\n'
              '  _descriptor.typeName,\n'
              '  key,\n'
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
              '    await _rows.erase(_descriptor.typeName, key);\n'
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
}
