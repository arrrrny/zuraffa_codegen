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
            // The effect is NOT created here: _onIntent calls
            // CleanView.of(context) (an inherited-widget read) when no explicit
            // context is given, which is invalid during initState and drops the
            // initial intent. Initialize once from didChangeDependencies instead.
            // (issue #2665 defect 1)
            body: Code('\nsuper.initState();\n'),
          ),
          _method(
            'didChangeDependencies',
            returns: refer('void'),
            override: true,
            body: Code(
              '\nsuper.didChangeDependencies();\n'
              'if (_effect == null) {\n'
              '  _effect = ZfaEffect(this, _onIntent);\n'
              '}\n',
            ),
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
            body: Code(
              '\n_effect?.dispose();\n_effect = null;\nsuper.dispose();\n',
            ),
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
            body: Code(
              '\nfinal intent = widget.intents.value;\nif (intent == _lastIntent) {\n  return;\n}\n_lastIntent = intent;\nif (intent == null) {\n  return;\n}\nfinal runContext = widget.context ?? CleanView.of(context);\nunawaited(_runIntent(intent, runContext));\n',
            ),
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
