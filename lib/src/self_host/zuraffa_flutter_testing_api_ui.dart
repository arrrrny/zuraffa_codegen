part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingApiUi on ZuraffaFlutterTestingEmitter {
  Class _extensionUiClass() => _finalClass(
    'ZfaE2eExtensionUi',
    interfaces: ['ZfaE2eUi'],
    docs: [
      '/// The [ZfaE2eUi] plane that answers through the app\'s',
      '/// `ext.zuraffa.*` extensions.',
    ],
    constructors: [
      _constructor(required: [_thisPositional('_driver')]),
    ],
    fields: [
      _field('_driver', 'ZfaE2eChannelDriver'),
      _mutableField('_lastTree', 'ZfaE2eNode?'),
    ],
    methods: [
      _method(
        'tree',
        async: true,
        returns: 'Future<ZfaE2eNode>',
        annotations: ['override'],
        body: r'''
    final answer = _answer('tree', await _driver.call('tree'));
    final node = ZfaE2eNode.fromJson(answer['tree'], fallbackId: 'root');
    return _lastTree = node;''',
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
    try {
      _answer(
        'ui.act',
        await _driver.call('ui.act', <String, Object?>{
          'action': 'waitFor',
          'target': contractId,
          'timeoutMs': timeout.inMilliseconds,
        }),
      );
    } on ZfaE2eFailure catch (failure) {
      throw await _timeout(
        'ui.waitFor($contractId)',
        timeout,
        detail: failure.message,
      );
    }
    final node = (await tree()).find(contractId);
    if (node == null) {
      throw await _timeout(
        'ui.waitFor($contractId)',
        timeout,
        detail: 'the app reported the wait settled but the node is absent',
      );
    }
    return node;''',
      ),
      _method(
        'readText',
        async: true,
        returns: 'Future<String?>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: r'''
    final answer = _answer(
      'ui.query',
      await _driver.call('ui.query', <String, Object?>{
        'contractId': contractId,
      }),
    );
    final result = answer['result'];
    if (result is! Map<String, Object?>) return null;
    final text = result['text'];
    return text is String ? text : null;''',
      ),
      _method(
        'tap',
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: "    return _act('tap', contractId, const <String, Object?>{});",
      ),
      _method(
        'enterText',
        returns: 'Future<void>',
        annotations: ['override'],
        required: [
          _positional('contractId', 'String'),
          _positional('text', 'String'),
        ],
        body: "    return _act('enterText', contractId, <String, Object?>{'text': text});",
      ),
      _method(
        'toggle',
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body:
            "    return _act('toggle', contractId, const <String, Object?>{});",
      ),
      _method(
        'select',
        returns: 'Future<void>',
        annotations: ['override'],
        required: [
          _positional('contractId', 'String'),
          _positional('option', 'String'),
        ],
        body: "    return _act('select', contractId, <String, Object?>{'option': option});",
      ),
      _method(
        'scrollTo',
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('contractId', 'String')],
        body: "    return _act('scrollIntoView', contractId, const <String, Object?>{});",
      ),
      _method(
        'waitIdle',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        body: r'''
    _answer(
      'ui.act',
      await _driver.call('ui.act', const <String, Object?>{
        'action': 'waitIdle',
      }),
    );''',
      ),
      _method(
        '_act',
        async: true,
        returns: 'Future<void>',
        required: [
          _positional('action', 'String'),
          _positional('contractId', 'String'),
          _positional('payload', 'Map<String, Object?>'),
        ],
        body: r'''
    _answer(
      'ui.act',
      await _driver.call('ui.act', <String, Object?>{
        'action': action,
        'target': contractId,
        ...payload,
      }),
    );''',
      ),
      _method(
        '_answer',
        returns: 'Map<String, Object?>',
        required: [
          _positional('operation', 'String'),
          _positional('answer', 'Map<String, Object?>'),
        ],
        body: r'''
    final failure = answer['failure'];
    if (failure is Map<String, Object?>) {
      throw ZfaE2eFailure(operation, failure);
    }
    return answer;''',
      ),
      _method(
        '_timeout',
        async: true,
        returns: 'Future<ZfaE2eTimeout>',
        required: [
          _positional('operation', 'String'),
          _positional('timeout', 'Duration'),
        ],
        optional: [_named('detail', 'String?')],
        body: r'''
    String? route;
    var pending = const <String>[];
    var visible = const <String>[];
    try {
      final described = await _driver.describe();
      final value = described['route'];
      if (value is String) route = value;
      pending = _stringList(described['pendingTasks']);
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
      detail: detail,
    );''',
      ),
    ],
  );

  Method _numberHelper() => _method(
    '_number',
    returns: 'double',
    required: [_positional('value', 'Object?')],
    body: '    return value is num ? value.toDouble() : 0;',
  );

  Method _textOfHelper() => _method(
    '_textOf',
    returns: 'String?',
    required: [_positional('json', 'Map<String, Object?>')],
    body: r'''
    for (final key in const <String>['text', 'label', 'title']) {
      final value = json[key];
      if (value is String) return value;
    }
    return null;''',
  );

  Method _stringListHelper() => _method(
    '_stringList',
    returns: 'List<String>',
    required: [_positional('value', 'Object?')],
    body: r'''
    return value is List<Object?>
        ? <String>[
            for (final item in value)
              if (item is String) item,
          ]
        : const <String>[];''',
  );

  Method _signatureHelper() => _method(
    '_signature',
    returns: 'String',
    required: [_positional('node', 'ZfaE2eNode')],
    body:
        '    final children =\n'
        "        node.children.map((child) => child.contractId).join(',');\n"
        "    return '\${node.text}|\${node.value}|\${node.enabled}|\${node.visible}'\n"
        "        '|\${node.bounds}|\$children';",
  );
}
