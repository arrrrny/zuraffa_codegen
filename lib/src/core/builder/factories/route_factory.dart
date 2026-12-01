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
  /// Each route is registered from its typed `<View>Route` definition, and the
  /// single `redirect` consults the guard each definition names.
  Library routerLibrary({
    required String functionName,
    required List<RouteSpec> routeSpecs,
  }) => Library(
    (b) => b
      ..directives.addAll([
        Directive.import(SpecUrls.zuraffa),
        Directive.import(SpecUrls.goRouter),
      ])
      ..body.add(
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
        ),
      ),
  );

  String _goRoute(RouteSpec route) {
    final definition = '${route.className}Route';
    final builder = route.hasParameters
        ? '$definition.paramsFrom(state)'
        : 'const ${route.className}()';
    return '    GoRoute(\n'
        '      path: $definition.path,\n'
        '      name: $definition.name,\n'
        '      builder: (context, state) => ${route.className}(\n'
        '        params: $builder,\n'
        '      ),\n'
        '    ),';
  }
}
