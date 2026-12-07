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

    test('pins the exact adapter surface: import, constructor, signatures', () async {
      final plan = await SyncPlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
          .content!;
      final flat = content.replaceAll(RegExp(r'\s+'), ' ');

      // The import alias is what the emitted body is written against; a mutated
      // URI is an uncompilable part, not a cosmetic change.
      expect(flat, contains("import 'package:zuraffa/zuraffa.dart' as zfa;"));

      // The outbox is constructor-injected: without the parameter the field is
      // final-and-uninitialised and the adapter cannot be built at all.
      expect(flat, contains('ProductSyncAdapter(this._outbox)'));

      String paramsOf(String signature) {
        final start = flat.indexOf('$signature(');
        expect(start, isNot(-1), reason: 'missing `$signature(` in:\n$flat');
        final open = start + signature.length + 1;
        final close = flat.indexOf(')', open);
        return flat.substring(open, close).replaceAll(RegExp(r'[\s,]'), '');
      }

      expect(flat, contains('Set<String> conflictingPaths('));
      expect(
        paramsOf('conflictingPaths'),
        'ZorphyPatch<Product>localZorphyPatch<Product>remote',
      );

      expect(flat, contains('ZfaSyncEntry<Product> enqueue('));
      expect(
        paramsOf('enqueue'),
        'ObjectkeyZorphyPatch<Product>localPatchProductbaseSnapshot',
      );
    });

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
