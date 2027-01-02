part of 'browser_rpc_plugin.dart';

/// The `ctx.abortFailure` guard every emitted client `invoke` leads with: a
/// cancelled, expired or budget-spent context returns a transport error before
/// any dispatch or bridge frame is sent (issue #2609 gap 2, matching the
/// hand-written client in arrrrny/zuraffa_browser_core#183).
String _abortFailureGuard() =>
    'final abort = ctx.abortFailure;\n'
    'if (abort != null) {\n'
    '  return BrowserRpcResponse.failed(\n'
    '    BrowserRpcTransportError(abort.message, cause: abort),\n'
    '  );\n'
    '}\n';

extension _BrowserRpcRuntimeEmitters on _BrowserRpcEmitter {
  Class _dispatcherClass() => Class(
    (c) => c
      ..name = dispatcherName
      ..modifier = ClassModifier.final$
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'catalog'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'policy'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'handlers'
                  ..named = true
                  ..required = true
                  ..type = _mapOf('String', _handlerType),
              ),
            ])
            ..initializers.add(Code('_handlers = Map.unmodifiable(handlers)')),
        ),
      )
      ..fields.addAll([
        finalField(name: 'catalog', type: refer(catalogName)),
        finalField(name: 'policy', type: refer(policyName)),
        Field(
          (f) => f
            ..name = '_handlers'
            ..modifier = FieldModifier.final$
            ..type = _mapOf('String', _handlerType),
        ),
      ])
      ..methods.add(
        Method(
          (m) => m
            ..name = 'dispatch'
            ..modifier = MethodModifier.async
            ..returns = _futureOf(responseName)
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
                  ..name = 'capabilities'
                  ..named = true
                  ..required = true
                  ..type = refer('CapabilitySet'),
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
              'final descriptor = catalog.lookup(request.capability);\n'
              'if (descriptor == null) {\n'
              '  return $responseName.failed(${prefix}UnsupportedCapabilityError(\n'
              '    \'no capability named "\${request.capability}"\',\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n'
              'final availability = capabilities.availabilityOf(\n'
              '  request.capability,\n'
              ');\n'
              'if (availability != null &&\n'
              '    availability != $availabilityName.supported) {\n'
              '  return $responseName.failed(${prefix}UnsupportedCapabilityError(\n'
              '    \'"\${request.capability}" is not available on this transport\',\n'
              '    details: <String, Object?>{\n'
              '      \'capability\': request.capability,\n'
              '      \'availability\': availability.name,\n'
              '    },\n'
              '  ));\n'
              '}\n'
              'if (!capabilities.containsAll(descriptor.requiredCapabilities)) {\n'
              '  return $responseName.failed(${prefix}UnsupportedCapabilityError(\n'
              '    \'transport lacks a capability "\${request.capability}" requires\',\n'
              '    details: <String, Object?>{\n'
              '      \'capability\': request.capability,\n'
              '      \'required\': [...descriptor.requiredCapabilities]..sort(),\n'
              '    },\n'
              '  ));\n'
              '}\n'
              'final missing = <String>[\n'
              '  for (final argument in descriptor.requiredArguments)\n'
              '    if (!request.arguments.containsKey(argument)) argument,\n'
              '];\n'
              'if (missing.isNotEmpty) {\n'
              '  return $responseName.failed(${prefix}InvalidArgumentsError(\n'
              '    \'"\${request.capability}" is missing required arguments\',\n'
              '    details: <String, Object?>{\n'
              '      \'capability\': request.capability,\n'
              '      \'missing\': missing,\n'
              '    },\n'
              '  ));\n'
              '}\n'
              'try {\n'
              '  final decision = await policy.evaluate(\n'
              '    request: request,\n'
              '    descriptor: descriptor,\n'
              '    ctx: ctx,\n'
              '  );\n'
              '  if (!decision.allowed) {\n'
              '    return $responseName.failed(${prefix}PolicyDeniedError(\n'
              '      decision.reason ?? \'denied by policy\',\n'
              '      details: <String, Object?>{\'capability\': request.capability},\n'
              '    ));\n'
              '  }\n'
              '} on $errorName catch (error) {\n'
              '  return $responseName.failed(error);\n'
              '} on Object catch (error) {\n'
              '  return $responseName.failed(${prefix}ExecutionError(\n'
              '    \'policy evaluation threw\',\n'
              '    cause: error,\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n'
              'final handler = _handlers[request.capability];\n'
              'if (handler == null) {\n'
              '  return $responseName.failed(${prefix}UnsupportedCapabilityError(\n'
              '    \'no handler is installed for "\${request.capability}"\',\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n'
              'try {\n'
              '  return $responseName.ok(await handler(request.arguments));\n'
              '} on $errorName catch (error) {\n'
              '  return $responseName.failed(error);\n'
              '} on Object catch (error) {\n'
              '  return $responseName.failed(${prefix}ExecutionError(\n'
              '    \'handler for "\${request.capability}" threw\',\n'
              '    cause: error,\n'
              '    details: <String, Object?>{\'capability\': request.capability},\n'
              '  ));\n'
              '}\n',
            ),
        ),
      ),
  );

  // ---------------------------------------------------------------------------
  // The two transports.
  // ---------------------------------------------------------------------------

  /// `EmbeddedBrowserRpcClient` — direct in-process dispatch.
  Library embeddedLibrary() {
    final clientUri = _uriOf(clientPath, from: embeddedPath);
    final capabilityUri = _uriOf(capabilityPath, from: embeddedPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(clientUri))
        ..directives.add(Directive.import(capabilityUri))
        ..body.add(
          Class(
            (c) => c
              ..name = embeddedName
              ..modifier = ClassModifier.final$
              ..implements.add(refer(clientName))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..constant = true
                    ..optionalParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'dispatcher'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'capabilities'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                    ]),
                ),
              )
              ..fields.addAll([
                finalField(name: 'dispatcher', type: refer(dispatcherName)),
                Field(
                  (b) => b
                    ..name = 'capabilities'
                    ..type = refer('CapabilitySet')
                    ..modifier = FieldModifier.final$
                    ..annotations.add(refer('override')),
                ),
              ])
              ..methods.addAll([
                Method(
                  (m) => m
                    ..name = 'transport'
                    ..annotations.add(refer('override'))
                    ..type = MethodType.getter
                    ..returns = refer(transportName)
                    ..lambda = true
                    ..body = Code('$transportName.embedded'),
                ),
                Method(
                  (m) => m
                    ..name = 'invoke'
                    ..annotations.add(refer('override'))
                    ..returns = _futureOf(responseName)
                    ..requiredParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'request'
                          ..type = refer(requestName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..modifier = MethodModifier.async
                    ..body = Code(
                      '${_abortFailureGuard()}'
                      'return dispatcher.dispatch(request: request, '
                      'capabilities: capabilities, ctx: ctx);',
                    ),
                ),
              ]),
          ),
        ),
    );
  }

  /// `BridgeBrowserRpcClient` and the bridge wire it preserves.
  Library bridgeLibrary() {
    final clientUri = _uriOf(clientPath, from: bridgePath);
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(clientUri))
        ..body.addAll([
          Class(
            (c) => c
              ..name = bridgeInterfaceName
              ..abstract = true
              ..modifier = ClassModifier.interface
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'send'
                    ..returns = _futureOf(_mapOf('String', 'Object?'))
                    ..requiredParameters.add(
                      Parameter(
                        (q) => q
                          ..name = 'frame'
                          ..type = _mapOf('String', 'Object?'),
                      ),
                    ),
                ),
              ),
          ),
          Class(
            (c) => c
              ..name = bridgeName
              ..modifier = ClassModifier.final$
              ..implements.add(refer(clientName))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..constant = true
                    ..optionalParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'bridge'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'capabilities'
                          ..named = true
                          ..required = true
                          ..toThis = true,
                      ),
                    ]),
                ),
              )
              ..fields.addAll([
                finalField(name: 'bridge', type: refer(bridgeInterfaceName)),
                Field(
                  (b) => b
                    ..name = 'capabilities'
                    ..type = refer('CapabilitySet')
                    ..modifier = FieldModifier.final$
                    ..annotations.add(refer('override')),
                ),
              ])
              ..methods.addAll([
                Method(
                  (m) => m
                    ..name = 'transport'
                    ..annotations.add(refer('override'))
                    ..type = MethodType.getter
                    ..returns = refer(transportName)
                    ..lambda = true
                    ..body = Code('$transportName.bridge'),
                ),
                Method(
                  (m) => m
                    ..name = 'invoke'
                    ..annotations.add(refer('override'))
                    ..modifier = MethodModifier.async
                    ..returns = _futureOf(responseName)
                    ..requiredParameters.addAll([
                      Parameter(
                        (q) => q
                          ..name = 'request'
                          ..type = refer(requestName),
                      ),
                      Parameter(
                        (q) => q
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = Code(
                      '${_abortFailureGuard()}'
                      'try {\n'
                      '  final frame = await bridge.send(<String, Object?>{\n'
                      "    'kind': '$feature.invoke',\n"
                      "    'version': capabilities.version,\n"
                      "    'request': request.toWire(),\n"
                      '  });\n'
                      '  return $responseName.fromWire(frame);\n'
                      '} on Object catch (error) {\n'
                      '  return $responseName.failed(${prefix}TransportError(\n'
                      "    'bridge transport failed',\n"
                      '    cause: error,\n'
                      '  ));\n'
                      '}\n',
                    ),
                ),
              ]),
          ),
        ]),
    );
  }
}
