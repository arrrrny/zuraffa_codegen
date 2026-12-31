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
              _namedDefault('autofocus', Code('false')),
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
          _field('autofocus', _flutter('bool')),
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
        try {
          unawaited(
            ControlledWidget.dispatch<C>(
              context,
              binding.value(),
              ctx: this.context,
            )
                .then<void>((_) {})
                .catchError((Object error, StackTrace stack) {
                  FlutterError.reportError(FlutterErrorDetails(
                    exception: error,
                    stack: stack,
                    library: 'zuraffa_flutter',
                    context: ErrorDescription(
                      'while dispatching a ZfaIntentShortcuts intent',
                    ),
                  ));
                }),
          );
        } on Object catch (error, stack) {
          FlutterError.reportError(FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'zuraffa_flutter',
            context: ErrorDescription(
              'while dispatching a ZfaIntentShortcuts intent',
            ),
          ));
        }
      },
  },
  child: Focus(autofocus: autofocus, child: child),
);
'''),
          ),
        ],
      ),
    ],
  );
}
