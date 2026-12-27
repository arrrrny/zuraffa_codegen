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
            body: Code('''
super.initState();
$chain._register(this);
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
$chain._unregister(this);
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
            '_forwardFlutterError',
            returns: refer('void'),
            required: [_param('details', _flutter('FlutterErrorDetails'))],
            body: Code('''
widget.onFailure?.call(
  AppFailure.from(details.exception, details.stack),
);
'''),
          ),
          _method(
            '_forwardPlatformError',
            returns: refer('void'),
            required: [
              _param('error', refer('Object')),
              _param('stack', _flutter('StackTrace')),
            ],
            body: Code('''
widget.onFailure?.call(AppFailure.from(error, stack));
'''),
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
      _nullable(_function(refer('bool'), [refer('Object'), _flutter('StackTrace')])),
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
      body: Code('''
if (!_flutterHooked) {
  _flutterOriginal = FlutterError.onError;
  FlutterError.onError = _dispatchFlutter;
  _flutterHooked = true;
}
if (!_platformHooked) {
  _platformOriginal = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = _dispatchPlatform;
  _platformHooked = true;
}
_states.add(s);
'''),
    ),
    _method(
      '_unregister',
      static: true,
      returns: refer('void'),
      required: [_param('s', _type(state))],
      body: Code('''
_states.removeWhere((candidate) => identical(candidate, s));
_restoreIfIdle();
'''),
    ),
    _method(
      '_restoreIfIdle',
      static: true,
      returns: refer('void'),
      body: Code('''
if (_flutterHooked && _states.isEmpty) {
  FlutterError.onError = _flutterOriginal;
  _flutterHooked = false;
}
if (_platformHooked && _states.isEmpty) {
  PlatformDispatcher.instance.onError = _platformOriginal;
  _platformHooked = false;
}
'''),
    ),
    _method(
      '_dispatchFlutter',
      static: true,
      returns: refer('void'),
      required: [_param('details', _flutter('FlutterErrorDetails'))],
      body: Code('''
for (final s in List<$state>.of(_states).reversed) {
  s._forwardFlutterError(details);
}
final original = _flutterOriginal;
if (original != null) {
  original(details);
} else {
  FlutterError.presentError(details);
}
'''),
    ),
    _method(
      '_dispatchPlatform',
      static: true,
      returns: refer('bool'),
      required: [
        _param('error', refer('Object')),
        _param('stack', _flutter('StackTrace')),
      ],
      body: Code('''
for (final s in List<$state>.of(_states).reversed) {
  s._forwardPlatformError(error, stack);
}
final original = _platformOriginal;
return original != null ? original(error, stack) : _states.isNotEmpty;
'''),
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
