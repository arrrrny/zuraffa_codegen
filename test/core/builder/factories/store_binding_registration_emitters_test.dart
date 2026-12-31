import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// Pairing test for the DI registration and outbox-codec emitters (AGENTS.md
/// rule 11): the registration unit and the codec it binds are asserted here.
void main() {
  String emit(Spec spec) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffa),
          Directive.import('dart:async'),
          Directive.import('../../domain/entities/product/product.dart'),
          Directive.import('../../domain/repositories/product_repository.dart'),
        ])
        ..body.add(spec),
    ),
  );

  test('sqlite binds the descriptor and hydrates the generated adapter', () {
    final source = emit(
      const StoreBindingFactory().registration(
        'Product',
        StorePersistence.sqlite,
      ),
    );

    expect(source, contains('container.registry.register(Product.descriptor)'));
    expect(source, contains('SqliteStoreDataSource<Product>('));
    expect(source, contains('container.requireStore(),'));
    expect(source, contains('rows: rows,'));
    expect(source, contains('await adapter.load()'));
    expect(source, contains('container.registerStoreAdapter(adapter);'));
  });

  test('fileWal resolves the file-WAL adapter', () {
    final source = emit(
      const StoreBindingFactory().registration(
        'Product',
        StorePersistence.fileWal,
      ),
    );

    expect(source, contains('FileWalStoreDataSource<Product>('));
    expect(source, contains('required PersistentStoreRows rows'));
  });

  test('inMemory needs no rows driver and no hydration', () {
    final source = emit(
      const StoreBindingFactory().registration(
        'Product',
        StorePersistence.inMemory,
      ),
    );

    expect(source, contains('InMemoryStoreDataSource<Product>('));
    expect(source, isNot(contains('PersistentStoreRows')));
    expect(source, isNot(contains('load()')));
  });

  test('an adapter the container already holds is reused, not rebuilt', () {
    final source = emit(
      const StoreBindingFactory().registration(
        'Product',
        StorePersistence.sqlite,
      ),
    );

    expect(
      source,
      contains(
        'if (container.storeAdapter<Product>(Product.descriptor) == null) {',
      ),
    );
  });

  test(
    '--sync builds the outbox from the generated codec when none arrives',
    () {
      final source = emit(
        const StoreBindingFactory().registration(
          'Product',
          StorePersistence.sqlite,
          sync: true,
        ),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      expect(
        normalized,
        contains(
          'final syncOutbox = outbox ?? ZfaSyncOutbox<Product, String>( '
          'storage: container.outboxStorage, '
          'codec: const ProductOutboxCodec(), );',
        ),
      );
      expect(
        source,
        contains(
          'container.registerSyncOutbox(Product.descriptor, syncOutbox);',
        ),
      );
    },
  );

  test('a failed hydration is folded through Result, never thrown', () {
    final source = emit(
      const StoreBindingFactory().registration(
        'Product',
        StorePersistence.sqlite,
      ),
    );

    expect(source, contains('return Result<void, AppFailure>.err(failure);'));
    expect(source, isNot(contains('throw StateError')));
    expect(source, contains('return Result<void, AppFailure>.ok(null);'));
  });

  test('the outbox codec binds the descriptor key and the generated patch', () {
    final source = emit(
      const StoreBindingFactory().outboxCodec(
        'Product',
        const EntityKey.scalar(),
      ),
    ).replaceAll(RegExp(r'\s+'), ' ');

    expect(
      source,
      contains(
        'final class ProductOutboxCodec implements '
        'ZfaOutboxCodec<Product, String>',
      ),
    );
    expect(source, contains('const ProductOutboxCodec();'));
    expect(source, contains('zfaDescriptorOutboxCodec<Product, String>('));
    expect(source, contains('patchFromWire: ProductPatch.fromWire,'));
    for (final signature in <String>[
      'Map<String, Object?> encodeKey(String key)',
      'Map<String, Object?> encodePatch(ZorphyPatch<Product> patch)',
      'ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> wire)',
      'ZorphyBoundaryResult<ZorphyPatch<Product>> decodePatch(',
    ]) {
      expect(source, contains(signature), reason: 'missing $signature');
    }
  });

  // --- issue #2146: a composite outbox codec must not hand the record to the
  // rejecting core codec; it re-encodes the components map via the descriptor.

  test('a composite outbox codec encodes the key through the descriptor', () {
    final source = emit(
      StoreBindingFactory().outboxCodec(
        'Listing',
        EntityKey(type: 'ListingKey', components: ['sellerId', 'sku']),
      ),
    ).replaceAll(RegExp(r'\s+'), ' ');

    expect(source, contains('implements ZfaOutboxCodec<Listing, ListingKey>'));
    // The composite encodeKey rebuilds the components map and lets the
    // descriptor shape the wire, instead of calling _codec.encodeKey on the
    // record (which core rejects with key.unsupported).
    expect(source, contains('zfaEncodePrincipalKey(Listing.descriptor,'));
    expect(source, contains('<String, Object?>{'));
    expect(source, contains("'sellerId': key.sellerId"));
    expect(source, contains("'sku': key.sku"));
    expect(source, isNot(contains('_codec.encodeKey(key)')));
    // The non-key codecs still delegate to the shared codec.
    expect(source, contains('_codec.encodePatch(patch)'));
    expect(source, contains('_codec.decodeKey(wire)'));
  });

  test('negative control: a scalar outbox codec still delegates encodeKey', () {
    final source = emit(
      const StoreBindingFactory().outboxCodec(
        'Product',
        const EntityKey.scalar(),
      ),
    ).replaceAll(RegExp(r'\s+'), ' ');

    expect(source, contains('_codec.encodeKey(key)'));
    expect(source, isNot(contains('zfaEncodePrincipalKey')));
  });
}
