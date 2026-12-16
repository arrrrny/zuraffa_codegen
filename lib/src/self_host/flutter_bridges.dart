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

/// The `dart:async` types the stream/subscription bridges name.
const String _dartAsync = 'dart:async';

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
      'ZfaAppLifecycleBridge' => _appLifecycleBridge(),
      'ZfaStoreQueryBuilder' => _storeQueryBuilder(),
      'ZfaTaskProgressBuilder' => _taskProgressBuilder(),
      'ZfaSyncStatusBuilder' => _syncStatusBuilder(),
      'ZfaReactionListener' => _reactionListener(),
      'ZfaFormField' => _formField(),
      'ZfaPlatformMenuBar' => _platformMenuBar(),
      'ZfaIntentShortcuts' => _intentShortcuts(),
      'ZfaWindowScope' => _windowScope(),
      'ZfaMarketScope' => _marketScope(),
      'ZfaConnectivityBanner' => _connectivityBanner(),
      'ZfaFeatureFlagBuilder' => _featureFlagBuilder(),
      'ZfaAppVersionGate' => _appVersionGate(),
      'ZfaFlightRecorderTrigger' => _flightRecorderTrigger(),
      'ZfaComputeBuilder' => _computeBuilder(),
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
if (!mounted) {
  return;
}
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
if (widget.create != null) {
  _created = true;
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
if (!mounted) {
  return;
}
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
          _field(
            '_generation',
            refer('int'),
            assignment: Code('0'),
            finalField: false,
          ),
          _field(
            '_pendingDispose',
            _nullable(_type('Future', [refer('void')])),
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
final generation = ++_generation;
final pending = _pendingDispose;
_pendingDispose = null;
if (pending != null) {
  await pending;
}
if (!mounted || generation != _generation) {
  return;
}
try {
  final result = await widget.bootstrap();
  if (!mounted || generation != _generation) {
    await result.valueOrNull?.dispose();
    return;
  }
  setState(() {
    _result = result;
    _bootstrap = result.valueOrNull;
  });
} on Object catch (error, stack) {
  if (!mounted || generation != _generation) {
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
_generation++;
final bootstrap = _bootstrap;
_bootstrap = null;
if (bootstrap != null) {
  _pendingDispose = bootstrap.dispose();
}
super.dispose();
'''),
          ),
          _method(
            '_retry',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
final bootstrap = _bootstrap;
_bootstrap = null;
_generation++;
if (bootstrap != null) {
  _pendingDispose = bootstrap.dispose();
}
final pending = _pendingDispose;
_pendingDispose = null;
if (pending != null) {
  await pending;
}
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
          _field(
            '_installedFlutterOnError',
            _nullable(
              _function(refer('void'), [_flutter('FlutterErrorDetails')]),
            ),
            finalField: false,
          ),
          _field(
            '_installedPlatformOnError',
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
_installedFlutterOnError = _onFlutterError;
_installedPlatformOnError = _onPlatformError;
FlutterError.onError = _installedFlutterOnError;
PlatformDispatcher.instance.onError = _installedPlatformOnError;
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
final flutterOnError = _installedFlutterOnError;
if (flutterOnError != null &&
    identical(FlutterError.onError, flutterOnError)) {
  FlutterError.onError = _previousFlutterOnError;
}
final platformOnError = _installedPlatformOnError;
if (platformOnError != null &&
    identical(PlatformDispatcher.instance.onError, platformOnError)) {
  PlatformDispatcher.instance.onError = _previousPlatformOnError;
}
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

/// `ZfaAppLifecycleBridge`: flushes on pause and disposes on macOS quit.
///
/// Binds Flutter's own `AppLifecycleListener` (issue #740): the WAL is durable
/// on every append, so a pause asks the host to drain its outbox through
/// [onPause], and a desktop exit request awaits [onExitRequested] before
/// closing the durable storages through `ZuraffaBootstrap.dispose`.
Library _appLifecycleBridge() {
  const widget = 'ZfaAppLifecycleBridge';
  const state = '_ZfaAppLifecycleBridgeState';
  final futureVoid = _type('Future', [refer('void')]);

  return _library(
    [_flutterImport, _dartAsyncImport, _appExitImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Owns an [AppLifecycleListener] for the application: a mobile',
          '/// pause runs [onPause] (the host drains its WAL/outbox there), and a',
          '/// desktop exit request runs [onExitRequested] before disposing the',
          '/// [ZuraffaBootstrap] and letting the process quit.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('bootstrap'),
              _namedToThis('child'),
              _namedToThis('onPause', required: false),
              _namedToThis('onExitRequested', required: false),
            ]);
          }),
        ],
        fields: [
          _field('bootstrap', _zfa('ZuraffaBootstrap')),
          _field('child', _flutter('Widget')),
          _field('onPause', _nullable(_function(futureVoid, const []))),
          _field(
            'onExitRequested',
            _nullable(_function(_type('Future', [refer('bool')]), const [])),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [_type(widget)]),
            override: true,
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        fields: [
          _field(
            '_listener',
            _nullable(_flutter('AppLifecycleListener')),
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
_listener = AppLifecycleListener(
  onStateChange: _onStateChange,
  onExitRequested: _onExitRequested,
);
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_listener?.dispose();
_listener = null;
super.dispose();
'''),
          ),
          _method(
            '_onStateChange',
            returns: refer('void'),
            required: [_param('state', _flutter('AppLifecycleState'))],
            body: Code('''
if (state == AppLifecycleState.paused ||
    state == AppLifecycleState.detached) {
  unawaited(_flush());
}
'''),
          ),
          _method(
            '_flush',
            returns: futureVoid,
            async: true,
            body: Code('''
final onPause = widget.onPause;
if (onPause == null) {
  return;
}
try {
  await onPause();
} on Object catch (error, stack) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'zuraffa_flutter',
    ),
  );
}
'''),
          ),
          _method(
            '_onExitRequested',
            returns: _type('Future', [_flutter('AppExitResponse')]),
            async: true,
            body: Code('''
try {
  final onExitRequested = widget.onExitRequested;
  final allowed = onExitRequested == null ? true : await onExitRequested();
  if (!allowed) {
    return AppExitResponse.cancel;
  }
  await widget.bootstrap.dispose();
  return AppExitResponse.exit;
} on Object catch (error, stack) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'zuraffa_flutter',
    ),
  );
  return AppExitResponse.cancel;
}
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
              _namedDefault(
                'interval',
                _type('Duration'),
                Code('const Duration(seconds: 2)'),
              ),
            ]);
          }),
        ],
        fields: [
          _field('storage', _zfa('ZfaTaskStorage')),
          _field('interval', _type('Duration')),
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
try {
  final records = await widget.storage.listIncompleteTasks();
  if (!mounted) {
    return;
  }
  setState(() {
    _slice = AsyncSlice.ready(
      data: $progress(
        records: records,
        nowMillis: DateTime.now().millisecondsSinceEpoch,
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

/// `ZfaSyncStatusBuilder<T, K>`: the outbox's pending depth and conflicts.
///
/// Binds `ZfaSyncOutbox.pendingCount` / `onEnqueued` and
/// `ZfaSyncWorker.lastConflicts` (issue #740): an enqueue refreshes the status
/// immediately, a timer re-reads the depth, and the conflict listener keeps
/// the latest drain's conflicts. Every subscription is dropped on unmount.
Library _syncStatusBuilder() {
  const widget = 'ZfaSyncStatusBuilder';
  const state = '_ZfaSyncStatusBuilderState';
  const status = 'ZfaSyncStatus';
  final t = _typeParam('T', bound: _zfa('ZorphyEntityBase', [refer('K')]));
  final k = _typeParam('K');
  final tRef = refer('T');
  final kRef = refer('K');
  final widgetType = _type(widget, [tRef, kRef]);
  final slice = _zfa('AsyncSlice', [_type(status)]);

  return _library(
    [_dartAsyncImport, _flutterImport, _zuraffaImport],
    [
      _class(
        status,
        modifier: ClassModifier.final$,
        docs: ['/// A snapshot of the durable sync queue.'],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _namedToThis('pending'),
              _namedToThis('conflicts'),
            ]);
          }),
        ],
        fields: [
          _field('pending', refer('int')),
          _field('conflicts', refer('int')),
        ],
        methods: [
          _getter(
            'isDrained',
            refer('bool'),
            Code('return pending == 0 && conflicts == 0;'),
          ),
        ],
      ),
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [t, k],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Watches [outbox] (and [worker] when one is supplied) and hands',
          '/// [builder] the [AsyncSlice] of the sync queue [$status].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('outbox'),
              _namedToThis('worker', required: false),
              _namedToThis('builder'),
              _namedDefault(
                'interval',
                _type('Duration'),
                Code('const Duration(seconds: 1)'),
              ),
            ]);
          }),
        ],
        fields: [
          _field('outbox', _zfa('ZfaSyncOutbox', [tRef, kRef])),
          _field('worker', _nullable(_zfa('ZfaSyncWorker', [tRef, kRef]))),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), slice]),
          ),
          _field('interval', _type('Duration')),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return $state<T, K>();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        types: [t, k],
        fields: [
          _field('_timer', _nullable(_type('Timer')), finalField: false),
          _field(
            '_stopEnqueued',
            _nullable(_function(refer('void'), const [])),
            finalField: false,
          ),
          _field(
            '_stopConflict',
            _nullable(_function(refer('void'), const [])),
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
_stopEnqueued = widget.outbox.onEnqueued(_refresh);
final worker = widget.worker;
if (worker != null) {
  _stopConflict = worker.onConflict((_) => _refresh());
}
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
if (identical(oldWidget.outbox, widget.outbox) &&
    identical(oldWidget.worker, widget.worker) &&
    oldWidget.interval == widget.interval) {
  return;
}
_timer?.cancel();
_timer = null;
_stopEnqueued?.call();
_stopEnqueued = null;
_stopConflict?.call();
_stopConflict = null;
_stopEnqueued = widget.outbox.onEnqueued(_refresh);
final worker = widget.worker;
if (worker != null) {
  _stopConflict = worker.onConflict((_) => _refresh());
}
_refresh();
_timer = Timer.periodic(widget.interval, (_) => _refresh());
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_timer?.cancel();
_timer = null;
_stopEnqueued?.call();
_stopEnqueued = null;
_stopConflict?.call();
_stopConflict = null;
super.dispose();
'''),
          ),
          _method(
            '_refresh',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
try {
  final pending = await widget.outbox.pendingCount;
  if (!mounted) {
    return;
  }
  setState(() {
    _slice = AsyncSlice.ready(
      data: $status(
        pending: pending,
        conflicts: widget.worker?.lastConflicts.length ?? 0,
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

/// `ZfaFormField`: a typed `FieldViolation` binding for one form field.
///
/// Binds the boundary's `FieldViolation` (issue #740): a `ZfaViolationScope`
/// carries a form's violations, and a field builder receives only the
/// violation whose JSON-pointer path addresses it.
Library _formField() {
  const scope = 'ZfaViolationScope';
  const field = 'ZfaFormField';
  const match = 'ZfaFieldViolationMatch';

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        scope,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        docs: [
          '/// The form violations the nearest [$field] descendants read.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('violations'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [
          _field('violations', _type('List', [_zfa('FieldViolation')])),
        ],
        methods: [
          _method(
            'of',
            static: true,
            returns: _type('List', [_zfa('FieldViolation')]),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope =
    context.dependOnInheritedWidgetOfExactType<$scope>();
return scope?.violations ?? const <FieldViolation>[];
'''),
          ),
          _method(
            'violationFor',
            static: true,
            returns: _nullable(_zfa('FieldViolation')),
            required: [
              _param('context', _flutter('BuildContext')),
              _param('field', refer('String')),
            ],
            body: Code('''
for (final violation in of(context)) {
  if (violation.matches(field)) {
    return violation;
  }
}
return null;
'''),
          ),
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [_param('oldWidget', _type(scope))],
            body: Code('return !identical(oldWidget.violations, violations);'),
          ),
        ],
      ),
      _class(
        field,
        modifier: ClassModifier.final$,
        extend: _flutter('StatelessWidget'),
        docs: [
          '/// `$field` bridge widget (Layer 3).',
          '///',
          '/// Resolves the [FieldViolation] addressing [field] from the nearest',
          '/// [$scope] and hands it to [builder] with the field context.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('field'),
              _namedToThis('builder'),
            ]);
          }),
        ],
        fields: [
          _field('field', refer('String')),
          _field(
            'builder',
            _function(_flutter('Widget'), [
              _flutter('BuildContext'),
              _nullable(_zfa('FieldViolation')),
            ]),
          ),
        ],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              'return builder(context, '
              '$scope.violationFor(context, field));',
            ),
          ),
        ],
      ),
      Extension((e) {
        e.name = match;
        e.on = _zfa('FieldViolation');
        e.methods.add(
          _method(
            'matches',
            returns: refer('bool'),
            required: [_param('field', refer('String'))],
            body: Code('''
final normalized = path.startsWith('/') ? path.substring(1) : path;
return normalized == field ||
    normalized.startsWith('\$field/') ||
    normalized.startsWith('\$field[') ||
    normalized.endsWith('/\$field');
'''),
          ),
        );
      }),
    ],
  );
}

/// `ZfaPlatformMenuBar`: the macOS menu bar from declarative entries.
///
/// Binds Flutter's `PlatformMenuBar` (issue #740): [ZfaMenuEntry] describes a
/// menu tree once, and [toPlatform] turns it into the `PlatformMenuItem` /
/// `PlatformMenu` tree the bar renders. On a platform without a native menu
/// bar the widget renders its child unchanged (Flutter's own contract).
Library _platformMenuBar() {
  const widget = 'ZfaPlatformMenuBar';
  const entry = 'ZfaMenuEntry';
  final entryRef = refer(entry);

  return _library(
    [_flutterImport],
    [
      _class(
        entry,
        modifier: ClassModifier.final$,
        docs: [
          '/// One declarative macOS menu entry, with an optional submenu.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _namedToThis('label'),
              _namedToThis('shortcut', required: false),
              _namedToThis('onSelected', required: false),
              _namedDefault(
                'items',
                _type('List', [entryRef]),
                Code('const <$entry>[]'),
              ),
            ]);
          }),
        ],
        fields: [
          _field('label', refer('String')),
          _field('shortcut', _nullable(_flutter('MenuSerializableShortcut'))),
          _field('onSelected', _nullable(_flutter('VoidCallback'))),
          _field('items', _type('List', [entryRef])),
        ],
        methods: [
          _method(
            'toPlatform',
            returns: _flutter('PlatformMenuItem'),
            body: Code('''
if (items.isEmpty) {
  return PlatformMenuItem(
    label: label,
    shortcut: shortcut,
    onSelected: onSelected,
  );
}
return PlatformMenu(
  label: label,
  menus: [for (final item in items) item.toPlatform()],
);
'''),
          ),
        ],
      ),
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatelessWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Renders [entries] as the macOS application menu bar above [child].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('entries'),
              _namedToThis('child', required: false),
            ]);
          }),
        ],
        fields: [
          _field('entries', _type('List', [entryRef])),
          _field('child', _nullable(_flutter('Widget'))),
        ],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
return PlatformMenuBar(
  menus: [
    for (final entry in entries)
      PlatformMenu(
        label: entry.label,
        menus: entry.items.isEmpty
            ? [entry.toPlatform()]
            : [for (final item in entry.items) item.toPlatform()],
      ),
  ],
  child: child,
);
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaIntentShortcuts`: keyboard shortcuts that dispatch typed intents.
///
/// Binds Flutter's `CallbackShortcuts` to a `ZfaController` scoped by
/// `ControlledWidget` (issue #740): every activator maps to an intent
/// factory, and the intent is dispatched through the controller with the
/// widget's `ZfaContext`.
Library _intentShortcuts() {
  const widget = 'ZfaIntentShortcuts';
  final c = _typeParam('C', bound: _controllerBound());
  final intentFactory = _function(_zfa('ZorphyIntentBase'), const []);

  return _library(
    [_flutterImport, _dartAsyncImport, _zuraffaImport, _controlledWidgetImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatelessWidget'),
        types: [c],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Installs [bindings] as application shortcuts and dispatches each',
          '/// intent through the nearest `ControlledWidget` of type [C].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('bindings'),
              _namedToThis('child'),
              _namedToThis('context', required: false),
            ]);
          }),
        ],
        fields: [
          _field(
            'bindings',
            _type('Map', [_flutter('ShortcutActivator'), intentFactory]),
          ),
          _field('child', _flutter('Widget')),
          _field('context', _nullable(_zfa('ZfaContext'))),
        ],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
return CallbackShortcuts(
  bindings: {
    for (final binding in bindings.entries)
      binding.key: () {
        unawaited(
          ControlledWidget.dispatch<C>(
            context,
            binding.value(),
            ctx: this.context,
          ),
        );
      },
  },
  child: Focus(autofocus: true, child: child),
);
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaWindowScope`: the multi-window / multi-profile sharing scope.
///
/// Binds no kernel type of its own (issue #740): it is the concrete named
/// scope a desktop host mounts once per window, carrying the window id, the
/// optional profile id and the `ZfaContainer` that every window of the same
/// profile shares. `ZfaScope` stays the generic typed scope; this is the
/// desktop identity on top of it.
Library _windowScope() {
  const widget = 'ZfaWindowScope';

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// The identity of one desktop window: its [windowId], the optional',
          '/// [profileId] it belongs to, and the [container] shared by every',
          '/// window of that profile.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('windowId'),
              _namedToThis('container'),
              _namedToThis('profileId', required: false),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [
          _field('windowId', refer('String')),
          _field('profileId', _nullable(refer('String'))),
          _field('container', _zfa('ZfaContainer')),
        ],
        methods: [
          _method(
            'of',
            static: true,
            returns: _type(widget),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope =
    context.dependOnInheritedWidgetOfExactType<$widget>();
if (scope == null) {
  throw FlutterError(
    '$widget.of called outside a $widget subtree',
  );
}
return scope;
'''),
          ),
          _method(
            'maybeOf',
            static: true,
            returns: _nullable(_type(widget)),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              'return context.dependOnInheritedWidgetOfExactType<$widget>();',
            ),
          ),
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [_param('oldWidget', _type(widget))],
            body: Code('''
return oldWidget.windowId != windowId ||
    oldWidget.profileId != profileId ||
    !identical(oldWidget.container, container);
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaMarketScope`: scopes a `ZfaMarketContext` for the subtree.
Library _marketScope() {
  const widget = 'ZfaMarketScope';

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Scopes a [ZfaMarketContext] for the subtree: [of] returns it and',
          '/// rebuilds dependents when the market changes, [maybeOf] returns it',
          '/// without throwing when no scope is mounted.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('market'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [_field('market', _zfa('ZfaMarketContext'))],
        methods: [
          _method(
            'of',
            static: true,
            returns: _zfa('ZfaMarketContext'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope = context.dependOnInheritedWidgetOfExactType<$widget>();
if (scope == null) {
  throw FlutterError('$widget.of called outside a $widget subtree');
}
return scope.market;
'''),
          ),
          _method(
            'maybeOf',
            static: true,
            returns: _nullable(_zfa('ZfaMarketContext')),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              'return context\n'
              '    .dependOnInheritedWidgetOfExactType<$widget>()\n'
              '    ?.market;',
            ),
          ),
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [_param('oldWidget', _type(widget))],
            body: Code('return oldWidget.market != market;'),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaConnectivityBanner`: shows an offline banner while the link is down.
Library _connectivityBanner() {
  const widget = 'ZfaConnectivityBanner';
  const state = '_ZfaConnectivityBannerState';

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
          '/// Watches [service] and renders an offline banner while the link',
          '/// is down; [builder] overrides the default banner and receives the',
          '/// current [ZfaConnectivityState].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('service'),
              _namedToThis('builder', required: false),
            ]);
          }),
        ],
        fields: [
          _field('service', _zfa('ZfaConnectivityService')),
          _field(
            'builder',
            _nullable(
              _function(_flutter('Widget'), [
                _flutter('BuildContext'),
                _zfa('ZfaConnectivityState'),
              ]),
            ),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [_type(widget)]),
            override: true,
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        fields: [
          _field('_effect', _nullable(_zfa('ZfaEffect')), finalField: false),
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
_effect = ZfaEffect(this, _onChanged);
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget.service, widget.service)) {
  return;
}
_effect?.dispose();
_started = false;
_effect = ZfaEffect(this, _onChanged);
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
            '_onChanged',
            returns: refer('void'),
            body: Code('''
widget.service.state.value;
if (!mounted) {
  return;
}
if (_started) {
  setState(() {});
}
_started = true;
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final state = widget.service.current;
if (state.isOnline) {
  return const SizedBox.shrink();
}
final builder = widget.builder;
if (builder != null) {
  return builder(context, state);
}
return ColoredBox(
  color: const Color(0xFFFFC107),
  child: Padding(
    padding: const EdgeInsets.all(8),
    child: Text(
      state == ZfaConnectivityState.captivePortal
          ? 'Waiting for network sign-in'
          : 'Offline',
    ),
  ),
);
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaFeatureFlagBuilder`: rebuilds on the typed value of one feature flag.
Library _featureFlagBuilder() {
  const widget = 'ZfaFeatureFlagBuilder';
  const state = '_ZfaFeatureFlagBuilderState';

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
          '/// Watches [flag] through [service] and rebuilds [builder] with its',
          '/// typed value; [orElse] is the value a missing flag answers.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('service'),
              _namedToThis('flag'),
              _namedToThis('builder'),
              _namedToThis('orElse', required: false),
            ]);
          }),
        ],
        fields: [
          _field('service', _zfa('FeatureFlagService')),
          _field('flag', refer('String')),
          _field('orElse', refer('Object?')),
          _field(
            'builder',
            _function(_flutter('Widget'), [
              _flutter('BuildContext'),
              refer('Object?'),
            ]),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [_type(widget)]),
            override: true,
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        fields: [
          _field('_effect', _nullable(_zfa('ZfaEffect')), finalField: false),
          _field(
            '_value',
            refer('Object?'),
            assignment: Code('null'),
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
_effect = ZfaEffect(this, _onChanged);
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget.service, widget.service) &&
    oldWidget.flag == widget.flag &&
    oldWidget.orElse == widget.orElse) {
  return;
}
_effect?.dispose();
_started = false;
_effect = ZfaEffect(this, _onChanged);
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
            '_onChanged',
            returns: refer('void'),
            body: Code('''
final next = widget.service
    .watchFlag(widget.flag, orElse: widget.orElse)
    .value;
if (!mounted) {
  return;
}
if (_started) {
  setState(() => _value = next);
} else {
  _value = next;
}
_started = true;
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.builder(context, _value);'),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaAppVersionGate`: renders its child unless the version gate blocks.
Library _appVersionGate() {
  const widget = 'ZfaAppVersionGate';
  const state = '_ZfaAppVersionGateState';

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
          '/// Watches [gate] and renders [child] while the app version is',
          '/// accepted; a blocking status renders [blocked] (or the gate\'s own',
          '/// message key) instead.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('gate'),
              _namedToThis('child'),
              _namedToThis('blocked', required: false),
            ]);
          }),
        ],
        fields: [
          _field('gate', _zfa('AppVersionGateService')),
          _field('child', _flutter('Widget')),
          _field(
            'blocked',
            _nullable(
              _function(_flutter('Widget'), [
                _flutter('BuildContext'),
                _zfa('AppVersionStatus'),
              ]),
            ),
          ),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [_type(widget)]),
            override: true,
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        fields: [
          _field('_effect', _nullable(_zfa('ZfaEffect')), finalField: false),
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
_effect = ZfaEffect(this, _onChanged);
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget.gate, widget.gate)) {
  return;
}
_effect?.dispose();
_started = false;
_effect = ZfaEffect(this, _onChanged);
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
            '_onChanged',
            returns: refer('void'),
            body: Code('''
widget.gate.watchStatus().value;
if (!mounted) {
  return;
}
if (_started) {
  setState(() {});
}
_started = true;
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final gate = widget.gate;
if (!gate.blocksApp) {
  return widget.child;
}
final status = gate.status;
final blocked = widget.blocked;
if (blocked != null) {
  return blocked(context, status);
}
return ColoredBox(
  color: const Color(0xFFB00020),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      gate.messageKeyFor(status) ?? 'This app version is not supported',
    ),
  ),
);
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaFlightRecorderTrigger`: records Flutter errors into a flight recorder.
Library _flightRecorderTrigger() {
  const widget = 'ZfaFlightRecorderTrigger';
  const state = '_ZfaFlightRecorderTriggerState';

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
          '/// Hooks [FlutterError.onError] while mounted and records every',
          '/// error into [recorder] under [traceId], then forwards it to the',
          '/// handler it replaced. The handler is restored on teardown.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('recorder'),
              _namedToThis('traceId'),
              _namedToThis('spanId', required: false),
              _namedToThis('child'),
            ]);
          }),
        ],
        fields: [
          _field('recorder', _zfa('ZfaFlightRecorder')),
          _field('traceId', refer('String')),
          _field('spanId', _nullable(refer('String'))),
          _field('child', _flutter('Widget')),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [_type(widget)]),
            override: true,
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        fields: [
          _field(
            '_previous',
            _nullable(
              _function(refer('void'), [_flutter('FlutterErrorDetails')]),
            ),
            finalField: false,
          ),
          _field(
            '_installed',
            _nullable(
              _function(refer('void'), [_flutter('FlutterErrorDetails')]),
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
_previous = FlutterError.onError;
_installed = _onError;
FlutterError.onError = _installed;
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
final installed = _installed;
if (installed != null && identical(FlutterError.onError, installed)) {
  FlutterError.onError = _previous;
}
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
            '_onError',
            returns: refer('void'),
            required: [_param('details', _flutter('FlutterErrorDetails'))],
            body: Code('''
widget.recorder.recordFailure(
  AppFailure.from(details.exception, details.stack),
  traceId: widget.traceId,
  spanId: widget.spanId,
);
final previous = _previous;
if (previous != null) {
  previous(details);
} else {
  FlutterError.presentError(details);
}
'''),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaComputeBuilder<I, O>`: runs one computation on the compute pool.
Library _computeBuilder() {
  const widget = 'ZfaComputeBuilder';
  const state = '_ZfaComputeBuilderState';
  final i = _typeParam('I');
  final o = _typeParam('O');
  final outcome = _type('Result', [o, _zfa('AppFailure')]);
  final snapshot = _type('AsyncSnapshot', [outcome]);
  final widgetType = _type(widget, [i, o]);

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [i, o],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Runs [work] over [input] on [pool] and rebuilds [builder] with the',
          '/// resulting snapshot; [zfaContext] carries the ambient execution',
          '/// context so the pool can observe cancellation.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('pool'),
              _namedToThis('input'),
              _namedToThis('work'),
              _namedToThis('builder'),
              _namedToThis('zfaContext', required: false),
            ]);
          }),
        ],
        fields: [
          _field('pool', _zfa('ZfaComputePool')),
          _field('input', i),
          _field('work', _function(o, [i])),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), snapshot]),
          ),
          _field('zfaContext', _nullable(_zfa('ZfaContext'))),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return _ZfaComputeBuilderState<I, O>();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        types: [i, o],
        docs: [
          '/// The public state of [ZfaComputeBuilder], so a harness can name it.',
        ],
        fields: [
          _field(
            '_future',
            _nullable(_type('Future', [outcome])),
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
_future = _run();
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget.pool, widget.pool) &&
    identical(oldWidget.input, widget.input) &&
    identical(oldWidget.work, widget.work) &&
    identical(oldWidget.zfaContext, widget.zfaContext)) {
  return;
}
setState(() => _future = _run());
'''),
          ),
          _method(
            '_run',
            returns: _type('Future', [outcome]),
            body: Code(
              'return widget.pool.run(\n'
              '  widget.input,\n'
              '  widget.work,\n'
              '  context: widget.zfaContext,\n'
              ');',
            ),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              'return FutureBuilder<Result<O, AppFailure>>(\n'
              '  future: _future,\n'
              '  builder: widget.builder,\n'
              ');',
            ),
          ),
        ],
      ),
    ],
  );
}

/// The root widget test for [bridge] (issue #740), emitted into the
/// `zuraffa_flutter` package's own `test/` tree.
///
/// Every bridge gets a compile-level contract test naming it through the
/// package barrel, and the bridges with a Flutter-only constructor additionally
/// get a mount test that exercises their real behavior. A bridge whose
/// dependencies are durable-runtime objects (a store adapter, a bootstrap) is
/// covered by the contract test only: constructing a fake of a kernel
/// interface in generated code would be a second, drifting definition of it.
Library flutterBridgeTestLibrary(WidgetBridgeDescriptor bridge) {
  final widget = bridge.widgetClass;
  final smoke = _bridgeSmokeTest(widget);
  return _library(
    [
      Directive.import('package:flutter_test/flutter_test.dart'),
      if (_bridgeTestUsesWidgets(widget))
        Directive.import('package:flutter/widgets.dart'),
      if (widget == 'ZuraffaAppRunner') Directive.import(_dartAsync),
      Directive.import('package:zuraffa_flutter/zuraffa_flutter.dart'),
    ],
    [
      Method((m) {
        m.name = 'main';
        m.body = Code('''
