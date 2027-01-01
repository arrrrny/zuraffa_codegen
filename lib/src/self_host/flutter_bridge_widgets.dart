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
        ],
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code(
              '\nsuper.initState();\nassert(() {\n  _leaks = ZfaSignalLeakDetector();\n  return true;\n}());\n_effect = ZfaEffect(this, _onChanged);\n_leaks?.watch(_effect!);\n',
            ),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code(
              '\nsuper.didUpdateWidget(oldWidget);\nif (identical(oldWidget._source, widget._source)) {\n  return;\n}\nfinal effect = _effect;\nif (effect != null) {\n  _leaks?.unwatch(effect);\n  effect.dispose();\n}\n_effect = ZfaEffect(this, _onChanged);\n_leaks?.watch(_effect!);\n',
            ),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code(
              '\nfinal effect = _effect;\n_effect = null;\nif (effect != null) {\n  _leaks?.unwatch(effect);\n  effect.dispose();\n}\nsuper.dispose();\n',
            ),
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
            // Track the source inside the effect so ZfaEffect re-subscribes to
            // it; without this read the effect has no dependencies and later
            // signal writes leave the widget stale until another rebuild.
            // (issue #2665 defect 2 — restores the read #2540 removed)
            body: Code(
              '\nif (!mounted) {\n  return;\n}\n'
              '// Track the source inside the effect so ZfaEffect re-subscribes to it\n'
              '// (issue #2665): the read closure lives on the widget, so read it via\n'
              '// the widget; without this read the effect has no dependencies and\n'
              '// later signal writes leave the widget stale until another rebuild.\n'
              'widget._read();\n'
              '_rebuild();\n',
            ),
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
            body: Code(
              '\nfinal scope = context.dependOnInheritedWidgetOfExactType<$scope>();\nreturn scope?.context ?? ZfaContext.root();\n',
            ),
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
            body: Code(
              '\nfinal inherited = context.dependOnInheritedWidgetOfExactType<$scope>();\nfinal scoped = widget.context ?? inherited?.context ?? _rootContext;\nreturn $scope(\n  context: scoped,\n  child: Builder(\n    builder: (context) => switch (widget.slice) {\n      AsyncSliceIdle<T>() =>\n        widget.empty?.call(context) ?? const SizedBox.shrink(),\n      AsyncSliceLoading<T>() =>\n        widget.loading?.call(context) ?? const SizedBox.shrink(),\n      AsyncSliceReady<T>(:final data) => widget.ready(context, data),\n      AsyncSliceFailed<T>(:final failure) =>\n        widget.error?.call(context, failure) ?? const SizedBox.shrink(),\n    },\n  ),\n);\n',
            ),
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
