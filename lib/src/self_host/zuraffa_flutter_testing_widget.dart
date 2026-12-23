part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingWidget on ZuraffaFlutterTestingEmitter {
  String _widgetFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [
        Directive.import('dart:async'),
        Directive.import('package:flutter/widgets.dart'),
        Directive.import('package:flutter_test/flutter_test.dart'),
        Directive.import('zfa_e2e_driver.dart'),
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
    final exact = find.byKey(ValueKey<String>('zfa:$contractId'));
    if (exact.evaluate().isNotEmpty) return exact;
    final short = contractId.startsWith('zfa.')
        ? contractId.substring('zfa.'.length)
        : contractId;
    return find.byKey(ValueKey<String>('zfa:$short'));''',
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
        body: r'''
    final own = _nodeFor(element);
    if (own != null) return <ZfaE2eNode>[own];
    final found = <ZfaE2eNode>[];
    element.visitChildren((child) {
      found.addAll(_collect(child));
    });
    return found;''',
      ),
      _method(
        '_nodeFor',
        returns: 'ZfaE2eNode?',
        required: [_positional('element', 'Element')],
        body: r'''
    final key = element.widget.key;
    if (key is! ValueKey<String>) return null;
    final raw = key.value;
    if (!raw.startsWith('zfa:')) return null;
    final rawId = raw.substring('zfa:'.length);
    if (rawId.isEmpty) return null;
    final contractId = rawId.startsWith('zfa.') ? rawId : 'zfa.$rawId';
    final children = <ZfaE2eNode>[];
    element.visitChildren((child) {
      children.addAll(_collect(child));
    });
    final renderObject = element.renderObject;
    final bounds = renderObject is RenderBox && renderObject.hasSize
        ? ZfaE2eRect(
            left: renderObject.localToGlobal(Offset.zero).dx,
            top: renderObject.localToGlobal(Offset.zero).dy,
            width: renderObject.size.width,
            height: renderObject.size.height,
          )
        : null;
    return ZfaE2eNode(
      contractId: contractId,
      text: _textUnder(element),
      enabled: _enabled(element),
      visible: bounds != null && bounds.width > 0 && bounds.height > 0,
      bounds: bounds,
      children: children,
    );''',
      ),
      _method(
        '_textUnder',
        returns: 'String?',
        required: [_positional('element', 'Element')],
        docs: [
          '/// The joined text of every [Text] / [EditableText] under [element].',
        ],
        body: r'''
    final parts = <String>[];
    void visit(Element node) {
      final widget = node.widget;
      if (widget is Text) {
        final data = widget.data ?? widget.textSpan?.toPlainText();
        if (data != null && data.isNotEmpty) parts.add(data);
      } else if (widget is EditableText) {
        if (widget.controller.text.isNotEmpty) {
          parts.add(widget.controller.text);
        }
      }
      node.visitChildren(visit);
    }

    visit(element);
    return parts.isEmpty ? null : parts.join(' ');''',
      ),
      _method(
        '_enabled',
        returns: 'bool',
        required: [_positional('element', 'Element')],
        body: r'''
    var enabled = true;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is AbsorbPointer && widget.absorbing) enabled = false;
      if (widget is IgnorePointer && widget.ignoring) enabled = false;
      return enabled;
    });
    return enabled;''',
      ),
      _method(
        'diff',
        async: true,
        returns: 'Future<ZfaE2eTreeDiff>',
        annotations: ['override'],
        optional: [_named('before', 'ZfaE2eNode?')],
        body: r'''
    final previous = before ?? _lastTree;
    final current = await tree();
    return ZfaE2eTreeDiff.between(previous ?? current, current);''',
      ),
      _method(
        'waitFor',
        async: true,
        returns: 'Future<ZfaE2eNode>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        optional: [
          _named(
            'timeout',
            'Duration',
            defaultTo: 'const Duration(seconds: 10)',
          ),
        ],
        body: r'''
    final watch = Stopwatch()..start();
    while (true) {
      final node = (await tree()).find(contractId);
      if (node != null) return node;
      if (watch.elapsed >= timeout) {
        throw await _timeout('ui.waitFor($contractId)', timeout);
      }
      await _tester.pump();
    }''',
      ),
      _method(
        'readText',
        async: true,
        returns: 'Future<String?>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: r'''
    await _tester.pump();
    return _textUnder(_element(contractId));''',
      ),
      _method(
        'tap',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: r'''
    final finder = _finder(contractId);
    await _ensureVisible(contractId);
    await _tester.tap(finder);
    await _tester.pump();''',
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
        body: r'''
    await _tester.pump();
    final editable = find.descendant(
      of: _finder(contractId),
      matching: find.byType(EditableText),
    );
    await _tester.enterText(editable, text);
    await _tester.pump();''',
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
    final optionFinder = find.text(option).last;
    await _tester.tap(optionFinder);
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
        'contract $contractId is not in the widget tree',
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
        'contract $contractId is not in the widget tree',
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
    try {
      final described = await _driver.describe();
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
      // Diagnostics are best effort.
    }
    try {
      visible = <String>[
        for (final node in (await tree()).flattened)
          if (node.visible) node.contractId,
      ];
    } on Object {
      // Same.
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
