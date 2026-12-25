part of 'zuraffa_flutter_testing.dart';

/// Emits the live X-Ray driver (`ZfaFlutterXrayDriver`, zuraffa_flutter#110
/// / #1709) and its widget test into `package:zuraffa_flutter`.
///
/// The driver walks the live `WidgetsBinding.instance.rootElement` tree across
/// routes and `Overlay`s and injects real gestures by direct hit-test dispatch
/// (`GestureBinding.hitTestInView` + per-target `handleEvent`, the
/// zuraffa_ui#282 path) / `EditableTextState`, so it
/// runs against a RUNNING app with no `flutter_test` in the production import
/// graph. Every entry point is a no-op in `kReleaseMode`; a release build that
/// never references the driver tree-shakes it completely.
extension ZuraffaFlutterTestingXray on ZuraffaFlutterTestingEmitter {
  /// The emitted live driver library.
  String _xrayFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [
        Directive.import('dart:async'),
        Directive.import('package:flutter/foundation.dart'),
        Directive.import('package:flutter/gestures.dart'),
        Directive.import('package:flutter/widgets.dart'),
        Directive.import('zfa_e2e_driver.dart'),
      ],
      [
        Class((c) {
          c
            ..name = 'ZfaFlutterXrayDriver'
            ..modifier = ClassModifier.final$
            ..docs.addAll([
              '/// The live Flutter widget-tree walker and gesture injector '
                  '(zuraffa_flutter#110).',
              '///',
              '/// Walks the running app\'s widget tree across every route and '
                  '`Overlay`, resolving each contract-addressed node\'s bounds, '
                  'text and state, and injects real pointer gestures and text '
                  'edits so Flutter\'s gesture arena, focus and validation run '
                  'exactly as for a human. Every entry point is a no-op in '
                  '`kReleaseMode`; a release build that does not reference the '
                  'driver tree-shakes it completely.',
            ]);
          c
            ..fields.add(
              Field(
                (f) => f
                  ..name = '_nextPointer'
                  ..type = refer('int')
                  ..docs.addAll([
                    '/// Monotonic pointer id, so down/up pairs stay distinct.',
                  ])
                  ..static = true
                  ..assignment = Code('100'),
              ),
            )
            ..fields.add(
              _field(
                '_hitTests',
                'Map<int, HitTestResult>',
                assignment: '<int, HitTestResult>{}',
                static: true,
                docs: [
                  '/// Per-pointer hit-test path, cached on down and reused on '
                      'move/up (zuraffa_ui#282).',
                ],
              ),
            )
            ..constructors.add(_constructor(constant: true));
          c.methods.addAll([
            _method(
              'tree',
              returns: 'Future<List<ZfaE2eNode>>',
              async: true,
              docs: [
                '/// The live tree, depth first, or empty in `kReleaseMode`.',
              ],
              body: r'''
    if (kReleaseMode) return const <ZfaE2eNode>[];
    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return const <ZfaE2eNode>[];
    final nodes = <ZfaE2eNode>[];
    _walk(root, nodes, <String, Element>{});
    return nodes;''',
            ),
            _method(
              'tap',
              returns: 'Future<void>',
              async: true,
              required: [_positional('contractId', 'String')],
              docs: ['/// Taps [contractId] with a real primary-button tap.'],
              body: r'''
    if (kReleaseMode) return;
    final element = _index()[contractId];
    if (element == null) {
      throw StateError('no contract node "$contractId" in the live tree');
    }
    final pointer = _nextPointer++;
    await _pointer(element, down: true, pointer: pointer);
    await WidgetsBinding.instance.endOfFrame;
    await _pointer(element, down: false, pointer: pointer);
    await WidgetsBinding.instance.endOfFrame;''',
            ),
            _method(
              'longPress',
              returns: 'Future<void>',
              async: true,
              required: [_positional('contractId', 'String')],
              docs: [
                '/// Holds a primary button down through several frames, then '
                    'releases — the live long-press hold (zuraffa_flutter#110).',
              ],
              body: r'''
    if (kReleaseMode) return;
    final element = _index()[contractId];
    if (element == null) {
      throw StateError('no contract node "$contractId" in the live tree');
    }
    final pointer = _nextPointer++;
    await _pointer(element, down: true, pointer: pointer);
    await Future<void>.delayed(kLongPressTimeout);
    await _pointer(element, down: false, pointer: pointer);
    await WidgetsBinding.instance.endOfFrame;''',
            ),
            _method(
              'enterText',
              returns: 'Future<void>',
              async: true,
              required: [
                _positional('contractId', 'String'),
                _positional('text', 'String'),
              ],
              docs: [
                '/// Types [text] into the editable field behind [contractId] '
                    'through `EditableTextState.userUpdateTextEditingValue`, so '
                    'the field\'s controller and validation run for real.',
              ],
              body: r'''
    if (kReleaseMode) return;
    final element = _index()[contractId];
    if (element == null) {
      throw StateError('no contract node "$contractId" in the live tree');
    }
    final state = _editableTextState(element);
    if (state == null) {
      throw StateError('"$contractId" is not an editable text field');
    }
    final newValue = state.textEditingValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    state.userUpdateTextEditingValue(newValue, SelectionChangedCause.keyboard);''',
            ),
            _method(
              'scrollIntoView',
              returns: 'Future<void>',
              async: true,
              required: [_positional('contractId', 'String')],
              docs: [
                '/// Scrolls the nearest `Scrollable` so [contractId] is '
                    'visible, via `Scrollable.ensureVisible`.',
              ],
              body: r'''
    if (kReleaseMode) return;
    final element = _index()[contractId];
    if (element == null) {
      throw StateError('no contract node "$contractId" in the live tree');
    }
    await Scrollable.ensureVisible(
      element,
      alignment: 0.5,
      duration: Duration.zero,
    );
    await WidgetsBinding.instance.endOfFrame;''',
            ),
            _method(
              'waitIdle',
              returns: 'Future<void>',
              async: true,
              docs: [
                '/// Waits until the scheduler has no frames queued — frame '
                    'settle, never a wall-clock sleep.',
              ],
              body: r'''
    if (kReleaseMode) return;
    final binding = WidgetsBinding.instance;
    var rounds = 0;
    while (binding.hasScheduledFrame && rounds < 64) {
      await binding.endOfFrame;
      rounds++;
    }
    await binding.endOfFrame;''',
            ),
            _method(
              '_walk',
              returns: 'void',
              static: true,
              required: [
                _positional('element', 'Element'),
                _positional('nodes', 'List<ZfaE2eNode>'),
                _positional('byId', 'Map<String, Element>'),
              ],
              body: r'''
    final contractId = _contractIdOf(element);
    if (contractId != null) {
      byId.putIfAbsent(contractId, () => element);
      nodes.add(_nodeFor(element, contractId));
    }
    element.visitChildren((child) {
      _walk(child, nodes, byId);
    });''',
            ),
            _method(
              '_contractIdOf',
              returns: 'String?',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    String? idFromKey(Key? key) {
      if (key is ValueKey<String>) {
        final value = key.value;
        if (value.startsWith('contract:')) {
          return value.substring('contract:'.length);
        }
        if (value.startsWith('zfa:')) {
          return value.substring('zfa:'.length);
        }
        if (value.startsWith('zfa.')) {
          return value.substring('zfa.'.length);
        }
      }
      return null;
    }

    final byKey = idFromKey(element.widget.key);
    if (byKey != null) return byKey;
    final widget = element.widget;
    if (widget is Semantics) {
      final properties = widget.properties;
      final label = properties.label ?? properties.tooltip;
      if (label != null) {
        if (label.startsWith('contract:')) {
          return label.substring('contract:'.length);
        }
        if (label.startsWith('zfa:')) {
          return label.substring('zfa:'.length);
        }
        if (label.startsWith('zfa.')) {
          return label.substring('zfa.'.length);
        }
      }
    }
    return null;''',
            ),
            _method(
              '_nodeFor',
              returns: 'ZfaE2eNode',
              static: true,
              required: [
                _positional('element', 'Element'),
                _positional('contractId', 'String'),
              ],
              body: r'''
    final box = _renderBoxOf(element);
    ZfaE2eRect? bounds;
    if (box != null) {
      final origin = box.localToGlobal(Offset.zero);
      bounds = ZfaE2eRect(
        left: origin.dx,
        top: origin.dy,
        width: box.size.width,
        height: box.size.height,
      );
    }
    return ZfaE2eNode(
      contractId: contractId,
      text: _textOf(element),
      enabled: _enabledOf(element),
      visible: _visibleOf(element),
      bounds: bounds,
    );''',
            ),
            _method(
              '_renderBoxOf',
              returns: 'RenderBox?',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    var render = element.renderObject;
    while (render != null && render is! RenderBox) {
      render = render.parent;
    }
    return render is RenderBox ? render : null;''',
            ),
            _method(
              '_textOf',
              returns: 'String?',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    final widget = element.widget;
    if (widget is EditableText) return widget.controller.text;
    if (widget is Text) return widget.data ?? widget.textSpan?.toPlainText();
    if (widget is Semantics) {
      final properties = widget.properties;
      return properties.label ?? properties.tooltip;
    }
    return null;''',
            ),
            _method(
              '_enabledOf',
              returns: 'bool',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    final widget = element.widget;
    if (widget is Semantics) return widget.properties.enabled ?? true;
    return true;''',
            ),
            _method(
              '_visibleOf',
              returns: 'bool',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    final box = _renderBoxOf(element);
    if (box == null) return false;
    return box.attached && box.size != Size.zero;''',
            ),
            _method(
              '_editableTextState',
              returns: 'EditableTextState?',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    if (element.widget is EditableText && element is StatefulElement) {
      final state = element.state;
      if (state is EditableTextState) return state;
    }
    for (final child in _descendants(element)) {
      if (child.widget is EditableText && child is StatefulElement) {
        final state = child.state;
        if (state is EditableTextState) return state;
      }
    }
    return null;''',
            ),
            _method(
              '_descendants',
              returns: 'Iterable<Element>',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    final found = <Element>[];
    element.visitChildren((child) {
      found.add(child);
      found.addAll(_descendants(child));
    });
    return found;''',
            ),
            _method(
              '_pointer',
              returns: 'Future<void>',
              static: true,
              async: true,
              required: [_positional('element', 'Element')],
              optional: [
                _named('pointer', 'int', required: true),
                _named('down', 'bool', required: true),
              ],
              body: r'''
    final box = _renderBoxOf(element);
    if (box == null) return;
    final position = box.localToGlobal(box.size.center(Offset.zero));
    final event = down
        ? PointerDownEvent(
            pointer: pointer,
            position: position,
            buttons: kPrimaryButton,
          )
        : PointerUpEvent(
            pointer: pointer,
            position: position,
            buttons: 0,
          );
    _dispatch(event);''',
            ),
            _method(
              '_dispatch',
              returns: 'void',
              static: true,
              required: [_positional('event', 'PointerEvent')],
              body: r'''
    final binding = GestureBinding.instance;
    final hitTestResult = _hitTestFor(event, binding);
    if (hitTestResult == null) return;
    WidgetsBinding.instance.mouseTracker.updateWithEvent(
      event,
      event is PointerMoveEvent ? null : hitTestResult,
    );
    for (final entry in hitTestResult.path) {
      try {
        entry.target.handleEvent(event.transformed(entry.transform), entry);
      } catch (exception, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: exception,
            stack: stack,
            library: 'zuraffa xray',
            context: ErrorDescription(
              'while dispatching an X-Ray pointer event',
            ),
          ),
        );
      }
    }''',
            ),
            _method(
              '_hitTestFor',
              returns: 'HitTestResult?',
              static: true,
              required: [
                _positional('event', 'PointerEvent'),
                _positional('binding', 'GestureBinding'),
              ],
              body: r'''
    if (event is PointerDownEvent ||
        event is PointerSignalEvent ||
        event is PointerHoverEvent ||
        event is PointerPanZoomStartEvent) {
      final result = HitTestResult();
      binding.hitTestInView(result, event.position, event.viewId);
      if (event is PointerDownEvent || event is PointerPanZoomStartEvent) {
        _hitTests[event.pointer] = result;
      }
      return result;
    }
    if (event is PointerUpEvent ||
        event is PointerCancelEvent ||
        event is PointerPanZoomEndEvent) {
      return _hitTests.remove(event.pointer);
    }
    if (event.down || event is PointerPanZoomUpdateEvent) {
      return _hitTests[event.pointer];
    }
    return null;''',
            ),
            _method(
              '_index',
              returns: 'Map<String, Element>',
              required: const <Parameter>[],
              body: r'''
    final byId = <String, Element>{};
    final root = WidgetsBinding.instance.rootElement;
    if (root != null) _walk(root, <ZfaE2eNode>[], byId);
    return byId;''',
            ),
          ]);
        }),
      ],
    ),
  );

  /// The emitted widget test: proves the driver walks a real tree (plain
  /// widgets and an open `showDialog` overlay) and injects tap, text entry,
  /// scroll-into-view and frame-idle with no `Future.delayed` sleep.
  String _xrayTestFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [
        Directive.import('package:flutter/material.dart'),
        Directive.import('package:flutter_test/flutter_test.dart'),
        Directive.import(
          'package:zuraffa_flutter/zuraffa_flutter_testing.dart',
        ),
      ],
      [
        Method((m) {
          m
            ..name = 'main'
            ..returns = refer('void');
          m.body = Code(r'''
  // ignore_for_file: deprecated_member_use
  final tapCount = ValueNotifier<int>(0);
  final fieldController = TextEditingController();
  final scrollController = ScrollController();

  /// Drives a frame-dependent driver action under `flutter test`'s fake
  /// async by pumping frames until it settles — the driver waits on real
  /// frames (correct for a running app); the test advances them.
  Future<void> drive(WidgetTester tester, Future<void> Function() action) async {
    final future = action();
    for (var i = 0; i < 100; i++) {
      await tester.pump();
    }
    await future;
  }

  testWidgets('ZfaFlutterXrayDriver walks and injects a live tree',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                Text('host title', key: const ValueKey('contract:host.title')),
                ElevatedButton(
                  key: const ValueKey('contract:host.button'),
                  onPressed: () => tapCount.value++,
                  child: const Text('press'),
                ),
                TextField(
                  key: const ValueKey('contract:host.field'),
                  controller: fieldController,
                ),
                const SizedBox(height: 1200),
                Text('host bottom', key: const ValueKey('contract:host.bottom')),
              ],
            ),
          ),
        ),
      ),
    );
    final driver = const ZfaFlutterXrayDriver();
    final ids = (await driver.tree()).map((node) => node.contractId).toSet();
    expect(ids, contains('host.title'));
    expect(ids, contains('host.button'));
    expect(ids, contains('host.field'));
    expect(ids, contains('host.bottom'));

    await drive(tester, () => driver.tap('host.button'));
    await tester.pump();
    expect(tapCount.value, 1);

    await drive(tester, () => driver.enterText('host.field', 'hello'));
    await tester.pump();
    expect(fieldController.text, 'hello');

    await drive(tester, () => driver.scrollIntoView('host.bottom'));
    await drive(tester, () => driver.waitIdle());
    expect(scrollController.offset, greaterThan(0));
  });

  testWidgets('ZfaFlutterXrayDriver sees an open dialog overlay',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              key: const ValueKey('contract:host.open'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('dialog.confirm'),
                  actions: [
                    TextButton(
                      key: const ValueKey('contract:dialog.confirm'),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('ok'),
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    final driver = const ZfaFlutterXrayDriver();
    await drive(tester, () => driver.tap('host.open'));
    await tester.pumpAndSettle();
    final ids = (await driver.tree()).map((node) => node.contractId).toSet();
    expect(ids, contains('dialog.confirm'));
    await drive(tester, () => driver.tap('dialog.confirm'));
    await tester.pumpAndSettle();
    expect(find.text('dialog.confirm'), findsNothing);
  });
''');
        }),
      ],
    ),
  );
}
