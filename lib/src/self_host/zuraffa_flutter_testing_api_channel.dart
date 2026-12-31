part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingApiChannel on ZuraffaFlutterTestingEmitter {
  Class _channelDriver() => Class((c) {
    c
      ..name = 'ZfaE2eChannelDriver'
      ..abstract = true
      ..modifier = ClassModifier.base
      ..implements.add(refer('ZfaE2eDriver'))
      ..docs.addAll([
        '/// A [ZfaE2eDriver] whose app-side operations travel through [call].',
        '///',
        '/// The widget backend answers [call] from in-process probes; the',
        '/// VM-service backend answers it from the live `ext.zuraffa.*`',
        '/// extensions. Everything above that one primitive is shared, so',
        '/// both backends speak the same protocol by construction.',
      ]);
    c.constructors.add(_constructor());
    c.fields.add(_mutableField('_ui', 'ZfaE2eUi?'));
    c.methods.addAll([
      _method(
        'call',
        returns: 'Future<Map<String, Object?>>',
        required: [_positional('extension', 'String')],
        optional: [
          _optional(
            'request',
            'Map<String, Object?>',
            defaultTo: 'const <String, Object?>{}',
          ),
        ],
        docs: [
          '/// One app-side request: [extension] is the `ext.zuraffa.`',
          '/// suffix (`describe`, `store.seed`, `ui.act`, …) and [request]',
          '/// its JSON body.',
        ],
      ),
      _method(
        'ui',
        getter: true,
        returns: 'ZfaE2eUi',
        annotations: ['override'],
        body: '    return _ui ??= ZfaE2eExtensionUi(this);',
      ),
      _method(
        'describe',
        returns: 'Future<Map<String, Object?>>',
        annotations: ['override'],
        body: "    return call('describe');",
      ),
      _method(
        'seedStore',
        generics: ['T'],
        async: true,
        returns: 'Future<int>',
        annotations: ['override'],
        required: [
          _positional('descriptor', 'ZfaE2eStore<T>'),
          _positional('entities', 'Iterable<T>'),
        ],
        body: r'''
    final records = <Map<String, Object?>>[
      for (final entity in entities) descriptor.encode(entity),
    ];
    final answer = _success(
      'store.seed',
      await call('store.seed', <String, Object?>{
        'store': descriptor.name,
        'records': records,
      }),
    );
    final seeded = answer['seeded'];
    if (seeded is! int) {
      throw ZfaE2eProtocolError(
        'store.seed',
        answer,
        detail: 'expected an int "seeded"',
      );
    }
    return seeded;''',
      ),
      _method(
        'queryStore',
        generics: ['T'],
        async: true,
        returns: 'Future<List<T>>',
        annotations: ['override'],
        required: [_positional('descriptor', 'ZfaE2eStore<T>')],
        optional: [
          _named(
            'where',
            'List<Map<String, Object?>>',
            defaultTo: 'const <Map<String, Object?>>[]',
          ),
          _named(
            'orderBy',
            'List<Map<String, Object?>>',
            defaultTo: 'const <Map<String, Object?>>[]',
          ),
          _named('limit', 'int?'),
          _named('offset', 'int?'),
        ],
        body: r'''
    final answer = _success(
      'query',
      await call('query', <String, Object?>{
        'store': descriptor.name,
        if (where.isNotEmpty) 'where': where,
        if (orderBy.isNotEmpty) 'orderBy': orderBy,
        'limit': ?limit,
        'offset': ?offset,
      }),
    );
    final records = answer['records'];
    if (records is! List<Object?>) {
      throw ZfaE2eProtocolError(
        'query',
        answer,
        detail: 'expected a "records" list',
      );
    }
    final decoded = <T>[];
    for (final record in records) {
      if (record is! Map<String, Object?>) {
        throw ZfaE2eProtocolError(
          'query',
          answer,
          detail: 'a record is not an object',
        );
      }
      final value = record['value'];
      if (value is! Map<String, Object?>) {
        throw ZfaE2eProtocolError(
          'query',
          answer,
          detail: 'a record carries no "value" object',
        );
      }
      decoded.add(descriptor.decode(value));
    }
    return decoded;''',
      ),
      _method(
        'dispatch',
        async: true,
        returns: 'Future<Map<String, Object?>>',
        annotations: ['override'],
        required: [_positional('intent', 'Object')],
        optional: [
          _named(
            'arguments',
            'Map<String, Object?>',
            defaultTo: 'const <String, Object?>{}',
          ),
        ],
        body: r'''
    final Map<String, Object?> request;
    if (intent is Map<String, Object?>) {
      request = intent;
    } else if (intent is String) {
      request = <String, Object?>{
        'intent': intent,
        'arguments': arguments,
      };
    } else {
      throw ArgumentError.value(
        intent,
        'intent',
        'is not an intent name or a wire request map',
      );
    }
    return _success('dispatch', await call('dispatch', request));''',
      ),
      _method(
        'navigate',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        required: [_positional('route', 'String')],
        optional: [
          _named(
            'pathParameters',
            'Map<String, String>',
            defaultTo: 'const <String, String>{}',
          ),
          _named(
            'queryParameters',
            'Map<String, String>',
            defaultTo: 'const <String, String>{}',
          ),
        ],
        body: r'''
    _success(
      'navigate',
      await call('navigate', <String, Object?>{
        'name': route,
        'pathParameters': pathParameters,
        'queryParameters': queryParameters,
      }),
    );''',
      ),
      _method(
        'waitForTaskIdle',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        optional: [
          _named('taskName', 'String?'),
          _named(
            'timeout',
            'Duration',
            defaultTo: 'const Duration(seconds: 30)',
          ),
        ],
        body: r'''
    final Map<String, Object?> answer;
    try {
      answer = _success(
        'task.waitIdle',
        await call('task.waitIdle', <String, Object?>{
          'taskName': ?taskName,
          'timeoutMs': timeout.inMilliseconds,
        }),
      );
    } on ZfaE2eFailure catch (failure) {
      if (failure.code != 'xray.task.timeout') rethrow;
      throw await _timeout(
        'waitForTaskIdle${taskName == null ? '' : '($taskName)'}',
        timeout,
        detail: failure.message,
      );
    }
    if (answer['idle'] != true) {
      throw await _timeout(
        'waitForTaskIdle${taskName == null ? '' : '($taskName)'}',
        timeout,
        detail: 'the app answered $answer',
      );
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
        optional: [_named('detail', 'String?')],
        docs: [
          '/// Collects the live state a timeout reports.',
          '///',
          '/// Best effort by design: a probe failing while we explain a',
          '/// failure must never replace the failure itself.',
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
      final described = await describe().timeout(deadline);
      final value = described['route'];
      if (value is String) route = value;
      pending = _stringList(described['pendingTasks']);
    } on Object {
      // The timeout is the failure; diagnostics are optional, and a diagnostic
      // deadline expiry keeps the fallbacks collected so far.
    }
    try {
      visible = <String>[
        for (final node in (await ui.tree().timeout(deadline)).flattened)
          if (node.visible) node.contractId,
      ];
    } on Object {
      // Same: the tree may be exactly what is broken, and a diagnostic
      // deadline expiry keeps the fallbacks collected so far.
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
      _method(
        '_success',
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
    if (answer.isEmpty) {
      throw ZfaE2eUnavailable(
        operation,
        'the adapter returned no acknowledgment (empty answer) for $operation; '
        'the operation outcome is unknown and must be revalidated',
      );
    }
    return answer;''',
      ),
    ]);
  });
}
