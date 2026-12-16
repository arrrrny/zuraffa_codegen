/// The adapter stream emitters: watch, notify, dispose, load, decode-all and persist (split out of `PersistenceFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';

extension PersistenceAdapterStreamEmitters on PersistenceFactory {
  /// so its snapshot is isolated: a throwing caller-supplied filter (or a
  /// failing store read) surfaces on the watcher's own stream via
  /// `addError`, never as the mutation's `Result.err` or an unhandled throw
  /// out of `patch` (review #429).
  Method watchMethod() => Method(
    (m) => m
      ..name = 'watch'
      ..docs.add(
        '/// Emits the matching entities on listen and again after every '
        'mutation — the reactive sibling of [query].',
      )
      ..returns = refer('Stream<List<T>>')
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'where'
            ..named = true
            ..type = refer('ZorphyFilter<T>?', zorphyAnnotationUrl),
        ),
      )
      ..body = Code(
        'final controller = StreamController<List<T>>();\n'
        'late final StreamSubscription<void> subscription;\n'
        'controller.onListen = () {\n'
        '  subscription = _changes.stream.listen(\n'
        '    (_) {\n'
        '      try {\n'
        '        controller.add(_snapshot(where));\n'
        '      } on Object catch (error, stackTrace) {\n'
        '        controller.addError(error, stackTrace);\n'
        '      }\n'
        '    },\n'
        '    onDone: () => controller.close(),\n'
        '  );\n'
        '  controller.add(_snapshot(where));\n'
        '};\n'
        'controller.onCancel = () => subscription.cancel();\n'
        'return controller.stream;',
      ),
  );

  /// The `watchQuery` arm of [emitAdapter] (kernel #345): the reactive query
  /// stream the kernel interface declares.
  ///
  /// It mirrors the kernel's own `InMemoryZfaStore.watchQuery`:
  ///
  ///  * the initial window is emitted on listen;
  ///  * a paused subscription buffers one pending flag, flushed once on resume,
  ///    never one list per change;
  ///  * [debounce] restarts a timer per change, so a burst emits once;
  ///  * a re-evaluation deep-equal to the last emission is dropped.
  ///
  /// The window is read from `ZfaStore.watchQuery`, so the watch subscribes to
  /// the query's index/type scopes and a mutation outside them never
  /// re-evaluates it. A disposed adapter (`_changes` closed) completes a new
  /// watchQuery at once, as the kernel's conformance suite requires.
  Method watchQueryMethod() => Method(
    (m) => m
      ..name = 'watchQuery'
      ..returns = refer('Stream<List<T>>')
      ..annotations.add(refer('override'))
      ..docs.add(
        '/// Emits [query]\'s window on listen and again whenever a mutation '
        'can change it.\n'
        '///\n'
        '/// A paused subscription coalesces to one pending re-evaluation, '
        '[debounce] folds a burst into one emission, and an unchanged window '
        'is not re-emitted.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = refer('ZfaQuery<T>', zuraffaCoreUrl),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'debounce'
            ..named = true
            ..type = refer('Duration')
            ..defaultTo = const Code('Duration.zero'),
        ),
      )
      ..body = Code(
        'late final StreamController<List<T>> controller;\n'
        'ZfaWatch<List<T>>? watch;\n'
        'void Function()? stop;\n'
        'Timer? timer;\n'
        'List<T>? last;\n'
        'var pending = false;\n'
        '\n'
        'bool sameAsLast(List<T> next) {\n'
        '  final previous = last;\n'
        '  if (previous == null || previous.length != next.length) {\n'
        '    return false;\n'
        '  }\n'
        '  for (var index = 0; index < next.length; index++) {\n'
        '    if (previous[index] != next[index]) return false;\n'
        '  }\n'
        '  return true;\n'
        '}\n'
        '\n'
        'void emit() {\n'
        '  timer?.cancel();\n'
        '  timer = null;\n'
        '  if (controller.isClosed) return;\n'
        '  if (controller.isPaused) {\n'
        '    pending = true;\n'
        '    return;\n'
        '  }\n'
        '  pending = false;\n'
        '  final next = watch!.value;\n'
        '  if (sameAsLast(next)) return;\n'
        '  last = next;\n'
        '  controller.add(next);\n'
        '}\n'
        '\n'
        'void schedule() {\n'
        '  if (debounce == Duration.zero) {\n'
        '    emit();\n'
        '    return;\n'
        '  }\n'
        '  timer?.cancel();\n'
        '  timer = Timer(debounce, emit);\n'
        '}\n'
        '\n'
        'void detach() {\n'
        '  timer?.cancel();\n'
        '  timer = null;\n'
        '  stop?.call();\n'
        '  stop = null;\n'
        '  watch?.dispose();\n'
        '  watch = null;\n'
        '}\n'
        '\n'
        'controller = StreamController<List<T>>(\n'
        '  onListen: () {\n'
        '    if (_changes.isClosed) {\n'
        '      unawaited(controller.close());\n'
        '      return;\n'
        '    }\n'
        '    watch = _store.watchQuery(query);\n'
        '    stop = _store.onChange(schedule);\n'
        '    _watches[controller] = detach;\n'
        '    emit();\n'
        '  },\n'
        '  onResume: () {\n'
        '    if (pending) emit();\n'
        '  },\n'
        '  onCancel: () {\n'
        '    _watches.remove(controller);\n'
        '    detach();\n'
        '  },\n'
        ');\n'
        'if (_changes.isClosed) {\n'
        '  unawaited(controller.close());\n'
        '} else {\n'
        '  _watches[controller] = null;\n'
        '}\n'
        'return controller.stream;',
      ),
  );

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
  /// (bounded) and releases the chain: an entry left behind would pin its
  /// future forever, and a mutation issued after this point is refused by
  /// [_serialized] instead of writing to a disposed adapter.
  Method disposeMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'dispose'
      ..docs.add(
        '/// Closes the mutation stream and completes every live watchQuery\n'
        '/// stream; a disposed adapter serves no watchers.',
      )
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        '${mechanism == PersistenceMechanism.inMemory ? '' : '_disposed = true;\n'}'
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
  static const String _settleChainBlock =
      'await Future.wait<void>(<Future<void>>[\n'
      '  _barrier,\n'
      '  ..._mutations.values,\n'
      ']).timeout(const Duration(seconds: 1), onTimeout: () => const <void>[]);\n'
      '_mutations.clear();\n';

  /// The real hydration path (issue #192): the rows the mechanism's driver
  /// persisted, decoded through the strict boundary by [decodeAllMethod],
  /// then written into the in-memory mirror so [query] / [watch] read the same
  /// truth the durable side holds.
  ///
  /// Without the mirror write the two read surfaces disagreed: `[query().all()]`
  /// reads the store through `ZfaStore.readAll`, which `load()` never filled,
  /// so a cold-started adapter answered `Ok([p1, p2])` from `load()` and `[]`
  /// from `query()` for the same two rows (review #193). The durable rows are
  /// the authority after a load: the mirror is replaced, not merged.
  Method loadMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'load'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', zuraffaCoreUrl)
      ..modifier = MethodModifier.async
      ..docs.add(switch (mechanism) {
        PersistenceMechanism.inMemory =>
          '/// Answers [readAll] for the in-memory mechanism: no backing driver '
              'persists rows, so there is nothing to hydrate or mirror.',
        _ =>
          '/// Hydrates every row the backing driver persisted for this entity '
              'type, each one decoded through the schema-migration and strict '
              'boundary seam, and mirrors the decoded rows into the store so '
              '[query] and [watch] agree with what was loaded.',
      })
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'try {\n'
              '  return await _serializedAll(() async {\n'
              '    final List<Map<String, Object?>> rows;\n'
              '    try {\n'
              '      rows = await _rows.rows(_descriptor.typeName);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      return Result<List<T>, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'load failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.load.failed\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    final decoded = await _decodeAll(rows);\n'
              '    if (decoded case Ok(: final value)) {\n'
              '      for (final stale in _store.readAll<T>(_descriptor)) {\n'
              '        _store.delete<T>(\n'
              '          _descriptor,\n'
              '          _descriptor.zfaPrincipalKeyOf(stale),\n'
              '        );\n'
              '      }\n'
              '      for (final entity in value) {\n'
              '        _store.upsert<T>(_descriptor, entity);\n'
              '      }\n'
              '      _notify();\n'
              '    }\n'
              '    return decoded;\n'
              '  });\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<List<T>, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'load failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.load.failed\',\n'
              '    ),\n'
              '  );\n'
              '}',
        PersistenceMechanism.inMemory => 'return readAll();',
      }),
  );

  /// The `_decodeAll` helper the persistent [load] bodies call — decodes every
  /// raw row through the strict boundary and returns the unmodifiable list.
  Method decodeAllMethod() => Method(
    (m) => m
      ..name = '_decodeAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', zuraffaCoreUrl)
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'rows'
            ..type = refer('List<Map<String, Object?>>'),
        ),
      )
      ..body = Code(
        'final decoded = <T>[];\n'
        'for (final raw in rows) {\n'
        '  final result = await _store.decode<T>('
        '_descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '  switch (result) {\n'
        '    case Ok(: final value):\n'
        '      decoded.add(value);\n'
        '    case Err(: final failure):\n'
        '      return Result<List<T>, AppFailure>.err(failure);\n'
        '  }\n'
        '}\n'
        'return Result<List<T>, AppFailure>.ok(\n'
        '  List<T>.unmodifiable(decoded),\n'
        ');',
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
  Method persistMethod(PersistenceMechanism mechanism) => Method(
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

  /// Emits `lib/src/persistence/persistent_rows.dart` (issue #192): the
  /// mechanism-neutral rows seam the three persistent adapters write through,
}
