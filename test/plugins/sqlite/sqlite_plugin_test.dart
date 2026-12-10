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

    test('pins the import URI and the class surface exactly', () async {
      final plan = await SqlitePlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('sqlite_product_data_source.dart'))
          .content!;

      // The zfa import is a URI, not a label: `contains('zuraffa')` survives a
      // mutation that corrupts the separator, and a corrupt import is an
      // uncompilable file. Assert the whole directive. The kernel import comes
      // from the `ZfaStore` reference; the entity import is the descriptor's
      // own library, which no facade re-exports.
      expect(
        content,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(
        content,
        contains("import '../../domain/entities/product/product.dart';"),
      );

      // The two fields ARE the generated class: `_store` is the sink every
      // accessor writes through and `row` is the column source. A test that only
      // looks for the accessor names survives an emission that drops both.
      expect(content, contains('final ZfaStore _store;'));
      expect(content, contains('final Map<String, Object?> row;'));
      expect(
        content,
        contains('SqliteProductDataSource(this._store, this.row);'),
      );

      // The real store surface: a descriptor-scoped upsert and read. The old
      // `_store.upsert<T>(value)` / `_store.get<T>(key)?.value` do not exist.
      expect(
        content,
        contains('_store.upsert<Product>(Product.descriptor, value);'),
      );
      expect(
        content,
        contains('_store.read<Product>(Product.descriptor, key);'),
      );
      expect(content, isNot(contains('_store.get<')));
    });

    test('emission carries no StringBuffer', () async {
      final plan = await SqlitePlugin(entities: [_product()]).plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });
  });
}
