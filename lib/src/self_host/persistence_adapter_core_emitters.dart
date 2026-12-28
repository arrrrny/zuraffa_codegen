part of 'persistence_adapter_emitters.dart';

// The adapter's core member emitters: the dispose chain-release, the
// watch notify, the descriptor/read/readAll accessors, and the upsert/patch
// arms (split out of persistence_adapter_emitters.dart so neither file
// crosses the 500-line module ceiling). The split-adapter root/part library
// builders stay in the main file. Parts share the main library's imports.

extension PersistenceAdapterCoreEmitters on PersistenceFactory {
  /// The one method a container needs to release an adapter's mutation stream
  /// (review #193): without it a scoped adapter keeps the feeding half of every
  /// watcher it ever served reachable for as long as the adapter lives.
  ///
  /// Every live `watchQuery` controller is completed too, and its store
  /// listener released (closing a controller does not invoke `onCancel`): a
  /// listener awaiting the next window would otherwise wait forever on an
  /// adapter that is gone. A paused subscription defers its done event, so the
  /// closes are bounded instead of awaited one by one.
  ///
  /// A mechanism-backed adapter then settles the mutations already in flight
  /// and releases the chain: a mutation issued after this point is refused by
  /// [_serialized] instead of writing to a disposed adapter.
  ///
  /// The settle is bounded by the adapter's `disposeTimeout` (issue #1197).
  /// When the chain does not drain within it, the pending futures are kept
  /// instead of discarded: they are the only references to writes still
  /// running, so clearing them would leave a `_persist()` nobody can await
  /// again. The incomplete drain is reported as a [TimeoutException], and a
  /// later [dispose] call awaits the same futures.
  Method disposeMethod(
    PersistenceMechanism mechanism, {
    bool coreTarget = false,
  }) => Method(
    (m) => m
      ..name = 'dispose'
      ..annotations.addAll(
        coreTarget ? [refer('override')] : const <Reference>[],
      )
      ..docs.add(
        [
          '/// Closes the mutation stream and completes every live watchQuery',
          '/// stream; a disposed adapter serves no watchers.',
          if (mechanism != PersistenceMechanism.inMemory) ...[
            '///',
            '/// A mechanism-backed adapter drains its in-flight mutations for',
            '/// `disposeTimeout` (30 seconds by default). When the chain does',
            '/// not drain in time, `dispose` throws a [TimeoutException] and',
            '/// keeps the pending futures, so a later `dispose()` awaits them',
            '/// again.',
          ],
        ].join('\n'),
      )
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        '_disposed = true;\n'
        'final watches = <StreamController<List<T>>>[..._watches.keys];\n'
        'for (final controller in watches) {\n'
        '  _watches.remove(controller)?.call();\n'
        '}\n'
        'await Future.wait<void>(<Future<void>>[\n'
        '  for (final controller in watches) controller.close(),\n'
        ']).timeout(const Duration(seconds: 1), onTimeout: () => const <void>[]);\n'
        '${mechanism == PersistenceMechanism.inMemory ? '' : _settleChainBlock}'
        'await _changes.close();',
      ),
  );

  /// The chain release `dispose` runs on a mechanism-backed adapter.
  ///
  /// A drained chain is released; an undrained one stays in `_mutations` and
  /// is reported, never silently discarded (issue #1197).
  static const String _settleChainBlock =
      'final pending = <Future<void>>[_barrier, ..._mutations.values];\n'
      'try {\n'
      '  await Future.wait<void>(pending).timeout(_disposeTimeout);\n'
      '} on TimeoutException {\n'
      '  // Kept, never cleared: these futures are the only references to\n'
      '  // writes still running, so a later dispose() can await them again.\n'
      '  await _changes.close();\n'
      '  throw TimeoutException(\n'
      '    \'dispose timed out after \$_disposeTimeout with '
      '\${_mutations.length} mutation(s) still running; they stay tracked '
      'for a later dispose()\',\n'
      '    _disposeTimeout,\n'
      '  );\n'
      '}\n'
      '_mutations.clear();\n';

  /// Notifies every [watch] listener that the adapter mutated the store.
  ///
  /// A disposed adapter has nothing to notify — [dispose] closed the stream —
  /// so a late mutation is a no-op instead of a `StateError` (review #193).
  Method notifyMethod() => Method(
    (m) => m
      ..name = '_notify'
      ..returns = refer('void')
      ..body = Code(
        'if (_changes.isClosed) return;\n'
        '_changes.add(null);',
      ),
  );

  Method descriptorGetter(String coreVersion) => Method(
    (m) => m
      ..name = 'descriptor'
      ..type = MethodType.getter
      ..returns = refer(
        'ZorphyEntityDescriptor<T>',
        zorphyUrlForKernel(coreVersion),
      )
      ..annotations.add(refer('override'))
      ..body = Code('return _descriptor;'),
  );

  Method readMethod() => Method(
    (m) => m
      ..name = 'read'
      ..returns = refer('Future<Result<T?, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
      )
      ..body = Code(
        'return Result<T?, AppFailure>.ok(_store.read<T>(_descriptor, key));',
      ),
  );

  Method readAllMethod() => Method(
    (m) => m
      ..name = 'readAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..body = refer('Result<List<T>, AppFailure>')
          .property('ok')
          .call([
            refer('List<T>').property('unmodifiable').call([
              refer('_store')
                  .property('readAll')
                  .call([refer('_descriptor')], {}, [refer('T')]),
            ]),
          ])
          .returned
          .statement,
  );

  /// The `upsert` arm of [emitAdapter].
  ///
  /// The write itself is
  /// [PersistenceAdapterMutationEmitters.upsertWriteMethod], beside the
  /// per-key chain it rides.
  Method upsertMethod(PersistenceMechanism mechanism) =>
      upsertWriteMethod(mechanism);

  /// The `patch` arm of [emitAdapter].
  ///
  /// The write itself is
  /// [PersistenceAdapterMutationEmitters.patchWriteMethod], beside the
  /// per-key chain it rides.
  Method patchMethod(PersistenceMechanism mechanism, String coreVersion) =>
      patchWriteMethod(mechanism, coreVersion);
}
