part of 'browser_rpc_plugin.dart';

extension _BrowserRpcClientEmitters on _BrowserRpcEmitter {
  // ---------------------------------------------------------------------------
  // The client seam.
  // ---------------------------------------------------------------------------

  /// The versioned client contract, request/response values and error taxonomy.
  Library clientLibrary() {
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..body.addAll([
          Field(
            (f) => f
              ..name = contractVersionName
              ..modifier = FieldModifier.constant
              ..type = refer('String')
              ..assignment = literalString(spec.version).code,
          ),
          _transportEnum(),
          _mutabilityEnum(),
          _riskEnum(),
          _capabilityAvailabilityEnum(),
          _capabilitySetClass(),
          _capabilitySetWire(),
          _transportByNameFunction(),
          _availabilityByNameFunction(),
          _errorBase(),
          for (final error in _errorSubclasses()) error,
          _requestClass(),
          _requestWire(),
          _responseClass(),
          _responseWire(),
          _clientInterface(),
          _typedExtension(),
        ]),
    );
  }

  Enum _transportEnum() => Enum(
    (e) => e
      ..name = transportName
      ..values.addAll([
        for (final transport in BrowserRpcTransportKind.values)
          EnumValue((v) => v..name = transport.name),
      ]),
  );

  Enum _mutabilityEnum() => Enum(
    (e) => e
      ..name = mutabilityName
      ..values.addAll([
        EnumValue((v) => v..name = 'readOnly'),
        EnumValue((v) => v..name = 'idempotent'),
        EnumValue((v) => v..name = 'mutating'),
      ]),
  );

  Enum _riskEnum() => Enum(
    (e) => e
      ..name = riskName
      ..values.addAll([
        EnumValue((v) => v..name = 'low'),
        EnumValue((v) => v..name = 'medium'),
        EnumValue((v) => v..name = 'high'),
      ]),
  );

  Enum _capabilityAvailabilityEnum() => Enum(
    (e) => e
      ..name = availabilityName
      ..values.addAll([
        EnumValue((v) => v..name = 'supported'),
        EnumValue((v) => v..name = 'unsupportedOnPlatform'),
        EnumValue((v) => v..name = 'notOnThisTransport'),
      ]),
  );

  Class _capabilitySetClass() => Class(
    (c) => c
      ..name = 'CapabilitySet'
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'version'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'transport'
                  ..named = true
                  ..toThis = true
                  ..type = refer('$transportName?'),
              ),
              Parameter(
                (q) => q
                  ..name = 'platform'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalString('').code,
              ),
              Parameter(
                (q) => q
                  ..name = 'capabilities'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalConstSet(
                    <Object?>{},
                    refer('String'),
                  ).code,
              ),
              Parameter(
                (q) => q
                  ..name = 'availability'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalConstMap(
                    <Object?, Object?>{},
                    refer('String'),
                    refer(availabilityName),
                  ).code,
              ),
            ]),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'fromWire'
            ..factory = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'wire'
                  ..type = _mapOf('String', 'Object?'),
              ),
            )
            ..body = Code(
              "final rawAvailability = wire['availability'];\n"
              'final availability = <String, $availabilityName>{};\n'
              'if (rawAvailability is Map<String, Object?>) {\n'
              '  for (final entry in rawAvailability.entries) {\n'
              '    final resolved = _availabilityByName(entry.value);\n'
              '    if (resolved != null) availability[entry.key] = resolved;\n'
              '  }\n'
              '}\n'
              'return CapabilitySet(\n'
              "  version: wire['version'] as String? ?? '',\n"
              "  transport: _transportByName(wire['transport']),\n"
              "  platform: wire['platform'] as String? ?? '',\n"
              '  capabilities: {...(wire[\'capabilities\'] as List<Object?>? ?? '
              'const <Object?>[]).whereType<String>()},\n'
              '  availability: availability,\n'
              ');',
            ),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'version', type: refer('String')),
        finalField(name: 'transport', type: refer('$transportName?')),
        finalField(name: 'platform', type: refer('String')),
        finalField(name: 'capabilities', type: _setOf('String')),
        finalField(
          name: 'availability',
          type: _mapOf('String', availabilityName),
        ),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'provides'
            ..returns = refer('bool')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'requirement'
                  ..type = refer('String'),
              ),
            )
            ..lambda = true
            ..body = Code('capabilities.contains(requirement)'),
        ),
        Method(
          (m) => m
            ..name = 'availabilityOf'
            ..returns = refer('$availabilityName?')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'capability'
                  ..type = refer('String'),
              ),
            )
            ..lambda = true
            ..body = Code('availability[capability]'),
        ),
        Method(
          (m) => m
            ..name = 'contains'
            ..returns = refer('bool')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'capability'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final declared = availability[capability];\n'
              'if (declared != null) {\n'
              '  return declared == $availabilityName.supported;\n'
              '}\n'
              'return capabilities.contains(capability);',
            ),
        ),
        Method(
          (m) => m
            ..name = 'containsAll'
            ..returns = refer('bool')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'required'
                  ..type = TypeReference(
                    (t) => t
                      ..symbol = 'Iterable'
                      ..types.add(refer('String')),
                  ),
              ),
            )
            ..lambda = true
            ..body = Code('required.every(capabilities.contains)'),
        ),
        Method(
          (m) => m
            ..name = 'isEmpty'
            ..type = MethodType.getter
            ..returns = refer('bool')
            ..lambda = true
            ..body = Code('capabilities.isEmpty'),
        ),
        Method(
          (m) => m
            ..name = 'sorted'
            ..type = MethodType.getter
            ..returns = _listOf('String')
            ..lambda = true
            ..body = Code('[...capabilities]..sort()'),
        ),
        Method(
          (m) => m
            ..name = 'union'
            ..returns = refer('CapabilitySet')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'other'
                  ..type = refer('CapabilitySet'),
              ),
            )
            ..body = Code(
              'return CapabilitySet(\n'
              '  version: version,\n'
              '  transport: transport ?? other.transport,\n'
              '  platform: platform.isEmpty ? other.platform : platform,\n'
              '  capabilities: {...capabilities, ...other.capabilities},\n'
              '  availability: {...availability, ...other.availability},\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'intersect'
            ..returns = refer('CapabilitySet')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'other'
                  ..type = refer('CapabilitySet'),
              ),
            )
            ..body = Code(
              'return CapabilitySet(\n'
              '  version: version,\n'
              '  transport: transport ?? other.transport,\n'
              '  platform: platform.isEmpty ? other.platform : platform,\n'
              '  capabilities: {...capabilities.where(other.capabilities.contains)},\n'
              '  availability: {\n'
              '    for (final entry in availability.entries)\n'
              '      if (other.availability[entry.key] == entry.value)\n'
              '        entry.key: entry.value,\n'
              '  },\n'
              ');',
            ),
        ),
      ]),
  );

  /// The wire codec of [CapabilitySet], kept off the class body so the type is
  /// not a concrete class *declaring* a codec (ZFA010, AGENTS.md rule 7).
  Extension _capabilitySetWire() => Extension(
    (e) => e
      ..name = '${prefix}CapabilitySetWire'
      ..on = refer('CapabilitySet')
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..body = Code(
              'return {\n'
              "  'version': version,\n"
              "  if (transport != null) 'transport': transport!.name,\n"
              "  if (platform.isNotEmpty) 'platform': platform,\n"
              "  'capabilities': sorted,\n"
              '  if (availability.isNotEmpty)\n'
              "    'availability': {\n"
              '      for (final entry in availability.entries)\n'
              '        entry.key: entry.value.name,\n'
              '    },\n'
              '};',
            ),
        ),
      ),
  );

  /// The tolerant wire-name lookup of [transportName], next to the codec that
  /// uses it so an unknown name decodes to null instead of throwing.
  Method _transportByNameFunction() => Method(
    (m) => m
      ..name = '_transportByName'
      ..returns = refer('$transportName?')
      ..requiredParameters.add(
        Parameter(
          (q) => q
            ..name = 'name'
            ..type = refer('Object?'),
        ),
      )
      ..body = Code(
        'for (final transport in $transportName.values) {\n'
        '  if (transport.name == name) return transport;\n'
        '}\n'
        'return null;',
      ),
  );

  /// The tolerant wire-name lookup of [availabilityName].
  Method _availabilityByNameFunction() => Method(
    (m) => m
      ..name = '_availabilityByName'
      ..returns = refer('$availabilityName?')
      ..requiredParameters.add(
        Parameter(
          (q) => q
            ..name = 'name'
            ..type = refer('Object?'),
        ),
      )
      ..body = Code(
        'for (final availability in $availabilityName.values) {\n'
        '  if (availability.name == name) return availability;\n'
        '}\n'
        'return null;',
      ),
  );

  Class _errorBase() => Class(
    (c) => c
      ..name = errorName
      ..abstract = true
      ..implements.add(refer('Exception'))
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'message'
                  ..toThis = true,
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'cause'
                  ..named = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'details'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalConstMap(
                    <Object?, Object?>{},
                    refer('String'),
                    refer('Object?'),
                  ).code,
              ),
            ]),
        ),
      )
      ..fields.addAll([
        finalField(name: 'message', type: refer('String')),
        finalField(name: 'cause', type: refer('Object?')),
        finalField(name: 'details', type: _mapOf('String', 'Object?')),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'code'
            ..type = MethodType.getter
            ..returns = refer('String'),
        ),
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code(
              "{'code': code, 'message': message, 'details': details}",
            ),
        ),
        Method(
          (m) => m
            ..name = 'fromWire'
            ..static = true
            ..returns = refer(errorName)
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'wire'
                  ..type = _mapOf('String', 'Object?'),
              ),
            )
            ..body = Code(
              "final code = wire['code'];\n"
              "final message = wire['message'] as String? ?? "
              "'browser RPC failure';\n"
              "final details = wire['details'] as Map<String, Object?>? ?? "
              'const <String, Object?>{};\n'
              'return switch (code) {\n'
              "  'transport' => ${prefix}TransportError(message, "
              'details: details),\n'
              "  'unsupported_capability' => "
              '${prefix}UnsupportedCapabilityError(message, '
              'details: details),\n'
              "  'invalid_arguments' => ${prefix}InvalidArgumentsError("
              'message, details: details),\n'
              "  'policy_denied' => ${prefix}PolicyDeniedError(message, "
              'details: details),\n'
              '  _ => ${prefix}ExecutionError(message, details: details),\n'
              '};\n',
            ),
        ),
        Method(
          (m) => m
            ..name = 'toString'
            ..annotations.add(refer('override'))
            ..returns = refer('String')
            ..lambda = true
            ..body = Code("'\$code: \$message'"),
        ),
      ]),
  );

  List<Class> _errorSubclasses() {
    Class subclass(String name, String code) => Class(
      (c) => c
        ..name = '$prefix$name'
        ..modifier = ClassModifier.final$
        ..extend = refer(errorName)
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..constant = true
              ..requiredParameters.add(
                Parameter(
                  (q) => q
                    ..name = 'message'
                    ..toSuper = true,
                ),
              )
              ..optionalParameters.addAll([
                Parameter(
                  (q) => q
                    ..name = 'cause'
                    ..named = true
                    ..toSuper = true,
                ),
                Parameter(
                  (q) => q
                    ..name = 'details'
                    ..named = true
                    ..toSuper = true,
                ),
              ]),
          ),
        )
        ..methods.add(
          Method(
            (m) => m
              ..name = 'code'
              ..annotations.add(refer('override'))
              ..type = MethodType.getter
              ..returns = refer('String')
              ..lambda = true
              ..body = literalString(code).code,
          ),
        ),
    );
    return [
      subclass('TransportError', 'transport'),
      subclass('UnsupportedCapabilityError', 'unsupported_capability'),
      subclass('InvalidArgumentsError', 'invalid_arguments'),
      subclass('PolicyDeniedError', 'policy_denied'),
      subclass('ExecutionError', 'execution'),
    ];
  }
}
