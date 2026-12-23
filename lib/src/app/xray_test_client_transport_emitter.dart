part of 'xray_seam_factory.dart';

extension XrayTestClientTransportEmitter on XraySeamFactory {
  Class _transportInterface() => Class((c) {
    c
      ..name = 'XrayProbeTransport'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.add(
        '/// How `XrayTestClient` reaches the probes.\n'
        '///\n'
        '/// `XrayInProcessTransport` is the headless Dart VM (the probes are\n'
        '/// called as plain functions); a Flutter E2E suite implements this\n'
        '/// over `package:vm_service` and attaches to the running app\'s VM.',
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'evaluate'
            ..returns = refer('Future<String>')
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'probe'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'requestJson'
                  ..type = refer('String'),
              ),
            ])
            ..docs.add(
              '/// Evaluates [probe] with [requestJson] and answers its JSON.',
            ),
        ),
      );
  });

  Class _inProcessTransport() => Class((c) {
    c
      ..name = 'XrayInProcessTransport'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('XrayProbeTransport'))
      ..docs.add(
        '/// The headless transport: calls the app\'s probe functions directly\n'
        '/// in the isolate a `dart test` runs in.',
      )
      ..fields.add(
        Field(
          (f) => f
            ..name = 'probes'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'Map<String, FutureOr<String> Function(String requestJson)>',
            ),
        ),
      )
      ..constructors.add(
        Constructor((ctor) {
          ctor.requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'probes'
                ..toThis = true,
            ),
          );
        }),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'evaluate'
            ..modifier = MethodModifier.async
            ..returns = refer('Future<String>')
            ..annotations.add(refer('override'))
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'probe'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'requestJson'
                  ..type = refer('String'),
              ),
            ])
            ..body = Code(
              'final function = probes[probe];\n'
              'if (function == null) {\n'
              "  throw ArgumentError.value(probe, 'probe', 'is not wired');\n"
              '}\n'
              'return function(requestJson);',
            ),
        ),
      );
  });

  Class _vmServiceTransport() => Class((c) {
    c
      ..name = 'XrayVmServiceTransport'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('XrayProbeTransport'))
      ..docs.add(
        '/// The live transport: calls the generated `ext.zuraffa.*`\n'
        '/// VM-service extensions on a running app.\n'
        '///\n'
        '/// Connect it with `vmServiceConnectUri` (the WebSocket URI\n'
        '/// `flutter run` prints), then drive the same probes the headless\n'
        '/// transport does.\n',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'service'
            ..modifier = FieldModifier.final$
            ..type = refer('VmService'),
        ),
        Field(
          (f) => f
            ..name = 'isolateId'
            ..modifier = FieldModifier.final$
            ..type = refer('String?'),
        ),
      ])
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'service'
                  ..toThis = true,
              ),
            )
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'isolateId'
                  ..named = true
                  ..toThis = true,
              ),
            );
        }),
      )
      ..methods.add(
        Method((m) {
          m
            ..name = 'evaluate'
            ..modifier = MethodModifier.async
            ..returns = refer('Future<String>')
            ..annotations.add(refer('override'))
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'probe'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'requestJson'
                  ..type = refer('String'),
              ),
            ])
            ..docs.add(
              '/// Calls the extension exposing [probe] and answers its JSON.',
            )
            ..body = Code(
              'final extension = XrayProbeSet.extensionOf(probe);\n'
              'if (extension == null) {\n'
              "  throw ArgumentError.value(probe, 'probe', 'is not a generated probe');\n"
              '}\n'
              'final response = await service.callServiceExtension(\n'
              '  extension,\n'
              '  isolateId: isolateId ?? (await service.getVM()).isolates!.first.id,\n'
              "  args: <String, String>{'request': requestJson},\n"
              ');\n'
              'final result = response.json;\n'
              'if (result == null) {\n'
              "  throw StateError('The VM service answered no result for \$extension');\n"
              '}\n'
              'return jsonEncode(result);',
            );
        }),
      );
  });
}
