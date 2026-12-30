import 'package:analyzer/dart/analysis/utilities.dart';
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

  group('RoutePluginSpecs — nullable scalar params (issue #2154)', () {
    test('nullable parameters emit valid Dart and a null-aware fromState', () {
      // A nullable scalar must not be emitted as the invalid
      // `String?.fromWire(...)` / `int?.fromWire(...)` syntax, and its
      // RouteParams.fromState must be able to yield null (absent/unparseable)
      // rather than a non-null default.
      const nullableRoute = RouteSpec(
        className: 'SettingsView',
        path: '/settings',
        queryParameters: {'nick': 'String?', 'retry': 'int?'},
      );

      final source = RoutePlugin().emitRouteParams(nullableRoute);

      expect(source, isNot(contains('String?.fromWire')));
      expect(source, isNot(contains('int?.fromWire')));
      expect(
        parseString(content: source).errors,
        isEmpty,
        reason: 'the emitted RouteParams must parse as valid Dart',
      );
      // fields stay nullable
      expect(source, contains('final String? nick;'));
      expect(source, contains('final int? retry;'));
      // the decoder is null-aware: int? uses tryParse with no `?? 0` default
      expect(source, contains('int.tryParse'));
      expect(
        source,
        isNot(
          contains(r"int.tryParse(state.queryParameters['retry'] ?? '') ?? 0"),
        ),
      );
    });
  });
}
