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
            body: Code(
              '\nsuper.initState();\n_effect = ZfaEffect(this, _onChanged);\n',
            ),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', _type(widget))],
            body: Code(
              '\nsuper.didUpdateWidget(oldWidget);\nif (identical(oldWidget.gate, widget.gate)) {\n  return;\n}\n_effect?.dispose();\n_started = false;\n_effect = ZfaEffect(this, _onChanged);\n',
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
              '\nwidget.gate.watchStatus().value;\nif (!mounted) {\n  return;\n}\nif (_started) {\n  _rebuild();\n}\n_started = true;\n',
            ),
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
            '_forwardError',
            returns: refer('void'),
            required: [_param('details', _flutter('FlutterErrorDetails'))],
            body: Code(
              '\nwidget.recorder.recordFailure(\n  AppFailure.from(details.exception, details.stack),\n  traceId: widget.traceId,\n  spanId: widget.spanId,\n);\n',
            ),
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
      body: Code(
        '\nif (!_hooked) {\n  _original = FlutterError.onError;\n  FlutterError.onError = _dispatch;\n  _hooked = true;\n}\n_states.add(s);\n',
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
        '\nif (_hooked && _states.isEmpty) {\n  FlutterError.onError = _original;\n  _hooked = false;\n}\n',
      ),
    ),
    _method(
      '_dispatch',
      static: true,
      returns: refer('void'),
      required: [_param('details', _flutter('FlutterErrorDetails'))],
      body: Code(
        '\nfor (final s in List<$state>.of(_states).reversed) {\n  s._forwardError(details);\n}\nfinal original = _original;\nif (original != null) {\n  original(details);\n} else {\n  FlutterError.presentError(details);\n}\n',
      ),
    ),
  ]);
});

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
            body: Code('\nsuper.initState();\n_future = _run();\n'),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code(
              '\nsuper.didUpdateWidget(oldWidget);\n// input carries value equality; pool, work and zfaContext are compared by\n// identity: a new closure means a new computation.\nif (identical(oldWidget.pool, widget.pool) &&\n    oldWidget.input == widget.input &&\n    identical(oldWidget.work, widget.work) &&\n    identical(oldWidget.zfaContext, widget.zfaContext)) {\n  return;\n}\nsetState(() {\n  _future = _run();\n});\n',
            ),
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
            body: Code(
              '\n_cancel();\nfinal parent = widget.zfaContext;\nfinal context = parent == null ? ZfaContext.root() : parent.child();\n_context = context;\nreturn widget.pool.run(\n  widget.input,\n  widget.work,\n  context: context,\n);\n',
            ),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('\n_cancel();\nsuper.dispose();\n'),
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
