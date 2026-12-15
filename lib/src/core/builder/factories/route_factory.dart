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
import 'route_deep_link_buffer.dart';
import 'route_navigation_adapter.dart';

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
          routeDeepLinkBufferClass(),
          routeNavigationAdapterClass(),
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

  static String _lowerCamel(String name) =>
      '${name[0].toLowerCase()}${name.substring(1)}';
}
