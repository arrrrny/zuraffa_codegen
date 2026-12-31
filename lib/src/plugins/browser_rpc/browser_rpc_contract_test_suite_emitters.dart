part of 'browser_rpc_plugin.dart';

extension _BrowserRpcContractSuiteEmitters on _BrowserRpcEmitter {
  /// The emitted `runContractSuite` body: the transport-grouped contract
  /// tests every client must pass, kept in a sibling extension so the
  /// library builder stays under the module ceiling.
  Method _runContractSuiteMethod() {
    // The first descriptor carrying a requirement no earlier descriptor
    // advertises: with nothing provided it is provably unsupportedOnPlatform,
    // so the reduced-provided tests cannot pass by accident.
    String? reducedTarget;
    String? reducedRequirement;
    final seenNames = <String>{};
    final seenRequirements = <String>{};
    for (final method in spec.methods) {
      for (final requirement in method.requiredCapabilities) {
        // The transport token is provided by every client of that transport,
        // so reducing on it would assert the bare set lacks something it has.
        if (requirement.startsWith('transport.')) continue;
        if (!seenNames.contains(requirement) &&
            !seenRequirements.contains(requirement)) {
          reducedTarget = method.name;
          reducedRequirement = requirement;
          break;
        }
      }
      if (reducedTarget != null) break;
      seenNames.add(method.name);
      seenRequirements.addAll(method.requiredCapabilities);
    }
    final requirementText = reducedRequirement ?? '';
    final targetText = reducedTarget ?? '';
    final reducedProvidedTest = reducedTarget == null
        ? ''
        : "  test('derives availability from the provided requirement tokens', () {\n"
              '    final bare = _capabilitiesFor(\n'
              '      client.transport,\n'
              '      provided: const <String>{},\n'
              '    );\n'
              "    expect(bare.contains('transport.\${client.transport.name}'), isTrue);\n"
              '    expect(bare.provides('
              '${SpecLibrary.dartStringLiteral(requirementText)}), isFalse);\n'
              '    expect(\n'
              '      bare.availabilityOf('
              '${SpecLibrary.dartStringLiteral(targetText)}),\n'
              '      $availabilityName.unsupportedOnPlatform,\n'
              '    );\n'
              '    expect(bare.contains('
              '${SpecLibrary.dartStringLiteral(targetText)}), isFalse);\n'
              '  });\n'
              '\n';
    final supportedOverrideTest = reducedTarget == null
        ? ''
        : "  test('a supported override never resurrects an unavailable "
              "descriptor', () {\n"
              '    final capped = _catalog.capabilitySet(\n'
              '      version: $contractVersionName,\n'
              '      transport: client.transport,\n'
              '      availability: {\n'
              '        ${SpecLibrary.dartStringLiteral(targetText)}: '
              '$availabilityName.supported,\n'
              '      },\n'
              '    );\n'
              '    expect(\n'
              '      capped.availabilityOf('
              '${SpecLibrary.dartStringLiteral(targetText)}),\n'
              '      $availabilityName.unsupportedOnPlatform,\n'
              '    );\n'
              '    expect(capped.contains('
              '${SpecLibrary.dartStringLiteral(targetText)}), isFalse);\n'
              '  });\n'
              '\n';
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
              '        capability: ${SpecLibrary.dartStringLiteral(withRequired.name)},\n'
              '      ),\n'
              '      ZfaContext.root(),\n'
              '    );\n'
              '    expect(response.error, isA<${prefix}InvalidArgumentsError>());\n'
              '  });\n'
              '\n';
    final embeddedLiteral = SpecLibrary.dartStringLiteral(
      'transport.${BrowserRpcTransportKind.embedded.name}',
    );
    final bridgeLiteral = SpecLibrary.dartStringLiteral(
      'transport.${BrowserRpcTransportKind.bridge.name}',
    );
    return Method(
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
          '$reducedProvidedTest'
          '$supportedOverrideTest'
          "  test('lets an explicit override win over the derived "
          "verdict', () {\n"
          '    final descriptor = _catalog.descriptors.first;\n'
          '    final overridden = _catalog.capabilitySet(\n'
          '      version: $contractVersionName,\n'
          '      transport: client.transport,\n'
          '      provided: _allRequirements,\n'
          '      availability: {\n'
          '        descriptor.name: $availabilityName.notOnThisTransport,\n'
          '      },\n'
          '    );\n'
          '    expect(\n'
          '      overridden.availabilityOf(descriptor.name),\n'
          '      $availabilityName.notOnThisTransport,\n'
          '    );\n'
          '    expect(overridden.contains(descriptor.name), isFalse);\n'
          '  });\n'
          '\n'
          "  test('refuses a capability its availability marks "
          "unavailable', () async {\n"
          '    final descriptor = _catalog.descriptors.first;\n'
          '    final unavailable = _catalog.capabilitySet(\n'
          '      version: $contractVersionName,\n'
          '      transport: client.transport,\n'
          '      provided: _allRequirements,\n'
          '      availability: {\n'
          '        descriptor.name: $availabilityName.notOnThisTransport,\n'
          '      },\n'
          '    );\n'
          '    final response = await _dispatcher.dispatch(\n'
          '      request: $requestName(capability: descriptor.name),\n'
          '      capabilities: unavailable,\n'
          '      ctx: ZfaContext.root(),\n'
          '    );\n'
          '    expect(\n'
          '      response.error,\n'
          '      isA<${prefix}UnsupportedCapabilityError>(),\n'
          '    );\n'
          '  });\n'
          '\n'
          "  test('round-trips the capability set through its wire "
          "form', () {\n"
          '    final original = _capabilitiesFor(client.transport);\n'
          '    final decoded = CapabilitySet.fromWire(original.toWire());\n'
          '    expect(decoded.version, original.version);\n'
          '    expect(decoded.transport, original.transport);\n'
          '    expect(decoded.platform, original.platform);\n'
          '    expect(decoded.sorted, original.sorted);\n'
          '    expect(decoded.availability, original.availability);\n'
          '  });\n'
          '\n'
          "  test('drops an unknown wire name instead of throwing', () {\n"
          '    final decoded = CapabilitySet.fromWire(const <String, '
          'Object?>{\n'
          "      'version': '0.0.0',\n"
          "      'transport': 'not_a_transport',\n"
          "      'availability': <String, Object?>{\n"
          "        'browser_x': 'not_an_availability',\n"
          '      },\n'
          '    });\n'
          '    expect(decoded.transport, isNull);\n'
          '    expect(decoded.availability, isEmpty);\n'
          '  });\n'
          '\n'
          "  test('merges capability sets through union and intersect', "
          '() {\n'
          '    final left = CapabilitySet(\n'
          '      version: $contractVersionName,\n'
          '      transport: $transportName.embedded,\n'
          "      platform: 'macos',\n"
          "      capabilities: const <String>{'browser_x', 'browser_y'},\n"
          '      availability: const <String, $availabilityName>{\n'
          "        'browser_x': $availabilityName.supported,\n"
          "        'browser_y': $availabilityName.supported,\n"
          '      },\n'
          '    );\n'
          '    final right = CapabilitySet(\n'
          '      version: $contractVersionName,\n'
          "      platform: 'linux',\n"
          '      capabilities: const <String>{\n'
          "        'browser_x',\n"
          "        'browser_y',\n"
          "        'browser_z',\n"
          '      },\n'
          '      availability: const <String, $availabilityName>{\n'
          "        'browser_x': $availabilityName.notOnThisTransport,\n"
          "        'browser_y': $availabilityName.supported,\n"
          "        'browser_z': $availabilityName.supported,\n"
          '      },\n'
          '    );\n'
          '    final merged = left.union(right);\n'
          '    expect(merged.transport, $transportName.embedded);\n'
          "    expect(merged.platform, 'macos');\n"
          "    expect(merged.capabilities.contains('browser_z'), isTrue);\n"
          '    expect(\n'
          "      merged.availabilityOf('browser_x'),\n"
          '      $availabilityName.notOnThisTransport,\n'
          '    );\n'
          '    final common = left.intersect(right);\n'
          "    expect(common.capabilities.contains('browser_z'), isFalse);\n"
          "    expect(common.availabilityOf('browser_x'), isNull);\n"
          '    expect(\n'
          "      common.availabilityOf('browser_y'),\n"
          '      $availabilityName.supported,\n'
          '    );\n'
          '  });\n'
          '\n'
          "  test('dispatches a known capability', () async {\n"
          '    final response = await client.invoke(\n'
          '      $requestName(\n'
          '        capability: ${SpecLibrary.dartStringLiteral(first.name)},\n'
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
          '        capability: ${SpecLibrary.dartStringLiteral((withRequired ?? first).name)},\n'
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
    );
  }
}
