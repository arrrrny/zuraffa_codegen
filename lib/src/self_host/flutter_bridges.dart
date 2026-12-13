/// The per-bridge Flutter widget emitters for the `zuraffa_flutter` Layer 3
/// package (issue #489).
///
/// [flutterBridgeLibrary] turns one [WidgetBridgeDescriptor] into a real
/// contract over the kernel's public API instead of the identical pass-through
/// every bridge used to emit:
///
/// - `ZfaSignalBuilder` subscribes to a `ZfaSignal` / `ZfaComputed` through a
///   `ZfaEffect`, rebuilds only its subtree, releases the effect on unmount and
///   exposes a `ZfaSignalLeakDetector` for the verification harness.
/// - `ControlledWidget` owns and disposes a `ZfaController`, scopes it through
///   an `InheritedWidget` (`ControlledWidget.of<C>(context)`), rebuilds on its
///   selector state and dispatches intents.
/// - `CleanView` renders the four `AsyncSlice` slots (loading / empty / ready /
///   error) and scopes a `ZfaContext` for the subtree.
/// - `ZuraffaAppRunner` awaits `ZuraffaBootstrap.run`, renders boot / loading /
///   error from its `Result`, and mounts the `ZfaContainer` scope plus the
///   router seam.
/// - `FlutterUncaughtErrorBridge` routes `FlutterError.onError` and
///   `PlatformDispatcher.instance.onError` into `AppFailure`, restoring both
///   handlers on teardown.
/// - `ZfaScope<T>` is the minimal typed `InheritedWidget` scope, with no
///   `package:provider` or `package:get_it` behind it.
///
/// Every emitted constructor takes `super.key`. Emission is 100%
/// `package:code_builder` (no `StringBuffer`), matching the rest of the
/// generator.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The Flutter widgets runtime every bridge is built on.
const String _flutterWidgets = 'package:flutter/widgets.dart';

/// The `dart:ui` types the uncaught-error bridge names.
const String _dartUi = 'dart:ui';

/// Builds the bridge library for [bridge].
///
/// An unknown bridge name falls back to a keyed pass-through: a manifest may
/// declare a widget this generator does not know yet, and a widget that renders
/// its builder is still more useful than a build failure.
Library flutterBridgeLibrary(WidgetBridgeDescriptor bridge) =>
    switch (bridge.widgetClass) {
      'ZfaSignalBuilder' => _signalBuilder(),
      'ControlledWidget' => _controlledWidget(),
      'CleanView' => _cleanView(),
      'ZuraffaAppRunner' => _appRunner(),
      'FlutterUncaughtErrorBridge' => _uncaughtErrorBridge(),
      'ZfaScope' => _zfaScope(),
      _ => _passThrough(bridge),
    };

