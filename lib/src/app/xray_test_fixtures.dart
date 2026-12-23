part of 'xray_seam_factory.dart';

extension XrayTestFixtures on XraySeamFactory {
  Class _fakeUiHookClass() => Class((c) {
    c
      ..name = '_FakeUiHook'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('ZfaXrayUiHook'))
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'treeJson'
            ..returns = refer('Map<String, Object?>')
            ..annotations.add(refer('override'))
            ..body = const Code(
              'return <String, Object?>{\n'
              "  'root': <String, Object?>{\n"
              "    'contractId': 'home.screen',\n"
              "    'type': 'screen',\n"
              '  },\n'
              '};',
            ),
        ),
        Method(
          (m) => m
            ..name = 'diffJson'
            ..returns = refer('Map<String, Object?>')
            ..annotations.add(refer('override'))
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'before'
                  ..type = refer('Map<String, Object?>'),
              ),
              Parameter(
                (p) => p
                  ..name = 'after'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..body = const Code(
              'return <String, Object?>{\n'
              "  'before': before,\n"
              "  'after': after,\n"
              "  'added': const <String>[],\n"
              "  'removed': const <String>[],\n"
              "  'changed': const <String>[],\n"
              '};',
            ),
        ),
        Method(
          (m) => m
            ..name = 'query'
            ..returns = refer('Map<String, Object?>')
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'request'
                  ..type = refer('Map<String, Object?>'),
              ),
            )
            ..body = const Code(
              'return <String, Object?>{\n'
              "  'contractId': request['contractId'],\n"
              "  'text': 'fake',\n"
              "  'hitTestable': true,\n"
              '};',
            ),
        ),
        Method(
          (m) => m
            ..name = 'act'
            ..modifier = MethodModifier.async
            ..returns = refer('Future<Map<String, Object?>>')
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'request'
                  ..type = refer('Map<String, Object?>'),
              ),
            )
            ..body = const Code(
              'return <String, Object?>{\n'
              "  'acted': true,\n"
              "  'action': request['action'],\n"
              "  'target': request['target'],\n"
              '};',
            ),
        ),
      ]);
  });
  Class _fakeNavigationClass() => Class((c) {
    c
      ..name = '_FakeNavigation'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('ZfaNavigationPort'))
      ..fields.add(
        Field(
          (f) => f
            ..name = '_state'
            ..type = refer('ZfaRouteState')
            ..assignment = Code(
              'const ZfaRouteState(\n'
              "  location: '/',\n"
              "  path: '/',\n"
              "  matchedLocation: '/',\n"
              ')',
            ),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'currentState'
            ..type = MethodType.getter
            ..returns = refer('ZfaRouteState')
            ..annotations.add(refer('override'))
            ..body = const Code('return _state;'),
        ),
        Method(
          (m) => m
            ..name = 'stateStream'
            ..type = MethodType.getter
            ..returns = refer('Stream<ZfaRouteState>')
            ..annotations.add(refer('override'))
            ..body = const Code('return const Stream<ZfaRouteState>.empty();'),
        ),
        Method(
          (m) => m
            ..name = 'windowStates'
            ..type = MethodType.getter
            ..returns = refer('List<ZfaRouteState>')
            ..annotations.add(refer('override'))
            ..body = const Code('return <ZfaRouteState>[_state];'),
        ),
        Method(
          (m) => m
            ..name = 'goNamed'
            ..returns = refer('Future<Result<void, AppFailure>>')
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'name'
                  ..type = refer('String'),
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'pathParameters'
                  ..named = true
                  ..type = refer('Map<String, String>')
                  ..defaultTo = const Code('const <String, String>{}'),
              ),
              Parameter(
                (p) => p
                  ..name = 'queryParameters'
                  ..named = true
                  ..type = refer('Map<String, String>')
                  ..defaultTo = const Code('const <String, String>{}'),
              ),
              Parameter(
                (p) => p
                  ..name = 'context'
                  ..named = true
                  ..required = true
                  ..type = refer('ZfaContext'),
              ),
            ])
            ..body = Code(
              '_state = ZfaRouteState(\n'
              "  location: '/\$name',\n"
              '  path: name,\n'
              '  matchedLocation: name,\n'
              '  pathParameters: pathParameters,\n'
              '  queryParameters: queryParameters,\n'
              ');\n'
              'return Future<Result<void, AppFailure>>.value(\n'
              '  const Result<void, AppFailure>.ok(null),\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'goNamedScoped'
            ..returns = refer('Future<Result<void, AppFailure>>')
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'name'
                  ..type = refer('String'),
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'windowId'
                  ..named = true
                  ..type = refer('String')
                  ..defaultTo = const Code("'main'"),
              ),
              Parameter(
                (p) => p
                  ..name = 'tabId'
                  ..named = true
                  ..type = refer('String?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'profileId'
                  ..named = true
                  ..type = refer('String?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'pathParameters'
                  ..named = true
                  ..type = refer('Map<String, String>')
                  ..defaultTo = const Code('const <String, String>{}'),
              ),
              Parameter(
                (p) => p
                  ..name = 'queryParameters'
                  ..named = true
                  ..type = refer('Map<String, String>')
                  ..defaultTo = const Code('const <String, String>{}'),
              ),
              Parameter(
                (p) => p
                  ..name = 'context'
                  ..named = true
                  ..required = true
                  ..type = refer('ZfaContext'),
              ),
            ])
            ..body = const Code(
              'return goNamed(\n'
              '  name,\n'
              '  pathParameters: pathParameters,\n'
              '  queryParameters: queryParameters,\n'
              '  context: context,\n'
              ');',
            ),
        ),
        for (final name in const ['pushNamed', 'replaceNamed'])
          Method(
            (m) => m
              ..name = name
              ..returns = refer('Future<Result<void, AppFailure>>')
              ..annotations.add(refer('override'))
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'name'
                    ..type = refer('String'),
                ),
              )
              ..optionalParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'pathParameters'
                    ..named = true
                    ..type = refer('Map<String, String>')
                    ..defaultTo = const Code('const <String, String>{}'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'queryParameters'
                    ..named = true
                    ..type = refer('Map<String, String>')
                    ..defaultTo = const Code('const <String, String>{}'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'context'
                    ..named = true
                    ..required = true
                    ..type = refer('ZfaContext'),
                ),
              ])
              ..body = const Code(
                'return goNamed(\n'
                '  name,\n'
                '  pathParameters: pathParameters,\n'
                '  queryParameters: queryParameters,\n'
                '  context: context,\n'
                ');',
              ),
          ),
        Method(
          (m) => m
            ..name = 'openDeepLink'
            ..returns = refer('Future<Result<void, AppFailure>>')
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'uri'
                  ..type = refer('Uri'),
              ),
            )
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'context'
                  ..named = true
                  ..required = true
                  ..type = refer('ZfaContext'),
              ),
            )
            ..body = const Code(
              'return goNamed(\n'
              '  uri.path,\n'
              '  context: context,\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'pop'
            ..returns = refer('Future<Result<void, AppFailure>>')
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'context'
                  ..type = refer('ZfaContext'),
              ),
            )
            ..body = const Code(
              'return Future<Result<void, AppFailure>>.value(\n'
              '  const Result<void, AppFailure>.ok(null),\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'dispose'
            ..returns = refer('Future<void>')
            ..annotations.add(refer('override'))
            ..body = const Code('return Future<void>.value();'),
        ),
      ]);
  });
}
