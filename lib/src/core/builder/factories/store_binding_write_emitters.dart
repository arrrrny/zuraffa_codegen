part of 'store_binding_factory.dart';

extension StoreBindingWriteEmitters on StoreBindingFactory {
  /// The `save` method: upsert, then (with `--sync`) the outbox delta.
  Method save(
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
    // The key computation can fail — a null principal-key component raises
    // `key.absent` — so it is wrapped: a bad key is an `Err`, never a throw
    // (the boundary the sibling contracts answer). Non-sync saves never
    // compute a key.
    final keyPrelude = sync
        ? 'final Object key;\n'
              'try {\n'
              '  key = $entityType.descriptor.zfaPrincipalKeyOf(entity);\n'
              '} on AppFailure catch (error, stackTrace) {\n'
              '  return Result<$entityType, AppFailure>.err(\n'
              '    AppFailure.from(error, stackTrace),\n'
              '  );\n'
              '}\n'
        : '';
    // The outbox is generic over the typed key. The descriptor answers the
    // principal key as `Object`: the scalar value for a single-key entity, but
    // the components Map for a composite one — which is not the record the
    // outbox is generic over, so casting it would throw a TypeError at runtime.
    // For a composite key build the typed record from the entity's components
    // here; the Map stays what the adapter addresses the row with.
    final enqueueKeyArg = key.composite
        ? '(${key.components.map((c) => '$c: entity.$c').join(', ')})'
        : 'key as ${key.type}';
    final enqueue = sync
        ? 'final outbox = this.outbox;\n'
              'if (outbox != null) {\n'
              '  try {\n'
              '    final patch = prior == null\n'
              '        ? $patchType.fromWire(value.toWire()).getOrThrow()\n'
              '        : $patchType.diff(prior, value);\n'
              '    if (patch.isNotEmpty) {\n'
              '      await outbox.enqueue(\n'
              '        $enqueueKeyArg,\n'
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
          'final abort = ctx.abortFailure;\n'
          'if (abort != null) return Result.err(abort);\n'
          '$keyPrelude'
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
  Method patch(
    String entityType, {
    required bool sync,
    EntityKey key = const EntityKey.scalar(),
    String? coreVersion,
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
    // The outbox is generic over the typed key. For a composite key the
    // descriptor answers the components Map, not the record the outbox is
    // generic over; build the record from the patched entity here. The adapter
    // above already addresses the row with the components Map (`storeKey`).
    final enqueueKeyDecl = key.composite
        ? '    final key = '
              '(${key.components.map((c) => '$c: (prior ?? value).$c').join(', ')});\n'
        : '    final key = '
              '$entityType.descriptor.zfaPrincipalKeyOf(prior ?? value) '
              'as ${key.type};\n';
    final enqueue = sync
        ? 'final outbox = this.outbox;\n'
              'if (outbox != null && delta.isNotEmpty) {\n'
              '  try {\n'
              '$enqueueKeyDecl'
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
              ..type = ZfaReferences.zorphyPatch(
                entityType,
                coreVersion: coreVersion,
              ),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          'final abort = ctx.abortFailure;\n'
          'if (abort != null) return Result.err(abort);\n'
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
  Method compareAndSet(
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
          'final abort = ctx.abortFailure;\n'
          'if (abort != null) return Result.err(abort);\n'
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

  /// The `delete` method: the adapter removes the row and reports the outcome.
  Method _delete(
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
          'final abort = ctx.abortFailure;\n'
          'if (abort != null) return Result.err(abort);\n'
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
}
