/// The `GoRouter` library factory the route plugin emits through
/// (ZCG-006 / issue #40).
///
/// The factory owns the router's fixed shape — one `GoRouter` whose `routes`
/// list is built from the typed route definitions — so the route plugin only
/// decides which routes are registered, never how a router is assembled.
library;

import 'package:code_builder/code_builder.dart';

import '../shared/spec_library.dart';
import '../patterns/vpc_patterns.dart';

/// Builds the router library from a route table.
class RouteFactory {
  /// The `GoRouter` factory library for [routeSpecs].
  ///
  /// Each route is registered from its typed `<View>Route` definition. A route
  /// that names guards carries its own `redirect` that builds a
  /// `ZuraffaRouteState` from the `GoRouterState` and awaits every guard's
  /// `canActivate`, falling back to its `onRejected` — so the `middleware:` the
  /// definition attaches is live, not decorative.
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
    final needsAdapter = routeSpecs.any(
      (route) =>
          route.guards.isNotEmpty || route.hasParameters || route.isTabShell,
    );
    return Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffa),
          Directive.import(SpecUrls.goRouter),
        ])
        ..body.addAll([
          if (needsAdapter) _zuraffaRouteStateAdapter(),
          _routerFunction(functionName, routeSpecs, notFoundRoute),
        ]),
    );
  }

  Method _routerFunction(
    String functionName,
    List<RouteSpec> routeSpecs,
    String notFoundRoute,
  ) => Method(
    (m) => m
      ..name = functionName
      ..returns = refer('GoRouter')
      ..body = Code(
        'return GoRouter(\n'
        '  routes: [\n'
        '${routeSpecs.map((route) => _goRoute(route, notFoundRoute)).join('\n')}\n'
        '  ],\n'
        '  redirect: (context, state) => null,\n'
        ');',
      ),
  );

  /// The pure-Dart `GoRouterState` → `ZuraffaRouteState` adapter a guard's
  /// `canActivate` / `onRejected` consume.
  Method _zuraffaRouteStateAdapter() => Method(
    (m) => m
      ..name = '_zuraffaRouteState'
      ..returns = refer('ZuraffaRouteState')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'state'
            ..type = refer('GoRouterState'),
        ),
      )
      ..body = Code(
        'return ZuraffaRouteState(\n'
        '  location: state.uri.toString(),\n'
        '  path: state.fullPath ?? state.matchedLocation,\n'
        '  matchedLocation: state.matchedLocation,\n'
        '  queryParameters: state.uri.queryParameters,\n'
        '  pathParameters: state.pathParameters,\n'
        '  extra: state.extra,\n'
        ');',
      ),
  );

  String _goRoute(RouteSpec route, String notFoundRoute) {
    final definition = '${route.className}Route';
    final builder = switch (route) {
      _ when route.isTabShell => 'const ${route.tabShellClass}()',
      _ when route.hasParameters =>
        '${route.className}(\n'
            '        params: $definition.paramsFrom(_zuraffaRouteState(state)),\n'
            '      )',
      _ => 'const ${route.className}()',
    };
    final nested = route.isTabShell
        ? '\n      routes: [\n'
              '${route.tabs.map((tab) => _goRoute(tab, notFoundRoute)).join('\n')}\n'
              '      ],\n'
        : '';
    return '    GoRoute(\n'
        '      path: $definition.path,\n'
        '      name: $definition.name,\n'
        '      builder: (context, state) => $builder,\n'
        '$nested'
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
    final checks = <String>[
      for (var i = 0; i < route.guards.length; i++)
        'final _g$i = ${route.guards[i]}();\n'
            '      if (!await _g$i.canActivate(_zuraffaRouteState(state))) {\n'
            '        return _g$i.onRejected(_zuraffaRouteState(state));\n'
            '      }',
      if (route.hasParameters)
        'try {\n'
            '        ${route.argsSchemaClass}.fromState(state: _zuraffaRouteState(state));\n'
            '      } on BoundaryViolationFailure catch (_) {\n'
            '        return $notFoundRoute.path;\n'
            '      }',
    ];
    return '      redirect: (context, state) async {\n'
        '${checks.join('\n')}\n'
        '        return null;\n'
        '      },\n';
  }
}
