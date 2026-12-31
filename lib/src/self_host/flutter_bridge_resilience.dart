/// The app-version gate, flight-recorder and compute bridges of
/// [flutterBridgeLibrary] (issue #789), kept in a part of the same library
/// so every bridge shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

/// `ZfaAppVersionGate`: renders its child unless the version gate blocks.
Library _appVersionGate() {
  const widget = 'ZfaAppVersionGate';
  const state = '_ZfaAppVersionGateState';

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
  _rebuild();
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
          _rebuild(
            'An app version status written while the tree is building must not call\n'
            '  // setState synchronously: the framework answers\n'
            '  // "setState() or markNeedsBuild() called during build". Defer one frame.',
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
  const chain = '_ZfaFlightRecorderTriggerChain';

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
          '///',
          '/// Mounted triggers share one chain, so a trigger disposed out of',
          '/// order is removed from it immediately and the pre-mount handler',
          '/// is restored verbatim once none remain.',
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
            '_forwardError',
            returns: refer('void'),
            required: [_param('details', _flutter('FlutterErrorDetails'))],
            body: Code('''
widget.recorder.recordFailure(
  AppFailure.from(details.exception, details.stack),
  traceId: widget.traceId,
  spanId: widget.spanId,
);
'''),
          ),
        ],
      ),
      _flightRecorderTriggerChainClass(state),
    ],
  );
}

/// The shared single-global handler chain every [`state`] registers into: one
/// dispatcher that reaches each mounted trigger and then the handler captured
/// before the first trigger mounted, restored verbatim once the last unregisters.
Class _flightRecorderTriggerChainClass(String state) => Class((c) {
  c.name = '_ZfaFlightRecorderTriggerChain';
  c.modifier = ClassModifier.final$;
  c.docs.addAll([
    '/// The shared handler chain for [ZfaFlightRecorderTrigger].',
    '///',
    '/// One dispatcher reaches every mounted trigger and then the handler',
    '/// captured before the first trigger mounted; when the last trigger',
    '/// unregisters the dispatcher is removed and that handler restored',
    '/// verbatim, so a trigger disposed out of order never stays installed.',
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
      '_original',
      _nullable(_function(refer('void'), [_flutter('FlutterErrorDetails')])),
      static: true,
      finalField: false,
    ),
    _field(
      '_hooked',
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
if (!_hooked) {
  _original = FlutterError.onError;
  FlutterError.onError = _dispatch;
  _hooked = true;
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
if (_hooked && _states.isEmpty) {
  FlutterError.onError = _original;
  _hooked = false;
}
'''),
    ),
    _method(
      '_dispatch',
      static: true,
      returns: refer('void'),
      required: [_param('details', _flutter('FlutterErrorDetails'))],
      body: Code('''
for (final s in List<$state>.of(_states).reversed) {
  s._forwardError(details);
}
final original = _original;
if (original != null) {
  original(details);
} else {
  FlutterError.presentError(details);
}
'''),
    ),
  ]);
});

