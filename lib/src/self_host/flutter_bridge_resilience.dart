/// The app-version gate, flight-recorder and compute bridges of
/// [flutterBridgeLibrary] (issue #789), kept in a part of the same library
/// so every bridge shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

/// `ZfaAppVersionGate`: renders its child unless the version gate blocks.
Library _appVersionGate() {
  const widget = 'ZfaAppVersionGate';
  const state = '_ZfaAppVersionGateState';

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
  setState(() {});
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
        ],
      ),
    ],
  );
}

/// `ZfaFlightRecorderTrigger`: records Flutter errors into a flight recorder.
Library _flightRecorderTrigger() {
  const widget = 'ZfaFlightRecorderTrigger';
  const state = '_ZfaFlightRecorderTriggerState';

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
        fields: [
          _field(
            '_previous',
            _nullable(
              _function(refer('void'), [_flutter('FlutterErrorDetails')]),
            ),
            finalField: false,
          ),
          _field(
            '_installed',
            _nullable(
              _function(refer('void'), [_flutter('FlutterErrorDetails')]),
            ),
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
_previous = FlutterError.onError;
_installed = _onError;
FlutterError.onError = _installed;
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
final installed = _installed;
if (installed != null && identical(FlutterError.onError, installed)) {
  FlutterError.onError = _previous;
}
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
            '_onError',
            returns: refer('void'),
            required: [_param('details', _flutter('FlutterErrorDetails'))],
            body: Code('''
widget.recorder.recordFailure(
  AppFailure.from(details.exception, details.stack),
  traceId: widget.traceId,
  spanId: widget.spanId,
);
final previous = _previous;
if (previous != null) {
  previous(details);
} else {
  FlutterError.presentError(details);
}
'''),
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
