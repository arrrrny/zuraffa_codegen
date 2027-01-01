part of 'persistence_adapter_stream_emitters.dart';

extension PersistenceAdapterStreamEmitters on PersistenceFactoryTarget {
  /// The `ZfaQuery` translation surface (issue #192): the adapter exposes the
  /// store's typed query, so a consumer translates its predicate through the
  /// same generated `<Entity>Fields` descriptors instead of hand-filtering.
  Method queryMethod(String coreVersion, {bool coreTarget = false}) => Method(
    (m) => m
      ..name = 'query'
      ..annotations.addAll(
        coreTarget ? [refer('override')] : const <Reference>[],
      )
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
            ..type = refer('ZorphyFilter<T>?', zorphyUrlForKernel(coreVersion)),
        ),
      )
      ..body = Block.of([
        declareFinal('base')
            .assign(
              refer('_store')
                  .property('query')
                  .call([refer('_descriptor')], {}, [refer('T')]),
            )
            .statement,
        refer('where')
            .equalTo(literalNull)
            .conditional(
              refer('base'),
              refer('base').property('where').call([refer('where')]),
            )
            .returned
            .statement,
      ]),
  );

  /// The current snapshot [watch] emits — the same translation [query] gives.
  Method snapshotMethod(String coreVersion) => Method(
    (m) => m
      ..name = '_snapshot'
      ..returns = refer('List<T>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'where'
            ..type = refer('ZorphyFilter<T>?', zorphyUrlForKernel(coreVersion)),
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
  /// so its snapshot is isolated: a throwing caller-supplied filter (or a
  /// failing store read) surfaces on the watcher's own stream via
  /// `addError`, never as the mutation's `Result.err` or an unhandled throw
  /// out of `patch` (review #429).
  Method watchMethod(String coreVersion, {bool coreTarget = false}) => Method(
    (m) => m
      ..name = 'watch'
      ..annotations.addAll(
        coreTarget ? [refer('override')] : const <Reference>[],
      )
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
            ..type = refer('ZorphyFilter<T>?', zorphyUrlForKernel(coreVersion)),
        ),
      )
      ..body = Code(
        'final controller = StreamController<List<T>>();\n'
        'StreamSubscription<void>? subscription;\n'
        'void detach() {\n'
        '  unawaited(subscription?.cancel());\n'
        '  _watches.remove(controller);\n'
        '}\n'
        'controller.onListen = () {\n'
        '  if (_disposed || _changes.isClosed) {\n'
        '    unawaited(controller.close());\n'
        '    return;\n'
        '  }\n'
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
        '  _watches[controller] = detach;\n'
        '  try {\n'
        '    controller.add(_snapshot(where));\n'
        '  } on Object catch (error, stackTrace) {\n'
        '    controller.addError(error, stackTrace);\n'
        '  }\n'
        '};\n'
        'controller.onCancel = () {\n'
        '  _watches.remove(controller);\n'
        '  unawaited(subscription?.cancel());\n'
        '};\n'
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
  /// re-evaluates it. A disposed adapter completes a new watchQuery at once,
  /// as the kernel's conformance suite requires.
  ///
  /// The controller joins [_watches] only from `onListen` (issue #1197): a
  /// stream obtained and never listened to is then garbage the moment the
  /// caller drops it, instead of an entry the registry retains until dispose.
  /// Every adapter checks `_disposed`, which is set before the first await of
  /// `dispose`, not only when `_changes` closes at its end (zuraffa#2540
  /// finding 5).
  Method watchQueryMethod(PersistenceMechanism mechanism) {
    const disposedCheck = '_disposed || _changes.isClosed';
    // A durable write suspends, so a burst of awaited mutations can outlast the
    // debounce window and the timer would fire between two writes, emitting an
    // intermediate window. A mechanism-backed adapter therefore defers the
    // debounced emission while a mutation is in flight; the chain's last notify
    // schedules the emission that sees the final window.
    final inFlightGuard = mechanism == PersistenceMechanism.inMemory
        ? ''
        : '  if (debounce > Duration.zero && _mutations.isNotEmpty) {\n'
              '    timer = Timer(debounce, emit);\n'
              '    return;\n'
              '  }\n';
    return Method(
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
          'void emitNow() {\n'
          '  pending = false;\n'
          '  final next = watch!.value;\n'
          '  if (sameAsLast(next)) return;\n'
          '  last = next;\n'
          '  controller.add(next);\n'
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
          '$inFlightGuard'
          '  emitNow();\n'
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
          '    if ($disposedCheck) {\n'
          '      unawaited(controller.close());\n'
          '      return;\n'
          '    }\n'
          '    watch = _store.watchQuery(query);\n'
          '    stop = _store.onChange(schedule);\n'
          '    _watches[controller] = detach;\n'
          '    emitNow();\n'
          '  },\n'
          '  onResume: () {\n'
          '    if (pending) emit();\n'
          '  },\n'
          '  onCancel: () {\n'
          '    _watches.remove(controller);\n'
          '    detach();\n'
          '  },\n'
          ');\n'
          'if ($disposedCheck) {\n'
          '  unawaited(controller.close());\n'
          '}\n'
          'return controller.stream;',
        ),
    );
  }
}
