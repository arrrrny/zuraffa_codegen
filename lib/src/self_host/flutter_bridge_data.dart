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
