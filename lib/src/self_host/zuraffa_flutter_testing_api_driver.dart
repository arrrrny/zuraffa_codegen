part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingApiDriver on ZuraffaFlutterTestingEmitter {
  Class _uiInterface() => Class((c) {
    c
      ..name = 'ZfaE2eUi'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.add('/// The UI plane of a [ZfaE2eDriver].');
    c.methods.addAll([
      _method(
        'tree',
        returns: 'Future<ZfaE2eNode>',
        docs: ['/// The current UI tree, rooted at the app\'s root contract.'],
      ),
      _method(
        'diff',
        returns: 'Future<ZfaE2eTreeDiff>',
        optional: [_named('before', 'ZfaE2eNode?')],
        docs: [
          '/// The difference between [before] (default: the last tree read)',
          '/// and the current tree.',
        ],
      ),
      _method(
        'waitFor',
        returns: 'Future<ZfaE2eNode>',
        required: [_positional('contractId', 'String')],
        optional: [
          _named(
            'timeout',
            'Duration',
            defaultTo: 'const Duration(seconds: 10)',
          ),
        ],
        docs: [
          '/// Waits until [contractId] is present, or fails with',
          '/// [ZfaE2eTimeout].',
        ],
      ),
      _method(
        'readText',
        returns: 'Future<String?>',
        required: [_positional('contractId', 'String')],
        docs: ['/// The resolved text of [contractId], or `null`.'],
      ),
      _method(
        'tap',
        returns: 'Future<void>',
        required: [_positional('contractId', 'String')],
        docs: ['/// Taps [contractId].'],
      ),
      _method(
        'enterText',
        returns: 'Future<void>',
        required: [
          _positional('contractId', 'String'),
          _positional('text', 'String'),
        ],
        docs: ['/// Types [text] into [contractId].'],
      ),
      _method(
        'toggle',
        returns: 'Future<void>',
        required: [_positional('contractId', 'String')],
        docs: ['/// Toggles [contractId].'],
      ),
      _method(
        'select',
        returns: 'Future<void>',
        required: [
          _positional('contractId', 'String'),
          _positional('option', 'String'),
        ],
        docs: ['/// Selects [option] on [contractId].'],
      ),
      _method(
        'scrollTo',
        returns: 'Future<void>',
        required: [_positional('contractId', 'String')],
        docs: ['/// Scrolls [contractId] into view.'],
      ),
      _method(
        'waitIdle',
        returns: 'Future<void>',
        docs: [
          '/// Waits until the UI has no scheduled frames or running',
          '/// transitions.',
        ],
      ),
    ]);
  });

  Class _driverInterface() => Class((c) {
    c
      ..name = 'ZfaE2eDriver'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.add('/// The one E2E test API both backends implement.');
    c.methods.addAll([
      _method(
        'ui',
        getter: true,
        returns: 'ZfaE2eUi',
        docs: ['/// The UI plane.'],
      ),
      _method(
        'describe',
        returns: 'Future<Map<String, Object?>>',
        docs: [
          '/// What the app exposes right now: route, store types, intents,',
          '/// streams, whether a UI hook is attached, and any pending tasks',
          '/// it reports.',
        ],
      ),
      _method(
        'seedStore',
        generics: ['T'],
        returns: 'Future<int>',
        required: [
          _positional('descriptor', 'ZfaE2eStore<T>'),
          _positional('entities', 'Iterable<T>'),
        ],
        docs: [
          '/// Upserts [entities] into the store [descriptor] names,',
          '/// answering the number of records written.',
        ],
      ),
      _method(
        'queryStore',
        generics: ['T'],
        returns: 'Future<List<T>>',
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
        docs: [
          '/// The store records matching the query, decoded through',
          '/// [descriptor].',
        ],
      ),
      _method(
        'dispatch',
        returns: 'Future<Map<String, Object?>>',
        required: [_positional('intent', 'Object')],
        optional: [
          _named(
            'arguments',
            'Map<String, Object?>',
            defaultTo: 'const <String, Object?>{}',
          ),
        ],
        docs: [
          '/// Dispatches one intent.',
          '///',
          '/// [intent] is an intent name (with [arguments]) or an',
          '/// already-built `{intent: …, arguments: {…}}` request, which',
          '/// wins over [arguments].',
        ],
      ),
      _method(
        'navigate',
        returns: 'Future<void>',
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
        docs: ['/// Navigates to the route [route].'],
      ),
      _method(
        'waitForTaskIdle',
        returns: 'Future<void>',
        optional: [
          _named('taskName', 'String?'),
          _named(
            'timeout',
            'Duration',
            defaultTo: 'const Duration(seconds: 30)',
          ),
        ],
        docs: [
          '/// Waits until no durable task is incomplete, optionally only',
          '/// [taskName].',
        ],
      ),
      _method(
        'close',
        returns: 'Future<void>',
        docs: ['/// Releases the backend\'s resources.'],
      ),
    ]);
  });

  Class _storeClass() => _finalClass(
    'ZfaE2eStore',
    generics: ['T'],
    docs: [
      '/// What the driver needs to know about one store type.',
      '///',
      '/// [name] is the type name the app registers the store under,',
      '/// [encode] turns an entity into its wire map and [decode] turns a',
      '/// wire map back into one.',
    ],
    constructors: [
      _constructor(
        constant: true,
        required: [
          _thisNamed('name', required: true),
          _thisNamed('encode', required: true),
          _thisNamed('decode', required: true),
        ],
      ),
    ],
    fields: [
      _field('name', 'String', docs: ['/// The registered type name.']),
      _field(
        'encode',
        'Map<String, Object?> Function(T value)',
        docs: ['/// Entity to wire.'],
      ),
      _field(
        'decode',
        'T Function(Map<String, Object?> wire)',
        docs: ['/// Wire to entity.'],
      ),
    ],
    methods: [
      _method(
        'fromDescriptor',
        static: true,
        generics: ['E extends ZorphyEntityBase<Object?>'],
        returns: 'ZfaE2eStore<E>',
        required: [_positional('descriptor', 'ZorphyEntityDescriptor<E>')],
        docs: [
          '/// A store descriptor over a generated entity descriptor.',
          '///',
          '/// Decoding is strict: a wire map the entity does not accept',
          '/// throws a [ZfaE2eProtocolError] carrying the boundary',
          '/// violations, never a raw `TypeError`.',
        ],
        body: r'''
    return ZfaE2eStore<E>(
      name: descriptor.typeName,
      encode: descriptor.toWire,
      decode: (wire) {
        final decoded = descriptor.fromWire(wire, mode: ZorphyWireMode.strict);
        return switch (decoded) {
          BoundaryOk<E>(:final value) => value,
          BoundaryErr<E>(:final violations) => throw ZfaE2eProtocolError(
            descriptor.typeName,
            wire,
            detail: 'boundary violations: $violations',
          ),
        };
      },
    );''',
      ),
    ],
  );
}

extension _VmClientClasses on ZuraffaFlutterTestingEmitter {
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
