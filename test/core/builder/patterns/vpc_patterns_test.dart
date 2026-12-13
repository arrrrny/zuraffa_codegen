import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';

/// The presentation-tier descriptors every v8 emitter shares
/// (ZCG-006 / issue #40).
///
/// These carry the *derived* names (`ProductDomainState`, `ProductUiState`,
/// `ProductController`) and the deduplicated slice list, so every emitter
/// agrees on what a feature is called without each one re-deriving it.
void main() {
  group('VpcFeature — derived names', () {
    const feature = VpcFeature(entity: 'Product', feature: 'product');

    test('the state pair is named from the entity', () {
      expect(feature.domainStateClass, 'ProductDomainState');
      expect(feature.uiStateClass, 'ProductUiState');
    });

    test('the controller is named from the entity', () {
      expect(feature.controllerClass, 'ProductController');
    });

    test('a feature defaults to no intents and no routes', () {
      expect(feature.intents, isEmpty);
      expect(feature.slices, isEmpty);
    });
  });

  group('VpcFeature — output root', () {
    test('defaults to the v8 feature layout', () {
      const feature = VpcFeature(entity: 'Product', feature: 'product');
      expect(feature.directory, 'lib/src/features/product');
    });

    test('moves every artifact under a declared root', () {
      const feature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        outputRoot: 'lib/src/presentation',
      );
      expect(feature.directory, 'lib/src/presentation/product');
      // The entity import is relative to the feature directory, so it follows.
      expect(feature.entityImport, startsWith('../../'));
    });
  });

  group('VpcFeature — intents import', () {
    test('falls back to the default entity library', () {
      const feature = VpcFeature(entity: 'Product', feature: 'product');
      expect(
        feature.intentsImport,
        '../../domain/entities/product/product.dart',
      );
    });

    test('prefers entityPath over the default entity library', () {
      const feature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        entityPath: 'lib/src/domain/model/product.dart',
      );
      expect(feature.intentsImport, '../../domain/model/product.dart');
    });

    test('prefers intentsPath over entityPath', () {
      const feature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        entityPath: 'lib/src/domain/model/product.dart',
        intentsPath: 'lib/src/domain/intents/product_intents.dart',
      );
      expect(
        feature.intentsImport,
        '../../domain/intents/product_intents.dart',
      );
    });
  });

  group('VpcFeature — slice projection', () {
    test('one slice per intent, in first-declared order', () {
      const feature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        intents: [
          VpcIntent(
            name: 'LoadProduct',
            usecase: 'GetProductUseCase',
            resultType: 'Product',
            slice: 'activeSlice',
          ),
          VpcIntent(
            name: 'SearchProducts',
            usecase: 'ListProductsUseCase',
            resultType: 'List<Product>',
            slice: 'resultsSlice',
          ),
        ],
      );
      expect(feature.slices.map((s) => s.name), [
        'activeSlice',
        'resultsSlice',
      ]);
      expect(feature.slices.map((s) => s.type), ['Product', 'List<Product>']);
    });

    test('two intents settling the same slice expose it once', () {
      const feature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        intents: [
          VpcIntent(
            name: 'LoadProduct',
            usecase: 'GetProductUseCase',
            resultType: 'Product',
            slice: 'activeSlice',
          ),
          VpcIntent(
            name: 'SaveProduct',
            usecase: 'UpdateProductUseCase',
            resultType: 'Product',
            slice: 'activeSlice',
          ),
        ],
      );
      // A duplicated getter would not compile, so deduplication is load-bearing.
      expect(feature.slices, hasLength(1));
      expect(feature.slices.single.name, 'activeSlice');
    });

    test('the first intent declaring a slice decides its type', () {
      const feature = VpcFeature(
        entity: 'Product',
        feature: 'product',
        intents: [
          VpcIntent(
            name: 'LoadProduct',
            usecase: 'GetProductUseCase',
            resultType: 'Product',
            slice: 'activeSlice',
          ),
          VpcIntent(
            name: 'SaveProduct',
            usecase: 'UpdateProductUseCase',
            resultType: 'Product',
            slice: 'activeSlice',
          ),
        ],
      );
      expect(feature.slices.single.type, 'Product');
    });
  });

  group('RouteSpec — derived names and parameter detection', () {
    test('the params class is named from the view', () {
      const route = RouteSpec(
        className: 'ProductDetailView',
        path: '/products/:id',
      );
      expect(route.paramsClass, 'ProductDetailViewRouteParams');
    });

    test('a route with no parameters reports so', () {
      const route = RouteSpec(className: 'HomeView', path: '/');
      expect(route.hasParameters, isFalse);
    });

    test('one path parameter makes the route parameterised', () {
      const route = RouteSpec(
        className: 'ProductDetailView',
        path: '/products/:id',
        pathParameters: {'id': 'String'},
      );
      expect(route.hasParameters, isTrue);
    });

    test('one query parameter alone also makes it parameterised', () {
      const route = RouteSpec(
        className: 'SearchView',
        path: '/search',
        queryParameters: {'q': 'String'},
      );
      expect(route.hasParameters, isTrue);
    });
  });

  group('RouterSpec — route table', () {
    test('holds the factory name and its routes', () {
      const spec = RouterSpec(
        functionName: 'createAppRouter',
        routes: [RouteSpec(className: 'HomeView', path: '/')],
      );
      expect(spec.functionName, 'createAppRouter');
      expect(spec.routes, hasLength(1));
    });

    test('a table defaults to no routes', () {
      expect(const RouterSpec(functionName: 'createAppRouter').routes, isEmpty);
    });
  });
}
