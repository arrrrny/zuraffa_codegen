/// The `GoRouter` library factory the route plugin emits through
/// (ZCG-006 / issue #40, unified on the kernel route contract in #551).
///
/// The factory owns the router's fixed shape — one `GoRouter` whose `routes`
/// list is built from the typed route definitions, plus the typed composition
/// the app supplies and the `GoRouterNavigationAdapter` that exposes the
/// router through the kernel's `ZfaNavigationPort` — so the route plugin only
/// decides which routes are registered, never how a router is assembled.
library;

import 'package:code_builder/code_builder.dart';

import '../shared/spec_library.dart';
import '../patterns/vpc_patterns.dart';

/// Builds the router library from a route table.
class RouteFactory {
  /// The `GoRouter` factory library for [routeSpecs].
  ///
  /// The emitted library carries four units:
  ///
  /// - `_zfaRouteState` — the `GoRouterState` → `ZfaRouteState` adapter, with
  ///   no `extra` field (the kernel's route state is wire-safe);
  /// - `AppComposition` — the typed composition the app implements: one getter
  ///   per guard and one provider per view, so nothing the router builds is a
  ///   zero-argument constructor;
  /// - `createAppRouter(...)` — the `GoRouter`, accepting the composition, the
  ///   caller's `ZfaContext`, `observers`, `initialLocation` and `navigatorKey`;
  /// - `GoRouterNavigationAdapter` — `ZfaNavigationPort` over the `GoRouter`.
  ///
  /// Each route is registered from its typed `<View>Route` definition. A route
  /// that names guards carries its own `redirect` that builds a
  /// `ZfaRouteState` from the `GoRouterState` and awaits every injected guard's
  /// `canActivate`, falling back to its `onRejected`.
  ///
  /// A route that binds a route-args schema (ZCG-006) decodes its deep-link
  /// arguments inside the `redirect`: a `BoundaryViolationFailure` — a bad
  /// deep-link — redirects to [notFoundRoute] instead of building a view from
  /// malformed args. A route that declares nested tabs is registered as a
  /// stateful `<View>TabShell` so each tab keeps its state across switches.
  Library routerLibrary({
    required String functionName,
    required List<RouteSpec> routeSpecs,
    String notFoundRoute = 'NotFoundRoute',
  }) {
    final flat = _flatten(routeSpecs);
    final guards = <String>{for (final route in flat) ...route.guards}.toList()
      ..sort();
    final providers = _providers(flat);
    return Library(
      (b) => b
        ..directives.addAll([
          Directive.import('dart:async'),
          Directive.import(SpecUrls.zuraffaCore),
          Directive.import(SpecUrls.goRouter),
          Directive.import(SpecUrls.flutterWidgets),
        ])
        ..body.addAll([
          if (flat.any(
            (route) => route.guards.isNotEmpty || route.hasParameters,
          ))
            _zfaRouteStateAdapter(),
          _compositionClass(guards, providers),
          _routerFunction(functionName, routeSpecs, notFoundRoute),
          _deepLinkBufferClass(),
          _navigationAdapterClass(),
        ]),
    );
  }

  /// Every route in [specs], depth-first, including nested tab routes.
  static List<RouteSpec> _flatten(List<RouteSpec> specs) => [
    for (final spec in specs) ...[spec, ..._flatten(spec.tabs)],
  ];

  /// The view provider each route needs, deduplicated by member name.
  static List<RouteSpec> _providers(List<RouteSpec> flat) {
    final seen = <String>{};
    return [
      for (final route in flat)
        if (seen.add(_viewMember(route))) route,
    ];
  }

  /// The `AppComposition` member that builds [route]'s view.
  static String _viewMember(RouteSpec route) =>
      _lowerCamel(route.isTabShell ? route.tabShellClass : route.className);

