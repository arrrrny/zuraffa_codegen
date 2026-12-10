import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';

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

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

void main() {
  group('StrategyPlugin — sync conflict-resolution strategies', () {
    late GenerationContext generation;

    setUp(() {
      generation = GenerationContext.create(fileSystem: InMemoryFileSystem());
    });

    test('emits a conflict-resolution strategy per entity', () async {
      final plan = await StrategyPlugin(entities: [_product()])
          .plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('product_sync_strategy.dart'))
          .content!;

      expect(content, contains('class ProductSyncStrategy'));
      expect(content, contains('conflictingPaths'));

      final flat = content.replaceAll(RegExp(r'\s+'), ' ');

      // The import URI is what the emitted body is written against; a mutated
      // URI is an uncompilable part, not a cosmetic change.
      expect(
        flat,
        contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
      );
      expect(
        flat,
        contains("import '../domain/entities/product/product.dart';"),
      );
      expect(flat, contains('Set<String> resolve('));
      final start = flat.indexOf('resolve(') + 'resolve('.length;
      final params = flat.substring(start, flat.indexOf(')', start));
      expect(params, contains('local'));
      expect(params, contains('remote'));
      // The conflict set belongs to the two patches, not to the entity's
      // descriptor (which declares no `conflictingPaths`).
      expect(flat, contains('local.conflictingPaths(remote);'));
      expect(flat, isNot(contains('Product.descriptor.conflictingPaths')));
    });

    test('emission carries no StringBuffer', () async {
      final plan = await StrategyPlugin(entities: [_product()])
          .plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });
  });
}
