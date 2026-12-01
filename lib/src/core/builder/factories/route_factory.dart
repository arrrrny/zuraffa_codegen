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
  Library routerLibrary({
    required String functionName,
    required List<RouteSpec> routeSpecs,
  }) {
    final needsAdapter = routeSpecs.any(
      (route) => route.guards.isNotEmpty || route.hasParameters,
    );
    return Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffa),
          Directive.import(SpecUrls.goRouter),
        ])
        ..body.addAll([
          if (needsAdapter) _zuraffaRouteStateAdapter(),
          _routerFunction(functionName, routeSpecs),
        ]),
    );
  }

  Method _routerFunction(String functionName, List<RouteSpec> routeSpecs) =>
      Method(
        (m) => m
          ..name = functionName
          ..returns = refer('GoRouter')
          ..body = Code(
            'return GoRouter(\n'
            '  routes: [\n'
            '${routeSpecs.map(_goRoute).join('\n')}\n'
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

  String _goRoute(RouteSpec route) {
    final definition = '${route.className}Route';
    final builder = route.hasParameters
        ? '$definition.paramsFrom(_zuraffaRouteState(state))'
        : 'const ${route.className}()';
    return '    GoRoute(\n'
        '      path: $definition.path,\n'
        '      name: $definition.name,\n'
        '      builder: (context, state) => ${route.className}(\n'
        '        params: $builder,\n'
        '      ),\n'
        '${_guardRedirect(route)}'
        '    ),';
  }

  /// The per-route `redirect` that consults every guard the route names, or an
  /// empty string when the route is unguarded.
  String _guardRedirect(RouteSpec route) {
    if (route.guards.isEmpty) return '';
    final checks = <String>[
      for (var i = 0; i < route.guards.length; i++)
        'final _g$i = ${route.guards[i]}();\n'
            '      if (!await _g$i.canActivate(_zuraffaRouteState(state))) {\n'
            '        return _g$i.onRejected(_zuraffaRouteState(state));\n'
            '      }',
    ];
    return '      redirect: (context, state) async {\n'
        '${checks.join('\n')}\n'
        '        return null;\n'
        '      },\n';
  }
}
