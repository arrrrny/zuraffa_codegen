part of 'browser_rpc_plugin.dart';

extension _BrowserRpcContractTestEmitters on _BrowserRpcEmitter {
  // ---------------------------------------------------------------------------
  // The shared contract suite.
  // ---------------------------------------------------------------------------

  /// The test both transports run, plus their discovery-advertised cases.
  Library contractTestLibrary() {
    final clientUri = _uriOf(clientPath, from: contractTestPath);
    final capabilityUri = _uriOf(capabilityPath, from: contractTestPath);
    final embeddedUri = _uriOf(embeddedPath, from: contractTestPath);
    final bridgeUri = _uriOf(bridgePath, from: contractTestPath);
    final first = spec.methods.first;
    final withRequired = _firstOrNull(
      spec.methods.where((method) => method.requiredArguments.isNotEmpty),
    );
    final arguments = <String, Object?>{
      for (final argument in first.arguments)
        if (argument.required) argument.name: _sampleValue(argument.type),
    };
    final requiredArguments = <String, Object?>{
      for (final argument in (withRequired ?? first).arguments)
        if (argument.required) argument.name: _sampleValue(argument.type),
    };
    final missingArgumentTest = withRequired == null
        ? ''
        : "  test('rejects a request missing a required argument', () async {\n"
              '    final response = await client.invoke(\n'
              '      $requestName(\n'
              '        capability: ${literalString(withRequired.name)},\n'
              '      ),\n'
              '      ZfaContext.root(),\n'
              '    );\n'
              '    expect(response.error, isA<${prefix}InvalidArgumentsError>());\n'
              '  });\n'
              '\n';
    final embeddedLiteral = literalString(
      'transport.${BrowserRpcTransportKind.embedded.name}',
    );
    final bridgeLiteral = literalString(
      'transport.${BrowserRpcTransportKind.bridge.name}',
    );
    final providedCapabilities = <String>{
      for (final method in spec.methods) ...method.requiredCapabilities,
    };

    return Library(
      (b) => b
        ..directives.add(Directive.import('package:test/test.dart'))
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.addAll([
          Directive.import(clientUri),
          Directive.import(capabilityUri),
          if (embeddedSelected) Directive.import(embeddedUri),
          if (bridgeSelected) Directive.import(bridgeUri),
        ])
        ..body.addAll([
          Field(
            (f) => f
              ..name = '_catalog'
              ..modifier = FieldModifier.final$
              ..type = refer(catalogName)
              ..assignment = refer(catalogName)
                  .call([refer(descriptorsName)])
                  .code,
          ),
          Field(
            (f) => f
              ..name = '_policy'
              ..modifier = FieldModifier.final$
              ..type = refer('_RecordingPolicy')
              ..assignment = refer('_RecordingPolicy').call([]).code,
          ),
          Field(
            (f) => f
              ..name = '_dispatcher'
              ..modifier = FieldModifier.final$
              ..type = refer(dispatcherName)
              ..assignment = refer(dispatcherName).call([], {
                'catalog': refer('_catalog'),
                'policy': refer('_policy'),
                'handlers': literalMap({
                  for (final method in spec.methods)
                    method.name: Method(
                      (m) => m
                        ..lambda = true
                        ..requiredParameters.add(
                          Parameter(
                            (q) => q
                              ..name = 'arguments'
                              ..type = _mapOf('String', 'Object?'),
                          ),
                        )
                        ..body = Code('Future<Object?>.value(arguments)'),
                    ).closure,
                }),
              }).code,
          ),
          Method(
            (m) => m
              ..name = '_capabilitiesFor'
              ..returns = refer('CapabilitySet')
              ..requiredParameters.add(
                Parameter(
                  (q) => q
                    ..name = 'transport'
                    ..type = refer(transportName),
                ),
              )
              ..lambda = true
              ..body = Code(
                '_catalog.capabilitySet('
                'version: $contractVersionName, transport: transport, '
                'provided: ${literalConstSet(providedCapabilities).code})',
              ),
          ),
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Code(
                '${embeddedSelected ? "runContractSuite('embedded', () => "
                          '$embeddedName(dispatcher: _dispatcher, '
                          'capabilities: _capabilitiesFor($transportName.embedded)));\n' : ''}'
                '${bridgeSelected ? "runContractSuite('bridge', () => "
                          '$bridgeName(bridge: _LoopbackBridge(_dispatcher, '
                          '_capabilitiesFor($transportName.bridge)), '
                          'capabilities: _capabilitiesFor($transportName.bridge)));\n' : ''}',
              ),
          ),
          Method(
            (m) => m
              ..name = 'runContractSuite'
              ..returns = refer('void')
              ..requiredParameters.addAll([
                Parameter(
                  (q) => q
                    ..name = 'name'
                    ..type = refer('String'),
                ),
                Parameter(
                  (q) => q
                    ..name = 'createClient'
                    ..type = refer('$clientName Function()'),
                ),
              ])
              ..body = Code(
                "group('\$name transport contract', () {\n"
                '  late $clientName client;\n'
                '  setUp(() {\n'
                '    client = createClient();\n'
                '    _policy.denyNext = false;\n'
                '  });\n'
                '\n'
                "  test('advertises a versioned capability set with every "
                "catalog entry', () {\n"
                '    expect(client.capabilities.version, $contractVersionName);\n'
                '    for (final descriptor in _catalog.descriptors) {\n'
                '      expect(\n'
                '        client.capabilities.contains(descriptor.name),\n'
                '        isTrue,\n'
                '        reason: descriptor.name,\n'
                '      );\n'
                '      for (final required in descriptor.requiredCapabilities) {\n'
                '        expect(\n'
                '          client.capabilities.contains(required),\n'
                '          isTrue,\n'
                '          reason: required,\n'
                '        );\n'
                '      }\n'
                '      expect(\n'
                '        client.capabilities.availabilityOf(descriptor.name),\n'
                '        $availabilityName.supported,\n'
                '        reason: descriptor.name,\n'
                '      );\n'
                '    }\n'
                '  });\n'
                '\n'
                "  test('dispatches a known capability', () async {\n"
                '    final response = await client.invoke(\n'
                '      $requestName(\n'
                '        capability: ${literalString(first.name)},\n'
                '        arguments: ${_source(_literalJson(arguments))},\n'
                '      ),\n'
                '      ZfaContext.root(),\n'
                '    );\n'
                '    expect(response.isOk, isTrue, reason: response.error?.message);\n'
                '    expect(response.resultAs<Map<String, Object?>>(), isNotNull);\n'
                '  });\n'
                '\n'
                "  test('maps an unknown capability onto the error taxonomy', "
                '() async {\n'
                '    final response = await client.invoke(\n'
                '      const $requestName(capability: \'not_a_capability\'),\n'
                '      ZfaContext.root(),\n'
                '    );\n'
                '    expect(response.error, isA<${prefix}UnsupportedCapabilityError>());\n'
                "    expect(response.error!.code, 'unsupported_capability');\n"
                '  });\n'
                '\n'
                '$missingArgumentTest'
                "  test('surfaces a policy denial', () async {\n"
                '    _policy.denyNext = true;\n'
                '    final response = await client.invoke(\n'
                '      $requestName(\n'
                '        capability: ${literalString((withRequired ?? first).name)},\n'
                '        arguments: ${_source(_literalJson(requiredArguments))},\n'
                '      ),\n'
                '      ZfaContext.root(),\n'
                '    );\n'
                '    expect(response.error, isA<${prefix}PolicyDeniedError>());\n'
                '  });\n'
                '\n'
                "  test('advertises its transport-specific cases through "
                "discovery', () {\n"
                '    if (client.capabilities.contains($embeddedLiteral)) {\n'
                '      expect(client.transport, $transportName.embedded);\n'
                '    }\n'
                '    if (client.capabilities.contains($bridgeLiteral)) {\n'
                '      expect(client.transport, $transportName.bridge);\n'
                '    }\n'
                '  });\n'
                '});\n',
              ),
          ),
          Class(
            (c) => c
              ..name = '_RecordingPolicy'
              ..modifier = ClassModifier.final$
              ..implements.add(refer(policyName))
              ..fields.add(
                Field(
                  (f) => f
                    ..name = 'denyNext'
                    ..type = refer('bool')
                    ..assignment = literalBool(false).code,
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'evaluate'
                    ..annotations.add(refer('override'))
                    ..modifier = MethodModifier.async
                    ..returns = _futureOf(policyDecisionName)
                    ..optionalParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'request'
                          ..named = true
                          ..required = true
                          ..type = refer(requestName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'descriptor'
                          ..named = true
                          ..required = true
                          ..type = refer(descriptorName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'ctx'
                          ..named = true
                          ..required = true
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = Code(
                      'if (denyNext) {\n'
                      '  return const $policyDecisionName.deny(\n'
                      "    'denied by the contract suite',\n"
                      '  );\n'
                      '}\n'
                      'return const $policyDecisionName.allow();\n',
                    ),
                ),
              ),
          ),
          if (bridgeSelected)
            Class(
              (c) => c
                ..name = '_LoopbackBridge'
                ..modifier = ClassModifier.final$
                ..implements.add(refer(bridgeInterfaceName))
                ..constructors.add(
                  Constructor(
                    (ctor) => ctor
                      ..requiredParameters.addAll([
                        Parameter(
                          (q) => q
                            ..name = '_dispatcher'
                            ..toThis = true,
                        ),
                        Parameter(
                          (q) => q
                            ..name = '_capabilities'
                            ..toThis = true,
                        ),
                      ]),
                  ),
                )
                ..fields.addAll([
                  finalField(name: '_dispatcher', type: refer(dispatcherName)),
                  finalField(
                    name: '_capabilities',
                    type: refer('CapabilitySet'),
                  ),
                ])
                ..methods.add(
                  Method(
                    (m) => m
                      ..name = 'send'
                      ..annotations.add(refer('override'))
                      ..modifier = MethodModifier.async
                      ..returns = _futureOf(_mapOf('String', 'Object?'))
                      ..requiredParameters.add(
                        Parameter(
                          (q) => q
                            ..name = 'frame'
                            ..type = _mapOf('String', 'Object?'),
                        ),
                      )
                      ..body = Code(
                        'final request = $requestName.fromWire(\n'
                        "  frame['request'] as Map<String, Object?>,\n"
                        ');\n'
                        'final response = await _dispatcher.dispatch(\n'
                        '  request: request,\n'
                        '  capabilities: _capabilities,\n'
                        '  ctx: ZfaContext.root(),\n'
                        ');\n'
                        'return response.toWire();\n',
                      ),
                  ),
                ),
            ),
        ]),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared helpers.
  // ---------------------------------------------------------------------------

  Reference get _handlerType =>
      refer('Future<Object?> Function(Map<String, Object?>)');

  /// A sample value for a declared argument [type], so the contract suite can
  /// send a request the dispatcher accepts.
  Object? _sampleValue(String type) {
    final trimmed = type.trim();
    if (trimmed == 'String') return 'sample';
    if (trimmed == 'int') return 1;
    if (trimmed == 'double' || trimmed == 'num') return 1.0;
    if (trimmed == 'bool') return true;
    if (trimmed == 'Map<String, Object?>') return <String, Object?>{};
    if (trimmed == 'List<String>') return <String>[];
    return null;
  }

  /// The Dart source of [expression], so it can be spliced into a raw [Code]
  /// body (an Expression's own toString is a debug form, not source).
  String _source(Expression expression) => expression
      .accept<StringSink>(
        DartEmitter(allocator: Allocator(), useNullSafetySyntax: true),
      )
      .toString();

  /// Emits a JSON value as a const literal expression.
  Expression _literalJson(Object? value) {
    if (value is Map) {
      return literalConstMap({
        for (final entry in value.entries) entry.key: _literalJson(entry.value),
      });
    }
    if (value is List) {
      return literalConstList([for (final item in value) _literalJson(item)]);
    }
    if (value is String) return literalString(value);
    if (value is bool) return literalBool(value);
    if (value is num) return literal(value);
    return literalNull;
  }

  Reference _mapOf(String key, Object value) => TypeReference(
    (t) => t
      ..symbol = 'Map'
      ..types.addAll([refer(key), _asReference(value)]),
  );

  Reference _asReference(Object value) =>
      value is Reference ? value : refer(value as String);

  Reference _listOf(String element) => TypeReference(
    (t) => t
      ..symbol = 'List'
      ..types.add(refer(element)),
  );

  Reference _setOf(String element) => TypeReference(
    (t) => t
      ..symbol = 'Set'
      ..types.add(refer(element)),
  );

  Reference _futureOf(Object value) => TypeReference(
    (t) => t
      ..symbol = 'Future'
      ..types.add(_asReference(value)),
  );

  /// The import URI of [path] as seen from [from] (both repo-relative).
  String _uriOf(String path, {required String from}) {
    final package = packageName;
    if (package != null && path.startsWith('lib/')) {
      return 'package:$package/${path.substring('lib/'.length)}';
    }
    return p.url.relative(path, from: p.url.dirname(from));
  }
}
