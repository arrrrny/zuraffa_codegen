part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingWidget on ZuraffaFlutterTestingEmitter {
  String _widgetFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [
        Directive.import('dart:async'),
        Directive.import('package:flutter/widgets.dart'),
        Directive.import('package:flutter_test/flutter_test.dart'),
        // The in-process backend reaches the backend-agnostic API through the
        // testing entrypoint barrel (issue 1445 finding 8) and is emitted
        // under `test/` (issue 2736): it must not live in the published `lib/`
        // or be barrel-exported, because it imports `flutter_test`. Importing
        // the package barrel (not a relative sibling) keeps it valid under
        // `test/`, where a relative sibling into `lib/` would not resolve the
        // same way.
        Directive.import(
          'package:zuraffa_flutter/zuraffa_flutter_testing.dart',
        ),
      ],
      [_probeTypedef(), _widgetDriverClass(), _widgetUiClass()],
    ),
  );

  TypeDef _probeTypedef() => TypeDef((t) {
    t
      ..name = 'ZfaE2eProbe'
      ..docs.addAll([
        '/// Answers one app-side request in process.',
        '///',
        '/// The stand-in for an `ext.zuraffa.*` VM-service extension inside a',
        '/// widget test: the extension name is the `ext.zuraffa.` suffix and',
        '/// the request is its JSON body.',
      ])
      ..definition = FunctionType((f) {
        f
          ..returnType = refer('FutureOr<Map<String, Object?>>')
          ..requiredParameters.addAll([
            refer('String'),
            refer('Map<String, Object?>'),
          ]);
      });
  });

  Class _widgetDriverClass() => Class((c) {
    c
      ..name = 'ZfaWidgetE2eDriver'
      ..modifier = ClassModifier.final$
      ..extend = refer('ZfaE2eChannelDriver')
      ..docs.add('/// The `flutter_test` backend of [ZfaE2eDriver].');
    c.constructors.add(
      _constructor(
        required: [_thisPositional('tester')],
        optional: [
          _thisNamed('probes'),
          _thisNamed('timeout', defaultTo: 'const Duration(seconds: 10)'),
        ],
      ),
    );
    c.fields.addAll([
      _field(
        'tester',
        'WidgetTester',
        docs: ['/// The tester driving the tree.'],
      ),
      _field(
        'probes',
        'ZfaE2eProbe?',
        docs: ['/// The app\'s in-process X-Ray seam, when wired.'],
      ),
      _field(
        'timeout',
        'Duration',
        docs: ['/// The default wait budget of the UI plane.'],
      ),
      _mutableField('_ui', 'ZfaE2eUi?'),
    ]);
    c.methods.addAll([
      _method(
        'ui',
        getter: true,
        returns: 'ZfaE2eUi',
        annotations: ['override'],
        body: '    return _ui ??= ZfaWidgetE2eUi(this);',
      ),
      _method(
        'call',
        returns: 'Future<Map<String, Object?>>',
        annotations: ['override'],
        required: [_positional('extension', 'String')],
        optional: [
          _optional(
            'request',
            'Map<String, Object?>',
            defaultTo: 'const <String, Object?>{}',
          ),
        ],
        body: r'''
    final probes = this.probes;
    if (probes == null) {
      throw ZfaE2eUnavailable(
        extension,
        'pass `probes` to ZfaWidgetE2eDriver (the in-process X-Ray seam of '
        'the app under test)',
      );
    }
    return Future<Map<String, Object?>>.value(probes(extension, request));''',
      ),
      _method(
        'close',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        body: '    _ui = null;',
      ),
    ]);
  });

  Class _widgetUiClass() => Class((c) {
    c
      ..name = 'ZfaWidgetE2eUi'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('ZfaE2eUi'))
      ..docs.add('/// The [ZfaE2eUi] plane over a [WidgetTester].');
    c.constructors.add(_constructor(required: [_thisPositional('_driver')]));
    c.fields.addAll([
      _field('_driver', 'ZfaWidgetE2eDriver'),
      _mutableField('_lastTree', 'ZfaE2eNode?'),
    ]);
    c.methods.addAll([
      _method(
        '_tester',
        getter: true,
        returns: 'WidgetTester',
        body: '    return _driver.tester;',
      ),
      _method(
        '_finder',
        returns: 'Finder',
        required: [_positional('contractId', 'String')],
        body: r'''
    if (contractId.startsWith('zfa.')) {
      final rest = contractId.substring('zfa.'.length);
      final dotted = find.byKey(ValueKey<String>(contractId));
      if (dotted.evaluate().isNotEmpty) return dotted;
      final colon = find.byKey(ValueKey<String>('zfa:$rest'));
      if (colon.evaluate().isNotEmpty) return colon;
      return dotted;
    }
    final contract = find.byKey(ValueKey<String>('contract:$contractId'));
    if (contract.evaluate().isNotEmpty) return contract;
    final zfaForm = find.byKey(ValueKey<String>('zfa:$contractId'));
    if (zfaForm.evaluate().isNotEmpty) return zfaForm;
    return contract;''',
      ),
      _method(
        'tree',
        async: true,
        returns: 'Future<ZfaE2eNode>',
        annotations: ['override'],
        body: r'''
    await _tester.pump();
    final root = _tester.binding.rootElement;
    final children = root == null
        ? const <ZfaE2eNode>[]
        : _collect(root);
    return _lastTree = ZfaE2eNode(contractId: 'root', children: children);''',
      ),
      _method(
        '_collect',
        returns: 'List<ZfaE2eNode>',
        required: [_positional('element', 'Element')],
        docs: ['/// Every contract-keyed node under [element], depth first.'],
        body: '\n    final own = _nodeFor(element);\n    if (own != null) return <ZfaE2eNode>[own];\n    final found = <ZfaE2eNode>[];\n    element.visitChildren((child) {\n      found.addAll(_collect(child));\n    });\n    return found;',
      ),
      _method(
        '_normalizeContractId',
        returns: 'String?',
        required: [_positional('raw', 'String')],
        body: r'''
    if (raw.startsWith('zfa.')) return raw; // already-qualified zfa. — preserve verbatim, never double-prefix
    if (raw.startsWith('zfa:')) return 'zfa.${raw.substring('zfa:'.length)}';
    if (raw.startsWith('contract:')) return raw.substring('contract:'.length);
    if (raw.contains('.')) return raw; // bare dotted id — preserve, don't drop
    return null;''',
      ),
      _method(
        '_nodeFor',
        returns: 'ZfaE2eNode?',
        required: [_positional('element', 'Element')],
        body: '\n    final key = element.widget.key;\n    if (key is! ValueKey<String>) return null;\n    final contractId = _normalizeContractId(key.value);\n    if (contractId == null) return null;\n    final children = <ZfaE2eNode>[];\n    element.visitChildren((child) {\n      children.addAll(_collect(child));\n    });\n    final renderObject = element.renderObject;\n    final bounds = renderObject is RenderBox && renderObject.attached && renderObject.hasSize\n        ? ZfaE2eRect(\n            left: renderObject.localToGlobal(Offset.zero).dx,\n            top: renderObject.localToGlobal(Offset.zero).dy,\n            width: renderObject.size.width,\n            height: renderObject.size.height,\n          )\n        : null;\n    return ZfaE2eNode(\n      contractId: contractId,\n      text: _textUnder(element),\n      enabled: _enabled(element),\n      visible: bounds != null && bounds.width > 0 && bounds.height > 0,\n      bounds: bounds,\n      children: children,\n    );',
      ),
      _method(
        '_textUnder',
        returns: 'String?',
        required: [_positional('element', 'Element')],
        docs: [
          '/// The joined text of every [Text] / [EditableText] under [element],',
          '/// stopping at a nested contract key so nested subtrees are walked',
          '/// once (issue 2111) instead of re-walked for every ancestor.',
        ],
        body: r'''
    final parts = <String>[];
    bool hasContractKey(Element node) {
      final key = node.widget.key;
      return key is ValueKey<String> && _normalizeContractId(key.value) != null;
    }
    void visit(Element node, bool isRoot) {
      final widget = node.widget;
      if (widget is Text) {
        final data = widget.data ?? widget.textSpan?.toPlainText();
        if (data != null && data.isNotEmpty) parts.add(data);
      } else if (widget is EditableText) {
        if (widget.controller.text.isNotEmpty) {
          parts.add(widget.controller.text);
        }
      }
      if (!isRoot && hasContractKey(node)) return;
      node.visitChildren((child) => visit(child, false));
    }

    visit(element, true);
    return parts.isEmpty ? null : parts.join(' ');''',
      ),
      _method(
        '_enabled',
        returns: 'bool',
        required: [_positional('element', 'Element')],
        body: '\n    var enabled = true;\n    element.visitAncestorElements((ancestor) {\n      final widget = ancestor.widget;\n      if (widget is AbsorbPointer && widget.absorbing) enabled = false;\n      if (widget is IgnorePointer && widget.ignoring) enabled = false;\n      return enabled;\n    });\n    return enabled;',
      ),
      _method(
        'diff',
        async: true,
        returns: 'Future<ZfaE2eTreeDiff>',
        annotations: ['override'],
        optional: [_named('before', 'ZfaE2eNode?')],
        body: '\n    final previous = before ?? _lastTree;\n    final current = await tree();\n    return ZfaE2eWireCodec.treeDiffBetween(previous ?? current, current);',
      ),
      _method(
        'waitFor',
        async: true,
        returns: 'Future<ZfaE2eNode>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        optional: [_named('timeout', 'Duration?')],
        body: r'''
    final budget = timeout ?? _driver.timeout;
    final watch = Stopwatch()..start();
    while (true) {
      final node = (await tree()).find(contractId);
      if (node != null) return node;
      if (watch.elapsed >= budget) {
        throw await _timeout('ui.waitFor($contractId)', budget);
      }
      await _tester.pump(const Duration(milliseconds: 16));
    }''',
      ),
      _method(
        'readText',
        async: true,
        returns: 'Future<String?>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: '\n    await _tester.pump();\n    return _textUnder(_element(contractId));',
      ),
      _method(
        'tap',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: '\n    final finder = _finder(contractId);\n    await _ensureVisible(contractId);\n    await _tester.tap(finder);\n    await _tester.pump();',
      ),
      _method(
        'enterText',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        required: [
          _positional('contractId', 'String'),
          _positional('text', 'String'),
        ],
        body: '\n    await _tester.pump();\n    final editable = find.descendant(\n      of: _finder(contractId),\n      matching: find.byType(EditableText),\n    );\n    await _tester.enterText(editable, text);\n    await _tester.pump();',
      ),
      _method(
        'toggle',
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: '    return tap(contractId);',
      ),
      _method(
        'select',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        required: [
          _positional('contractId', 'String'),
          _positional('option', 'String'),
        ],
        body: r'''
    await tap(contractId);
    await _tester.pumpAndSettle();
    // Issue 1445 finding 7: resolve the option inside the opened control and
    // REJECT an ambiguous match instead of tapping the last matching text in
    // the whole tree — that could hit a different hittable widget and leave
    // the requested field unchanged.
    final scoped = find.descendant(
      of: _finder(contractId),
      matching: find.text(option),
    );
    final candidates = scoped.evaluate().isNotEmpty
        ? scoped
        : find.text(option);
    final count = candidates.evaluate().length;
    if (count == 0) {
      throw ZfaE2eProtocolError(
        'ui.select',
        <String, Object?>{'target': contractId, 'option': option},
        detail: 'no option "$option" found for "$contractId"',
      );
    }
    if (candidates.evaluate().length > 1) {
      throw StateError(
        'select("$contractId", "$option"): the option matches '
        '${candidates.evaluate().length} elements; refusing to guess',
      );
    }
    await _tester.tap(candidates.first);
    await _tester.pumpAndSettle();''',
      ),
      _method(
        'scrollTo',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: '    await _ensureVisible(contractId);',
      ),
      _method(
        'waitIdle',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        body: '    await _tester.pumpAndSettle();',
      ),
      _method(
        '_element',
        returns: 'Element',
        required: [_positional('contractId', 'String')],
        body: r'''
    final finder = _finder(contractId);
    if (finder.evaluate().isEmpty) {
      throw ZfaE2eProtocolError(
        'ui',
        const <String, Object?>{},
        detail: 'contract $contractId is not in the widget tree',
      );
    }
    return finder.evaluate().first;''',
      ),
      _method(
        '_ensureVisible',
        async: true,
        returns: 'Future<void>',
        required: [_positional('contractId', 'String')],
        body: r'''
    final finder = _finder(contractId);
    if (finder.evaluate().isEmpty) {
      throw ZfaE2eProtocolError(
        'ui',
        const <String, Object?>{},
        detail: 'contract $contractId is not in the widget tree',
      );
    }
    final element = finder.evaluate().first;
    if (Scrollable.maybeOf(element) != null) {
      await Scrollable.ensureVisible(element);
      await _tester.pumpAndSettle();
    }''',
      ),
      _method(
        '_timeout',
        async: true,
        returns: 'Future<ZfaE2eTimeout>',
        required: [
          _positional('operation', 'String'),
          _positional('timeout', 'Duration'),
        ],
        body: r'''
    String? route;
    var pending = const <String>[];
    var visible = const <String>[];
    // Finding 3: a short diagnostic deadline per request, so explaining a
    // timeout can never block the expired wait itself. On expiry the partial
    // fallbacks collected so far are kept and the caller's ZfaE2eTimeout still
    // reaches the caller.
    final deadline = const Duration(milliseconds: 250);
    try {
      final described = await _driver.describe().timeout(deadline);
      final value = described['route'];
      if (value is String) route = value;
      final tasks = described['pendingTasks'];
      if (tasks is List<Object?>) {
        pending = <String>[
          for (final task in tasks)
            if (task is String) task,
        ];
      }
    } on Object {
      // Diagnostics are best effort; a diagnostic deadline expiry keeps the
      // fallbacks collected so far.
    }
    try {
      visible = <String>[
        for (final node in (await tree().timeout(deadline)).flattened)
          if (node.visible) node.contractId,
      ];
    } on Object {
      // Same; a diagnostic deadline expiry keeps the fallbacks collected so
      // far.
    }
    return ZfaE2eTimeout(
      operation: operation,
      timeout: timeout,
      route: route,
      visibleContractIds: visible,
      pendingTasks: pending,
    );''',
      ),
    ]);
  });
}
