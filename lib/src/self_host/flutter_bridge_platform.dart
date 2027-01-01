/// The uncaught-error, scope, app-lifecycle and window bridges of
/// [flutterBridgeLibrary], kept in a part of the same library so
/// every bridge shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

/// `FlutterUncaughtErrorBridge`: routes uncaught errors into `AppFailure`.
Library _uncaughtErrorBridge() {
  const widget = 'FlutterUncaughtErrorBridge';
  const state = '_FlutterUncaughtErrorBridgeState';
  const chain = '_FlutterUncaughtErrorBridgeChain';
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
          '///',
          '/// Mounted bridges share one chain, so a bridge disposed out of order',
          '/// is removed from it immediately and the pre-mount handlers are',
          '/// restored verbatim once none remain.',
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
            body: Code('return $state();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [_type(widget)]),
        methods: [
          _method(
            'initState',
            returns: refer('void'),
            override: true,
            body: Code('\nsuper.initState();\n$chain._register(this);\n'),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('\n$chain._unregister(this);\nsuper.dispose();\n'),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.child;'),
          ),
          _method(
            '_forwardFlutterError',
            returns: refer('void'),
            required: [_param('details', _flutter('FlutterErrorDetails'))],
            body: Code(
              '\nwidget.onFailure?.call(\n  AppFailure.from(details.exception, details.stack),\n);\n',
            ),
          ),
          _method(
            '_forwardPlatformError',
            returns: refer('void'),
            required: [
              _param('error', refer('Object')),
              _param('stack', _flutter('StackTrace')),
            ],
            body: Code(
              '\nwidget.onFailure?.call(AppFailure.from(error, stack));\n',
            ),
          ),
        ],
      ),
      _uncaughtErrorChainClass(state),
    ],
  );
}

/// The shared handler chain every [`state`] registers into: one dispatcher per
/// global that reaches each mounted state and then the handler captured before
/// the first bridge mounted, and a restore to that captured handler once the
/// last state unregisters. A bridge disposed out of order unregisters
/// immediately, so it never forwards and never leaves a disposed handler
/// installed.
Class _uncaughtErrorChainClass(String state) => Class((c) {
  c.name = '_FlutterUncaughtErrorBridgeChain';
  c.modifier = ClassModifier.final$;
  c.docs.addAll([
    '/// The shared handler chain for [FlutterUncaughtErrorBridge].',
    '///',
    '/// One dispatcher per global reaches every mounted state and then the',
    '/// handler captured before the first bridge mounted; when the last state',
    '/// unregisters the dispatcher is removed and the captured handler restored',
    '/// verbatim, so a bridge disposed out of order never stays installed.',
  ]);
  c.fields.addAll([
    _field(
      '_states',
      _type('List', [_type(state)]),
      assignment: Code('<$state>[]'),
      static: true,
      finalField: true,
    ),
    _field(
      '_flutterOriginal',
      _nullable(_function(refer('void'), [_flutter('FlutterErrorDetails')])),
      static: true,
      finalField: false,
    ),
    _field(
      '_platformOriginal',
      _nullable(
        _function(refer('bool'), [refer('Object'), _flutter('StackTrace')]),
      ),
      static: true,
      finalField: false,
    ),
    _field(
      '_flutterHooked',
      refer('bool'),
      assignment: Code('false'),
      static: true,
      finalField: false,
    ),
    _field(
      '_platformHooked',
      refer('bool'),
      assignment: Code('false'),
      static: true,
      finalField: false,
    ),
  ]);
  c.methods.addAll([
    _method(
      '_register',
      static: true,
      returns: refer('void'),
      required: [_param('s', _type(state))],
      body: Code(
        '\nif (!_flutterHooked) {\n  _flutterOriginal = FlutterError.onError;\n  FlutterError.onError = _dispatchFlutter;\n  _flutterHooked = true;\n}\nif (!_platformHooked) {\n  _platformOriginal = PlatformDispatcher.instance.onError;\n  PlatformDispatcher.instance.onError = _dispatchPlatform;\n  _platformHooked = true;\n}\n_states.add(s);\n',
      ),
    ),
    _method(
      '_unregister',
      static: true,
      returns: refer('void'),
      required: [_param('s', _type(state))],
      body: Code(
        '\n_states.removeWhere((candidate) => identical(candidate, s));\n_restoreIfIdle();\n',
      ),
    ),
    _method(
      '_restoreIfIdle',
      static: true,
      returns: refer('void'),
      body: Code(
        '\nif (_flutterHooked && _states.isEmpty) {\n  FlutterError.onError = _flutterOriginal;\n  _flutterHooked = false;\n}\nif (_platformHooked && _states.isEmpty) {\n  PlatformDispatcher.instance.onError = _platformOriginal;\n  _platformHooked = false;\n}\n',
      ),
    ),
    _method(
      '_dispatchFlutter',
      static: true,
      returns: refer('void'),
      required: [_param('details', _flutter('FlutterErrorDetails'))],
      body: Code(
        '\nfor (final s in List<$state>.of(_states).reversed) {\n  s._forwardFlutterError(details);\n}\nfinal original = _flutterOriginal;\nif (original != null) {\n  original(details);\n} else {\n  FlutterError.presentError(details);\n}\n',
      ),
    ),
    _method(
      '_dispatchPlatform',
      static: true,
      returns: refer('bool'),
      required: [
        _param('error', refer('Object')),
        _param('stack', _flutter('StackTrace')),
      ],
      body: Code(
        '\nfor (final s in List<$state>.of(_states).reversed) {\n  s._forwardPlatformError(error, stack);\n}\nfinal original = _platformOriginal;\nreturn original != null ? original(error, stack) : _states.isNotEmpty;\n',
      ),
    ),
  ]);
});

/// `ZfaScope<T>`: a minimal typed `InheritedWidget` scope.
///
/// This is the sixth bridge (issue #554): the smallest typed scope a view can
/// read, with no third-party state-management or dependency-injection package behind it.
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
          '/// subtree through [of] and [maybeOf], with no third-party',
          '/// state-management or dependency-injection package.',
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
            body: Code(
              '\nsuper.initState();\n_listener = AppLifecycleListener(\n  onStateChange: _onStateChange,\n  onExitRequested: _onExitRequested,\n);\n',
            ),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code(
              '\n_listener?.dispose();\n_listener = null;\nsuper.dispose();\n',
            ),
          ),
          _method(
            '_onStateChange',
            returns: refer('void'),
            required: [_param('state', _flutter('AppLifecycleState'))],
            body: Code(
              '\nif (state == AppLifecycleState.paused ||\n    state == AppLifecycleState.detached) {\n  unawaited(_flush());\n}\n',
            ),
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
