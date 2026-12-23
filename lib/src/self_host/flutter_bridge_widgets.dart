/// The signal-builder bridge of [flutterBridgeLibrary], kept in a part of
/// the same library so every bridge shares the one set of code_builder
/// helpers.
part of 'flutter_bridges.dart';

/// `ZfaSignalBuilder<T>`: rebuilds its subtree when a signal changes.
Library _signalBuilder() {
  const widget = 'ZfaSignalBuilder';
  const state = 'ZfaSignalBuilderState';
  final t = refer('T');
  final widgetType = _type(widget, [t]);

  return _library(
    [_flutterImport, _flutterSchedulerImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [t],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Subscribes to a [ZfaSignal] or [ZfaComputed] for the lifetime of',
          '/// the widget and rebuilds only the subtree [builder] returns.',
        ],
        constructors: [
          Constructor((c) {
            c.optionalParameters.addAll([
              _key(),
              _named('signal', _zfa('ZfaSignal', [t])),
              _namedToThis('builder'),
            ]);
            c.initializers.add(
              Code('_read = (() => signal.value), _source = signal'),
            );
          }),
          Constructor((c) {
            c.name = 'computed';
            c.optionalParameters.addAll([
              _key(),
              _named('computed', _zfa('ZfaComputed', [t])),
              _namedToThis('builder'),
            ]);
            c.initializers.add(
              Code('_read = (() => computed.value), _source = computed'),
            );
          }),
        ],
        fields: [
          _field('_read', _function(t, const [])),
          // The signal (or computed) `_read` closes over. `_read` is a fresh
          // closure per widget instance, so comparing it can never detect a
          // change; this field is the identity `didUpdateWidget` compares.
          _field('_source', refer('Object')),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), t]),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return ZfaSignalBuilderState<T>();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        types: [t],
        docs: [
          '/// The public state of [ZfaSignalBuilder], so a verification harness',
          '/// can name it and read [leakDetector].',
        ],
        fields: [
          _field('_effect', _nullable(_zfa('ZfaEffect')), finalField: false),
          _field(
            '_leaks',
            _nullable(_zfa('ZfaSignalLeakDetector')),
            finalField: false,
          ),
          _field(
            '_started',
            refer('bool'),
            assignment: Code('false'),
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
assert(() {
  _leaks = ZfaSignalLeakDetector();
  return true;
}());
_effect = ZfaEffect(this, _onChanged);
_leaks?.watch(_effect!);
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget._source, widget._source)) {
  return;
}
final effect = _effect;
if (effect != null) {
  _leaks?.unwatch(effect);
  effect.dispose();
}
_started = false;
_effect = ZfaEffect(this, _onChanged);
_leaks?.watch(_effect!);
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
final effect = _effect;
_effect = null;
if (effect != null) {
  _leaks?.unwatch(effect);
  effect.dispose();
}
super.dispose();
'''),
          ),
          _method(
            'leakDetector',
            returns: _zfa('ZfaSignalLeakDetector'),
            body: Code('''
final leaks = _leaks;
if (leaks == null) {
  throw StateError(
    'leakDetector() is debug/test-only: the detector is allocated only '
    'when asserts are enabled',
  );
}
return leaks;
'''),
            docs: [
              '/// The detector watching this widget\'s reactive island.',
              '///',
              '/// The detector is allocated only in debug/test builds (asserts',
              '/// enabled), so this accessor is only valid there and throws a',
              '/// [StateError] naming that contract otherwise. The',
              '/// verification harness drops the widget, runs a collection',
              '/// pressure pass and reads `verify(...)` from this detector. It',
              '/// reads it off the public [ZfaSignalBuilderState], so a harness',
              '/// outside this library can name the type it calls.',
            ],
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.builder(context, widget._read());'),
          ),
          _method(
            '_onChanged',
            returns: refer('void'),
            body: Code('''
widget._read();
if (!mounted) {
  return;
}
if (_started) {
  _rebuild();
}
_started = true;
'''),
          ),
          _rebuild(
            'A signal written while the tree is building must not call setState\n'
            '  // synchronously: the framework answers\n'
            '  // "setState() or markNeedsBuild() called during build". Defer one frame.',
          ),
        ],
      ),
    ],
  );
}

/// `CleanView<T>`: renders an `AsyncSlice` and scopes a `ZfaContext`.
Library _cleanView() {
  const widget = 'CleanView';
  const state = '_CleanViewState';
  const scope = '_ZfaContextScope';
  final t = refer('T');
  final widgetType = _type(widget, [t]);
  final failureSlot = _function(_flutter('Widget'), [
    _flutter('BuildContext'),
    _zfa('AppFailure'),
  ]);

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [t],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// The feature-view shell: it renders the [AsyncSlice] slot the slice',
          '/// is in and scopes a [ZfaContext] for the subtree, so a view never',
          '/// reaches for an ambient context of its own.',
          '///',
          '/// With no ancestor scope, each mounted element falls back to its own',
          '/// root [ZfaContext] — never one shared app-wide — so fallback',
          '/// dispatches keep distinct trace identity and cancellation.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('slice'),
              _namedToThis('ready'),
              _namedToThis('loading', required: false),
              _namedToThis('empty', required: false),
              _namedToThis('error', required: false),
              _namedToThis('context', required: false),
            ]);
          }),
        ],
        fields: [
          _field('slice', _zfa('AsyncSlice', [t])),
          _field(
            'ready',
            _function(_flutter('Widget'), [_flutter('BuildContext'), t]),
          ),
          _field('loading', _nullable(_flutter('WidgetBuilder'))),
          _field('empty', _nullable(_flutter('WidgetBuilder'))),
          _field('error', _nullable(failureSlot)),
          _field('context', _nullable(_zfa('ZfaContext'))),
        ],
        methods: [
          _method(
            'of',
            static: true,
            returns: _zfa('ZfaContext'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope = context.dependOnInheritedWidgetOfExactType<$scope>();
return scope?.context ?? ZfaContext.root();
'''),
            docs: ['/// The context scoped by the nearest [CleanView].'],
          ),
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
            '_rootContext',
            _zfa('ZfaContext'),
            assignment: Code('ZfaContext.root()'),
          ),
        ],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final inherited = context.dependOnInheritedWidgetOfExactType<$scope>();
final scoped = widget.context ?? inherited?.context ?? _rootContext;
return $scope(
  context: scoped,
  child: Builder(
    builder: (context) => switch (widget.slice) {
      AsyncSliceIdle<T>() =>
        widget.empty?.call(context) ?? const SizedBox.shrink(),
      AsyncSliceLoading<T>() =>
        widget.loading?.call(context) ?? const SizedBox.shrink(),
      AsyncSliceReady<T>(:final data) => widget.ready(context, data),
      AsyncSliceFailed<T>(:final failure) =>
        widget.error?.call(context, failure) ?? const SizedBox.shrink(),
    },
  ),
);
'''),
          ),
        ],
      ),
      _class(
        scope,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _namedToThis('context'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [_field('context', _zfa('ZfaContext'))],
        methods: [
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [_param('oldWidget', _type(scope))],
            body: Code('return !identical(oldWidget.context, context);'),
          ),
        ],
      ),
    ],
  );
}
