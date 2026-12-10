import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/cache/cache_plugin.dart';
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

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

void main() {
  group('CachePlugin — CachePolicy wrappers', () {
    late GenerationContext generation;

    setUp(() {
      generation = GenerationContext.create(fileSystem: InMemoryFileSystem());
    });

    test('emits a CachePolicy wrapper per entity', () async {
      final plan = await CachePlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('product_cache_policy.dart'))
          .content!;

      expect(content, contains('class ProductCachePolicy'));
      // The kernel's own union and factory names: a wrapper naming a policy
      // the kernel does not declare compiles to nothing.
      expect(content, contains('CachePolicy.staleWhileRevalidate('));
      expect(content, contains('CachePolicy.networkFirst('));
      expect(content, isNot(contains('ZfaCachePolicy')));
      expect(content, isNot(contains('ZfaCachePolicy.offlineFirst')));
      // The wrapper returns `CachePolicy`, so the emitted library must
      // import it: the type name alone appears without the directive.
      expect(
        content,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
    });

    test('emission carries no StringBuffer', () async {
      final plan = await CachePlugin(entities: [_product()]).plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });
  });
}
