/// The app-runner bridge of [flutterBridgeLibrary], kept in a part of the
/// same library so every bridge shares the one set of code_builder helpers.
/// kept in a part of the same library so every bridge shares the one
/// set of code_builder helpers.
part of 'flutter_bridges.dart';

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
          '///',
          '/// [xrayLifecycleEnabled] is the test seam: when non-null it replaces',
          '/// the `!kReleaseMode` default, so a debug test can drive the release',
          '/// path (or a forced debug path) without a release build. Each lifecycle',
          '/// call is caught and reported independently, and the runner tracks the',
          '/// registrar it actually attached so a failed detach cannot wedge the',
          '/// replacement or leave `dispose()` detaching the wrong registrar.',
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
              _namedToThis('xrayLifecycleEnabled', required: false),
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
          _field(
            'xrayLifecycleEnabled',
            _nullable(_function(refer('bool'), [])),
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
          _field(
            '_retrying',
            refer('bool'),
            assignment: Code('false'),
            finalField: false,
          ),
          _field(
            '_attachedRegistrar',
            _nullable(_type('ZfaXrayUiRegistrar')),
            finalField: false,
          ),
        ],
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code(
              '\nsuper.initState();\nif (_xrayActive()) {\n  _attachXray(widget.xrayRegistrar);\n}\nunawaited(_run());\n',
            ),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code(
              '\nsuper.didUpdateWidget(oldWidget);\nif (!_xrayActive()) {\n  _detachXray(_attachedRegistrar);\n  _attachedRegistrar = null;\n  return;\n}\nfinal previous = oldWidget.xrayRegistrar;\nfinal next = widget.xrayRegistrar;\nif (identical(previous, next) && identical(_attachedRegistrar, next)) {\n  return;\n}\nif (identical(previous, next)) {\n  // The registrar is unchanged but a previous detach failed and the\n  // replacement attach never ran: re-attach to recover instead of\n  // early-returning and leaving the attachment missing.\n  _attachXray(next);\n  return;\n}\n_detachXray(_attachedRegistrar);\n_attachedRegistrar = null;\n_attachXray(next);\n',
            ),
          ),
          _method(
            '_run',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code(
              '\nfinal generation = ++_generation;\nfinal pending = _pendingDispose;\n_pendingDispose = null;\nif (pending != null) {\n  await pending;\n}\nif (!mounted || generation != _generation) {\n  return;\n}\ntry {\n  final result = await widget.bootstrap();\n  if (!mounted || generation != _generation) {\n    final stale = result.valueOrNull;\n    if (stale != null) {\n      await _disposeBootstrap(stale);\n    }\n    return;\n  }\n  setState(() {\n    _result = result;\n    _bootstrap = result.valueOrNull;\n  });\n} on Object catch (error, stack) {\n  if (!mounted || generation != _generation) {\n    return;\n  }\n  setState(() {\n    _result = Result<ZuraffaBootstrap, AppFailure>.err(\n      AppFailure.from(error, stack),\n    );\n  });\n}\n',
            ),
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
            body: Code(
              '\nif (_xrayActive()) {\n  _detachXray(_attachedRegistrar);\n  _attachedRegistrar = null;\n}\n_generation++;\nfinal bootstrap = _bootstrap;\n_bootstrap = null;\nif (bootstrap != null) {\n  _pendingDispose = _disposeBootstrap(bootstrap);\n}\nsuper.dispose();\n',
            ),
          ),
          _method(
            '_xrayActive',
            returns: refer('bool'),
            body: Code(
              'return widget.xrayLifecycleEnabled?.call() ?? !kReleaseMode;',
            ),
            docs: [
              '/// Whether the X-Ray lifecycle calls run: the test seam when one is',
              '/// supplied, otherwise the release build default `!kReleaseMode`.',
            ],
          ),
          _method(
            '_attachXray',
            returns: refer('void'),
            required: [
              _param('registrar', _nullable(_type('ZfaXrayUiRegistrar'))),
            ],
            body: Code('''
if (registrar == null) {
  _attachedRegistrar = null;
  return;
}
try {
  registrar.attach();
  _attachedRegistrar = registrar;
} on Object catch (error, stack) {
  // A throwing attach leaves the runner with nothing tracked as attached;
  // the registrar must be idempotent so a later re-attach is safe.
  _attachedRegistrar = null;
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'zuraffa_flutter',
      context: ErrorDescription('while attaching the X-Ray UI driver'),
    ),
  );
}
'''),
            docs: [
              '/// Attaches [registrar] and tracks it as the attached registrar.',
              '/// A throwing attach is reported and treated as not attached; it',
              '/// never propagates into the widget lifecycle.',
            ],
          ),
          _method(
            '_detachXray',
            returns: refer('void'),
            required: [
              _param('registrar', _nullable(_type('ZfaXrayUiRegistrar'))),
            ],
            body: Code('''
if (registrar == null) {
  return;
}
try {
  registrar.detach();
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
'''),
            docs: [
              '/// Detaches [registrar], reporting a failure instead of propagating',
              '/// it, so a throwing detach never blocks a replacement attach.',
            ],
          ),
          _method(
            '_retry',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code(
              '\nif (_retrying) {\n  return;\n}\n_retrying = true;\ntry {\n  final bootstrap = _bootstrap;\n  _bootstrap = null;\n  _generation++;\n  if (bootstrap != null) {\n    _pendingDispose = _disposeBootstrap(bootstrap);\n  }\n  final pending = _pendingDispose;\n  _pendingDispose = null;\n  if (pending != null) {\n    await pending;\n  }\n  if (!mounted) {\n    return;\n  }\n  setState(() {\n    _result = null;\n  });\n  await _run();\n} finally {\n  _retrying = false;\n}\n',
            ),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              '\nfinal result = _result;\nif (result == null) {\n  return widget.loading?.call(context) ?? const SizedBox.shrink();\n}\nreturn result.fold(\n  (bootstrap) => $scope(\n    container: bootstrap.container,\n    child: widget.router?.call(context, bootstrap) ??\n        widget.builder!(context, bootstrap),\n  ),\n  (failure) =>\n      widget.error?.call(context, failure, _retry) ?? const SizedBox.shrink(),\n);\n',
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