/// `ZfaSignalBuilder<T>`: rebuilds its subtree when a signal changes.
Library _signalBuilder() {
  const widget = 'ZfaSignalBuilder';
  const state = 'ZfaSignalBuilderState';
  final t = refer('T');
  final widgetType = _type(widget, [t]);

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
if (_started) {
  setState(() {});
}
_started = true;
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ControlledWidget<C>`: scopes a controller and rebuilds on its state.
Library _controlledWidget() {
  const widget = 'ControlledWidget';
  const state = '_ControlledWidgetState';
  const scope = '_ControlledWidgetScope';
  final c = _typeParam('C', bound: _controllerBound());
  final cRef = refer('C');
  final widgetType = _type(widget, [cRef]);

  return _library(
    [_cleanViewImport, _flutterImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [c],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Exposes a [ZfaController] to the subtree through [of] and rebuilds',
          '/// [builder] whenever the controller\'s state signal changes.',
          '///',
          '/// [ControlledWidget.create] owns its controller: it is created once',
          '/// in `didChangeDependencies` (so the `create(context)` callback may',
          '/// read inherited widgets, which `initState` forbids) and disposed',
          '/// on unmount. [ControlledWidget.value] borrows a controller the',
          '/// parent owns and never disposes it.',
        ],
        constructors: [
          Constructor((cc) {
            cc.name = 'create';
            cc.constant = true;
            cc.optionalParameters.addAll([
              _key(),
              _named('create', _function(cRef, [_flutter('BuildContext')])),
              _namedToThis('builder'),
            ]);
            cc.initializers.add(Code('controller = null, create = create'));
          }),
          Constructor((cc) {
            cc.name = 'value';
            cc.constant = true;
            cc.optionalParameters.addAll([
              _key(),
              _named('controller', cRef),
              _namedToThis('builder'),
            ]);
            cc.initializers.add(Code('controller = controller, create = null'));
          }),
        ],
        fields: [
          _field('controller', _nullable(_type('C'))),
          _field(
            'create',
            _nullable(_function(cRef, [_flutter('BuildContext')])),
          ),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), cRef]),
          ),
        ],
        methods: [
          _method(
            'of',
            static: true,
            types: [_typeParam('C', bound: _controllerBound())],
            returns: refer('C'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope = context
    .dependOnInheritedWidgetOfExactType<$scope<C>>();
if (scope == null) {
  throw FlutterError(
    'ControlledWidget.of called outside a ControlledWidget subtree',
  );
}
return scope.controller;
'''),
            docs: [
              '/// The controller scoped by the nearest [ControlledWidget].',
            ],
          ),
          _method(
            'dispatch',
            static: true,
            types: [_typeParam('C', bound: _controllerBound())],
            returns: _type('Future', [
              _zfa('Result', [refer('Object?'), _zfa('AppFailure')]),
            ]),
            required: [
              _param('context', _flutter('BuildContext')),
              _param('intent', _zfa('ZorphyIntentBase')),
            ],
            named: [_namedParam('ctx', _nullable(_zfa('ZfaContext')))],
            body: Code(
              'return of<C>(context).dispatch(intent, ctx ?? CleanView.of(context));',
            ),
            docs: ['/// Dispatches [intent] against the scoped controller.'],
          ),
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return _ControlledWidgetState<C>();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        types: [_typeParam('C', bound: _controllerBound())],
        fields: [
          _field('_controller', _nullable(_type('C')), finalField: false),
          _field(
            '_ownsController',
            refer('bool'),
            assignment: Code('false'),
            finalField: false,
          ),
          _field('_effect', _nullable(_zfa('ZfaEffect')), finalField: false),
          _field(
            '_started',
            refer('bool'),
            assignment: Code('false'),
            finalField: false,
          ),
          _field(
            '_created',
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
if (widget.create == null) {
  _bind();
}
'''),
          ),
          _method(
            'didChangeDependencies',
            returns: refer('void'),
            override: true,
            body: Code('''
super.didChangeDependencies();
if (_created || widget.create == null) {
  return;
}
_created = true;
_bind();
'''),
            docs: [
              '/// Creates an owned controller here rather than in `initState`:',
              '/// `create(context)` may depend on an inherited widget, and',
              '/// `BuildContext.dependOnInheritedWidgetOfExactType` must not be',
              '/// called from `initState`. The `_created` guard keeps it once.',
            ],
          ),
          _method(
            '_bind',
            returns: refer('void'),
            body: Code('''
final previous = _controller;
final owned = _ownsController;
final create = widget.create;
if (create != null) {
  _controller = create(context);
  _ownsController = true;
} else {
  _controller = widget.controller;
  _ownsController = false;
}
if (owned && !identical(previous, _controller)) {
  previous?.dispose();
}
_effect?.dispose();
_started = false;
_effect = ZfaEffect(this, _onChanged);
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if ((oldWidget.create != null) == (widget.create != null) &&
    identical(oldWidget.controller, widget.controller)) {
  return;
}
_bind();
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_effect?.dispose();
_effect = null;
if (_ownsController) {
  _controller?.dispose();
}
_controller = null;
super.dispose();
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final controller = _controller!;
return $scope<C>(
  controller: controller,
  child: widget.builder(context, controller),
);
'''),
          ),
          _method(
            '_onChanged',
            returns: refer('void'),
            body: Code('''
_controller?.state.value;
if (_started) {
  setState(() {});
}
_started = true;
'''),
          ),
        ],
      ),
      _class(
        scope,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        types: [_typeParam('C', bound: _controllerBound())],
        constructors: [
          Constructor((cc) {
            cc.constant = true;
            cc.optionalParameters.addAll([
              _namedToThis('controller'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [_field('controller', refer('C'))],
        methods: [
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [
              _param('oldWidget', _type(scope, [refer('C')])),
            ],
            body: Code('return !identical(oldWidget.controller, controller);'),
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
final child = switch (widget.slice) {
  AsyncSliceIdle<T>() =>
    widget.empty?.call(context) ?? const SizedBox.shrink(),
  AsyncSliceLoading<T>() =>
    widget.loading?.call(context) ?? const SizedBox.shrink(),
  AsyncSliceReady<T>(:final data) => widget.ready(context, data),
  AsyncSliceFailed<T>(:final failure) =>
    widget.error?.call(context, failure) ?? const SizedBox.shrink(),
};
final scoped = widget.context;
if (scoped != null) {
  return $scope(context: scoped, child: child);
}
if (inherited != null) {
  return child;
}
return $scope(context: _rootContext, child: child);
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

/// `ZuraffaAppRunner`: boots the durable runtime and mounts its container.
Library _appRunner() {
  const widget = 'ZuraffaAppRunner';
  const state = '_ZuraffaAppRunnerState';
  const scope = '_ZfaContainerScope';
  final bootstrapResult = _zfa('Result', [
    _zfa('ZuraffaBootstrap'),
    _zfa('AppFailure'),
  ]);

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Awaits [bootstrap], renders [loading] while it runs and [error] on a',
          '/// failed boot (with a `retry` callback that disposes the previous',
          '/// bootstrap before booting again), then mounts the [ZfaContainer]',
          '/// scope and the [router] seam (or [builder]) once it succeeds.',
          '///',
          '/// [builder] is optional when [router] is supplied: a router owns the',
          '/// subtree it mounts.',
          '///',
          '/// The router is a seam, not a `go_router` mount: `go_router` is a',
          '/// Flutter-consumer concern deliberately absent from the Layer 3',
          '/// boundary (#99 / #417), so the application supplies its router.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('bootstrap'),
              _namedToThis('builder', required: false),
              _namedToThis('loading', required: false),
              _namedToThis('error', required: false),
              _namedToThis('router', required: false),
            ]);
            c.initializers.add(
              Code('assert(builder != null || router != null)'),
            );
          }),
        ],
        fields: [
          _field(
            'bootstrap',
            _function(_type('Future', [bootstrapResult]), const []),
          ),
          _field(
            'builder',
            _nullable(
              _function(_flutter('Widget'), [
                _flutter('BuildContext'),
                _zfa('ZuraffaBootstrap'),
              ]),
            ),
          ),
          _field('loading', _nullable(_flutter('WidgetBuilder'))),
          _field(
            'error',
            _nullable(
              _function(_flutter('Widget'), [
                _flutter('BuildContext'),
                _zfa('AppFailure'),
                _flutter('VoidCallback'),
              ]),
            ),
          ),
          _field(
            'router',
            _nullable(
              _function(_flutter('Widget'), [
                _flutter('BuildContext'),
                _zfa('ZuraffaBootstrap'),
              ]),
            ),
          ),
        ],
        methods: [
          _method(
            'containerOf',
            static: true,
            returns: _zfa('ZfaContainer'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope = context.dependOnInheritedWidgetOfExactType<$scope>();
if (scope == null) {
  throw FlutterError(
    'ZuraffaAppRunner.containerOf called outside a ZuraffaAppRunner subtree',
  );
}
return scope.container;
'''),
            docs: ['/// The container mounted by the nearest [$widget].'],
          ),
          _method(
            'createState',
            returns: _type('State', [_type(widget)]),
            override: true,
            body: Code('return _ZuraffaAppRunnerState();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        fields: [
          _field(
            '_result',
            _nullable(
              _zfa('Result', [_zfa('ZuraffaBootstrap'), _zfa('AppFailure')]),
            ),
            finalField: false,
          ),
          _field(
            '_bootstrap',
            _nullable(_zfa('ZuraffaBootstrap')),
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
_run();
'''),
          ),
          _method(
            '_run',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
try {
  final result = await widget.bootstrap();
  if (!mounted) {
    await result.valueOrNull?.dispose();
    return;
  }
  setState(() {
    _result = result;
    _bootstrap = result.valueOrNull;
  });
} on Object catch (error, stack) {
  if (!mounted) {
    return;
  }
  setState(() {
    _result = Result<ZuraffaBootstrap, AppFailure>.err(
      AppFailure.from(error, stack),
    );
  });
}
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_bootstrap?.dispose();
_bootstrap = null;
super.dispose();
'''),
          ),
          _method(
            '_retry',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
await _bootstrap?.dispose();
_bootstrap = null;
if (!mounted) {
  return;
}
setState(() {
  _result = null;
});
await _run();
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final result = _result;
if (result == null) {
  return widget.loading?.call(context) ?? const SizedBox.shrink();
}
return result.fold(
  (bootstrap) => $scope(
    container: bootstrap.container,
    child: widget.router?.call(context, bootstrap) ??
        widget.builder!(context, bootstrap),
  ),
  (failure) =>
      widget.error?.call(context, failure, _retry) ?? const SizedBox.shrink(),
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
              _namedToThis('container'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [_field('container', _zfa('ZfaContainer'))],
        methods: [
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [_param('oldWidget', _type(scope))],
            body: Code('return !identical(oldWidget.container, container);'),
          ),
        ],
      ),
    ],
  );
}

/// `FlutterUncaughtErrorBridge`: routes uncaught errors into `AppFailure`.
Library _uncaughtErrorBridge() {
  const widget = 'FlutterUncaughtErrorBridge';
  const state = '_FlutterUncaughtErrorBridgeState';
  final failureCallback = _function(refer('void'), [_zfa('AppFailure')]);

  return _library(
    [_flutterImport, _dartUiImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Hooks [FlutterError.onError] and [PlatformDispatcher.onError] into',
          '/// [AppFailure] while mounted and restores both handlers on teardown.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('child'),
              _namedToThis('onFailure', required: false),
            ]);
          }),
        ],
        fields: [
          _field('child', _flutter('Widget')),
          _field('onFailure', _nullable(failureCallback)),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [_type(widget)]),
            override: true,
            body: Code('return _FlutterUncaughtErrorBridgeState();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        fields: [
          _field(
            '_previousFlutterOnError',
            _nullable(
              _function(refer('void'), [_flutter('FlutterErrorDetails')]),
            ),
            finalField: false,
          ),
          _field(
            '_previousPlatformOnError',
            _nullable(
              _function(refer('bool'), [
                refer('Object'),
                _flutter('StackTrace'),
              ]),
            ),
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
_previousFlutterOnError = FlutterError.onError;
_previousPlatformOnError = PlatformDispatcher.instance.onError;
FlutterError.onError = _onFlutterError;
PlatformDispatcher.instance.onError = _onPlatformError;
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
FlutterError.onError = _previousFlutterOnError;
PlatformDispatcher.instance.onError = _previousPlatformOnError;
super.dispose();
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.child;'),
          ),
          _method(
            '_onFlutterError',
            returns: refer('void'),
            required: [_param('details', _flutter('FlutterErrorDetails'))],
            body: Code('''
widget.onFailure?.call(
  AppFailure.from(details.exception, details.stack),
);
final previous = _previousFlutterOnError;
if (previous != null) {
  previous(details);
} else {
  FlutterError.presentError(details);
}
'''),
          ),
          _method(
            '_onPlatformError',
            returns: refer('bool'),
            required: [
              _param('error', refer('Object')),
              _param('stack', _flutter('StackTrace')),
            ],
            body: Code('''
widget.onFailure?.call(AppFailure.from(error, stack));
final previous = _previousPlatformOnError;
if (previous != null) {
  return previous(error, stack);
}
return widget.onFailure != null;
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaScope<T>`: a minimal typed `InheritedWidget` scope.
///
/// This is the sixth bridge (issue #554): the smallest typed scope a view can
/// read, with no `package:provider` and no `package:get_it` behind it.
Library _zfaScope() {
  const widget = 'ZfaScope';

  return _library(
    [_flutterImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        types: [_typeParam('T', bound: refer('Object'))],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// A minimal typed [InheritedWidget]: it exposes one [value] to the',
          '/// subtree through [of] and [maybeOf], with no `package:provider` or',
          '/// `package:get_it` dependency.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('value'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [_field('value', refer('T'))],
        methods: [
          _method(
            'of',
            static: true,
            types: [_typeParam('S', bound: refer('Object'))],
            returns: refer('S'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope = context.dependOnInheritedWidgetOfExactType<$widget<S>>();
if (scope == null) {
  throw FlutterError(
    '$widget.of<\$S>() called outside a $widget<\$S> subtree',
  );
}
return scope.value;
'''),
            docs: [
              '/// The value scoped by the nearest [$widget] of type `S`.',
            ],
          ),
          _method(
            'maybeOf',
            static: true,
            types: [_typeParam('S', bound: refer('Object'))],
            returns: _nullable(_type('S')),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              'return context'
              '.dependOnInheritedWidgetOfExactType<$widget<S>>()?.value;',
            ),
            docs: ['/// The value scoped by the nearest [$widget], if any.'],
          ),
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [
              _param('oldWidget', _type(widget, [refer('T')])),
            ],
            body: Code('return oldWidget.value != value;'),
          ),
        ],
      ),
    ],
  );
}

/// A keyed pass-through for a bridge name this generator does not know.
Library _passThrough(WidgetBridgeDescriptor bridge) {
  final widget = bridge.widgetClass;
  return _library(
    [_flutterImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatelessWidget'),
        docs: ['/// `$widget` bridge widget (Layer 3).'],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([_key(), _namedToThis('builder')]);
          }),
        ],
        fields: [_field('builder', _flutter('WidgetBuilder'))],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return builder(context);'),
          ),
        ],
      ),
    ],
  );
}

/// The `package:flutter/widgets.dart` import directive.
final Directive _flutterImport = Directive.import(_flutterWidgets);

/// The `dart:ui` import directive (the uncaught-error bridge names
/// `PlatformDispatcher`).
final Directive _dartUiImport = Directive.import(
  _dartUi,
  show: ['PlatformDispatcher'],
);

/// The `package:zuraffa/zuraffa.dart` import directive.
final Directive _zuraffaImport = Directive.import(SpecUrls.zuraffa);

/// The sibling `CleanView` bridge library.
///
/// `ControlledWidget.dispatch` defaults its context to `CleanView.of`, and
/// each bridge is emitted as its own library under `lib/src/bridges/`, so the
/// reference needs this relative import to resolve.
final Directive _cleanViewImport = Directive.import('clean_view.dart');

/// The generic bound every controller-scoped bridge shares.
Reference _controllerBound() => _zfa('ZfaController', [
  refer('Object'),
  _zfa('ZorphyIntentBase'),
  refer('Object'),
]);

/// A Layer 3 reference (`package:zuraffa/zuraffa.dart`).
Reference _zfa(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..url = SpecUrls.zuraffa
        ..types.addAll(types),
    );

/// A Flutter reference (resolved by the explicit widgets import).
Reference _flutter(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..types.addAll(types),
    );

/// [inner] marked nullable, whichever spec kind it is.
Reference _nullable(Reference inner) => switch (inner) {
  TypeReference() => inner.rebuild((t) => t.isNullable = true),
  FunctionType() => inner.rebuild((f) => f.isNullable = true),
  _ => inner,
};

/// A plain reference (a local type or a `dart:core` type).
Reference _type(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..types.addAll(types),
    );

/// A function type returning [returns] and taking [parameters].
Reference _function(Reference returns, List<Reference> parameters) =>
    FunctionType((f) {
      f.returnType = returns;
      f.requiredParameters.addAll(parameters);
    });

/// A class type parameter with an optional [bound].
Reference _typeParam(String name, {Reference? bound}) => TypeReference(
  (t) => t
    ..symbol = name
    ..bound = bound,
);

/// A `super.key` parameter.
Parameter _key() => Parameter(
  (p) => p
    ..name = 'key'
    ..named = true
    ..toSuper = true,
);

/// A required named parameter [name] of [type].
Parameter _named(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type
    ..named = true
    ..required = true,
);

/// A named parameter [name] forwarded to the field of the same name.
Parameter _namedToThis(String name, {bool required = true}) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..required = required
    ..toThis = true,
);

/// A required named parameter [name] forwarded to `super`.
Parameter _superNamed(String name) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..required = true
    ..toSuper = true,
);

/// A required positional parameter.
Parameter _param(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type,
);

/// An optional named parameter.
Parameter _namedParam(String name, Reference type, {bool required = false}) =>
    Parameter(
      (p) => p
        ..name = name
        ..type = type
        ..named = true
        ..required = required,
    );

/// A field named [name] of [type].
Field _field(
  String name,
  Reference type, {
  Code? assignment,
  bool finalField = true,
  bool static = false,
}) => Field((f) {
  f.name = name;
  f.type = type;
  if (finalField) f.modifier = FieldModifier.final$;
  if (static) f.static = true;
  if (assignment != null) f.assignment = assignment;
});

/// A method named [name].
Method _method(
  String name, {
  Reference? returns,
  List<Reference> types = const [],
  List<Parameter> required = const [],
  List<Parameter> named = const [],
  Code? body,
  bool static = false,
  bool override = false,
  bool async = false,
  List<String> docs = const [],
}) => Method((m) {
  m.name = name;
  if (returns != null) m.returns = returns;
  m.types.addAll(types);
  m.requiredParameters.addAll(required);
  m.optionalParameters.addAll(named);
  if (body != null) m.body = body;
  if (async) m.modifier = MethodModifier.async;
  m.static = static;
  if (override) m.annotations.add(refer('override'));
  m.docs.addAll(docs);
});

/// A class named [name].
Class _class(
  String name, {
  Reference? extend,
  ClassModifier? modifier,
  List<Reference> types = const [],
  List<Constructor> constructors = const [],
  List<Field> fields = const [],
  List<Method> methods = const [],
  List<String> docs = const [],
}) => Class((b) {
  b.name = name;
  if (extend != null) b.extend = extend;
  if (modifier != null) b.modifier = modifier;
  b.types.addAll(types);
  b.constructors.addAll(constructors);
  b.fields.addAll(fields);
  b.methods.addAll(methods);
  b.docs.addAll(docs);
});

/// A library with [directives] and [body].
Library _library(List<Directive> directives, List<Spec> body) => Library((b) {
  b.directives.addAll(directives);
  b.body.addAll(body);
});
