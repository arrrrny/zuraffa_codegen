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
        body: '\n    final info = await _service.getVM();\n    final refs = info.isolates ?? const <vm.IsolateRef>[];\n    final result = <ZfaVmIsolate>[];\n    for (final ref in refs) {\n      final id = ref.id;\n      if (id == null) continue;\n      try {\n        final isolate = await _service.getIsolate(id);\n        result.add(\n          ZfaVmIsolate(\n            id: id,\n            name: isolate.name,\n            extensionRPCs:\n                isolate.extensionRPCs ?? const <String>[],\n          ),\n        );\n      } on vm.RPCError {\n        // Service and system isolates refuse getIsolate; they are not\n        // the app isolate, but keep them visible to selection.\n        result.add(ZfaVmIsolate(id: id, name: ref.name));\n      }\n    }\n    return result;',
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
        body: '\n    try {\n      await _service.dispose();\n    } on Object {\n      // The socket may already be gone; closing twice is not a failure.\n    }',
      ),
    ]);
  });

  Class _vmDriverClass() => Class((c) {
    c
      ..name = 'ZfaVmServiceE2eDriver'
      ..modifier = ClassModifier.final$
      ..extend = refer('ZfaE2eChannelDriver')
      ..docs.add('/// The live VM-service backend of [ZfaE2eDriver].');
    c.constructors.addAll([
      _constructor(name: '_', required: [_thisPositional('_client')]),
      Constructor((ctor) {
        ctor
          ..name = 'withClient'
          ..factory = true
          ..docs.addAll([
            '/// A driver over an already-built [ZfaVmServiceClient].',
            '///',
            '/// The test seam: production connects with [connect], which',
            '/// owns the socket, the URI normalization and the isolate',
            '/// discovery this exercises.',
          ])
          ..annotations.add(refer('visibleForTesting'))
          ..requiredParameters.add(_positional('client', 'ZfaVmServiceClient'))
          ..body = Code('return ZfaVmServiceE2eDriver._(client);');
      }),
    ]);
    c.fields.addAll([
      _field('_client', 'ZfaVmServiceClient'),
      _mutableField('_isolateId', 'String?'),
      _mutableField('_process', 'Process?'),
      _mutableField('_stdout', 'StreamSubscription<String>?'),
      _mutableField('_stderr', 'StreamSubscription<String>?'),
    ]);
    c.methods.addAll([
      _method(
        'connect',
        static: true,
        async: true,
        returns: 'Future<ZfaVmServiceE2eDriver>',
        required: [_positional('vmServiceUri', 'Uri')],
        optional: [
          _named(
            'timeout',
            'Duration',
            defaultTo: 'const Duration(seconds: 30)',
          ),
        ],
        docs: [
          '/// Attaches to the app whose VM service is at [vmServiceUri].',
          '///',
          '/// [vmServiceUri] is either form the tooling prints: the',
          '/// `http://…/` URI of a `flutter run` banner or the',
          '/// `ws://…/ws` URI a tool connects with. Both normalize to the',
          '/// same WebSocket endpoint ([zfaVmServiceWebSocketUri]).',
        ],
        body: '\n    final webSocketUri = zfaVmServiceWebSocketUri(vmServiceUri);\n    final service = await vm_io\n        .vmServiceConnectUri(webSocketUri.toString())\n        .timeout(timeout);\n    return ZfaVmServiceE2eDriver._(LiveVmServiceClient(service));',
      ),
      _method(
        'launch',
        static: true,
        async: true,
        returns: 'Future<ZfaVmServiceE2eDriver>',
        optional: [
          _named('executable', 'String', defaultTo: "'flutter'"),
          _named('device', 'String', defaultTo: "'linux'"),
          _named('arguments', 'List<String>', defaultTo: 'const <String>[]'),
          _named(
            'timeout',
            'Duration',
            defaultTo: 'const Duration(minutes: 2)',
          ),
          _named('onOutput', 'void Function(String line)?'),
        ],
        docs: [
          '/// Starts `flutter run`, parses its VM service URI and attaches.',
          '///',
          '/// [arguments] are appended after `run -d <device>`, so a caller',
          '/// can pass `--target`, `--flavor` or a dart define. Every output',
          '/// line is forwarded to [onOutput]. The driver owns the process:',
          '/// [close] kills it.',
        ],
        body: r'''
    final process = await Process.start(executable, <String>[
      'run',
      '-d',
      device,
      ...arguments,
    ]);
    final uri = Completer<Uri>();
    final stdoutLines = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    final stderrLines = process.stderr.transform(utf8.decoder);
    final stdout = stdoutLines.listen((line) {
      onOutput?.call(line);
      final parsed = zfaVmServiceUriFromFlutterRunOutput(line);
      if (parsed != null && !uri.isCompleted) uri.complete(parsed);
    });
    final stderr = stderrLines.listen((chunk) {
      onOutput?.call(chunk.trimRight());
    });
    unawaited(process.exitCode.then((code) {
      if (!uri.isCompleted) {
        uri.completeError(
          StateError(
            'flutter run exited with $code before printing the VM service URI',
          ),
        );
      }
    }));
    try {
      final vmServiceUri = await uri.future.timeout(timeout);
      final driver = await connect(vmServiceUri, timeout: timeout);
      return driver
        .._process = process
        .._stdout = stdout
        .._stderr = stderr;
    } on Object {
      await stdout.cancel();
      await stderr.cancel();
      process.kill();
      rethrow;
    }''',
      ),
      _method(
        'call',
        async: true,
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
    final isolateId = await _isolate();
    try {
      return await _client.callExtension(
        isolateId,
        'ext.zuraffa.$extension',
        <String, String>{'request': jsonEncode(request)},
      );
    } on vm.RPCError {
      // Issue 1445 finding 5: clearing the cached isolate and replaying onto
      // "whatever the inventory now selects" can land a mutating command on a
      // DIFFERENT app instance after a hot restart or inventory change, and
      // the caller is never told the target changed. Bind the retry to the
      // intended instance: if the isolate is unchanged, replay against it; if
      // it changed, report an unknown outcome and require revalidation
      // instead of replaying onto a different app.
      // Issue 1925: discover FRESH — _isolate() returns the cached id, which
      // would make the changed-isolate guard dead code and the replay land on
      // a different app isolate after a hot restart.
      // Issue 2122: clear the stale cached isolate BEFORE rediscovery. When
      // _discoverIsolate() throws (hot restart, no app isolate) the obsolete
      // id must not survive the failure, or the next call reuses it and fails
      // again. The local `isolateId` preserves the original id for the
      // changed-isolate comparison; a stable result re-caches the fresh id.
      _isolateId = null;
      final discovered = await _discoverIsolate();
      if (discovered != isolateId) {
        throw ZfaE2eUnavailable(
          'call',
          'the app isolate changed under $extension ($isolateId -> '
          '$discovered) after an RPCError; the command outcome is unknown '
          'and must be revalidated before retrying',
        );
      }
      // Issue 2112: never replay a mutating extension — a replayed
      // store.seed/dispatch/ui.act/navigate would double-apply state. On the
      // same isolate only the idempotent read-only extensions may replay;
      // everything else rethrows with its outcome unknown after the error.
      if (!const {'describe', 'tree', 'query', 'ui.query'}.contains(extension)) {
        throw ZfaE2eUnavailable(
          'call',
          '$extension is not idempotent; after an RPCError on the same '
          'isolate the command outcome is unknown and must not be replayed',
        );
      }
      _isolateId = discovered;
      return _client.callExtension(
        discovered,
        'ext.zuraffa.$extension',
        <String, String>{'request': jsonEncode(request)},
      );
    }''',
      ),
      _method(
        '_discoverIsolate',
        async: true,
        returns: 'Future<String>',
        body: r'''
    final isolates = await _client.isolates();
    final selected = selectMainFlutterIsolate(isolates);
    if (selected == null) {
      throw ZfaE2eUnavailable(
        'discoverMainFlutterIsolate',
        'the VM reports no Flutter isolate ($isolates): start the app in '
        'debug mode so its main isolate registers ext.zuraffa.* or '
        'ext.flutter.*',
      );
    }
    return selected;''',
      ),
      _method(
        '_isolate',
        async: true,
        returns: 'Future<String>',
        body: '\n    final cached = _isolateId;\n    if (cached != null) return cached;\n    return _isolateId = await _discoverIsolate();',
      ),
      _method(
        'close',
        async: true,
        returns: 'Future<void>',
        annotations: ['override'],
        body: '\n    await _stdout?.cancel();\n    await _stderr?.cancel();\n    _stdout = null;\n    _stderr = null;\n    _process?.kill();\n    _process = null;\n    await _client.close();',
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
