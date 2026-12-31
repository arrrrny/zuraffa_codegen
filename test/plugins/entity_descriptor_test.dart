import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

const _productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
}
''';

const _productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
}
''';

const _listingSource = '''
@ZorphyEntity(principalKey: [#sellerId, #sku])
class \$Listing {
  final String sellerId;
  final String sku;
  final int qty;
}
''';

const _listingFields = '''
abstract final class ListingFields {
  static const ZorphyField<Listing, String> sellerId =
      ZorphyField<Listing, String>(name: 'sellerId', pointer: '/sellerId');
  static const ZorphyField<Listing, String> sku =
      ZorphyField<Listing, String>(name: 'sku', pointer: '/sku');
  static const ZorphyField<Listing, int> qty =
      ZorphyField<Listing, int>(name: 'qty', pointer: '/qty');
}
''';

void main() {
  group('EntityDescriptor', () {
    test('builds from an entity introspection, deriving the v8 names', () {
      final info = EntityFieldResolver.resolve(
        _productSource,
        generatedSource: _productFields,
      )!;
      final descriptor = EntityDescriptor.fromIntrospection(info)!;

      expect(descriptor.name, 'Product');
      expect(descriptor.principalKey, 'id');
      expect(descriptor.repositoryName, 'ProductRepository');
      expect(descriptor.remoteDataSourceName, 'RemoteProductDataSource');
      expect(descriptor.localDataSourceName, 'LocalProductDataSource');
      expect(descriptor.mockDataSourceName, 'MockProductDataSource');
      expect(descriptor.mockDataName, 'ProductMockData');
      expect(descriptor.snakeName, 'product');
      expect(descriptor.fields.map((f) => f.name), ['id', 'name']);
    });

    test('fromIntrospection preserves a composite principalKeyComponents', () {
      final info = EntityFieldResolver.resolve(
        _listingSource,
        generatedSource: _listingFields,
      )!;
      final descriptor = EntityDescriptor.fromIntrospection(info)!;
      // The full component list survives, not just the first component
      // (zuraffa_codegen#2164): SyncPlugin needs it to reject a composite.
      expect(descriptor.principalKeyComponents, ['sellerId', 'sku']);
      expect(descriptor.principalKey, 'sellerId'); // the first component
    });

    test('fromIntrospection records a single-component scalar key', () {
      final info = EntityFieldResolver.resolve(
        _productSource,
        generatedSource: _productFields,
      )!;
      final descriptor = EntityDescriptor.fromIntrospection(info)!;
      expect(descriptor.principalKeyComponents, ['id']);
    });

    test('returns null for a non-entity archetype', () {
      const valueSource =
          '@ZorphyValue\nclass \$Money {\n  final int cents;\n}';
      final info = EntityFieldResolver.resolve(valueSource)!;
      expect(EntityDescriptor.fromIntrospection(info), isNull);
    });

    test('snake-cases a multi-word entity name', () {
      const src = '@ZorphyEntity(principalKey: #id)\nclass \$OrderItem {}';
      final info = EntityFieldResolver.resolve(src)!;
      expect(EntityDescriptor.fromIntrospection(info)!.snakeName, 'order_item');
    });

    test('snake-cases every internal capital, including the range edges', () {
      String snakeOf(String name) {
        final src = '@ZorphyEntity(principalKey: #id)\nclass \$$name {}';
        final info = EntityFieldResolver.resolve(src)!;
        return EntityDescriptor.fromIntrospection(info)!.snakeName;
      }

      // The first letter is lower-cased without a leading separator, and each
      // later upper-case letter is a word boundary — `A` (0x41) and `Z` (0x5A)
      // are the two edges the comparison flips move.
      expect(snakeOf('ProductDetail'), 'product_detail');
      expect(snakeOf('ProductARef'), 'product_a_ref');
      expect(snakeOf('ProductZebra'), 'product_zebra');
      expect(snakeOf('A'), 'a');
    });

    test(
      'resolves a pure acronym to one stem, not one underscore per letter',
      () {
        String snakeOf(String name) {
          final src = '@ZorphyEntity(principalKey: #id)\nclass \$$name {}';
          final info = EntityFieldResolver.resolve(src)!;
          return EntityDescriptor.fromIntrospection(info)!.snakeName;
        }

        // A contiguous acronym run collapses to a single stem: `APIKey` is
        // `api_key`, never `a_p_i_k_e_y`.
        expect(snakeOf('APIKey'), 'api_key');
        expect(snakeOf('HTTPRequest'), 'http_request');
        expect(snakeOf('UserID'), 'user_id');
      },
    );
  });
}
