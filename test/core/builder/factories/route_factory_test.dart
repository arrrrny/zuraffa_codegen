import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';

void main() {
  group('RouteFactory', () {
    test('emits one GoRouter whose routes list is non-empty', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [RouteSpec(className: 'HomeView', path: '/')],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(source, contains('GoRouter'));
      expect(source, contains('createAppRouter'));
      expect(source, contains('HomeViewRoute.path'));
    });

    test('a parameterised route reads its path off the typed definition', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [
          RouteSpec(
            className: 'ProductDetailView',
            path: '/products/:id',
            pathParameters: {'id': 'String'},
          ),
        ],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(
        source,
        contains(
          'ProductDetailViewRoute.paramsFrom(_zuraffaRouteState(state))',
        ),
      );
      expect(source, isNot(contains("path: '/products/:id'")));
    });

    test('a parameterless route builds a const view', () {
      final lib = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [RouteSpec(className: 'HomeView', path: '/')],
      );
      final source = DartEmitter(useNullSafetySyntax: true)
          .visitLibrary(lib)
          .toString();
      expect(source, contains('const HomeView()'));
    });
  });
}
