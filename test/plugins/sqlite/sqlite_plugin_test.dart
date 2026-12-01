import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';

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
  group('SqlitePlugin — typed SQLite DataSource emission', () {
    late GenerationContext generation;

    setUp(() {
      generation = GenerationContext.create(fileSystem: InMemoryFileSystem());
    });

    test('emits a typed SQLite DataSource per entity', () async {
      final plan = await SqlitePlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('sqlite_product_data_source.dart'))
          .content!;

      expect(content, contains('class SqliteProductDataSource'));
      expect(content, contains('Product'));
      // Every field becomes a typed column accessor.
      expect(content, contains('id'));
      expect(content, contains('price'));
    });

    test('emission carries no StringBuffer', () async {
      final plan = await SqlitePlugin(entities: [_product()]).plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });
  });
}
