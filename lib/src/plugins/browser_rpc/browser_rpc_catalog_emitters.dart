part of 'browser_rpc_plugin.dart';

extension _BrowserRpcCatalogEmitters on _BrowserRpcEmitter {
  // ---------------------------------------------------------------------------
  // The neutral catalog and dispatcher.
  // ---------------------------------------------------------------------------

  /// The descriptor, catalog, policy hook and shared dispatcher.
  Library capabilityLibrary() {
    final clientUri = _uriOf(clientPath, from: capabilityPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(clientUri))
        ..body.addAll([
          _descriptorClass(),
          _descriptorWire(),
          Field(
            (f) => f
              ..name = descriptorsName
              ..modifier = FieldModifier.constant
              ..type = _listOf(descriptorName)
              ..assignment = literalConstList([
                for (final method in spec.methods)
                  refer(descriptorName).call([], {
                    'name': SpecLibrary.dartStringLiteral(method.name),
                    'description': SpecLibrary.dartStringLiteral(
                      method.description,
                    ),
                    'inputSchema': _literalJson(method.resolvedInputSchema),
                    'mutability': refer('$mutabilityName.${method.mutability}'),
                    'risk': refer('$riskName.${method.risk}'),
                    'requiredCapabilities': literalConstSet(
                      method.requiredCapabilities.toSet(),
                    ),
                    'resultContract': SpecLibrary.dartStringLiteral(
                      method.resultContract,
                    ),
                  }),
              ]).code,
          ),
          _catalogClass(),
          _policyClass(),
          _policyDecisionClass(),
          _dispatcherClass(),
        ]),
    );
  }

  Class _descriptorClass() => Class(
    (c) => c
      ..name = descriptorName
      ..modifier = ClassModifier.final$
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..optionalParameters.addAll([
              for (final field in const [
                'name',
                'description',
                'inputSchema',
                'mutability',
                'risk',
                'requiredCapabilities',
                'resultContract',
              ])
                Parameter(
                  (q) => q
                    ..name = field
                    ..named = true
                    ..required = true
                    ..toThis = true,
                ),
            ]),
        ),
      )
      ..fields.addAll([
        finalField(name: 'name', type: refer('String')),
        finalField(name: 'description', type: refer('String')),
        finalField(name: 'inputSchema', type: _mapOf('String', 'Object?')),
        finalField(name: 'mutability', type: refer(mutabilityName)),
        finalField(name: 'risk', type: refer(riskName)),
        finalField(name: 'requiredCapabilities', type: _setOf('String')),
        finalField(name: 'resultContract', type: refer('String')),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'requiredArguments'
            ..type = MethodType.getter
            ..returns = _listOf('String')
            ..body = Code(
              "final required = inputSchema['required'];\n"
              'return required is List\n'
              '    ? required.whereType<String>().toList()\n'
              '    : const <String>[];\n',
            ),
        ),
      ]),
  );

  /// The wire codec of [descriptorName], kept off the class body (ZFA010).
  Extension _descriptorWire() => Extension(
    (e) => e
      ..name = '${prefix}CapabilityDescriptorWire'
      ..on = refer(descriptorName)
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code(
              "{'name': name, 'description': description, "
              "'inputSchema': inputSchema, 'mutability': mutability.name, "
              "'risk': risk.name, 'requiredCapabilities': [..."
              'requiredCapabilities]..sort(), '
              "'resultContract': resultContract}",
            ),
        ),
      ),
  );

  Class _catalogClass() => Class(
    (c) => c
      ..name = catalogName
      ..modifier = ClassModifier.final$
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'descriptors'
                  ..type = TypeReference(
                    (t) => t
                      ..symbol = 'Iterable'
                      ..types.add(refer(descriptorName)),
                  ),
              ),
            )
            ..initializers.add(
              Code('descriptors = List.unmodifiable(descriptors)'),
            )
            ..body = Code(
              'for (final descriptor in this.descriptors) {\n'
              '  _byName[descriptor.name] = descriptor;\n'
              '}\n',
            ),
        ),
      )
      ..fields.addAll([
        finalField(name: 'descriptors', type: _listOf(descriptorName)),
        Field(
          (f) => f
            ..name = '_byName'
            ..modifier = FieldModifier.final$
            ..type = _mapOf('String', descriptorName)
            ..assignment = literalMap(<Object?, Object?>{}).code,
        ),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'lookup'
            ..returns = refer('$descriptorName?')
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'name'
                  ..type = refer('String'),
              ),
            )
            ..lambda = true
            ..body = Code('_byName[name]'),
        ),
        Method(
          (m) => m
            ..name = 'capabilityNames'
            ..type = MethodType.getter
            ..returns = _setOf('String')
            ..lambda = true
            ..body = Code('_byName.keys.toSet()'),
        ),
        Method(
          (m) => m
            ..name = 'capabilitySet'
            ..returns = refer('CapabilitySet')
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'version'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
              Parameter(
                (q) => q
                  ..name = 'transport'
                  ..named = true
                  ..required = true
                  ..type = refer(transportName),
              ),
              Parameter(
                (q) => q
                  ..name = 'platform'
                  ..named = true
                  ..type = refer('String')
                  ..defaultTo = SpecLibrary.dartStringLiteral('').code,
              ),
              Parameter(
                (q) => q
                  ..name = 'provided'
                  ..named = true
                  ..type = _setOf('String')
                  ..defaultTo = literalConstSet(
                    <Object?>{},
                    refer('String'),
                  ).code,
              ),
              Parameter(
                (q) => q
                  ..name = 'availability'
                  ..named = true
                  ..type = _mapOf('String', availabilityName)
                  ..defaultTo = literalConstMap(
                    <Object?, Object?>{},
                    refer('String'),
                    refer(availabilityName),
                  ).code,
              ),
            ])
            ..body = Code(
              'final capabilities = <String>{...provided, '
              "'transport.\${transport.name}'};\n"
              'final resolved = <String, $availabilityName>{};\n'
              'for (final descriptor in descriptors) {\n'
              '  final declared = availability[descriptor.name];\n'
              '  final $availabilityName status;\n'
              '  if (declared != null &&\n'
              '      declared != $availabilityName.supported) {\n'
              '    status = declared;\n'
              '  } else if (descriptor.requiredCapabilities.every(\n'
              '      capabilities.contains)) {\n'
              '    status = $availabilityName.supported;\n'
              '  } else {\n'
              '    status = $availabilityName.unsupportedOnPlatform;\n'
              '  }\n'
              '  resolved[descriptor.name] = status;\n'
              '  if (status == $availabilityName.supported) {\n'
              '    capabilities\n'
              '      ..add(descriptor.name)\n'
              '      ..addAll(descriptor.requiredCapabilities);\n'
              '  }\n'
              '}\n'
              'return CapabilitySet(\n'
              '  version: version,\n'
              '  transport: transport,\n'
              '  platform: platform,\n'
              '  capabilities: capabilities,\n'
              '  availability: resolved,\n'
              ');',
            ),
        ),
      ]),
  );

  Class _policyClass() => Class(
    (c) => c
      ..name = policyName
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.add(
        Method(
          (m) => m
            ..name = 'evaluate'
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
            ]),
        ),
      ),
  );

  Class _policyDecisionClass() => Class(
    (c) => c
      ..name = policyDecisionName
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..name = 'allow'
            ..constant = true
            ..initializers.addAll([
              Code('allowed = true'),
              Code('reason = null'),
            ]),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'deny'
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'reason'
                  ..toThis = true,
              ),
            )
            ..initializers.add(Code('allowed = false')),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'allowed', type: refer('bool')),
        finalField(name: 'reason', type: refer('String?')),
      ]),
  );
}
