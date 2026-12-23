/// The clean-view and app-runner bridges of [flutterBridgeLibrary],
/// kept in a part of the same library so every bridge shares the one
/// set of code_builder helpers.
part of 'flutter_bridges.dart';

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
    [_dartAsyncImport, _flutterImport, _foundationImport, _zuraffaImport],
    [
      _class(
        'ZfaXrayUiRegistrar',
        abstract: true,
        modifier: ClassModifier.interface,
        docs: [
          '/// The neutral X-Ray UI attach point [$widget] drives.',
          '///',
          '/// The contract is declared here, never in `zuraffa_ui`: the UI',
          '/// kit depends on this package, so this package importing it back',
          '/// would be a cycle. A consumer supplies an implementation that',
          '/// owns its live UI driver, and the runner only owns the lifecycle.',
          '///',
          '/// Both calls happen only when `!kReleaseMode`, so a release build',
          '/// folds them away with the branch that guards them.',
        ],
        methods: [
          _method(
            'attach',
            returns: refer('void'),
            docs: [
              '/// Starts the UI driver; called once when the runner mounts.',
            ],
          ),
          _method(
            'detach',
            returns: refer('void'),
            docs: [
              '/// Stops the UI driver; called once when the runner disposes.',
            ],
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
          '///',
          '/// [xrayRegistrar] is the optional X-Ray UI attach point: the runner',
          '/// calls it when it mounts and tears it down when it disposes, only',
          '/// outside a release build (`!kReleaseMode`, so debug and profile',
          '/// attach and a release build folds the calls away).',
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
              _namedToThis('xrayRegistrar', required: false),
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
          _field('xrayRegistrar', _nullable(_type('ZfaXrayUiRegistrar'))),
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
          _field(
            '_retrying',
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
if (!kReleaseMode) {
  widget.xrayRegistrar?.attach();
}
unawaited(_run());
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (identical(oldWidget.xrayRegistrar, widget.xrayRegistrar)) {
  return;
}
if (!kReleaseMode) {
  oldWidget.xrayRegistrar?.detach();
  widget.xrayRegistrar?.attach();
}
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
            '_disposeBootstrap',
            returns: _type('Future', [refer('void')]),
            required: [_param('bootstrap', _zfa('ZuraffaBootstrap'))],
            body: Code('''
return bootstrap.dispose().catchError((Object error, StackTrace stack) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'zuraffa_flutter',
      context: ErrorDescription(
        'while disposing the ZuraffaAppRunner bootstrap',
      ),
    ),
  );
});
'''),
            docs: [
              '/// Disposes [bootstrap] without leaking a failure into the zone.',
              '///',
              '/// The returned future never completes with an error: a throwing',
              '/// dispose is reported through [FlutterError.reportError]',
              '/// instead of becoming an unhandled asynchronous error.',
            ],
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
if (!kReleaseMode) {
  try {
    widget.xrayRegistrar?.detach();
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'zuraffa_flutter',
        context: ErrorDescription('while detaching the X-Ray UI driver'),
      ),
    );
  }
}
_generation++;
final bootstrap = _bootstrap;
_bootstrap = null;
if (bootstrap != null) {
  _pendingDispose = _disposeBootstrap(bootstrap);
}
super.dispose();
'''),
          ),
          _method(
            '_retry',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code('''
if (_retrying) {
  return;
}
_retrying = true;
try {
  final bootstrap = _bootstrap;
  _bootstrap = null;
  _generation++;
  if (bootstrap != null) {
    _pendingDispose = _disposeBootstrap(bootstrap);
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
} finally {
  _retrying = false;
}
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
