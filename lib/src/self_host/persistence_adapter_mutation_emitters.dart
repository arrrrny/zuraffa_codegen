/// The adapter mutation emitters: delete, batch, flush, query and snapshot (split out of `PersistenceFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';

extension PersistenceAdapterMutationEmitters on PersistenceFactory {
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
              '  await _rows.erase(_descriptor.typeName, key);\n'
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
  /// reports ([flushMethod]), which is why the answer is the commit's own
  /// report and not a second read of the store.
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
        '${mechanism == PersistenceMechanism.inMemory ? '' : _flushBatchBlock}'
        '    _notify();\n'
        '    return Result<ZfaStoreMutation, AppFailure>.ok(value);\n'
        '}',
      ),
  );

  /// The durable-write half of `batch`: the entries the commit reports, written
  /// through the rows driver in the order the batch applied them.
  ///
  /// Kept as a named seam so the emitted `Ok` arm wraps the write once, in the
  /// same `try`/`catch` shape `upsert` and `patch` use.
  static const String _flushBatchBlock =
      '    try {\n'
      '      await _flush(value);\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<ZfaStoreMutation, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: \'batch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
      '          code: \'store.batch.failed\',\n'
      '        ),\n'
      '      );\n'
      '    }\n';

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

  /// The `ZfaQuery` translation surface (issue #192): the adapter exposes the
  /// store's typed query, so a consumer translates its predicate through the
  /// same generated `<Entity>Fields` descriptors instead of hand-filtering.
  Method queryMethod() => Method(
    (m) => m
      ..name = 'query'
      ..docs.add(
        '/// A typed query over this adapter\'s entity type. The optional [where] '
        'predicate is translated into the store\'s `ZfaQuery`, so filtering and '
        'ordering run through the generated field descriptors.',
      )
      ..returns = refer('ZfaQuery<T>', zuraffaCoreUrl)
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'where'
            ..named = true
            ..type = refer('ZorphyFilter<T>?', zorphyAnnotationUrl),
        ),
      )
      ..body = Code(
        'final base = _store.query<T>(_descriptor);\n'
        'return where == null ? base : base.where(where);',
      ),
  );

  /// The current snapshot [watch] emits — the same translation [query] gives.
  Method snapshotMethod() => Method(
    (m) => m
      ..name = '_snapshot'
      ..returns = refer('List<T>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'where'
            ..type = refer('ZorphyFilter<T>?', zorphyAnnotationUrl),
        ),
      )
      ..body = Code('return query(where: where).all();'),
  );

  /// The reactive `watch` surface (issue #192): the current snapshot on listen,
  /// then a fresh one after every mutation this adapter performs.
  ///
  /// The snapshot is emitted from [StreamController.onListen] of a per-listen
  /// controller, never from an `async*` body: an `async*` body suspends at its
  /// `yield` with no subscriber on [_changes], and a broadcast controller
  /// discards an `add()` nobody is listening for — so a mutation landing
  /// between the first snapshot and the subscription was silently dropped
  /// (review #193). `onListen` runs before the consumer receives anything, so
  /// no mutation can fall in that gap.
  ///
  /// [_changes] is a *synchronous* broadcast controller: the snapshot is taken
  /// when the mutation notifies, not when the async delivery runs later. With
  /// async delivery an `upsert` followed by a `delete` before the event loop
  /// drained re-read the post-delete store for both events, so the watcher
  /// never saw the upserted entity (issue #401, kernel conformance suite).
  ///
  /// The synchronous notify means a listener runs inside the mutation call,
}