test('$widget is exported from the zuraffa_flutter barrel', () {
  const Type bridge = $widget;
  expect(bridge, isNotNull);
});
$smoke
''');
      }),
    ],
  );
}

/// Whether the emitted test for [widget] renders Flutter widgets.
bool _bridgeTestUsesWidgets(String widget) => const {
  'ZfaSignalBuilder',
  'CleanView',
  'FlutterUncaughtErrorBridge',
  'ZfaScope',
  'ZfaFormField',
  'ZuraffaAppRunner',
  'ZfaMarketScope',
  'ZfaConnectivityBanner',
}.contains(widget);

/// The mount test for [widget], or an empty string when it has none.
String _bridgeSmokeTest(String widget) => switch (widget) {
  'ZfaSignalBuilder' =>
    '''
testWidgets('ZfaSignalBuilder rebuilds when its signal changes', (
  tester,
) async {
  final signal = ZfaSignal<int>(Object(), 0);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaSignalBuilder<int>(
        signal: signal,
        builder: (context, value) => Text('value \$value'),
      ),
    ),
  );
  expect(find.text('value 0'), findsOneWidget);
  signal.value = 1;
  await tester.pump();
  expect(find.text('value 1'), findsOneWidget);
});
''',
  'CleanView' =>
    '''
testWidgets('CleanView renders the idle and ready slots', (tester) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: CleanView<int>(
        slice: const AsyncSliceIdle<int>(),
        ready: (context, data) => Text('ready \$data'),
        empty: (context) => const Text('empty'),
      ),
    ),
  );
  expect(find.text('empty'), findsOneWidget);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: CleanView<int>(
        slice: AsyncSlice.ready(data: 1, isRefreshing: false),
        ready: (context, data) => Text('ready \$data'),
      ),
    ),
  );
  expect(find.text('ready 1'), findsOneWidget);
});
''',
  'FlutterUncaughtErrorBridge' =>
    '''
