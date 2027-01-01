import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the sqlite plugin (issue #2099).
///
/// The sqlite plugin emits sqlite persistence per entity through its real
/// `plan` path. Two cases: a three-field entity (happy) and a composite-key
/// entity (edge — the composite principal key).
void main() {
  const productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

  const productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

  const listingSource = '''
@ZorphyEntity(principalKey: [#sellerId, #sku])
class \$Listing {
  final String sellerId;
  final String sku;
  final int qty;
}
''';

  const listingFields = '''
abstract final class ListingFields {
  static const ZorphyField<Listing, String> sellerId =
      ZorphyField<Listing, String>(name: 'sellerId', pointer: '/sellerId');
  static const ZorphyField<Listing, String> sku =
      ZorphyField<Listing, String>(name: 'sku', pointer: '/sku');
  static const ZorphyField<Listing, int> qty =
      ZorphyField<Listing, int>(name: 'qty', pointer: '/qty');
}
''';

  EntityDescriptor product() => EntityDescriptor.fromIntrospection(
    EntityFieldResolver.resolve(productSource, generatedSource: productFields)!,
  )!;

  EntityDescriptor listing() => EntityDescriptor.fromIntrospection(
    EntityFieldResolver.resolve(listingSource, generatedSource: listingFields)!,
  )!;

  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test(
    'happy path — three-field entity emits its sqlite persistence',
    () async {
      await recordGoldenPlan(
        plugin: 'sqlite',
        caseName: 'happy',
        emit: () async =>
            (await SqlitePlugin(entities: [product()]).plan(context()))
                .operations,
      );
    },
  );

  test('edge — composite-key entity emits its sqlite persistence', () async {
    await recordGoldenPlan(
      plugin: 'sqlite',
      caseName: 'edge',
      emit: () async =>
          (await SqlitePlugin(entities: [listing()]).plan(context()))
              .operations,
    );
  });
}