  Method _routerFunction(
    String functionName,
    List<RouteSpec> routeSpecs,
    String notFoundRoute,
  ) => Method(
    (m) => m
      ..name = functionName
      ..returns = refer('GoRouter')
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'composition'
            ..named = true
            ..required = true
            ..type = refer('AppComposition'),
        ),
        Parameter(
          (p) => p
            ..name = 'context'
            ..named = true
            ..required = true
            ..type = refer('ZfaContext'),
        ),
        Parameter(
          (p) => p
            ..name = 'observers'
            ..named = true
            ..type = refer('List<NavigatorObserver>')
            ..defaultTo = const Code('const <NavigatorObserver>[]'),
        ),
        Parameter(
          (p) => p
            ..name = 'initialLocation'
            ..named = true
            ..type = refer('String?'),
        ),
        Parameter(
          (p) => p
            ..name = 'navigatorKey'
            ..named = true
            ..type = refer('GlobalKey<NavigatorState>?'),
        ),
        Parameter(
          (p) => p
            ..name = 'isReady'
            ..named = true
            ..type = refer('bool Function()?'),
        ),
        Parameter(
          (p) => p
            ..name = 'refreshListenable'
            ..named = true
            ..type = refer('Listenable?'),
        ),
        Parameter(
          (p) => p
            ..name = 'homePath'
            ..named = true
            ..type = refer('String')
            ..defaultTo = const Code("'/'"),
        ),
      ])
      ..body = Code(
        'final deepLinks = ZfaDeepLinkBuffer(homePath: homePath);\n'
        'return GoRouter(\n'
        '  routes: [\n'
        '${routeSpecs.map((route) => _goRoute(route, notFoundRoute)).join('\n')}\n'
        '  ],\n'
        '  observers: observers,\n'
        '  initialLocation: initialLocation,\n'
        '  navigatorKey: navigatorKey,\n'
        '  refreshListenable: refreshListenable,\n'
        // Cold-start deep links: the OS hands the router its initial location
        // before the app has finished booting, and navigating into a feature
        // whose composition is not mounted yet loses the link. Until isReady()
        // says otherwise, park every non-home location and show home; the
        // refreshListenable re-runs this redirect the moment readiness flips,
        // and the parked link is replayed in FIFO order.
        '  redirect: (context, state) {\n'
        '    final ready = isReady;\n'
        '    if (ready == null || ready()) {\n'
        '      return deepLinks.take();\n'
        '    }\n'
        '    return deepLinks.park(state.uri.toString());\n'
        '  },\n'
        ');',
      ),
  );

  /// `ZfaDeepLinkBuffer` — the FIFO of OS deep links received before the app
  /// is ready, emitted beside the router.
  ///
  /// The top-level redirect parks every location while `isReady()` is false
  /// and replays one per redirect pass afterwards, so a cold start onto a
  /// nested route is not dropped by a router whose composition is not mounted
  /// yet.
  Class _deepLinkBufferClass() => Class(
    (b) => b
      ..name = 'ZfaDeepLinkBuffer'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// Buffers cold-start deep links until the application is ready.',
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'homePath'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ),
        ),
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'homePath'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = '_pending'
            ..modifier = FieldModifier.final$
            ..type = refer('List<String>')
            ..assignment = const Code('<String>[]'),
        ),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'pending'
            ..type = MethodType.getter
            ..returns = refer('List<String>')
            ..body = const Code('return List<String>.unmodifiable(_pending);'),
        ),
        Method(
          (m) => m
            ..name = 'hasPending'
            ..type = MethodType.getter
            ..returns = refer('bool')
            ..body = const Code('return _pending.isNotEmpty;'),
        ),
        Method(
          (m) => m
            ..name = 'park'
            ..returns = refer('String')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'location'
                  ..type = refer('String'),
              ),
            )
            ..body = const Code(
              'if (location != homePath) {\n'
              '  _pending.add(location);\n'
              '}\n'
              'return homePath;',
            ),
        ),
        Method(
          (m) => m
            ..name = 'take'
            ..returns = refer('String?')
            ..body = const Code(
              'if (_pending.isEmpty) {\n'
              '  return null;\n'
              '}\n'
              'return _pending.removeAt(0);',
            ),
        ),
      ]),
  );

  /// The pure-Dart `GoRouterState` → `ZfaRouteState` adapter a guard's
  /// `canActivate` / `onRejected` consume.
  ///
  /// There is no `extra` field: `ZfaRouteState` is a wire-safe boundary value
  /// and `GoRouterState.extra` is an untyped `Object?` (issue #551).
  Method _zfaRouteStateAdapter() => Method(
    (m) => m
      ..name = '_zfaRouteState'
      ..returns = refer('ZfaRouteState')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'state'
            ..type = refer('GoRouterState'),
        ),
      )
      ..body = const Code(
        'return ZfaRouteState(\n'
        '  location: state.uri.toString(),\n'
        '  path: state.fullPath ?? state.matchedLocation,\n'
        '  matchedLocation: state.matchedLocation,\n'
        '  queryParameters: state.uri.queryParameters,\n'
        '  pathParameters: state.pathParameters,\n'
        ');',
      ),
  );

  /// The typed composition the app implements and `createAppRouter` requires.
  ///
  /// One getter per distinct guard and one provider per view: the router never
  /// calls a zero-argument constructor, so every dependency a guard or view
  /// needs arrives through this one injected seam.
  Class _compositionClass(
    List<String> guards,
    List<RouteSpec> providers,
  ) => Class(
    (b) => b
      ..name = 'AppComposition'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.addAll([
        '/// The app-supplied composition `createAppRouter` injects.',
        '///',
        '/// Guards and views are resolved from here, never constructed with',
        '/// no arguments, so an implementation owns their dependencies.',
      ])
      ..methods.addAll([
        for (final guard in guards)
          Method(
            (m) => m
              ..name = _lowerCamel(guard)
              ..type = MethodType.getter
              ..returns = refer(guard),
          ),
        for (final route in providers)
          if (route.isTabShell)
            Method(
              (m) => m
                ..name = _viewMember(route)
                ..returns = refer(route.tabShellClass)
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'navigationShell'
                      ..type = refer('StatefulNavigationShell'),
                  ),
                ),
            )
          else if (route.hasParameters)
            Method(
              (m) => m
                ..name = _viewMember(route)
                ..returns = refer(route.className)
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'params'
                      ..type = refer(route.paramsClass),
                  ),
                ),
            )
          else
            Method(
              (m) => m
                ..name = _viewMember(route)
                ..type = MethodType.getter
                ..returns = refer(route.className),
            ),
      ]),
  );

  String _goRoute(
    RouteSpec route,
    String notFoundRoute, {
    String? pathOverride,
  }) {
    final definition = '${route.className}Route';
    if (route.isTabShell) {
      // One branch per tab: `StatefulShellRoute.indexedStack` keeps every
      // branch navigator alive, so a tab's state survives a switch without a
      // manual IndexedStack over freshly constructed views.
      final branches = route.tabs
          .map((tab) {
            final path = tab.path.startsWith('/')
                ? tab.path
                : '${route.path}/${tab.path}';
            return '        StatefulShellBranch(\n'
                '          routes: [\n'
                '${_goRoute(tab, notFoundRoute, pathOverride: path)}\n'
                '          ],\n'
                '        ),';
          })
          .join('\n');
      return '    StatefulShellRoute.indexedStack(\n'
          '      builder: (context, state, navigationShell) =>\n'
          '          composition.${_viewMember(route)}(navigationShell),\n'
          '${_redirect(route, notFoundRoute)}'
          '      branches: [\n'
          '$branches\n'
          '      ],\n'
          '    ),';
    }
    final builder = route.hasParameters
        ? 'composition.${_viewMember(route)}('
              '$definition.paramsFrom(_zfaRouteState(state)))'
        : 'composition.${_viewMember(route)}';
    final path = pathOverride == null ? '$definition.path' : "'$pathOverride'";
    return '    GoRoute(\n'
        '      path: $path,\n'
        '      name: $definition.name,\n'
        '      builder: (context, state) => $builder,\n'
        '${_redirect(route, notFoundRoute)}'
        '    ),';
  }

  /// The per-route `redirect` that decodes the deep-link args (ZCG-006) and
  /// consults every guard the route names, or an empty string when the route
  /// is neither parameterised nor guarded.
  ///
  /// A parameterised route decodes its args through the bound args schema's
  /// `fromState` (the `fromWire` path) inside a `try`: a
  /// `BoundaryViolationFailure` — a bad deep-link — returns [notFoundRoute]'s
  /// path so the malformed link never reaches the view. The lenient
  /// `RouteParams.fromState` is deliberately NOT used here — it defaults a bad
  /// value (`int.tryParse(raw) ?? 0`) instead of throwing, which would make
  /// the `catch` dead.
  String _redirect(RouteSpec route, String notFoundRoute) {
    if (route.guards.isEmpty && !route.hasParameters) return '';
    final guardArgument = route.guards.isEmpty
        ? ''
        : route.guards
              .map((guard) => 'composition.${_lowerCamel(guard)}')
              .join(', ');
    final checks = <String>[
      if (route.guards.isNotEmpty)
        'final _guard = ${route.className}Guard($guardArgument);\n'
            '      if (!await _guard.canActivate(_state, context)) {\n'
            '        return _guard.onRejected(_state, context);\n'
            '      }',
      if (route.hasParameters)
        'try {\n'
            '        ${route.argsSchemaClass}.fromState(state: _state);\n'
            '      } on BoundaryViolationFailure catch (_) {\n'
            '        return $notFoundRoute.path;\n'
            '      }',
    ];
    return '      redirect: (_, state) async {\n'
        '        final _state = _zfaRouteState(state);\n'
        '${checks.join('\n')}\n'
        '        return null;\n'
        '      },\n';
  }

  /// `GoRouterNavigationAdapter` — the kernel's `ZfaNavigationPort` over the
  /// `GoRouter`, emitted beside `createAppRouter` in the app's router library.
  ///
  /// Every navigation answers a typed `Result`: a `GoError` (an unknown route
  /// name, an empty stack on pop) becomes an `Err` carrying a
  /// `NotFoundFailure`, a cancelled `ZfaContext` an `Err` carrying the abort's
  /// own failure, and any other error an `Err` carrying `AppFailure.from`.
  /// There is no `Object? extra` anywhere on the surface.
  Class _navigationAdapterClass() => Class(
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
            ..body = const Code(
              'router.routerDelegate.addListener(_onChanged);',
            ),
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
            ..body = const Code(
              'final configuration = router.routerDelegate.currentConfiguration;\n'
              'return ZfaRouteState(\n'
              '  location: configuration.uri.toString(),\n'
              '  path: configuration.fullPath,\n'
              '  matchedLocation: configuration.uri.path,\n'
              '  pathParameters: configuration.pathParameters,\n'
              '  queryParameters: configuration.uri.queryParameters,\n'
              ');',
            ),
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
              ..body = Code(
                'return _navigate(\n'
                '  context,\n'
                '  () => router.${entry.call}(\n'
                '    name,\n'
                '    pathParameters: pathParameters,\n'
                '    queryParameters: queryParameters,\n'
                '  ),\n'
                ');',
              ),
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
            ..body = const Code(
              'return _navigate(context, () => router.pop());',
            ),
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
              '} catch (error, stackTrace) {\n'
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

  static String _lowerCamel(String name) =>
      '${name[0].toLowerCase()}${name.substring(1)}';
}
