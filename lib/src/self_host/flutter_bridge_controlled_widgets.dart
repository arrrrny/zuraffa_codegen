/// The controlled-widget bridge of [flutterBridgeLibrary], kept in a part
/// of the same library so every bridge shares the one set of code_builder
/// helpers.
part of 'flutter_bridges.dart';

/// `ControlledWidget<C>`: scopes a controller and rebuilds on its state.
Library _controlledWidget() {
  const widget = 'ControlledWidget';
  const state = '_ControlledWidgetState';
  const scope = '_ControlledWidgetScope';
  final c = _typeParam('C', bound: _controllerBound());
  final cRef = refer('C');
  final widgetType = _type(widget, [cRef]);

  return _library(
    [_cleanViewImport, _flutterImport, _flutterSchedulerImport, _zuraffaImport],
    [
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [c],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Exposes a [ZfaController] to the subtree through [of] and rebuilds',
          '/// [builder] whenever the controller\'s state signal changes.',
          '///',
          '/// [ControlledWidget.create] owns its controller: it is created once',
          '/// in `didChangeDependencies` (so the `create(context)` callback may',
          '/// read inherited widgets, which `initState` forbids) and disposed',
          '/// on unmount. [ControlledWidget.value] borrows a controller the',
          '/// parent owns and never disposes it.',
        ],
        constructors: [
          // Two redirecting constructors over one generative target: an
          // initializing formal takes the FIELD's nullable type, so
          // `this.create` / `this.controller` on the public constructors
          // would widen their required, non-null parameters to nullable
          // (zuraffa_codegen#1223). The target owns the nullable fields; the
          // public parameters stay non-null.
          Constructor((cc) {
            cc.name = 'create';
            cc.constant = true;
            cc.optionalParameters.addAll([
              _namedParam('key', _nullable(_flutter('Key'))),
              _named('create', _function(cRef, [_flutter('BuildContext')])),
              _named(
                'builder',
                _function(_flutter('Widget'), [_flutter('BuildContext'), cRef]),
              ),
            ]);
            cc.initializers.add(
              Code('this._(key: key, create: create, builder: builder)'),
            );
          }),
          Constructor((cc) {
            cc.name = 'value';
            cc.constant = true;
            cc.optionalParameters.addAll([
              _namedParam('key', _nullable(_flutter('Key'))),
              _named('controller', cRef),
              _named(
                'builder',
                _function(_flutter('Widget'), [_flutter('BuildContext'), cRef]),
              ),
            ]);
            cc.initializers.add(
              Code(
                'this._(key: key, controller: controller, builder: builder)',
              ),
            );
          }),
          Constructor((cc) {
            cc.name = '_';
            cc.constant = true;
            cc.optionalParameters.addAll([
              _key(),
              _namedToThis('controller', required: false),
              _namedToThis('create', required: false),
              _namedToThis('builder'),
            ]);
          }),
        ],
        fields: [
          _field('controller', _nullable(_type('C'))),
          _field(
            'create',
            _nullable(_function(cRef, [_flutter('BuildContext')])),
          ),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), cRef]),
          ),
        ],
        methods: [
          _method(
            'of',
            static: true,
            types: [_typeParam('C', bound: _controllerBound())],
            returns: refer('C'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final scope = context
    .dependOnInheritedWidgetOfExactType<$scope<C>>();
if (scope == null) {
  throw FlutterError(
    'ControlledWidget.of called outside a ControlledWidget subtree',
  );
}
return scope.controller;
'''),
            docs: [
              '/// The controller scoped by the nearest [ControlledWidget].',
            ],
          ),
          _method(
            'dispatch',
            static: true,
            types: [_typeParam('C', bound: _controllerBound())],
            returns: _type('Future', [
              _zfa('Result', [refer('Object?'), _zfa('AppFailure')]),
            ]),
            required: [
              _param('context', _flutter('BuildContext')),
              _param('intent', _zfa('ZorphyIntentBase')),
            ],
            named: [_namedParam('ctx', _nullable(_zfa('ZfaContext')))],
            body: Code(
              'return of<C>(context).dispatch(intent, ctx ?? CleanView.of(context));',
            ),
            docs: ['/// Dispatches [intent] against the scoped controller.'],
          ),
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return _ControlledWidgetState<C>();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        types: [_typeParam('C', bound: _controllerBound())],
        fields: [
          _field('_controller', _nullable(_type('C')), finalField: false),
          _field(
            '_ownsController',
            refer('bool'),
            assignment: Code('false'),
            finalField: false,
          ),
          _field('_effect', _nullable(_zfa('ZfaEffect')), finalField: false),
          _field(
            '_started',
            refer('bool'),
            assignment: Code('false'),
            finalField: false,
          ),
          _field(
            '_created',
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
if (widget.create == null) {
  _bind();
}
'''),
          ),
          _method(
            'didChangeDependencies',
            returns: refer('void'),
            override: true,
            body: Code('''
super.didChangeDependencies();
if (_created || widget.create == null) {
  return;
}
_created = true;
_bind();
'''),
            docs: [
              '/// Creates an owned controller here rather than in `initState`:',
              '/// `create(context)` may depend on an inherited widget, and',
              '/// `BuildContext.dependOnInheritedWidgetOfExactType` must not be',
              '/// called from `initState`. The `_created` guard keeps it once.',
            ],
          ),
          _method(
            '_bind',
            returns: refer('void'),
            body: Code('''
final previous = _controller;
final owned = _ownsController;
final create = widget.create;
if (create != null) {
  _controller = create(context);
  _ownsController = true;
} else {
  _controller = widget.controller;
  _ownsController = false;
}
if (owned && !identical(previous, _controller)) {
  previous?.dispose();
}
_effect?.dispose();
_started = false;
_effect = ZfaEffect(this, _onChanged);
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if ((oldWidget.create != null) == (widget.create != null) &&
    identical(oldWidget.controller, widget.controller)) {
  return;
}
if (widget.create != null) {
  _created = true;
}
_bind();
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code('''
_effect?.dispose();
_effect = null;
if (_ownsController) {
  _controller?.dispose();
}
_controller = null;
super.dispose();
'''),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('''
final controller = _controller!;
return $scope<C>(
  controller: controller,
  child: widget.builder(context, controller),
);
'''),
          ),
          _method(
            '_onChanged',
            returns: refer('void'),
            body: Code('''
_controller?.state.value;
if (!mounted) {
  return;
}
if (_started) {
  _rebuild();
}
_started = true;
'''),
          ),
          _rebuild(
            'A controller signal written while the tree is building must not call\n'
            '  // setState synchronously: the framework answers\n'
            '  // "setState() or markNeedsBuild() called during build". Defer one frame.',
          ),
        ],
      ),
      _class(
        scope,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        types: [_typeParam('C', bound: _controllerBound())],
        constructors: [
          Constructor((cc) {
            cc.constant = true;
            cc.optionalParameters.addAll([
              _namedToThis('controller'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [_field('controller', refer('C'))],
        methods: [
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [
              _param('oldWidget', _type(scope, [refer('C')])),
            ],
            body: Code('return !identical(oldWidget.controller, controller);'),
          ),
        ],
      ),
    ],
  );
}
