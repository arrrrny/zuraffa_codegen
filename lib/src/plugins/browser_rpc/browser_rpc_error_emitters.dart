part of 'browser_rpc_plugin.dart';

extension _BrowserRpcErrorEmitters on _BrowserRpcEmitter {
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
              "final rawMessage = wire['message'];\n"
              'final rawDetails = wire[\'details\'];\n'
              'final message = rawMessage is String ? rawMessage : '
              "'browser RPC failure';\n"
              'final details = rawDetails is Map<String, Object?>\n'
              '    ? rawDetails\n'
              '    : const <String, Object?>{};\n'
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
              ..body = SpecLibrary.dartStringLiteral(code).code,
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
