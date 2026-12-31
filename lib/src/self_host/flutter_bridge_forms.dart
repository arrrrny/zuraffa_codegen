/// The sync-status, form-field, menu-bar and shortcut bridges of
/// [flutterBridgeLibrary], kept in a part of the same library so
/// every bridge shares the one set of code_builder helpers.
part of 'flutter_bridges.dart';

/// `ZfaSyncStatusBuilder<T, K>`: the outbox's pending depth and conflicts.
///
/// Binds `ZfaSyncOutbox.pendingCount` / `onEnqueued` and
/// `ZfaSyncWorker.lastConflicts` (issue #740): an enqueue refreshes the status
/// immediately, a timer re-reads the depth, and the conflict listener keeps
/// the latest drain's conflicts. Every subscription is dropped on unmount.
Library _syncStatusBuilder() {
  const widget = 'ZfaSyncStatusBuilder';
  const state = '_ZfaSyncStatusBuilderState';
  const status = 'ZfaSyncStatus';
  final t = _typeParam('T', bound: _zfa('ZorphyEntityBase', [refer('K')]));
  final k = _typeParam('K');
  final tRef = refer('T');
  final kRef = refer('K');
  final widgetType = _type(widget, [tRef, kRef]);
  final slice = _zfa('AsyncSlice', [_type(status)]);

  return _library(
    [_dartAsyncImport, _flutterImport, _zuraffaImport],
    [
      _class(
        status,
        modifier: ClassModifier.final$,
        docs: ['/// A snapshot of the durable sync queue.'],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _namedToThis('pending'),
              _namedToThis('conflicts'),
            ]);
          }),
        ],
        fields: [
          _field('pending', refer('int')),
          _field('conflicts', refer('int')),
        ],
        methods: [
          _getter(
            'isDrained',
            refer('bool'),
            Code('return pending == 0 && conflicts == 0;'),
          ),
        ],
      ),
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatefulWidget'),
        types: [t, k],
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Watches [outbox] (and [worker] when one is supplied) and hands',
          '/// [builder] the [AsyncSlice] of the sync queue [$status].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('outbox'),
              _namedToThis('worker', required: false),
              _namedToThis('builder'),
              _namedDefault('interval', Code('const Duration(seconds: 1)')),
            ]);
          }),
        ],
        fields: [
          _field('outbox', _zfa('ZfaSyncOutbox', [tRef, kRef])),
          _field('worker', _nullable(_zfa('ZfaSyncWorker', [tRef, kRef]))),
          _field(
            'builder',
            _function(_flutter('Widget'), [_flutter('BuildContext'), slice]),
          ),
          _field('interval', _type('Duration')),
        ],
        methods: [
          _method(
            'createState',
            returns: _type('State', [widgetType]),
            override: true,
            body: Code('return $state<T, K>();'),
          ),
        ],
      ),
      _class(
        state,
        modifier: ClassModifier.final$,
        extend: _type('State', [widgetType]),
        types: [t, k],
        fields: [
          _field('_timer', _nullable(_type('Timer')), finalField: false),
          _field(
            '_stopEnqueued',
            _nullable(_function(refer('void'), const [])),
            finalField: false,
          ),
          _field(
            '_stopConflict',
            _nullable(_function(refer('void'), const [])),
            finalField: false,
          ),
          _field(
            '_slice',
            slice,
            assignment: Code('const AsyncSliceLoading()'),
            finalField: false,
          ),
          _field(
            '_refreshingGeneration',
            _nullable(refer('int')),
            finalField: false,
          ),
          _field(
            '_queuedGeneration',
            _nullable(refer('int')),
            finalField: false,
          ),
          _field(
            '_generation',
            refer('int'),
            assignment: Code('0'),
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
if (widget.interval <= Duration.zero) { throw ArgumentError.value(widget.interval, 'interval', 'must be greater than zero'); }
_stopEnqueued = widget.outbox.onEnqueued(_refresh);
final worker = widget.worker;
if (worker != null) {
  _stopConflict = worker.onConflict((_) => _refresh());
}
unawaited(_refresh());
_timer = Timer.periodic(widget.interval, (_) => unawaited(_refresh()));
'''),
          ),
          _method(
            'didUpdateWidget',
            returns: refer('void'),
            override: true,
            required: [_param('oldWidget', widgetType)],
            body: Code('''
super.didUpdateWidget(oldWidget);
if (widget.interval <= Duration.zero) { throw ArgumentError.value(widget.interval, 'interval', 'must be greater than zero'); }
if (identical(oldWidget.outbox, widget.outbox) &&
    identical(oldWidget.worker, widget.worker) &&
    oldWidget.interval == widget.interval) {
  return;
}
_generation++;
_timer?.cancel();
_timer = null;
_stopEnqueued?.call();
_stopEnqueued = null;
_stopConflict?.call();
_stopConflict = null;
_stopEnqueued = widget.outbox.onEnqueued(_refresh);
final worker = widget.worker;
if (worker != null) {
  _stopConflict = worker.onConflict((_) => _refresh());
}
unawaited(_refresh());
_timer = Timer.periodic(widget.interval, (_) => unawaited(_refresh()));
'''),
          ),
          _method(
            'dispose',
            returns: refer('void'),
            override: true,
            body: Code(
              '\n_timer?.cancel();\n_timer = null;\n_generation++;\n_stopEnqueued?.call();\n_stopEnqueued = null;\n_stopConflict?.call();\n_stopConflict = null;\nsuper.dispose();\n',
            ),
          ),
          _method(
            '_refresh',
            returns: _type('Future', [refer('void')]),
            async: true,
            body: Code(
              '\nfinal generation = _generation;\nif (_refreshingGeneration == generation) {\n  _queuedGeneration = generation;\n  return;\n}\n_refreshingGeneration = generation;\n_queuedGeneration = null;\ntry {\n  final pending = await widget.outbox.pendingCount;\n  if (!mounted || generation != _generation) {\n    return;\n  }\n  final conflicts = widget.worker?.lastConflicts.length ?? 0;\n  final current = _slice;\n  if (current is AsyncSliceReady<ZfaSyncStatus> &&\n      current.data.pending == pending &&\n      current.data.conflicts == conflicts) {\n    return;\n  }\n  setState(() {\n    _slice = AsyncSlice.ready(\n      data: $status(\n        pending: pending,\n        conflicts: conflicts,\n      ),\n      isRefreshing: false,\n    );\n  });\n} on Object catch (error, stack) {\n  if (!mounted || generation != _generation) {\n    return;\n  }\n  setState(() {\n    _slice = AsyncSlice.failed(failure: AppFailure.from(error, stack));\n  });\n} finally {\n  if (_refreshingGeneration == generation) {\n    _refreshingGeneration = null;\n    if (_queuedGeneration == generation && mounted) {\n      _queuedGeneration = null;\n      unawaited(_refresh());\n    }\n  }\n}\n',
            ),
          ),
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code('return widget.builder(context, _slice);'),
          ),
        ],
      ),
    ],
  );
}

/// `ZfaFormField`: a typed `FieldViolation` binding for one form field.
///
/// Binds the boundary's `FieldViolation` (issue #740): a `ZfaViolationScope`
/// carries a form's violations, and a field builder receives only the
/// violation whose JSON-pointer path addresses it.
Library _formField() {
  const scope = 'ZfaViolationScope';
  const field = 'ZfaFormField';
  const match = 'ZfaFieldViolationMatch';

  return _library(
    [_flutterImport, _zuraffaImport],
    [
      _class(
        scope,
        modifier: ClassModifier.final$,
        extend: _flutter('InheritedWidget'),
        docs: [
          '/// The form violations the nearest [$field] descendants read.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('violations'),
              _superNamed('child'),
            ]);
          }),
        ],
        fields: [
          _field('violations', _type('List', [_zfa('FieldViolation')])),
        ],
        methods: [
          _method(
            'of',
            static: true,
            returns: _type('List', [_zfa('FieldViolation')]),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              '\nfinal scope =\n    context.dependOnInheritedWidgetOfExactType<$scope>();\nreturn scope?.violations ?? const <FieldViolation>[];\n',
            ),
          ),
          _method(
            'violationFor',
            static: true,
            returns: _nullable(_zfa('FieldViolation')),
            required: [
              _param('context', _flutter('BuildContext')),
              _param('field', refer('String')),
            ],
            body: Code(
              '\nfor (final violation in of(context)) {\n  if (violation.matches(field)) {\n    return violation;\n  }\n}\nreturn null;\n',
            ),
          ),
          _method(
            'updateShouldNotify',
            override: true,
            returns: refer('bool'),
            required: [_param('oldWidget', _type(scope))],
            body: Code('return !identical(oldWidget.violations, violations);'),
          ),
        ],
      ),
      _class(
        field,
        modifier: ClassModifier.final$,
        extend: _flutter('StatelessWidget'),
        docs: [
          '/// `$field` bridge widget (Layer 3).',
          '///',
          '/// Resolves the [FieldViolation] addressing [field] from the nearest',
          '/// [$scope] and hands it to [builder] with the field context.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('field'),
              _namedToThis('builder'),
            ]);
          }),
        ],
        fields: [
          _field('field', refer('String')),
          _field(
            'builder',
            _function(_flutter('Widget'), [
              _flutter('BuildContext'),
              _nullable(_zfa('FieldViolation')),
            ]),
          ),
        ],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              'return builder(context, '
              '$scope.violationFor(context, field));',
            ),
          ),
        ],
      ),
      Extension((e) {
        e.name = match;
        e.on = _zfa('FieldViolation');
        e.methods.add(
          _method(
            'matches',
            returns: refer('bool'),
            required: [_param('field', refer('String'))],
            body: Code('''
final normalized = path.startsWith('/') ? path.substring(1) : path;
final normField = field.startsWith('/') ? field.substring(1) : field;
return normalized == normField ||
    normalized.startsWith('\$normField/') ||
    normalized.startsWith('\$normField[');
'''),
          ),
        );
      }),
    ],
  );
}

/// `ZfaPlatformMenuBar`: the macOS menu bar from declarative entries.
///
/// Binds Flutter's `PlatformMenuBar` (issue #740): [ZfaMenuEntry] describes a
/// menu tree once, and [toPlatform] turns it into the `PlatformMenuItem` /
/// `PlatformMenu` tree the bar renders. On a platform without a native menu
/// bar the widget renders its child unchanged (Flutter's own contract).
Library _platformMenuBar() {
  const widget = 'ZfaPlatformMenuBar';
  const entry = 'ZfaMenuEntry';
  final entryRef = refer(entry);

  return _library(
    [_flutterImport],
    [
      _class(
        entry,
        modifier: ClassModifier.final$,
        docs: [
          '/// One declarative macOS menu entry, with an optional submenu.',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _namedToThis('label'),
              _namedToThis('shortcut', required: false),
              _namedToThis('onSelected', required: false),
              _namedDefault('items', Code('const <$entry>[]')),
            ]);
          }),
        ],
        fields: [
          _field('label', refer('String')),
          _field('shortcut', _nullable(_flutter('MenuSerializableShortcut'))),
          _field('onSelected', _nullable(_flutter('VoidCallback'))),
          _field('items', _type('List', [entryRef])),
        ],
        methods: [
          _method(
            'toPlatform',
            returns: _flutter('PlatformMenuItem'),
            body: Code(
              '\nif (items.isEmpty) {\n  return PlatformMenuItem(\n    label: label,\n    shortcut: shortcut,\n    onSelected: onSelected,\n  );\n}\nreturn PlatformMenu(\n  label: label,\n  menus: [for (final item in items) item.toPlatform()],\n);\n',
            ),
          ),
        ],
      ),
      _class(
        widget,
        modifier: ClassModifier.final$,
        extend: _flutter('StatelessWidget'),
        docs: [
          '/// `$widget` bridge widget (Layer 3).',
          '///',
          '/// Renders [entries] as the macOS application menu bar above [child].',
        ],
        constructors: [
          Constructor((c) {
            c.constant = true;
            c.optionalParameters.addAll([
              _key(),
              _namedToThis('entries'),
              _namedToThis('child', required: false),
            ]);
          }),
        ],
        fields: [
          _field('entries', _type('List', [entryRef])),
          _field('child', _nullable(_flutter('Widget'))),
        ],
        methods: [
          _method(
            'build',
            override: true,
            returns: _flutter('Widget'),
            required: [_param('context', _flutter('BuildContext'))],
            body: Code(
              '\nreturn PlatformMenuBar(\n  menus: [\n    for (final entry in entries)\n      PlatformMenu(\n        label: entry.label,\n        menus: entry.items.isEmpty\n            ? [entry.toPlatform()]\n            : [for (final item in entry.items) item.toPlatform()],\n      ),\n  ],\n  child: child,\n);\n',
            ),
          ),
        ],
      ),
    ],
  );
}
