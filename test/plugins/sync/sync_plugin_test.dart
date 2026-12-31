import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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

      expect(content, contains('ZfaSyncOutbox<Product, String>'));
      expect(content, contains('class ProductSyncAdapter'));
    });

    test(
      'resolves conflicts from the two patches, never the descriptor',
      () async {
        final plan = await SyncPlugin(entities: [_product()]).plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
            .content!;

        expect(content, contains('local.conflictingPaths(remote)'));
        expect(content, isNot(contains('Product.descriptor.conflictingPaths')));
      },
    );

    test(
      'pins the exact adapter surface: import, constructor, signatures',
      () async {
        final plan = await SyncPlugin(entities: [_product()]).plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
            .content!;
        final flat = content.replaceAll(RegExp(r'\s+'), ' ');

        // The imports are what the emitted body is written against.
        expect(
          flat,
          contains(
            "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          ),
        );
        expect(
          flat,
          contains("import '../domain/entities/product/product.dart';"),
        );

        // Every collaborator is constructor-injected: the outbox (two type
        // arguments), its codec and the clock that stamps the entry.
        expect(flat, contains('ProductSyncAdapter(this._outbox)'));
        expect(flat, contains('final ZfaSyncOutbox<Product, String> _outbox;'));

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

        expect(flat, contains('Future<void> enqueue('));
        expect(
          paramsOf('enqueue'),
          'StringkeyZorphyPatch<Product>localPatch{requiredStringrequestId}',
        );

        // The outbox owns the entry: the adapter queues through its keyed
        // `enqueue` and rebuilds no entry, codec or timestamp of its own.
        expect(
          flat,
          contains('_outbox.enqueue(key, localPatch, requestId: requestId);'),
        );
        expect(flat, isNot(contains('ZfaOutboxEntry')));
        expect(flat, isNot(contains('ZfaSyncEntry')));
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

    test(
      'rejects a composite principal key with ZfaMisuseError (issue #2164)',
      () async {
        final listing = EntityDescriptor.fromIntrospection(
          EntityFieldResolver.resolve(
            _listingSource,
            generatedSource: _listingFields,
          )!,
        )!;
        await expectLater(
          SyncPlugin(entities: [listing]).plan(generation),
          throwsA(isA<ZfaMisuseError>()),
        );
      },
    );
  });

  group('coreVersion threading (issue #2164)', () {
    late GenerationContext generation;
    setUp(
      () => generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      ),
    );

    test('a pinned dev.68+ core routes the adapter to the umbrella barrel', () async {
      final fs = InMemoryFileSystem();
      fs.seed(
        'pubspec.lock',
        'packages:\n'
            '  zuraffa_core:\n'
            '    dependency: "direct main"\n'
            '    version: "8.0.0-dev.72"\n'
            'version: 1\n',
      );
      final pinned = GenerationContext.create(fileSystem: fs);
      final plan = await SyncPlugin(entities: [_product()]).plan(pinned);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
          .content!;
      // The umbrella re-exports the zorphy surface from dev.68, so the adapter
      // must import it and drop the redundant direct annotation import — the
      // `unnecessary_import` the omitted coreVersion produced.
      expect(
        content,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(
        content,
        isNot(
          contains(
            "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          ),
        ),
      );
    });

    test(
      'without a pinned core the historical direct annotation import stays',
      () async {
        final plan = await SyncPlugin(entities: [_product()]).plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
            .content!;
        expect(
          content,
          contains(
            "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          ),
        );
      },
    );
  });
}
