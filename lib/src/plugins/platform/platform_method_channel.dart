/// The Flutter-only `MethodChannel` stub emitted for a platform plugin.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/spec_library.dart';

/// The Flutter-only `MethodChannel<Pkg>Platform` stub.
///
/// [pascal] is the platform's PascalCase name, [stem] its snake-case file
/// stem, [lifecycleType] / [desktopLifecycle] / [desktopBridge] the emitted
/// type names, and [channel] the native channel the stub talks to.
Library methodChannelPlatformLibrary({
  required String pascal,
  required String stem,
  required String lifecycleType,
  required String desktopLifecycle,
  required String desktopBridge,
  required String channel,
}) => Library((b) {
  b.directives.addAll([
    Directive.import('dart:async'),
    Directive.import('package:flutter/services.dart'),
    Directive.import('package:flutter/widgets.dart'),
    Directive.import('${stem}_platform.dart'),
  ]);
  b.body.add(
    Class(
      (c) => c
        ..name = 'MethodChannel${pascal}Platform'
        ..modifier = ClassModifier.final$
        ..implements.addAll([
          refer('${pascal}Platform'),
          refer('${pascal}Port'),
        ])
        ..docs.addAll([
          '/// The `MethodChannel` implementation of both surfaces.',
          '///',
          '/// The lifecycle is a typed broadcast stream fed by the native',
          '/// side\'s `lifecycle` calls and by the host binding\'s',
          '/// [AppLifecycleListener]; [register] installs both and',
          '/// [dispose] removes them.',
        ])
        ..fields.addAll([
          Field(
            (f) => f
              ..name = '_channel'
              ..modifier = FieldModifier.final$
              ..type = refer('MethodChannel', 'package:flutter/services.dart'),
          ),
          Field(
            (f) => f
              ..name = '_desktop'
              ..modifier = FieldModifier.final$
              ..type = refer(desktopLifecycle),
          ),
          Field(
            (f) => f
              ..name = '_lifecycle'
              ..type = refer('StreamController<$lifecycleType>')
              ..assignment = Code(
                'StreamController<$lifecycleType>.broadcast()',
              ),
          ),
          Field(
            (f) => f
              ..name = '_registered'
              ..type = refer('bool')
              ..assignment = const Code('false'),
          ),
          Field(
            (f) => f
              ..name = '_appLifecycle'
              ..type = TypeReference(
                (t) => t
                  ..symbol = 'AppLifecycleListener'
                  ..isNullable = true,
              ),
          ),
        ])
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..optionalParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'channel'
                    ..named = true
                    ..type = TypeReference(
                      (t) => t
                        ..symbol = 'MethodChannel'
                        ..url = 'package:flutter/services.dart'
                        ..isNullable = true,
                    ),
                ),
                Parameter(
                  (p) => p
                    ..name = 'desktop'
                    ..named = true
                    ..type = refer(desktopLifecycle)
                    ..defaultTo = Code('const $desktopBridge()'),
                ),
              ])
              ..initializers.addAll([
                Code(
                  '_channel = channel ?? '
                  'const MethodChannel(${SpecLibrary.dartStringLiteral(channel).code})',
                ),
                const Code('_desktop = desktop'),
              ]),
          ),
        )
        ..methods.addAll([
          Method(
            (m) => m
              ..name = 'isAvailable'
              ..type = MethodType.getter
              ..annotations.add(refer('override'))
              ..returns = refer('bool')
              ..body = const Code('return true;'),
          ),
          Method(
            (m) => m
              ..name = 'lifecycle'
              ..type = MethodType.getter
              ..annotations.add(refer('override'))
              ..returns = refer('Stream<$lifecycleType>')
              ..body = const Code('return _lifecycle.stream;'),
          ),
          Method(
            (m) => m
              ..name = 'register'
              ..annotations.add(refer('override'))
              ..returns = refer('Future<void>')
              ..modifier = MethodModifier.async
              ..body = Code(
                'if (_registered) {\n'
                '  return;\n'
                '}\n'
                'if (_lifecycle.isClosed) {\n'
                '  _lifecycle = StreamController<$lifecycleType>.broadcast();\n'
                '}\n'
                '_channel.setMethodCallHandler(_onMethodCall);\n'
                'WidgetsFlutterBinding.ensureInitialized();\n'
                '_appLifecycle = AppLifecycleListener(\n'
                '  onStateChange: _onHostLifecycle,\n'
                ');\n'
                'try {\n'
                "  await _channel.invokeMethod<void>('register');\n"
                '  final current = await _desktop.currentState();\n'
                '  if (!_lifecycle.isClosed) {\n'
                '    _lifecycle.add(current);\n'
                '  }\n'
                '} on Object catch (_) {\n'
                '  _channel.setMethodCallHandler(null);\n'
                '  _appLifecycle?.dispose();\n'
                '  _appLifecycle = null;\n'
                '  rethrow;\n'
                '}\n'
                '_registered = true;',
              ),
          ),
          Method(
            (m) => m
              ..name = '_onHostLifecycle'
              ..returns = refer('void')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'state'
                    ..type = refer('AppLifecycleState'),
                ),
              )
              ..body = Code(
                'final mapped = switch (state) {\n'
                '  AppLifecycleState.detached => $lifecycleType.detached,\n'
                '  AppLifecycleState.resumed => $lifecycleType.resumed,\n'
                '  AppLifecycleState.inactive => $lifecycleType.inactive,\n'
                '  AppLifecycleState.hidden => $lifecycleType.hidden,\n'
                '  AppLifecycleState.paused => $lifecycleType.paused,\n'
                '};\n'
                'if (!_lifecycle.isClosed) {\n'
                '  _lifecycle.add(mapped);\n'
                '}',
              ),
          ),
          Method(
            (m) => m
              ..name = '_onMethodCall'
              ..returns = refer('Future<Object?>')
              ..modifier = MethodModifier.async
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'call'
                    ..type = refer('MethodCall'),
                ),
              )
              ..body = Code(
                'switch (call.method) {\n'
                "  case 'lifecycle':\n"
                '    final arguments = call.arguments;\n'
                '    final name = arguments is Map\n'
                "        ? arguments['state'] as String?\n"
                '        : arguments is String\n'
                '        ? arguments\n'
                '        : null;\n'
                '    if (!_lifecycle.isClosed) {\n'
                '      _lifecycle.add(\n'
                '        $lifecycleType.values.firstWhere(\n'
                '          (value) => value.name == name,\n'
                '          orElse: () => $lifecycleType.detached,\n'
                '        ),\n'
                '      );\n'
                '    }\n'
                '    return null;\n'
                "  case 'exit':\n"
                '    return _desktop.requestExit();\n'
                '  default:\n'
                '    return null;\n'
                '}',
              ),
          ),
          Method(
            (m) => m
              ..name = 'send'
              ..annotations.add(refer('override'))
              ..returns = refer('Future<Object?>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'method'
                    ..type = refer('String'),
                ),
              )
              ..optionalParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'arguments'
                    ..named = false
                    ..type = TypeReference(
                      (t) => t
                        ..symbol = 'Map'
                        ..types.addAll([refer('String'), refer('Object?')])
                        ..isNullable = true,
                    ),
                ),
              )
              ..body = const Code(
                'return _channel.invokeMethod<Object?>(method, arguments);',
              ),
          ),
          Method(
            (m) => m
              ..name = 'dispose'
              ..annotations.add(refer('override'))
              ..returns = refer('Future<void>')
              ..modifier = MethodModifier.async
              ..body = Code(
                '_registered = false;\n'
                '_channel.setMethodCallHandler(null);\n'
                '_appLifecycle?.dispose();\n'
                '_appLifecycle = null;\n'
                'if (!_lifecycle.isClosed) {\n'
                '  await _lifecycle.close();\n'
                '}',
              ),
          ),
        ]),
    ),
  );
});
