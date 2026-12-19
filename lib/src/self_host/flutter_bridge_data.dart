/// The store-query, task-progress and reaction-listener bridges of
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
  final t = _typeParam('T', bound: _zfa('ZorphyEntityBase'));
  final tRef = refer('T');
  final widgetType = _type(widget, [tRef]);
  final rows = _type('List', [tRef]);
  final slice = _zfa('AsyncSlice', [rows]);

  return _library(
    [_dartAsyncImport, _flutterImport, _zuraffaImport],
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
    !identical(oldWidget.where, widget.where)) {
  _subscribe();
}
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
    setState(() {
      _slice = AsyncSlice.ready(data: entities, isRefreshing: false);
    });
  },
  onError: (Object error, StackTrace stack) {
    if (!mounted) {
      return;
    }
    setState(() {
      _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));
    });
  },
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
              '(record.nextAttemptAtMillis ?? 0) <= nowMillis).length;',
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
            '_refreshing',
            refer('bool'),
            assignment: Code('false'),
            finalField: false,
          ),
          _field(
            '_refreshQueued',
            refer('bool'),
            assignment: Code('false'),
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
_refresh();
_timer = Timer.periodic(widget.interval, (_) => _refresh());
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget.storage, widget.storage) &&
    identical(oldWidget.clock, widget.clock) &&
    oldWidget.interval == widget.interval) {
  return;
}
_timer?.cancel();
_timer = Timer.periodic(widget.interval, (_) => _refresh());
_refresh();
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_timer?.cancel();
_timer = null;
super.dispose();
'''),
          ),
          _method(
            '_refresh',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
if (_refreshing) {
  _refreshQueued = true;
  return;
}
_refreshing = true;
try {
  final records = await widget.storage.listIncompleteTasks();
  if (!mounted) {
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
  if (!mounted) {
    return;
  }
  setState(() {
    _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));
  });
} finally {
  _refreshing = false;
  if (_refreshQueued && mounted) {
    _refreshQueued = false;
    unawaited(_refresh());
  }
}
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

/// `ZfaReactionListener`: runs a reaction chain whenever its intent signal
/// fires.
///
/// Binds `ZfaReactionBus.run` through a `ZfaEffect` (issue #740), so each new
/// value of [intents] dispatches exactly one chain, the effect is released on
/// unmount, and the terminal `Result<ZfaReactionRun, AppFailure>` reaches
/// [onRun] instead of being dropped.
Library _reactionListener() {
  const widget = 'ZfaReactionListener';
  const state = '_ZfaReactionListenerState';
  final widgetType = _type(widget);
  final runResult = _zfa('Result', [
    _zfa('ZfaReactionRun'),
    _zfa('AppFailure'),
  ]);

  return _library(
    [_flutterImport, _dartAsyncImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Runs [bus] once per distinct [intents] value, using [handler] as',
          '/// the chain\'s terminal runner, and reports the outcome to [onRun].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('bus'),
              _namedToThis('intents'),
              _namedToThis('handler'),
              _namedToThis('child'),
              _namedToThis('onRun', required: false),
              _namedToThis('context', required: false),
            ]);
          }),
        ],
        fields: [
          _field('bus', _zfa('ZfaReactionBus')),
          _field('intents', _zfa('ZfaSignal', [refer('Object?')])),
          _field('handler', _zfa('ZfaReactionRunner')),
          _field('onRun', _nullable(_function(refer('void'), [runResult]))),
          _field('context', _nullable(_zfa('ZfaContext'))),
          _field('child', _flutter('Widget')),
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
          _field('_effect', _nullable(_zfa('ZfaEffect')), finalField: false),
        ],
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code('''
super.initState();
_effect = ZfaEffect(this, _onIntent);
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget.bus, widget.bus) &&
    identical(oldWidget.intents, widget.intents) &&
    identical(oldWidget.handler, widget.handler)) {
  return;
}
_effect?.dispose();
_effect = ZfaEffect(this, _onIntent);
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_effect?.dispose();
_effect = null;
super.dispose();
'''),
          ),
          _method(
            '_onIntent',
            returns: refer('void'),
            body: Code('''
final intent = widget.intents.value;
if (intent == null) {
  return;
}
unawaited(
  widget.bus
      .run(
        intent,
        widget.context ?? ZfaContext.root(),
        handler: widget.handler,
      )
      .then((result) {
        widget.onRun?.call(result);
      }),
);
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.child;'),
          ),
        ],
      ),
    ],
  );
}
