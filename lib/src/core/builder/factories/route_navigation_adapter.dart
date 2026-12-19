/// The `GoRouterNavigationAdapter` emitter (split out of `RouteFactory`).
library;

import 'package:code_builder/code_builder.dart';

/// `GoRouterNavigationAdapter` — the kernel's `ZfaNavigationPort` over the
/// `GoRouter`, emitted beside `createAppRouter` in the app's router library.
///
/// Every navigation answers a typed `Result`: a `GoError` (an unknown route
/// name, an empty stack on pop) becomes an `Err` carrying a
/// `NotFoundFailure`, a cancelled `ZfaContext` an `Err` carrying the abort's
/// own failure, and any other error an `Err` carrying `AppFailure.from`.
/// There is no `Object? extra` anywhere on the surface.
Class routeNavigationAdapterClass() => Class(
  (b) => b
    ..name = 'GoRouterNavigationAdapter'
    ..implements.add(refer('ZfaNavigationPort'))
    ..docs.addAll([
      '/// Adapts [GoRouter] to the kernel\'s [ZfaNavigationPort].',
      '///',
      '/// The [stateStream] is a broadcast stream, so more than one observer',
      '/// can listen to one adapter.',
      '///',
      '/// It does not replay the current state: a listener attached after a',
      '/// navigation sees only the next one. Read [currentState] for where',
      '/// the router is now.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'router'
                ..toThis = true,
            ),
          )
          ..body = const Code('router.routerDelegate.addListener(_onChanged);'),
      ),
    )
    ..fields.addAll([
      Field(
        (f) => f
          ..name = 'router'
          ..modifier = FieldModifier.final$
          ..type = refer('GoRouter'),
      ),
      Field(
        (f) => f
          ..name = '_states'
          ..modifier = FieldModifier.final$
          ..type = refer('StreamController<ZfaRouteState>')
          ..assignment = const Code(
            'StreamController<ZfaRouteState>.broadcast()',
          ),
      ),
      Field(
        (f) => f
          ..name = '_disposed'
          ..type = refer('bool')
          ..assignment = const Code('false'),
      ),
    ])
    ..methods.addAll([
      Method(
        (m) => m
          ..name = 'currentState'
          ..type = MethodType.getter
          ..annotations.add(refer('override'))
          ..returns = refer('ZfaRouteState')
          ..body = Block.of([
            declareFinal('configuration')
                .assign(
                  refer('router')
                      .property('routerDelegate')
                      .property('currentConfiguration'),
                )
                .statement,
            refer('ZfaRouteState')
                .newInstance([], {
                  'location': refer('configuration')
                      .property('uri')
                      .property('toString')
                      .call([]),
                  'path': refer('configuration').property('fullPath'),
                  'matchedLocation': refer('configuration')
                      .property('uri')
                      .property('path'),
                  'pathParameters': refer('configuration')
                      .property('pathParameters'),
                  'queryParameters': refer('configuration')
                      .property('uri')
                      .property('queryParameters'),
                })
                .returned
                .statement,
          ]),
      ),
      Method(
        (m) => m
          ..name = 'stateStream'
          ..type = MethodType.getter
          ..annotations.add(refer('override'))
          ..returns = refer('Stream<ZfaRouteState>')
          ..body = const Code('return _states.stream;'),
      ),
      Method(
        (m) => m
          ..name = '_onChanged'
          ..returns = refer('void')
          ..body = const Code(
            'if (!_states.isClosed) _states.add(currentState);',
          ),
      ),
      for (final entry in const [
        (name: 'goNamed', call: 'goNamed'),
        (name: 'pushNamed', call: 'pushNamed'),
        (name: 'replaceNamed', call: 'replaceNamed'),
      ])
        Method(
          (m) => m
            ..name = entry.name
            ..annotations.add(refer('override'))
            ..returns = refer('Future<Result<void, AppFailure>>')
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
            ..body = refer('_navigate')
                .call([
                  refer('context'),
                  Method(
                    (m) => m
                      ..lambda = true
                      ..body = refer('router')
                          .property(entry.call)
                          .call(
                            [refer('name')],
                            {
                              'pathParameters': refer('pathParameters'),
                              'queryParameters': refer('queryParameters'),
                            },
                          )
                          .code,
                  ).closure,
                ])
                .returned
                .statement,
        ),
      Method(
        (m) => m
          ..name = 'pop'
          ..annotations.add(refer('override'))
          ..returns = refer('Future<Result<void, AppFailure>>')
          ..requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'context'
                ..type = refer('ZfaContext'),
            ),
          )
          ..body = const Code('return _navigate(context, () => router.pop());'),
      ),
      Method(
        (m) => m
          ..name = '_navigate'
          ..modifier = MethodModifier.async
          ..returns = refer('Future<Result<void, AppFailure>>')
          ..requiredParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'context'
                ..type = refer('ZfaContext'),
            ),
            Parameter(
              (p) => p
                ..name = 'navigate'
                ..type = refer('FutureOr<void> Function()'),
            ),
          ])
          ..body = const Code(
            'if (_disposed) {\n'
            '  return Result<void, AppFailure>.err(\n'
            "    AppFailure.unexpected(message: 'the navigation port is disposed'),\n"
            '  );\n'
            '}\n'
            'try {\n'
            '  context.throwIfCancelled();\n'
            '  await navigate();\n'
            '  return Result<void, AppFailure>.ok(null);\n'
            '} on ZfaContextAbortedException catch (aborted) {\n'
            '  return Result<void, AppFailure>.err(aborted.failure);\n'
            '} on GoError catch (error) {\n'
            '  return Result<void, AppFailure>.err(\n'
            '    NotFoundFailure(message: error.message),\n'
            '  );\n'
            '} on Object catch (error, stackTrace) {\n'
            '  return Result<void, AppFailure>.err(\n'
            '    AppFailure.from(error, stackTrace),\n'
            '  );\n'
            '}',
          ),
      ),
      Method(
        (m) => m
          ..name = 'dispose'
          ..annotations.add(refer('override'))
          ..modifier = MethodModifier.async
          ..returns = refer('Future<void>')
          ..body = const Code(
            'if (_disposed) return;\n'
            '_disposed = true;\n'
            'router.routerDelegate.removeListener(_onChanged);\n'
            'await _states.close();',
          ),
      ),
    ]),
);
