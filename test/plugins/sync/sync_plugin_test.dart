import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';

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
  group('SyncPlugin — ZfaSyncOutbox conflict-merge codegen', () {
    late InMemoryFileSystem fs;
    late GenerationContext generation;

    setUp(() {
      fs = InMemoryFileSystem();
      generation = GenerationContext.create(fileSystem: fs);
    });

    test('emits a ZfaSyncOutbox adapter per entity', () async {
      final plan = await SyncPlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
          .content!;

      expect(content, contains('ZfaSyncOutbox<Product>'));
      expect(content, contains('class ProductSyncAdapter'));
    });

    test(
      'uses descriptor.conflictingPaths(local, remote) for the merge',
      () async {
        final plan = await SyncPlugin(entities: [_product()]).plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
            .content!;

        expect(content, contains('conflictingPaths'));
        expect(content, contains('Product.descriptor'));
      },
    );

    test('emission carries no StringBuffer', () async {
      final plan = await SyncPlugin(entities: [_product()]).plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });

    test('output is deterministic', () async {
      final a = await SyncPlugin(entities: [_product()]).plan(generation);
      final b = await SyncPlugin(entities: [_product()]).plan(generation);
      final ca = a.operations.map((o) => '${o.path}:${o.content}').join('\n');
      final cb = b.operations.map((o) => '${o.path}:${o.content}').join('\n');
      expect(ca, equals(cb));
    });
  });
}
