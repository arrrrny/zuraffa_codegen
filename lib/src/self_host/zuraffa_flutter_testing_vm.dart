part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingVm on ZuraffaFlutterTestingEmitter {
  String _vmFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [
        Directive.import('dart:async'),
        Directive.import('dart:convert'),
        Directive.import('dart:io'),
        Directive.import('package:flutter/foundation.dart'),
        Directive.import('package:vm_service/vm_service.dart', as: 'vm'),
        Directive.import('package:vm_service/vm_service_io.dart', as: 'vm_io'),
        Directive.import('zfa_e2e_driver.dart'),
      ],
      [
        _isolateRecordClass(),
        _vmClientInterface(),
        _liveVmClientClass(),
        _vmDriverClass(),
        _webSocketUriFunction(),
        _flutterRunUriFunction(),
        _selectIsolateFunction(),
      ],
    ),
  );

  Class _isolateRecordClass() => _finalClass(
    'ZfaVmIsolate',
    docs: [
      '/// One isolate the VM service reports, narrowed to what selection needs.',
    ],
    constructors: [
      _constructor(
        constant: true,
        required: [_thisNamed('id', required: true)],
        optional: [
          _thisNamed('name'),
          _thisNamed('extensionRPCs', defaultTo: 'const <String>[]'),
        ],
      ),
    ],
    fields: [
      _field(
        'id',
        'String',
        docs: ['/// The isolate id, e.g. `isolates/123`.'],
      ),
      _field('name', 'String?', docs: ['/// The isolate\'s own name.']),
      _field(
        'extensionRPCs',
        'List<String>',
        docs: ['/// The service extensions registered in the isolate.'],
      ),
    ],
    methods: [
      _method(
        'toString',
        returns: 'String',
        annotations: ['override'],
        body: r"""    return 'ZfaVmIsolate($id, name: $name)';""",
      ),
    ],
  );

  Class _vmClientInterface() => Class((c) {
    c
      ..name = 'ZfaVmServiceClient'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.addAll([
        '/// The narrow VM-service surface the driver needs.',
        '///',
        '/// Narrow on purpose: the real implementation wraps a live',
        '/// `VmService`, and a test can answer the same protocol without one.',
      ]);
    c.methods.addAll([
      _method(
        'isolates',
        returns: 'Future<List<ZfaVmIsolate>>',
        docs: ['/// Every isolate the VM currently reports.'],
      ),
      _method(
        'callExtension',
        returns: 'Future<Map<String, Object?>>',
        required: [
          _positional('isolateId', 'String'),
          _positional('method', 'String'),
          _positional('args', 'Map<String, Object?>'),
        ],
        docs: [
          '/// Calls [method] in [isolateId] with [args], answering the',
          '/// extension\'s JSON.',
          '///',
          '/// [args] is the envelope `{\'request\': <json string>}` the seam',
          '/// reads: it takes `parameters[\'request\']` as a JSON string, so a',
          '/// raw map fails the cast instead of being wrapped.',
        ],
      ),
      _method(
        'close',
        returns: 'Future<void>',
        docs: ['/// Releases the connection.'],
      ),
    ]);
  });

  Class _liveVmClientClass() => Class((c) {
    c
      ..name = 'LiveVmServiceClient'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('ZfaVmServiceClient'))
      ..docs.add('/// [ZfaVmServiceClient] over a live [vm.VmService].');
    c.constructors.add(_constructor(required: [_thisPositional('_service')]));
    c.fields.add(_field('_service', 'vm.VmService'));
    c.methods.addAll([
      _method(
        'isolates',
        async: true,
        returns: 'Future<List<ZfaVmIsolate>>',
        annotations: ['override'],
        body: r'''
    final info = await _service.getVM();
    final refs = info.isolates ?? const <vm.IsolateRef>[];
    final result = <ZfaVmIsolate>[];
    for (final ref in refs) {
      final id = ref.id;
      if (id == null) continue;
      try {
        final isolate = await _service.getIsolate(id);
        result.add(
          ZfaVmIsolate(
            id: id,
            name: isolate.name,
            extensionRPCs:
                isolate.extensionRPCs ?? const <String>[],
          ),
        );
      } on vm.RPCError {
        // Service and system isolates refuse getIsolate; they are not
        // the app isolate, but keep them visible to selection.
        result.add(ZfaVmIsolate(id: id, name: ref.name));
      }
    }
    return result;''',
      ),
      _method(
        'callExtension',
        async: true,
        returns: 'Future<Map<String, Object?>>',
        annotations: ['override'],
        required: [
          _positional('isolateId', 'String'),
          _positional('method', 'String'),
          _positional('args', 'Map<String, Object?>'),
        ],
        body: r'''
    final payload = args['request'];
    if (payload is! String) {
      throw ZfaE2eUnavailable(
        'callExtension',
        'expected JSON-string args["request"] for $method, '
        'got ${payload.runtimeType}',
      );
    }
    final response = await _service.callServiceExtension(
      method,
      isolateId: isolateId,
      args: <String, String>{'request': payload},
    );
    final json = response.json;
    if (json == null) return const <String, Object?>{};
    return Map<String, Object?>.from(json);''',
      ),
      _method(
        'close',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        body: r'''
    try {
      await _service.dispose();
    } on Object {
      // The socket may already be gone; closing twice is not a failure.
    }''',
      ),
    ]);
  });

}
