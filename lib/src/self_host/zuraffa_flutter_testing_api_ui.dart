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
    final node = ZfaE2eWireCodec.decodeNode(answer['tree'], fallbackId: 'root');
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
    return ZfaE2eWireCodec.treeDiffBetween(previous ?? current, current);''',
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
    // Issue 1927: read the resolved text directly when present, else fall
    // back to the first match of the ui.query envelope (zuraffa_ui answers
    // {'count': N, 'matches': [node.debugJson(), ...]} with resolvedText on
    // each match), else null. The legacy {'text': ...} result still reads.
    final direct = _textOf(result);
    if (direct != null) return direct;
    final matches = result['matches'];
    if (matches is List && matches.isNotEmpty && matches.first is Map<String, Object?>) {
      return _textOf(matches.first as Map<String, Object?>);
    }
    return null;''',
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
    // Issue 1445 finding 6: a reply that reaches the adapter without JSON
    // becomes an empty map. That is an ABSENT acknowledgment, not a successful
    // result — returning it made tap/waitIdle report completion with no
    // evidence the action ran. Throw an unknown outcome instead. (A refusal
    // nested under `result`, e.g. {ok:false,error}, is a separate
    // wire-contract question the reviewer left unverified; it is not changed
    // here.)
    if (answer.isEmpty) {
      throw ZfaE2eUnavailable(
        operation,
        'the adapter returned no acknowledgment (empty answer) for $operation; '
        'the operation outcome is unknown and must be revalidated',
      );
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
    // Finding 3: a short diagnostic deadline per request, so explaining a
    // timeout can never block the expired wait itself. On expiry the partial
    // fallbacks collected so far are kept and the caller's ZfaE2eTimeout still
    // reaches the caller.
    final deadline = const Duration(milliseconds: 250);
    try {
      final described = await _driver.describe().timeout(deadline);
      final value = described['route'];
      if (value is String) route = value;
      pending = _stringList(described['pendingTasks']);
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
      detail: detail,
    );''',
      ),
    ],
  );

  Method _textOfHelper() => _method(
    '_textOf',
    returns: 'String?',
    required: [_positional('json', 'Map<String, Object?>')],
    body: r'''
    // Issue 1927: prefer a non-empty resolvedText (zuraffa_ui writes reactive
    // bound values there) over the static text/label/title, while still
    // preserving '' when nothing non-empty exists.
    for (final key in const <String>['resolvedText', 'text', 'label', 'title']) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
    }
    for (final key in const <String>['resolvedText', 'text', 'label', 'title']) {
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

}
