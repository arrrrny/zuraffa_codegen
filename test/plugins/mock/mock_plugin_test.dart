import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';

const _productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

const _productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

void main() {
  group('MockPlugin — deterministic Mock data sources', () {
    late InMemoryFileSystem fs;
    late GenerationContext generation;

    setUp(() {
      fs = InMemoryFileSystem();
      generation = GenerationContext.create(fileSystem: fs);
    });

    test('emits Mock<Entity>DataSource backed by ZfaStore.backend', () async {
      final plan = await MockPlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('mock_product_data_source.dart'))
          .content!;

      expect(content, contains('class MockProductDataSource'));
      expect(content, contains('ZfaBackend<Product>'));
      expect(content, contains('backend<Product>'));
      expect(content, contains('ProductMockData'));
      // The backend seam is a late final so the constructor body can assign it.
      expect(content, contains('late final ZfaBackend<Product> _backend;'));
      // Zero *Impl suffix (role-descriptive naming, #2196).
      expect(content, isNot(contains('Impl')));
    });

    test('delegates query to the typed ZfaQuery surface', () async {
      final plan = await MockPlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('mock_product_data_source.dart'))
          .content!;

      expect(content, contains('ZfaQuery<Product>'));
      expect(content, contains('query('));
    });

    test('emits Mock<Capability>Provider with VirtualClock latency', () async {
      final plan = await MockPlugin(
        entities: [_product()],
        capabilities: ['Pricing'],
      ).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('mock_pricing_provider.dart'))
          .content!;

      expect(content, contains('class MockPricingProvider'));
      expect(content, contains('PricingService'));
      expect(content, contains('VirtualClock'));
      expect(content, isNot(contains('Impl')));
    });

    test('emission carries no StringBuffer', () async {
      final plan = await MockPlugin(
        entities: [_product()],
        capabilities: ['Pricing'],
      ).plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });
  });
}
