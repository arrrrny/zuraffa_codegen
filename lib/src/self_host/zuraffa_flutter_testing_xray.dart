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
              body: '\n    if (kReleaseMode) return const <ZfaE2eNode>[];\n    final root = WidgetsBinding.instance.rootElement;\n    if (root == null) return const <ZfaE2eNode>[];\n    final nodes = <ZfaE2eNode>[];\n    _walk(root, nodes, <String, Element>{});\n    return nodes;',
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
    try {
      await _pointer(element, down: true, pointer: pointer);
      await WidgetsBinding.instance.endOfFrame;
      await _pointer(element, down: false, pointer: pointer);
      await WidgetsBinding.instance.endOfFrame;
    } finally {
      _hitTests.remove(pointer);
    }''',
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
    try {
      await _pointer(element, down: true, pointer: pointer);
      await Future<void>.delayed(kLongPressTimeout);
      await _pointer(element, down: false, pointer: pointer);
      await WidgetsBinding.instance.endOfFrame;
    } finally {
      _hitTests.remove(pointer);
    }''',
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
              body: '\n    if (kReleaseMode) return;\n    final binding = WidgetsBinding.instance;\n    var rounds = 0;\n    while (binding.hasScheduledFrame && rounds < 64) {\n      await binding.endOfFrame;\n      rounds++;\n    }\n    await binding.endOfFrame;',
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
              body: '\n    final contractId = _contractIdOf(element);\n    if (contractId != null) {\n      byId.putIfAbsent(contractId, () => element);\n      nodes.add(_nodeFor(element, contractId));\n    }\n    element.visitChildren((child) {\n      _walk(child, nodes, byId);\n    });',
            ),
            _method(
              '_contractIdOf',
              returns: 'String?',
              static: true,
              required: [_positional('element', 'Element')],
              body: r'''
    String? normalizeId(String value) {
      if (value.startsWith('zfa.')) {
        return value; // already-qualified zfa. — preserve verbatim, never double-prefix
      }
      if (value.startsWith('zfa:')) {
        return 'zfa.${value.substring('zfa:'.length)}';
      }
      if (value.startsWith('contract:')) {
        return value.substring('contract:'.length);
      }
      if (value.contains('.')) {
        return value; // bare dotted id — preserve, don't drop
      }
      return null;
    }

    String? idFromKey(Key? key) {
      if (key is ValueKey<String>) {
        return normalizeId(key.value);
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
        return normalizeId(label);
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
              body: '\n    final box = _renderBoxOf(element);\n    ZfaE2eRect? bounds;\n    if (box != null && box.attached && box.hasSize) {\n      final origin = box.localToGlobal(Offset.zero);\n      bounds = ZfaE2eRect(\n        left: origin.dx,\n        top: origin.dy,\n        width: box.size.width,\n        height: box.size.height,\n      );\n    }\n    return ZfaE2eNode(\n      contractId: contractId,\n      text: _textOf(element),\n      enabled: _enabledOf(element),\n      visible: _visibleOf(element),\n      bounds: bounds,\n    );',
            ),
            _method(
              '_renderBoxOf',
              returns: 'RenderBox?',
              static: true,
              required: [_positional('element', 'Element')],
              body: '\n    var render = element.renderObject;\n    while (render != null && render is! RenderBox) {\n      render = render.parent;\n    }\n    return render is RenderBox ? render : null;',
            ),
            _method(
              '_textOf',
              returns: 'String?',
              static: true,
              required: [_positional('element', 'Element')],
              body: '\n    final widget = element.widget;\n    if (widget is EditableText) return widget.controller.text;\n    if (widget is Text) return widget.data ?? widget.textSpan?.toPlainText();\n    if (widget is Semantics) {\n      final properties = widget.properties;\n      return properties.label ?? properties.tooltip;\n    }\n    return null;',
            ),
            _method(
              '_enabledOf',
              returns: 'bool',
              static: true,
              required: [_positional('element', 'Element')],
              body: '\n    final widget = element.widget;\n    if (widget is Semantics) return widget.properties.enabled ?? true;\n    return true;',
            ),
            _method(
              '_visibleOf',
              returns: 'bool',
              static: true,
              required: [_positional('element', 'Element')],
              body: '\n    final box = _renderBoxOf(element);\n    if (box == null) return false;\n    return box.attached && box.size != Size.zero;',
            ),
            _method(
              '_editableTextState',
              returns: 'EditableTextState?',
              static: true,
              required: [_positional('element', 'Element')],
              body: '\n    if (element.widget is EditableText && element is StatefulElement) {\n      final state = element.state;\n      if (state is EditableTextState) return state;\n    }\n    for (final child in _descendants(element)) {\n      if (child.widget is EditableText && child is StatefulElement) {\n        final state = child.state;\n        if (state is EditableTextState) return state;\n      }\n    }\n    return null;',
            ),
            _method(
              '_descendants',
              returns: 'Iterable<Element>',
              static: true,
              required: [_positional('element', 'Element')],
              body: '\n    final found = <Element>[];\n    element.visitChildren((child) {\n      found.add(child);\n      found.addAll(_descendants(child));\n    });\n    return found;',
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
              body: '\n    final box = _renderBoxOf(element);\n    if (box == null || !box.attached || !box.hasSize) return;\n    final position = box.localToGlobal(box.size.center(Offset.zero));\n    final event = down\n        ? PointerDownEvent(\n            pointer: pointer,\n            position: position,\n            buttons: kPrimaryButton,\n          )\n        : PointerUpEvent(\n            pointer: pointer,\n            position: position,\n            buttons: 0,\n          );\n    _dispatch(event);',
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
      } on Object catch (exception, stack) {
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
              body: '\n    if (event is PointerDownEvent ||\n        event is PointerSignalEvent ||\n        event is PointerHoverEvent ||\n        event is PointerPanZoomStartEvent) {\n      final result = HitTestResult();\n      binding.hitTestInView(result, event.position, event.viewId);\n      if (event is PointerDownEvent || event is PointerPanZoomStartEvent) {\n        _hitTests[event.pointer] = result;\n      }\n      return result;\n    }\n    if (event is PointerUpEvent ||\n        event is PointerCancelEvent ||\n        event is PointerPanZoomEndEvent) {\n      return _hitTests.remove(event.pointer);\n    }\n    if (event.down || event is PointerPanZoomUpdateEvent) {\n      return _hitTests[event.pointer];\n    }\n    return null;',
            ),
            _method(
              '_index',
              returns: 'Map<String, Element>',
              required: const <Parameter>[],
              body: '\n    final byId = <String, Element>{};\n    final root = WidgetsBinding.instance.rootElement;\n    if (root != null) _walk(root, <ZfaE2eNode>[], byId);\n    return byId;',
            ),
          ]);
        }),
      ],
    ),
  );
}
