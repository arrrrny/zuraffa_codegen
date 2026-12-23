part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingApiDiagnostics on ZuraffaFlutterTestingEmitter {
  Class _timeoutClass() => _finalClass(
    'ZfaE2eTimeout',
    interfaces: ['Exception'],
    docs: [
      '/// A wait that did not settle, carrying the live state that explains',
      '/// it.',
      '///',
      '/// Every wait in this API throws this instead of a bare',
      '/// `TimeoutException`: [route], [visibleContractIds] and',
      '/// [pendingTasks] are exactly what a failing E2E test needs to tell',
      '/// "the app is on the wrong screen" from "the app is still busy".',
    ],
    constructors: [
      _constructor(
        constant: true,
        required: [
          _thisNamed('operation', required: true),
          _thisNamed('timeout', required: true),
        ],
        optional: [
          _thisNamed('route'),
          _thisNamed('visibleContractIds', defaultTo: 'const <String>[]'),
          _thisNamed('pendingTasks', defaultTo: 'const <String>[]'),
          _thisNamed('detail'),
        ],
      ),
    ],
    fields: [
      _field(
        'operation',
        'String',
        docs: [
          '/// What was being waited on, e.g. `ui.waitFor(zfa.button.save)`.',
        ],
      ),
      _field('timeout', 'Duration', docs: ['/// How long it was given.']),
      _field(
        'route',
        'String?',
        docs: ['/// The app\'s current route, when the probe answered one.'],
      ),
      _field(
        'visibleContractIds',
        'List<String>',
        docs: ['/// Every visible contract id at the moment of the failure.'],
      ),
      _field(
        'pendingTasks',
        'List<String>',
        docs: [
          '/// The durable tasks still incomplete at the moment of the',
          '/// failure.',
        ],
      ),
      _field(
        'detail',
        'String?',
        docs: ['/// Anything else the failing operation knows.'],
      ),
    ],
    methods: [
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""
    final lines = <String>[
      'ZfaE2eTimeout: $operation did not settle within '
          '${timeout.inMilliseconds}ms',
      '  route: ${route ?? '<unknown>'}',
      '  visible contractIds: '
          '${visibleContractIds.isEmpty ? '<none>' : visibleContractIds.join(', ')}',
      '  pending tasks: '
          '${pendingTasks.isEmpty ? '<none>' : pendingTasks.join(', ')}',
      if (detail != null) '  detail: $detail',
    ];
    return lines.join('\n');""",
      ),
    ],
  );

  Class _protocolErrorClass() => _finalClass(
    'ZfaE2eProtocolError',
    interfaces: ['Exception'],
    docs: ['/// An `ext.zuraffa.*` answer that does not carry its shape.'],
    constructors: [
      _constructor(
        constant: true,
        required: [_thisPositional('operation'), _thisPositional('answer')],
        optional: [
          Parameter(
            (p) => p
              ..name = 'detail'
              ..named = true
              ..toThis = true,
          ),
        ],
      ),
    ],
    fields: [
      _field('operation', 'String', docs: ['/// The extension that answered.']),
      _field(
        'answer',
        'Map<String, Object?>',
        docs: ['/// The answer received.'],
      ),
      _field('detail', 'String?', docs: ['/// What shape was expected.']),
    ],
    methods: [
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""
    return 'ZfaE2eProtocolError: $operation answered $answer'
        '${detail == null ? '' : ' ($detail)'}';""",
      ),
    ],
  );

  Class _unavailableClass() => _finalClass(
    'ZfaE2eUnavailable',
    interfaces: ['Exception'],
    docs: ['/// The app under test does not expose the requested operation.'],
    constructors: [
      _constructor(
        constant: true,
        required: [_thisPositional('operation'), _thisPositional('fixHint')],
      ),
    ],
    fields: [
      _field('operation', 'String', docs: ['/// The probe that is not wired.']),
      _field('fixHint', 'String', docs: ['/// How to wire it.']),
    ],
    methods: [
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""
    return 'ZfaE2eUnavailable: $operation is not wired ($fixHint)';""",
      ),
    ],
  );

  Class _failureClass() => _finalClass(
    'ZfaE2eFailure',
    interfaces: ['Exception'],
    docs: ['/// The app\'s own structured rejection of one request.'],
    constructors: [
      _constructor(
        constant: true,
        required: [_thisPositional('operation'), _thisPositional('failure')],
      ),
    ],
    fields: [
      _field('operation', 'String', docs: ['/// The extension that rejected.']),
      _field(
        'failure',
        'Map<String, Object?>',
        docs: ['/// The `AppFailure` wire the app answered.'],
      ),
    ],
    methods: [
      _method(
        'code',
        getter: true,
        returns: 'String?',
        docs: ['/// The app\'s stable failure code, e.g. `xray.task.timeout`.'],
        body: r'''
    final value = failure['code'];
    return value is String ? value : null;''',
      ),
      _method(
        'message',
        getter: true,
        returns: 'String?',
        docs: ['/// The app\'s human-readable message.'],
        body: r'''
    final value = failure['message'];
    return value is String ? value : null;''',
      ),
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""
    return 'ZfaE2eFailure($operation): ${code ?? 'unknown'} '
        '${message ?? failure}';""",
      ),
    ],
  );
}
