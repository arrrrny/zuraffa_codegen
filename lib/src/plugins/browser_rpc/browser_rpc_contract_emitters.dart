part of 'browser_rpc_plugin.dart';

extension _BrowserRpcContractEmitters on _BrowserRpcEmitter {
  Class _requestClass() => Class(
    (c) => c
      ..name = requestName
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (q) => q
                  ..name = 'capability'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (q) => q
                  ..name = 'arguments'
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
              "final rawCapability = wire['capability'];\n"
              'final rawArguments = wire[\'arguments\'];\n'
              'return $requestName(\n'
              '  capability: rawCapability is String ? rawCapability : \'\',\n'
              '  arguments: rawArguments is Map<String, Object?>\n'
              '      ? rawArguments\n'
              '      : const <String, Object?>{},\n'
              ');',
            ),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'capability', type: refer('String')),
        finalField(name: 'arguments', type: _mapOf('String', 'Object?')),
      ]),
  );

  /// The wire codec of [requestName], kept off the class body (ZFA010).
  Extension _requestWire() => Extension(
    (e) => e
      ..name = '${prefix}RequestWire'
      ..on = refer(requestName)
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code("{'capability': capability, 'arguments': arguments}"),
        ),
      ),
  );

  Class _responseClass() => Class(
    (c) => c
      ..name = responseName
      ..modifier = ClassModifier.final$
      ..constructors.addAll([
        Constructor(
          (ctor) => ctor
            ..name = 'ok'
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'result'
                  ..toThis = true,
              ),
            )
            ..initializers.add(Code('error = null')),
        ),
        Constructor(
          (ctor) => ctor
            ..name = 'failed'
            ..constant = true
            ..requiredParameters.add(
              Parameter(
                (q) => q
                  ..name = 'error'
                  ..toThis = true,
              ),
            )
            ..initializers.add(Code('result = null')),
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
              "final error = wire['error'];\n"
              'if (error is Map<String, Object?>) {\n'
              '  return $responseName.failed($errorName.fromWire(error));\n'
              '}\n'
              "return $responseName.ok(wire['result']);\n",
            ),
        ),
      ])
      ..fields.addAll([
        finalField(name: 'result', type: refer('Object?')),
        finalField(name: 'error', type: refer('$errorName?')),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'isOk'
            ..type = MethodType.getter
            ..returns = refer('bool')
            ..lambda = true
            ..body = Code('error == null'),
        ),
        Method(
          (m) => m
            ..name = 'resultAs'
            ..types.add(refer('T'))
            ..returns = refer('T?')
            ..lambda = true
            ..body = Code('result is T ? result as T : null'),
        ),
      ]),
  );

  /// The wire codec of [responseName], kept off the class body (ZFA010).
  Extension _responseWire() => Extension(
    (e) => e
      ..name = '${prefix}ResponseWire'
      ..on = refer(responseName)
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toWire'
            ..returns = _mapOf('String', 'Object?')
            ..lambda = true
            ..body = Code(
              "error == null ? {'result': result} : {'error': error!.toWire()}",
            ),
        ),
      ),
  );

  Class _clientInterface() => Class(
    (c) => c
      ..name = clientName
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'transport'
            ..type = MethodType.getter
            ..returns = refer(transportName),
        ),
        Method(
          (m) => m
            ..name = 'capabilities'
            ..type = MethodType.getter
            ..returns = refer('CapabilitySet'),
        ),
        Method(
          (m) => m
            ..name = 'invoke'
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
            ]),
        ),
      ]),
  );

  Extension _typedExtension() => Extension(
    (e) => e
      ..name = '${prefix}Typed'
      ..on = refer(clientName)
      ..methods.addAll([
        for (final method in spec.methods) _typedInvocation(method),
      ]),
  );

  Method _typedInvocation(BrowserRpcMethodSpec method) => Method(
    (m) => m
      ..name = method.invokeName
      ..returns = _futureOf(responseName)
      ..optionalParameters.addAll([
        for (final argument in method.arguments)
          Parameter(
            (q) => q
              ..name = argument.name
              ..named = true
              ..required = argument.required
              ..type = refer(
                argument.required
                    ? argument.type
                    : _nullableType(argument.type),
              ),
          ),
        Parameter(
          (q) => q
            ..name = 'ctx'
            ..named = true
            ..required = true
            ..type = _zfaContext(),
        ),
      ])
      ..lambda = true
      ..body = Code(
        'this.invoke($requestName(capability: ${SpecLibrary.dartStringLiteral(method.name)}, '
        'arguments: <String, Object?>{'
        '${[for (final argument in method.arguments) "${SpecLibrary.dartStringLiteral(argument.name)}: ${argument.required ? argument.name : '?${argument.name}'}"].join(', ')}}), ctx)',
      ),
  );
}
