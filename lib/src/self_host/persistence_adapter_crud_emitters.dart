/// The CRUD surface of the persistent adapter emitters: the adapter and
/// state constructors plus the member emitters — the descriptor accessor, the
/// read/readAll queries, the upsert/patch mutation arms, the lifecycle
/// `dispose`/`notify` and the `descriptor` getter.
///
/// The serialized write arms live in
/// `persistence_adapter_mutation_emitters.dart` (with its
/// `persistence_adapter_write_emitters.dart` part), the query/stream members
/// and the decode pair in `persistence_adapter_stream_emitters.dart`, and
/// the atomic conditional write with the patch reconciliation in the
/// `persistence_adapter_cas_emitters.dart` part of
/// `persistence_adapter_emitters.dart`; this file holds the construction and
/// the remaining member emitters, so the adapter surface is one import.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_config.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';

/// The default bound `dispose` gives the in-flight mutation chain.
const String disposeTimeoutDefault = 'const Duration(seconds: 30)';

extension PersistenceAdapterCrudEmitters on PersistenceFactoryTarget {
  /// The constructor of an adapter: the store port and descriptor, plus the
  /// rows driver and the dispose bound on a mechanism-backed one.
  Constructor adapterConstructor(
    PersistenceMechanism mechanism,
    String coreVersion, {
    bool coreTarget = false,
  }) {
    final persistent = mechanism != PersistenceMechanism.inMemory;
    // Core target (zuraffa_core#604): the state fields are `late final` and
    // assigned in the body, so this constructor has no initializer list and
    // cannot fire `prefer_initializing_formals` under `--fatal-infos`. The
    // layer-3 target keeps the initializer list over plain `final` fields so
    // its emitted bytes stay pinned (review F2). The inline-initialised fields
    // (`_changes` / `_watches` / `_mutations` / `_barrier` / `_disposed`) keep
    // their field initialisers and are not listed either way.
    if (coreTarget) {
      return Constructor(
        (c) => c
          ..requiredParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'store'
                ..type = refer('ZfaStore', zuraffaCoreUrl),
            ),
            Parameter(
              (p) => p
                ..name = 'descriptor'
                ..type = refer(
                  'ZorphyEntityDescriptor<T>',
                  zorphyAnnotationUrl,
                ),
            ),
          ])
          ..optionalParameters.addAll([
            if (persistent)
              Parameter(
                (p) => p
                  ..name = 'rows'
                  ..named = true
                  ..required = true
                  ..type = refer('PersistentStoreRows', rowsImport),
              ),
            if (persistent)
              Parameter(
                (p) => p
                  ..name = 'disposeTimeout'
                  ..named = true
                  ..type = refer('Duration')
                  ..defaultTo = const Code(disposeTimeoutDefault),
              ),
          ])
          ..body = Code(
            '''
      _store = store;
      _descriptor = descriptor;
      ${persistent ? '_rows = rows;\n      _disposeTimeout = disposeTimeout;' : ''}''',
          ),
      );
    }
    return Constructor(
      (c) => c
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'store'
              ..type = refer('ZfaStore', zuraffaCoreUrl),
          ),
          Parameter(
            (p) => p
              ..name = 'descriptor'
              ..type = refer(
                'ZorphyEntityDescriptor<T>',
                zorphyUrlForKernel(coreVersion),
              ),
          ),
        ])
        ..optionalParameters.addAll([
          if (persistent)
            Parameter(
              (p) => p
                ..name = 'rows'
                ..named = true
                ..required = true
                ..type = refer('PersistentStoreRows', rowsImport),
            ),
          if (persistent)
            Parameter(
              (p) => p
                ..name = 'disposeTimeout'
                ..named = true
                ..type = refer('Duration')
                ..defaultTo = const Code(disposeTimeoutDefault),
            ),
        ])
        ..initializers.addAll([
          refer('_store').assign(refer('store')).code,
          refer('_descriptor').assign(refer('descriptor')).code,
          if (persistent) refer('_rows').assign(refer('rows')).code,
          if (persistent)
            refer('_disposeTimeout').assign(refer('disposeTimeout')).code,
        ]),
    );
  }

  /// The constructor of a durable wrapper: every parameter is a super formal
  /// forwarding to [persistentAdapterClass], so the wrapper declares nothing
  /// of its own and carries no forwarding initializer (issue #1281).
  Constructor wrapperConstructor() => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'store'
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..toSuper = true,
        ),
      ])
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'rows'
            ..named = true
            ..required = true
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'disposeTimeout'
            ..named = true
            ..toSuper = true
            ..defaultTo = const Code(disposeTimeoutDefault),
        ),
      ]),
  );

  /// The root constructor: a pure forwarding constructor. The adapter state
  /// and the helpers live in the private `_PersistentStoreState` base in the
  /// part, so the root declares no fields and forwards every argument with
  /// `toSuper` (zuraffa_codegen#2598 single-public-root shape). The super
  /// formals are deliberately untyped: a type on a super formal is redundant
  /// (the type comes from the superclass constructor) and fires the consumer's
  /// `type_init_formals` lint, which red the emitted zuara facade
  /// (zuraffa_codegen#1916).
  Constructor adapterDelegatingConstructor() => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'store'
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..toSuper = true,
        ),
      ])
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'rows'
            ..named = true
            ..required = true
            ..toSuper = true,
        ),
        Parameter(
          (p) => p
            ..name = 'disposeTimeout'
            ..named = true
            ..defaultTo = const Code(disposeTimeoutDefault)
            ..toSuper = true,
        ),
      ]),
  );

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
        'try {\n'
        '  return Result<T?, AppFailure>.ok(_store.read<T>(_descriptor, key));\n'
        '} on AppFailure catch (error) {\n'
        '  // The store port throws AppFailure(\'key.unsupported\') for a key it\n'
        '  // cannot address: answer a typed Result instead of letting the throw\n'
        '  // escape the Future<Result<T?, AppFailure>> this method promises.\n'
        '  return Result<T?, AppFailure>.err(error);\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<T?, AppFailure>.err(\n'
        '    AppFailure.storage(\n'
        '      message: \'read failed: \${AppFailure.from(error, stackTrace).message}\',\n'
        '      code: \'store.read.failed\',\n'
        '    ),\n'
        '  );\n'
        '}',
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