testWidgets('FlutterUncaughtErrorBridge renders its child', (tester) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: FlutterUncaughtErrorBridge(child: const Text('body')),
    ),
  );
  expect(find.text('body'), findsOneWidget);
});
''',
  'ZfaScope' =>
    '''
testWidgets('ZfaScope exposes its value to the subtree', (tester) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaScope<int>(
        value: 7,
        child: Builder(
          builder: (context) => Text('\${ZfaScope.of<int>(context)}'),
        ),
      ),
    ),
  );
  expect(find.text('7'), findsOneWidget);
});
''',
  'ZfaFormField' =>
    '''
testWidgets('ZfaFormField binds the matching violation', (tester) async {
  const violations = <FieldViolation>[
    FieldViolation(path: '/email', expected: 'String', actual: 'int'),
  ];
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaViolationScope(
        violations: violations,
        child: ZfaFormField(
          field: 'email',
          builder: (context, violation) =>
              Text(violation == null ? 'ok' : 'invalid'),
        ),
      ),
    ),
  );
  expect(find.text('invalid'), findsOneWidget);
});
''',
  'ZuraffaAppRunner' =>
    '''
testWidgets('ZuraffaAppRunner renders loading while boot is pending', (
  tester,
) async {
  final completer = Completer<Result<ZuraffaBootstrap, AppFailure>>();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZuraffaAppRunner(
        bootstrap: () => completer.future,
        loading: (context) => const Text('booting'),
        builder: (context, bootstrap) => const SizedBox.shrink(),
      ),
    ),
  );
  expect(find.text('booting'), findsOneWidget);
});
''',
  'ZfaMarketScope' =>
    '''
