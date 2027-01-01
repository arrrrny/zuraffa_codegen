import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the route emitter (issue #2099).
///
/// The route plugin emits typed `RouteParams` through its real `emitRouteParams`
/// path. Two cases: a route with path params, a query param and a guard
/// (happy) and a query-only route with no path params or guards (edge).
void main() {
  test('happy path — path + query params and a guard', () {
    recordGoldenSource(
      plugin: 'route',
      caseName: 'happy',
      emit: () => RoutePlugin().emitRouteParams(
        const RouteSpec(
          className: 'ProductDetailView',
          path: '/products/:id',
          pathParameters: {'id': 'String'},
          queryParameters: {'tab': 'int'},
          guards: ['AuthGuard'],
        ),
      ),
    );
  });

  test('edge — query-only route with no path params or guards', () {
    recordGoldenSource(
      plugin: 'route',
      caseName: 'edge',
      emit: () => RoutePlugin().emitRouteParams(
        const RouteSpec(
          className: 'SettingsView',
          path: '/settings',
          queryParameters: {'enabled': 'bool'},
        ),
      ),
    );
  });
}
