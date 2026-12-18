import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

void main() {
  const route = RouteSpec(
    className: 'ProductDetailView',
    path: '/products/:id',
    pathParameters: {'id': 'String'},
    queryParameters: {'tab': 'int'},
    guards: ['AuthGuard'],
  );

  group('RoutePluginSpecs', () {
    test('the params constructor and fromState factory initialize fields', () {
      final spec = RoutePlugin().routeParamsClass(route);
      final fromState = spec.constructors.singleWhere(
        (c) => c.name == 'fromState',
      );

      expect(fromState.factory, isTrue);
      expect(
        spec.constructors.first.optionalParameters.map((p) => p.name),
        containsAll(<String>['id', 'tab']),
      );
    });

    test('the guard activation names the guard field in lowerCamel', () {
      final spec = RoutePlugin().guardedActivationClass(route);

      expect(spec.fields.map((f) => f.name), contains('authGuard'));
    });
  });
}