testWidgets('ZfaMarketScope exposes its market to the subtree', (tester) async {
  const market = ZfaMarketContext(
    languageTag: 'en',
    countryCode: 'US',
    currencyCode: 'USD',
    timeZoneId: 'UTC',
    isRtl: false,
  );
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaMarketScope(
        market: market,
        child: Builder(
          builder: (context) => Text(ZfaMarketScope.of(context).countryCode),
        ),
      ),
    ),
  );
  expect(find.text('US'), findsOneWidget);
});
''',
  'ZfaConnectivityBanner' =>
    '''
testWidgets('ZfaConnectivityBanner follows the link state', (tester) async {
  final service = ZfaConnectivityService(
    initial: ZfaConnectivityState.offline,
  );
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaConnectivityBanner(service: service),
    ),
  );
  expect(find.text('Offline'), findsOneWidget);
  service.update(ZfaConnectivityState.wifi);
  await tester.pump();
  expect(find.text('Offline'), findsNothing);
});
''',
  _ => '',
};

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

/// The `dart:async` import directive (subscriptions, timers, `unawaited`).
final Directive _dartAsyncImport = Directive.import(_dartAsync);

/// The `dart:ui` import directive for the desktop exit response.
final Directive _appExitImport = Directive.import(
  _dartUi,
  show: ['AppExitResponse'],
);

/// The sibling `ControlledWidget` bridge library.
///
/// `ZfaIntentShortcuts` dispatches through the controller the nearest
/// `ControlledWidget` scopes, and each bridge is emitted as its own library
/// under `lib/src/bridges/`, so the reference needs this relative import.
final Directive _controlledWidgetImport = Directive.import(
  'controlled_widget.dart',
);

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
Reference _nullable(Reference inner) {
  if (inner is TypeReference) {
    return inner.rebuild((t) => t.isNullable = true);
  }
  if (inner is FunctionType) {
    return inner.rebuild((f) => f.isNullable = true);
  }
  // `refer(...)` builds the base [Reference], which carries no nullability
  // flag of its own: widen it to a [TypeReference] so `T?` is expressible.
  return TypeReference(
    (t) => t
      ..symbol = inner.symbol
      ..url = inner.url
      ..isNullable = true,
  );
}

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

/// A named parameter [name] of [type] with an inline default [value],
/// forwarded to the field of the same name.
Parameter _namedDefault(String name, Reference type, Code value) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..toThis = true
    ..type = type
    ..defaultTo = value,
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

/// A getter named [name] returning [returns], with [body].
Method _getter(String name, Reference returns, Code body) => Method((m) {
  m.name = name;
  m.type = MethodType.getter;
  m.returns = returns;
  m.body = body;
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
