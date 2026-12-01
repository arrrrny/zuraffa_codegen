import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// A minimal `@ZorphyEntity Product` with a generated `<Entity>Fields` part,
/// the input contract [DiPlugin] reads.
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
  group('DiPlugin — two-axis DI emission', () {
    late InMemoryFileSystem fs;
    late GenerationContext generation;

    setUp(() {
      fs = InMemoryFileSystem();
      generation = GenerationContext.create(fileSystem: fs);
    });

    test('plans an <entity>_module.dart registering the descriptor', () async {
      final plugin = DiPlugin(entities: [_product()]);
      final plan = await plugin.plan(generation);

      final module = plan.operations.singleWhere(
        (o) => o.path.endsWith('product_module.dart'),
      );
      expect(module.type, FileOperationType.create);
      expect(module.content, contains('ZfaTypeRegistry'));
      expect(module.content, contains('Product.descriptor'));
      expect(module.content, contains('registry.register<Product>'));
    });

    test(
      'binds <Entity>Repository -> Remote/Local DataSource (two-axis)',
      () async {
        final plugin = DiPlugin(entities: [_product()]);
        final plan = await plugin.plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_module.dart'))
            .content!;

        expect(content, contains('ProductRepository'));
        expect(content, contains('RemoteProductDataSource'));
        expect(content, contains('LocalProductDataSource'));
      },
    );

    test('mockFirst binds the repository to Mock<Entity>DataSource', () async {
      final plugin = DiPlugin(entities: [_product()], mockFirst: true);
      final plan = await plugin.plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('product_module.dart'))
          .content!;

      expect(content, contains('MockProductDataSource'));
    });

    test(
      'emission is 100% code_builder — no StringBuffer in the output',
      () async {
        final plugin = DiPlugin(entities: [_product()]);
        final plan = await plugin.plan(generation);
        for (final op in plan.operations) {
          expect(op.content, isNot(contains('StringBuffer')));
        }
      },
    );

    test('output is deterministic — same input, byte-identical', () async {
      final a = await DiPlugin(entities: [_product()]).plan(generation);
      final b = await DiPlugin(entities: [_product()]).plan(generation);
      final ca = a.operations.map((o) => '${o.path}:${o.content}').join('\n');
      final cb = b.operations.map((o) => '${o.path}:${o.content}').join('\n');
      expect(ca, equals(cb));
    });
  });
}
