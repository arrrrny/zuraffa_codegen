part of 'xray_seam_factory.dart';

extension XrayTestClientEmitter on XraySeamFactory {
  // ---------------------------------------------------------------------------
  // lib/src/xray/xray_test_client.dart
  // ---------------------------------------------------------------------------

  String _testClient(String appName, String coreVersion, String kernelImport) =>
      _emit(
        appName,
        coreVersion,
        Library((lib) {
          lib
            ..directives.addAll([
              Directive.import('dart:async'),
              Directive.import('dart:convert'),
              Directive.import('package:vm_service/vm_service.dart'),
              Directive.import(kernelImport),
            ])
            ..body.addAll([
              _transportInterface(),
              _inProcessTransport(),
              _vmServiceTransport(),
              _probeSetClass(),
              _clientClass(),
              _decodeAnswer(),
            ]);
        }),
      );

  Class _probeSetClass() => Class((c) {
    c
      ..name = 'XrayProbeSet'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// The probe names a generated app exposes, so a test names a probe\n'
        '/// exactly as the MCP X-Ray bridge does.',
      )
      ..fields.addAll([
        for (final probe in XraySeamFactory._probes)
          Field(
            (f) => f
              ..modifier = FieldModifier.constant
              ..static = true
              ..name = probe.probe
              ..type = refer('String')
              ..assignment = literalString(probe.function).code,
          ),
      ])
      ..fields.add(
        Field(
          (f) => f
            ..modifier = FieldModifier.constant
            ..static = true
            ..name = 'extensions'
            ..type = refer('Map<String, String>')
            ..docs.add(
              '/// The `ext.zuraffa.*` extension each probe function is\n'
              '/// registered as, so a live transport names the same API the\n'
              '/// VM service exposes.',
            )
            ..assignment = Code(
              '<String, String>{\n'
              '${[for (final probe in XraySeamFactory._probes) "  ${probe.probe}: 'ext.zuraffa.${probe.extension}',"].join('\n')}\n'
              '}',
            ),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'extensionOf'
            ..static = true
            ..returns = refer('String?')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'probe'
                  ..type = refer('String'),
              ),
            )
            ..docs.add('/// The extension exposing [probe], or `null`.')
            ..body = const Code('return extensions[probe];'),
        ),
      );
  });

  Class _clientClass() => Class((c) {
    c
      ..name = 'XrayTestClient'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// The typed E2E harness over one `XrayProbeTransport`.\n'
        '///\n'
        '/// Every method decodes the probe\'s JSON answer and throws its\n'
        '/// structured failure as an [AppFailure], so an assertion reads the\n'
        '/// app\'s own verdict instead of a raw string.',
      )
      ..fields.add(
        Field(
          (f) => f
            ..name = 'transport'
            ..modifier = FieldModifier.final$
            ..type = refer('XrayProbeTransport'),
        ),
      )
      ..constructors.add(
        Constructor((ctor) {
          ctor.requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'transport'
                ..toThis = true,
            ),
          );
        }),
      )
      ..methods.addAll([
        _clientMethod(
          name: 'describe',
          probe: 'zfaXrayDescribeJson',
          params: const [],
          request: 'const <String, Object?>{}',
        ),
        _clientMethod(
          name: 'queryStore',
          probe: 'zfaXrayQueryStoreJson',
          params: [
            _named('store', 'String', required: true),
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
          request:
              '<String, Object?>{\n'
              "    'store': store,\n"
              "    if (where.isNotEmpty) 'where': where,\n"
              "    if (orderBy.isNotEmpty) 'orderBy': orderBy,\n"
              "    'limit': ?limit,\n"
              "    'offset': ?offset,\n"
              '  }',
        ),
        _clientMethod(
          name: 'dispatchIntent',
          probe: 'zfaXrayDispatchIntentJson',
          params: [
            _named('intent', 'String', required: true),
            _named(
              'arguments',
              'Map<String, Object?>',
              defaultTo: 'const <String, Object?>{}',
            ),
          ],
          request:
              "<String, Object?>{'intent': intent, 'arguments': arguments}",
        ),
        _clientMethod(
          name: 'tree',
          probe: 'zfaXrayTreeJson',
          params: const [],
          request: 'const <String, Object?>{}',
        ),
        _clientMethod(
          name: 'diff',
          probe: 'zfaXrayDiffJson',
          params: [
            _named('before', 'Map<String, Object?>?'),
            _named('after', 'Map<String, Object?>?'),
          ],
          request:
              '<String, Object?>{\n'
              "    'before': ?before,\n"
              "    'after': ?after,\n"
              '  }',
        ),
        _clientMethod(
          name: 'uiAct',
          probe: 'zfaXrayUiActJson',
          params: [
            _named('action', 'String', required: true),
            _named('target', 'String?'),
            _named(
              'arguments',
              'Map<String, Object?>',
              defaultTo: 'const <String, Object?>{}',
            ),
          ],
          prelude:
              "if (action != 'waitIdle' && target == null) {\n"
              '  throw ArgumentError.value(\n'
              '    target,\n'
              "    'target',\n"
              "    'uiAct needs a target for action \"\$action\"; only \"waitIdle\" may omit it',\n"
              '  );\n'
              '}',
          request:
              '<String, Object?>{\n'
              "    'action': action,\n"
              "    'target': ?target,\n"
              '    ...arguments,\n'
              '  }',
        ),
        _clientMethod(
          name: 'uiQuery',
          probe: 'zfaXrayUiQueryJson',
          params: [
            _named('contractId', 'String?'),
            _named('predicate', 'Map<String, Object?>?'),
          ],
          request:
              '<String, Object?>{\n'
              "    'contractId': ?contractId,\n"
              "    'predicate': ?predicate,\n"
              '  }',
        ),
        _clientMethod(
          name: 'seedStore',
          probe: 'zfaXraySeedStoreJson',
          params: [
            _named('store', 'String', required: true),
            _named('records', 'List<Map<String, Object?>>', required: true),
          ],
          request:
              '<String, Object?>{\n'
              "    'store': store,\n"
              "    'records': records,\n"
              '  }',
        ),
        _clientMethod(
          name: 'waitTaskIdle',
          probe: 'zfaXrayWaitTaskIdleJson',
          params: [_named('taskName', 'String?'), _named('timeoutMs', 'int?')],
          request:
              '<String, Object?>{\n'
              "    'taskName': ?taskName,\n"
              "    'timeoutMs': ?timeoutMs,\n"
              '  }',
        ),
        _clientMethod(
          name: 'navigate',
          probe: 'zfaXrayNavigateJson',
          params: [
            _named('name', 'String', required: true),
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
          request:
              '<String, Object?>{\n'
              "    'name': name,\n"
              "    'pathParameters': pathParameters,\n"
              "    'queryParameters': queryParameters,\n"
              '  }',
        ),
        _clientMethod(
          name: 'openStream',
          probe: 'zfaXrayOpenStreamJson',
          params: [
            _named('stream', 'String', required: true),
            _named('payload', 'Map<String, Object?>?'),
          ],
          request:
              '<String, Object?>{\n'
              "    'stream': stream,\n"
              "    'payload': ?payload,\n"
              '  }',
        ),
        _clientMethod(
          name: 'pollStream',
          probe: 'zfaXrayPollStreamJson',
          params: [_named('streamId', 'String', required: true)],
          request: "<String, Object?>{'streamId': streamId}",
        ),
        _clientMethod(
          name: 'cancelStream',
          probe: 'zfaXrayCancelStreamJson',
          params: [_named('streamId', 'String', required: true)],
          request: "<String, Object?>{'streamId': streamId}",
        ),
      ]);
  });

  Parameter _named(
    String name,
    String type, {
    bool required = false,
    String? defaultTo,
  }) => Parameter((p) {
    p
      ..name = name
      ..named = true
      ..type = refer(type);
    if (required) p.required = true;
    if (defaultTo != null) p.defaultTo = Code(defaultTo);
  });

  Method _clientMethod({
    required String name,
    required String probe,
    required List<Parameter> params,
    required String request,
    String? prelude,
  }) => Method((m) {
    final body = StringBuffer();
    if (prelude != null) body.write('$prelude\n');
    body
      ..write('final answer = await transport.evaluate(\n')
      ..write("  '$probe',\n")
      ..write('  jsonEncode($request),\n')
      ..write(');\n')
      ..write('return _decodeAnswer(answer);');
    m
      ..name = name
      ..modifier = MethodModifier.async
      ..returns = refer('Future<Map<String, Object?>>')
      ..optionalParameters.addAll(params)
      ..docs.add('/// Calls `$probe` and decodes its answer.')
      ..body = Code(body.toString());
  });

  Method _decodeAnswer() => Method((m) {
    m
      ..name = '_decodeAnswer'
      ..returns = refer('Map<String, Object?>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'answer'
            ..type = refer('String'),
        ),
      )
      ..docs.add(
        '/// One probe answer: its object, or the structured failure it carries\n'
        '/// thrown as the [AppFailure] the app reported.',
      )
      ..body = Code(
        'final decoded = jsonDecode(answer);\n'
        'if (decoded is! Map<String, Object?>) {\n'
        "  throw const FormatException('The X-Ray probe answered no JSON object');\n"
        '}\n'
        "final failure = decoded['failure'];\n"
        'if (failure is Map<String, Object?>) {\n'
        '  throw AppFailure.fromWire(failure).getOrThrow();\n'
        '}\n'
        'return decoded;',
      );
  });
}
