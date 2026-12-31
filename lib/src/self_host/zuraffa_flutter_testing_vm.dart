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

  Method _webSocketUriFunction() => _method(
    'zfaVmServiceWebSocketUri',
    returns: 'Uri',
    required: [_positional('uri', 'Uri')],
    docs: [
      '/// The WebSocket endpoint of [uri], accepting either VM service form.',
      '///',
      '/// `http(s)` maps to `ws(s)` and the path is completed to `<auth>/ws`;',
      '/// a URI that already ends in `/ws` is kept as is.',
    ],
    body: r'''
  final String scheme;
  switch (uri.scheme) {
    case 'ws':
      scheme = 'ws';
    case 'wss':
      scheme = 'wss';
    case 'http':
      scheme = 'ws';
    case 'https':
      scheme = 'wss';
    default:
      throw ArgumentError.value(
        uri,
        'vmServiceUri',
        'must be an http(s) or ws(s) VM Service URI',
      );
  }
  final path = uri.path;
  final normalized = path.endsWith('/ws')
      ? path
      : '${path.endsWith('/') ? path : '$path/'}ws';
  return uri.replace(scheme: scheme, path: normalized);''',
  );

  Method _flutterRunUriFunction() => _method(
    'zfaVmServiceUriFromFlutterRunOutput',
    returns: 'Uri?',
    required: [_positional('line', 'String')],
    docs: [
      '/// The VM service URI in one `flutter run` output line, or `null`.',
    ],
    body: r'''
  final match = RegExp(
    r'A Dart VM Service .* is available at: (\S+)',
  ).firstMatch(line);
  return match == null ? null : Uri.tryParse(match.group(1)!);''',
  );

  Method _selectIsolateFunction() => _method(
    'selectMainFlutterIsolate',
    returns: 'String?',
    required: [_positional('isolates', 'Iterable<ZfaVmIsolate>')],
    docs: [
      '/// The main Flutter isolate of [isolates], or `null` when there is none.',
      '///',
      '/// The order is the app\'s own declarations first, the runtime\'s last:',
      '/// one registering `ext.zuraffa.*`, then a `main`-named isolate, then',
      '/// one registering `ext.flutter.*`, then the first isolate that is not',
      '/// a known service isolate. Deterministic: the input order decides ties.',
    ],
    body: r'''
  final list = isolates.toList(growable: false);
  if (list.isEmpty) return null;
  for (final isolate in list) {
    if (isolate.extensionRPCs.any((name) => name.startsWith('ext.zuraffa.'))) {
      return isolate.id;
    }
  }
  for (final isolate in list) {
    if (isolate.name == 'main') return isolate.id;
  }
  for (final isolate in list) {
    if (isolate.extensionRPCs.any((name) => name.startsWith('ext.flutter.'))) {
      return isolate.id;
    }
  }
  const serviceNames = <String>{
    'vm-service',
    'kernel-worker',
    'dartdev',
    'dds',
  };
  for (final isolate in list) {
    if (!serviceNames.contains(isolate.name)) return isolate.id;
  }
  return null;''',
  );
}
