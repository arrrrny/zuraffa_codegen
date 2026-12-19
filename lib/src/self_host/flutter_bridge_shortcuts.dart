part of 'flutter_bridges.dart';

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
