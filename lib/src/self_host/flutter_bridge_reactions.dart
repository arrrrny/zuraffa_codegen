/// The reaction-listener bridge of [flutterBridgeLibrary], kept in a part
/// of the same library so every bridge shares the one set of code_builder
/// helpers.
part of 'flutter_bridges.dart';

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
    [_flutterImport, _dartAsyncImport, _zuraffaImport, _cleanViewImport],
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
          _field('_lastIntent', refer('Object?'), finalField: false),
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
    identical(oldWidget.handler, widget.handler) &&
    identical(oldWidget.context, widget.context)) {
  return;
}
// A re-subscribe re-delivers the current intent. A bus/intents change must
// not have it dropped by the stale _lastIntent (issue #187); the reset is
// scoped to those dispatch inputs. A handler-closure or context-only
// re-subscribe must NOT refire an unchanged intent (pinned by 'does not
// refire an unchanged intent' and 'uses an updated context'), so those stay
// deduped.
if (!identical(oldWidget.bus, widget.bus) ||
    !identical(oldWidget.intents, widget.intents)) {
  _lastIntent = null;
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
            '_runIntent',
            returns: _type('Future', [refer('void')]),
            required: [
              _param('intent', refer('Object?')),
              _param('runContext', _zfa('ZfaContext')),
            ],
            async: true,
            body: Code('''
try {
  final result = await widget.bus.run(
    intent,
    runContext,
    handler: widget.handler,
  );
  if (!mounted) {
    return;
  }
  widget.onRun?.call(result);
} on Object catch (error, stackTrace) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'zuraffa_flutter',
      context: ErrorDescription('while running a ZfaReactionListener intent'),
    ),
  );
}
'''),
          ),
          _method(
            '_onIntent',
            returns: refer('void'),
            body: Code('''
final intent = widget.intents.value;
if (intent == _lastIntent) {
  return;
}
_lastIntent = intent;
if (intent == null) {
  return;
}
final runContext = widget.context ?? CleanView.of(context);
unawaited(_runIntent(intent, runContext));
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
          '/// context so the pool can observe cancellation. Each run derives a',
          '/// child of it (or a fresh root when it is absent), and that child is',
          '/// cancelled when the run is superseded or the widget unmounts, so',
          '/// stale work stops consuming pool slots.',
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
          _field('_context', _nullable(_zfa('ZfaContext')), finalField: false),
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
// input carries value equality; pool, work and zfaContext are compared by
// identity: a new closure means a new computation.
if (identical(oldWidget.pool, widget.pool) &&
    oldWidget.input == widget.input &&
    identical(oldWidget.work, widget.work) &&
    identical(oldWidget.zfaContext, widget.zfaContext)) {
  return;
}
setState(() {
  _future = _run();
});
'''),
          ),
          _method(
            '_cancel',
            returns: refer('void'),
            body: Code('''
final context = _context;
_context = null;
context?.cancellation.cancel('ZfaComputeBuilder superseded the run');
'''),
          ),
          _method(
            '_run',
            returns: _type('Future', [outcome]),
            body: Code('''
_cancel();
final parent = widget.zfaContext;
final context = parent == null ? ZfaContext.root() : parent.child();
_context = context;
return widget.pool.run(
  widget.input,
  widget.work,
  context: context,
);
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_cancel();
super.dispose();
'''),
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
