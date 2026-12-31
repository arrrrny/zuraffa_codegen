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
        ],
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code('''
super.initState();
_subscribe();
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (!identical(oldWidget.adapter, widget.adapter) ||
    !_sameWhere(oldWidget.where, widget.where)) {
  _subscribe();
}
'''),
          ),
          _method(
            '_sameWhere',
            returns: refer('bool'),
            required: [
              _param('a', _nullable(_zfa('ZorphyFilter', [tRef]))),
              _param('b', _nullable(_zfa('ZorphyFilter', [tRef]))),
            ],
            body: Code('''
if (identical(a, b)) {
  return true;
}
if (a == null || b == null) {
  return false;
}
return _wireEquals(a.toWire(), b.toWire());
'''),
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
            body: Code('''
if (a is List<Object?> && b is List<Object?>) {
  if (a.length != b.length) {
    return false;
  }
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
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
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
unawaited(_subscription?.cancel());
_subscription = null;
super.dispose();
'''),
          ),
          _method(
            '_setSlice',
            returns: refer('void'),
            required: [_param('update', _function(_type('void'), const []))],
            body: Code(
              'if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) { WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) { setState(update); } }); return; } setState(update);',
            ),
          ),
          _method(
            '_subscribe',
            returns: refer('void'),
            body: Code('''
unawaited(_subscription?.cancel());
_slice = const AsyncSliceLoading();
_subscription = widget.adapter.watch(where: widget.where).listen(
  (entities) {
    if (!mounted) {
      return;
    }
    _setSlice(() {
      _slice = AsyncSlice.ready(data: entities, isRefreshing: false);
    });
  },
  onError: (Object error, StackTrace stack) {
    if (!mounted) {
      return;
    }
    _setSlice(() {
      _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));
    });
  },
  onDone: () { if (!mounted || _slice is! AsyncSliceLoading<List<T>>) { return; } _setSlice(() { _slice = const AsyncSliceIdle(); }); },
);
'''),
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
            body: Code('''
_timer?.cancel();
_timer = null;
_generation++;
super.dispose();
'''),
          ),
          _method(
            '_refresh',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
final generation = _generation;
if (_refreshingGeneration == generation) {
  _queuedGeneration = generation;
  return;
}
_refreshingGeneration = generation;
_queuedGeneration = null;
try {
  final records = await widget.storage.listIncompleteTasks();
  if (!mounted || generation != _generation) {
    return;
  }
  final current = _slice;
  if (current is AsyncSliceReady<ZfaTaskProgress> &&
      _sameRecords(current.data.records, records)) {
    return;
  }
  setState(() {
    _slice = AsyncSlice.ready(
      data: $progress(
        records: records,
        nowMillis: widget.clock.nowMillis,
      ),
      isRefreshing: false,
    );
  });
} on Object catch (error, stack) {
  if (!mounted || generation != _generation) {
    return;
  }
  setState(() {
    _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));
  });
} finally {
  if (_refreshingGeneration == generation) {
    _refreshingGeneration = null;
    if (_queuedGeneration == generation && mounted) {
      _queuedGeneration = null;
      unawaited(_refresh());
    }
  }
}
'''),
          ),
          _method(
            '_sameRecords',
            returns: refer('bool'),
            types: [refer('T')],
            required: [
              _param('a', _type('List', [refer('T')])),
              _param('b', _type('List', [refer('T')])),
            ],
            body: Code('''
if (identical(a, b)) {
  return true;
}
if (a.length != b.length) {
  return false;
}
for (var index = 0; index < a.length; index++) {
  if (a[index] != b[index]) {
    return false;
  }
}
return true;
'''),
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
