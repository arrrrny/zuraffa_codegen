/// The market, connectivity and feature-flag bridges of
/// [flutterBridgeLibrary] (issue #789), kept in a part of the same library
/// so every bridge shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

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
    [_flutterImport, _flutterSchedulerImport, _zuraffaImport],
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
          '///',
          '/// Without a [builder], [offlineMessage] and [signInPausedMessage]',
          '/// replace the English fallbacks, so an app can resolve its own',
          '/// localized copy for each state.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('service'),
              _namedToThis('builder', required: false),
              _namedToThis('offlineMessage', required: false),
              _namedToThis('signInPausedMessage', required: false),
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
          _field('offlineMessage', _nullable(refer('String'))),
          _field('signInPausedMessage', _nullable(refer('String'))),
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
            body: Block.of([
              refer('super').property('initState').call([]).statement,
              refer('_effect')
                  .assign(
                    refer('ZfaEffect')
                        .newInstance([refer('this'), refer('_onChanged')]),
                  )
                  .statement,
            ]),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code(
              '\nsuper.didUpdateWidget(oldWidget);\nif (identical(oldWidget.service, widget.service)) {\n  return;\n}\n_effect?.dispose();\n_started = false;\n_effect = ZfaEffect(this, _onChanged);\n',
            ),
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
            '_onChanged',
            returns: refer('void'),
            body: Code(
              '\nwidget.service.state.value;\nif (!mounted) {\n  return;\n}\nif (_started) {\n  _rebuild();\n}\n_started = true;\n',
            ),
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
          ? (widget.signInPausedMessage ?? 'Waiting for network sign-in')
          : (widget.offlineMessage ?? 'Offline'),
    ),
  ),
);
'''),
          ),
          _rebuild(
            'A connectivity change written while the tree is building must not call\n'
            '  // setState synchronously: the framework answers\n'
            '  // "setState() or markNeedsBuild() called during build". Defer one frame.',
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
    [_flutterImport, _flutterSchedulerImport, _zuraffaImport],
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
          _field('_value', refer('Object?'), finalField: false),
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
            body: Block.of([
              refer('super').property('initState').call([]).statement,
              refer('_effect')
                  .assign(
                    refer('ZfaEffect')
                        .newInstance([refer('this'), refer('_onChanged')]),
                  )
                  .statement,
            ]),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code(
              '\nsuper.didUpdateWidget(oldWidget);\nif (identical(oldWidget.service, widget.service) &&\n    oldWidget.flag == widget.flag &&\n    oldWidget.orElse == widget.orElse) {\n  return;\n}\n_effect?.dispose();\n_started = false;\n_effect = ZfaEffect(this, _onChanged);\n',
            ),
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
            '_onChanged',
            returns: refer('void'),
            body: Code(
              '\nfinal next = widget.service\n    .watchFlag(widget.flag, orElse: widget.orElse)\n    .value;\nif (!mounted) {\n  return;\n}\nif (_started) {\n  if (next != _value) {\n    _value = next;\n    _rebuild();\n  }\n} else {\n  _value = next;\n}\n_started = true;\n',
            ),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.builder(context, _value);'),
          ),
          _rebuild(
            'A feature-flag change written while the tree is building must not call\n'
            '  // setState synchronously: the framework answers\n'
            '  // "setState() or markNeedsBuild() called during build". Defer one frame.',
          ),
        ],
      ),
    ],
  );
}
