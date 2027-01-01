/// The store-query and task-progress bridges of
/// [flutterBridgeLibrary], kept in a part of the same library so
/// every bridge shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

/// `ZfaStoreQueryBuilder<T>`: a live view over one store adapter.
///
/// Binds `ZfaStoreAdapter.watch` (issue #740): the subscription starts on
/// mount, follows the adapter/where pair when the widget updates, and is
/// cancelled on unmount. The builder receives an [AsyncSlice] so the loading,
/// ready and failed states are the same four slots `CleanView` renders.
Library _storeQueryBuilder() {
  const widget = 'ZfaStoreQueryBuilder';
  const state = '_ZfaStoreQueryBuilderState';
  final t = _typeParam(
    'T',
    bound: _zfa('ZorphyEntityBase', [refer('Object?')]),
  );
  final tRef = refer('T');
  final widgetType = _type(widget, [tRef]);
  final rows = _type('List', [tRef]);
  final slice = _zfa('AsyncSlice', [rows]);

  return _library(
    [_dartAsyncImport, _flutterImport, _flutterSchedulerImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [t],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Subscribes to [ZfaStoreAdapter.watch] for the lifetime of the',
          '/// widget (re-subscribing when [adapter] or [where] changes) and',
          '/// hands [builder] the [AsyncSlice] of matching entities.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('adapter'),
              _namedToThis('where', required: false),
              _namedToThis('builder'),
            ]);
          }),
        ],
        fields: [
          _field('adapter', _zfa('ZfaStoreAdapter', [tRef])),
          _field('where', _nullable(_zfa('ZorphyFilter', [tRef]))),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), slice]),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return $state<T>();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        types: [t],
        fields: [
          _field(
            '_subscription',
            _nullable(_type('StreamSubscription', [rows])),
            finalField: false,
          ),
          _field(
            '_slice',
            slice,
            assignment: Code('const AsyncSliceLoading()'),
            finalField: false,
          ),
          _field(
            '_generation',
            refer('int'),
            assignment: Code('0'),
            finalField: false,
          ),
        ],
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code('\nsuper.initState();\n_subscribe();\n'),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code(
              '\nsuper.didUpdateWidget(oldWidget);\nif (!identical(oldWidget.adapter, widget.adapter) ||\n    !_sameWhere(oldWidget.where, widget.where)) {\n  _subscribe();\n}\n',
            ),
          ),
          _method(
            '_sameWhere',
            returns: refer('bool'),
            required: [
              _param('a', _nullable(_zfa('ZorphyFilter', [tRef]))),
              _param('b', _nullable(_zfa('ZorphyFilter', [tRef]))),
            ],
            body: Code(
              '\nif (identical(a, b)) {\n  return true;\n}\nif (a == null || b == null) {\n  return false;\n}\nreturn _wireEquals(a.toWire(), b.toWire());\n',
            ),
          ),
          _method(
            '_wireEquals',
            returns: refer('bool'),
            required: [
              _param('a', _nullable(refer('Object'))),
              _param('b', _nullable(refer('Object'))),
            ],
            body: Code('''
if (identical(a, b)) {
  return true;
}
if (a is Map<Object?, Object?> && b is Map<Object?, Object?>) {
  if (a.length != b.length) {
    return false;
  }
  final op = a['op'];
  for (final key in a.keys) {
    if (!b.containsKey(key)) {
      return false;
    }
    // `value` is a filter's operand. `in` matches by MEMBERSHIP
    // (`ZorphyIn.matches` is `values.contains(...)`), so two equal-content
    // operand lists are equivalent predicates and compare structurally; every
    // other operator keeps operand identity, because `ZorphyFilter.matches`
    // compares the operand with `==` (identity for lists, maps and sets;
    // value equality for scalars) and deep-comparing it would call two
    // predicates equal that can match different rows.
    final equal = key == 'value'
        ? (op == 'in' ? _operandsEqual(a[key], b[key]) : a[key] == b[key])
        : _wireEquals(a[key], b[key]);
    if (!equal) {
      return false;
    }
  }
  return true;
}
if (a is List<Object?> && b is List<Object?>) {
  if (a.length != b.length) {
    return false;
  }
  for (var index = 0; index < a.length; index++) {
    if (!_wireEquals(a[index], b[index])) {
      return false;
    }
  }
  return true;
}
if (a is Set<Object?> && b is Set<Object?>) {
  if (a.length != b.length) {
    return false;
  }
  return a.every(b.contains);
}
return a == b;
'''),
          ),
          _method(
            '_operandsEqual',
            returns: refer('bool'),
            required: [
              _param('a', _nullable(refer('Object'))),
              _param('b', _nullable(refer('Object'))),
            ],
            body: Code(
              '\nif (a is List<Object?> && b is List<Object?>) {\n  if (a.length != b.length) {\n    return false;\n  }\n  for (var index = 0; index < a.length; index++) {\n    if (a[index] != b[index]) {\n      return false;\n    }\n  }\n  return true;\n}\nif (a is Set<Object?> && b is Set<Object?>) {\n  if (a.length != b.length) {\n    return false;\n  }\n  return a.every(b.contains);\n}\nreturn a == b;\n',
            ),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code(
              '\nunawaited(_subscription?.cancel());\n_subscription = null;\nsuper.dispose();\n',
            ),
          ),
          _method(
            '_setSlice',
            returns: refer('void'),
            required: [
              _param('update', _function(_type('void'), const [])),
              _param('generation', refer('int')),
            ],
            body: Code(
              'if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) { WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted && generation == _generation) { setState(update); } }); return; } setState(update);',
            ),
          ),
          _method(
            '_subscribe',
            returns: refer('void'),
            body: Code(
              '\nunawaited(_subscription?.cancel());\n'
              '_generation++;\n'
              'final generation = _generation;\n'
              '_slice = const AsyncSliceLoading();\n'
              '_subscription = widget.adapter.watch(where: widget.where).listen(\n'
              '  (entities) {\n'
              '    if (!mounted || generation != _generation) {\n'
              '      return;\n'
              '    }\n'
              '    _setSlice(() {\n'
              '      _slice = AsyncSlice.ready(data: entities, isRefreshing: false);\n'
              '    }, generation);\n'
              '  },\n'
              '  onError: (Object error, StackTrace stack) {\n'
              '    if (!mounted || generation != _generation) {\n'
              '      return;\n'
              '    }\n'
              '    _setSlice(() {\n'
              '      _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));\n'
              '    }, generation);\n'
              '  },\n'
              '  onDone: () {\n'
              '    if (!mounted || generation != _generation) {\n'
              '      return;\n'
              '    }\n'
              '    _setSlice(() {\n'
              '      if (_slice is! AsyncSliceLoading<List<T>>) {\n'
              '        return;\n'
              '      }\n'
              '      _slice = const AsyncSliceIdle();\n'
              '    }, generation);\n'
              '  },\n'
              ');\n',
            ),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.builder(context, _slice);'),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaTaskProgressBuilder`: polls incomplete durable tasks into a progress
/// view.
///
/// Binds `ZfaTaskStorage.listIncompleteTasks` (issue #740) on a timer, so a
/// progress panel follows the task store without a stream the kernel does not
/// expose. The timer is cancelled on unmount and restarted when the storage or
/// interval changes.
Library _taskProgressBuilder() {
  const widget = 'ZfaTaskProgressBuilder';
  const state = '_ZfaTaskProgressBuilderState';
  const progress = 'ZfaTaskProgress';
  final widgetType = _type(widget);
  final slice = _zfa('AsyncSlice', [_type(progress)]);

  return _library(
    [_dartAsyncImport, _flutterImport, _zuraffaImport],
    [
      _class(
        progress,
        modifier: ClassModifier.final$,
        docs: [
          '/// The derived progress of the durable tasks still in flight.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.add(_namedToThis('records'));
            c.optionalParameters.add(_namedToThis('nowMillis'));
          }),
        ],
        fields: [
          _field('records', _type('List', [_zfa('ZfaTaskRecord')])),
          _field('nowMillis', refer('int')),
        ],
        methods: [
          _getter('total', refer('int'), Code('return records.length;')),
          _getter(
            'running',
            refer('int'),
            Code(
              'return records.where((record) => '
              'record.status == ZfaTaskStatus.running).length;',
            ),
          ),
          _getter(
            'waiting',
            refer('int'),
            Code(
              'return records.where((record) => '
              'record.status == ZfaTaskStatus.waiting).length;',
            ),
          ),
          _getter(
            'due',
            refer('int'),
            Code(
              'return records.where((record) => '
              'record.status == ZfaTaskStatus.waiting && '
              'record.nextAttemptAtMillis != null && '
              'record.nextAttemptAtMillis! <= nowMillis).length;',
            ),
          ),
          _getter(
            'fraction',
            refer('double'),
            Code('return total == 0 ? 0 : (total - waiting) / total;'),
          ),
        ],
      ),
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Polls [storage] every [interval] and hands [builder] the',
          '/// [AsyncSlice] of the derived [$progress].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('storage'),
              _namedToThis('builder'),
              _namedDefault('interval', Code('const Duration(seconds: 2)')),
              _namedDefault('clock', Code('const ZfaSystemClock()')),
            ]);
          }),
        ],
        fields: [
          _field('storage', _zfa('ZfaTaskStorage')),
          _field('interval', _type('Duration')),
          _field('clock', _zfa('ZfaClock')),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), slice]),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        fields: [
          _field('_timer', _nullable(_type('Timer')), finalField: false),
          _field(
            '_refreshingGeneration',
            _nullable(refer('int')),
            finalField: false,
          ),
          _field(
            '_queuedGeneration',
            _nullable(refer('int')),
            finalField: false,
          ),
          _field(
            '_generation',
            refer('int'),
            assignment: Code('0'),
            finalField: false,
          ),
          _field(
            '_slice',
            slice,
            assignment: Code('const AsyncSliceLoading()'),
            finalField: false,
          ),
        ],
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code('''
super.initState();
if (widget.interval <= Duration.zero) { throw ArgumentError.value(widget.interval, 'interval', 'must be greater than zero'); }
unawaited(_refresh());
_timer = Timer.periodic(widget.interval, (_) => unawaited(_refresh()));
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (widget.interval <= Duration.zero) { throw ArgumentError.value(widget.interval, 'interval', 'must be greater than zero'); }
if (identical(oldWidget.storage, widget.storage) &&
    identical(oldWidget.clock, widget.clock) &&
    oldWidget.interval == widget.interval) {
  return;
}
_generation++;
_timer?.cancel();
_timer = Timer.periodic(widget.interval, (_) => unawaited(_refresh()));
unawaited(_refresh());
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code(
              '\n_timer?.cancel();\n_timer = null;\n_generation++;\nsuper.dispose();\n',
            ),
          ),
          _method(
            '_refresh',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code(
              '\nfinal generation = _generation;\nif (_refreshingGeneration == generation) {\n  _queuedGeneration = generation;\n  return;\n}\n_refreshingGeneration = generation;\n_queuedGeneration = null;\ntry {\n  final records = await widget.storage.listIncompleteTasks();\n  if (!mounted || generation != _generation) {\n    return;\n  }\n  final current = _slice;\n  if (current is AsyncSliceReady<ZfaTaskProgress> &&\n      _sameRecords(current.data.records, records) &&\n      current.data.nowMillis == widget.clock.nowMillis) {\n    return;\n  }\n  setState(() {\n    _slice = AsyncSlice.ready(\n      data: $progress(\n        records: records,\n        nowMillis: widget.clock.nowMillis,\n      ),\n      isRefreshing: false,\n    );\n  });\n} on Object catch (error, stack) {\n  if (!mounted || generation != _generation) {\n    return;\n  }\n  setState(() {\n    _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));\n  });\n} finally {\n  if (_refreshingGeneration == generation) {\n    _refreshingGeneration = null;\n    if (_queuedGeneration == generation && mounted) {\n      _queuedGeneration = null;\n      unawaited(_refresh());\n    }\n  }\n}\n',
            ),
          ),
          _method(
            '_sameRecords',
            returns: refer('bool'),
            types: [refer('T')],
            required: [
              _param('a', _type('List', [refer('T')])),
              _param('b', _type('List', [refer('T')])),
            ],
            body: Code(
              '\nif (identical(a, b)) {\n  return true;\n}\nif (a.length != b.length) {\n  return false;\n}\nfor (var index = 0; index < a.length; index++) {\n  if (a[index] != b[index]) {\n    return false;\n  }\n}\nreturn true;\n',
            ),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.builder(context, _slice);'),
          ),
        ],
      ),
    ],
  );
}
