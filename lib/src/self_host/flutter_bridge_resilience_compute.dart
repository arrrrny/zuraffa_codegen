part of 'flutter_bridges.dart';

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
