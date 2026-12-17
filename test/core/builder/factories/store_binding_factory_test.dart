import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// The store-binding emitter (zuraffa_codegen#231).
///
/// The issue's defect is that nothing binds a generated repository to the v8
/// store: a consumer app has no generated path from "I declared an entity" to
/// "its data lives in a `ZfaStore`, is persisted by a generated adapter, and
/// syncs through the outbox". These assertions pin the shape that closes it —
/// a `<Entity>Repository` implementation answered by a `ZfaStoreAdapter<T>`,
/// plus the DI registration that binds the descriptor and resolves the
/// generated persistence adapter.
void main() {
  /// Emits [spec] into one compilation unit the way the plugin does.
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

  group('store-bound data source', () {
    test('implements the entity repository over a store adapter', () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(
        source,
        contains(
          'final class StoreProductDataSource implements '
          'ProductRepository',
        ),
      );
      // The adapter IS the seam: a concrete datasource field would be ZFA005's
      // drift, and a consumer could not hand the app's own adapter in.
      expect(source, contains('final ZfaStoreAdapter<Product> adapter;'));
      expect(source, contains('this.adapter'));
    });

    test('folds a missing read onto store.missing instead of throwing', () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(source, contains('final result = await adapter.read(id);'));
      expect(source, contains('AppFailure.notFound('));
      expect(source, contains("code: 'store.missing'"));
    });

    test('answers query and watch through the adapter snapshot', () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(source, contains('Result<List<Product>, AppFailure>> query('));
      expect(
        source,
        contains('Stream<Result<List<Product>, AppFailure>> watch('),
      );
      expect(source, contains('Future<void> dispose()'));
    });

    test('writes go through the adapter and notify watchers', () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(source, contains('await adapter.upsert(entity)'));
      expect(source, contains('await adapter.patch(id, delta)'));
      expect(source, contains('await adapter.delete(id)'));
      expect(source, contains('void _notify()'));
    });

    test('compare-and-set is the adapter atomic conditional write', () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(
        source,
        contains('Future<Result<Product?, AppFailure>> compareAndSet('),
      );
      expect(
        source,
        contains('await adapter.compareAndSet(id, predicate, next)'),
      );
      // A refused swap answers Ok(null) and writes nothing, so only a written
      // replacement may wake the watchers.
      expect(
        source,
        contains('if (value != null) {\n          _notify();\n        }'),
      );
    });

    test('compare-and-set addresses a composite row by its components', () {
      final source = emit(
        const StoreBindingFactory().dataSource(
          'Listing',
          key: EntityKey(type: 'ListingKey', components: ['sellerId', 'sku']),
        ),
      );

      expect(
        source,
        contains('await adapter.compareAndSet(_storeKey(id), predicate, next)'),
      );
    });

    test('--sync wraps writes through the outbox by trace id', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );

      expect(source, contains('ZfaSyncOutbox<Product, String>? outbox'));
      expect(source, contains('ProductPatch.diff('));
      expect(source, contains('requestId: ctx.traceId'));
    });

    test('--sync takes the outbox as an initializing formal', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );

      // A named parameter cannot be private in Dart, so `this._outbox` is not
      // an option: the field is the public `outbox` and the named parameter
      // initializes it directly. The initializer-list form `_outbox = outbox`
      // is what a consumer's `prefer_initializing_formals` gate rejects
      // (zuraffa_codegen#566).
      expect(source, contains('{this.outbox}'));
      expect(source, isNot(contains('_outbox')));
    });

    test('--sync keys the outbox by the principal-key type it is given', () {
      final source = emit(
        const StoreBindingFactory().dataSource(
          'Product',
          sync: true,
          key: const EntityKey.scalar('int'),
        ),
      );

      expect(source, contains('ZfaSyncOutbox<Product, int>? outbox'));
      expect(source, contains('as int'));
      expect(source, isNot(contains('ZfaSyncOutbox<Product, Object>')));
    });

    test(
      '--sync keys a patch by the row it patched, not the patched value',
      () {
        final source = emit(
          const StoreBindingFactory().dataSource('Product', sync: true),
        );
        final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

        expect(
          normalized,
          contains(
            'final key = Product.descriptor.zfaPrincipalKeyOf(prior ?? value) as String;',
          ),
        );
      },
    );

    test('a failed pre-read returns before the write, never create', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      expect(source, isNot(contains('Err() => null')));
      expect(
        normalized,
        contains(
          'final Product? prior; switch (previous) { '
          'case Ok(:final value): prior = value; '
          'case Err(:final failure): '
          'return Result<Product, AppFailure>.err(failure); }',
        ),
      );
    });

    test('an outbox failure is folded into Result after notifying', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      expect(
        normalized,
        contains(
          '_notify(); final failure = AppFailure.from(error, stackTrace);',
        ),
      );
      expect(
        normalized,
        contains('return Result<Product, AppFailure>.err(failure);'),
      );
    });

    test('a create enqueues its full wire as an upsert patch', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      // A create has no prior row, so `diff` has nothing to diff against: the
      // entity's own wire is decoded as a patch setting every field.
      expect(
        normalized,
        contains(
          'final patch = prior == null ? '
          'ProductPatch.fromWire(value.toWire()).getOrThrow() : '
          'ProductPatch.diff(prior, value);',
        ),
      );
      // The old guard skipped the outbox for exactly the create case.
      expect(
        normalized,
        isNot(contains('if (prior != null && outbox != null)')),
      );
    });

    test('an unchanged save enqueues nothing', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );

      expect(source, contains('if (patch.isNotEmpty) {'));
    });

    test('a failed enqueue rolls the save write back', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      // A create is undone by removing the row; an update by restoring the
      // prior entity. The compensating write's own Result is captured.
      expect(
        normalized,
        contains(
          'final rollback = prior == null ? await adapter.delete(key) : '
          'await adapter.upsert(prior);',
        ),
      );
    });

    test('a failed rollback is folded into a composite abort', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      // The rollback answers a Result too: reporting a clean undo after it
      // failed would break the method's error contract.
      expect(
        normalized,
        contains(
          'if (rollback case Err(failure: final rollbackFailure)) { '
          'return Result<Product, AppFailure>.err( '
          'AppFailure.compositeAbort( '
          "message: 'enqueue failed and the local rollback failed', "
          'failures: [failure, rollbackFailure], '
          'attemptedCompensations: 1, ), ); }',
        ),
      );
    });

    test('a patch reads the prior row and reverts the delta surgically', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      expect(
        normalized,
        contains(
          'final previous = await adapter.read(id); final Product? prior; '
          'switch (previous) { case Ok(:final value): prior = value; '
          'case Err(:final failure): '
          'return Result<Product, AppFailure>.err(failure); } '
          'final result = await adapter.patch(id, delta);',
        ),
      );
      // Inverting the delta against the prior row reverts only the fields
      // this patch set; a whole-row restore would clobber concurrent updates.
      expect(
        normalized,
        contains(
          'Result<Product, AppFailure>? rollback; if (prior != null) { '
          'rollback = await adapter.patch(id, delta.invert(prior)); }',
        ),
      );
    });

    test('an empty patch delta enqueues nothing', () {
      final source = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );

      expect(source, contains('if (outbox != null && delta.isNotEmpty) {'));
    });

    test('a watch completes when the data source is disposed', () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(
        source.replaceAll(RegExp(r'\s+'), ' '),
        contains('onDone: () { controller.close(); },'),
      );
    });

    test('without --sync the emission carries no outbox at all', () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(source, isNot(contains('ZfaSyncOutbox')));
      expect(source, isNot(contains('ProductPatch')));
    });

    test('is byte-deterministic', () {
      final first = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );
      final second = emit(
        const StoreBindingFactory().dataSource('Product', sync: true),
      );

      expect(second, first);
    });
  });

  group('persistence registration', () {
    test('sqlite binds the descriptor and hydrates the generated adapter', () {
      final source = emit(
        const StoreBindingFactory().registration(
          'Product',
          StorePersistence.sqlite,
        ),
      );

      expect(
        source,
        contains('container.registry.register(Product.descriptor)'),
      );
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

    test('the registration keeps the adapter on the container', () {
      final source = emit(
        const StoreBindingFactory().registration(
          'Product',
          StorePersistence.sqlite,
        ),
      );

      expect(
        source,
        contains('Future<Result<void, AppFailure>> registerProduct('),
      );
      expect(source, contains('container.registerStoreAdapter(adapter);'));
      expect(source, isNot(contains('StoreProductDataSource')));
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

    test('--sync threads the outbox through the registration', () {
      final source = emit(
        const StoreBindingFactory().registration(
          'Product',
          StorePersistence.sqlite,
          sync: true,
        ),
      );

      expect(source, contains('ZfaSyncOutbox<Product, String>? outbox'));
      expect(
        source,
        contains(
          'container.registerSyncOutbox(Product.descriptor, syncOutbox);',
        ),
      );
    });

    test('--sync builds the outbox from the codec when none is supplied', () {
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
    });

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

    test('without --sync the registration takes no outbox', () {
      final source = emit(
        const StoreBindingFactory().registration(
          'Product',
          StorePersistence.sqlite,
        ),
      );

      expect(source, isNot(contains('ZfaSyncOutbox')));
      expect(source, isNot(contains('outbox')));
    });
  });

  group('outbox codec', () {
    test('binds the descriptor key codec and the generated patch codec', () {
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
      expect(source, contains('Product.descriptor,'));
      expect(source, contains('patchFromWire: ProductPatch.fromWire,'));
    });

    test('delegates every ZfaOutboxCodec member', () {
      final source = emit(
        const StoreBindingFactory().outboxCodec(
          'Product',
          const EntityKey.scalar(),
        ),
      ).replaceAll(RegExp(r'\s+'), ' ');

      for (final signature in <String>[
        'Map<String, Object?> encodeKey(String key)',
        'Map<String, Object?> encodePatch(ZorphyPatch<Product> patch)',
        'ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> wire)',
        'ZorphyBoundaryResult<ZorphyPatch<Product>> decodePatch(',
      ]) {
        expect(source, contains(signature), reason: 'missing $signature');
      }
    });

    test('is byte-deterministic', () {
      final first = emit(
        const StoreBindingFactory().outboxCodec(
          'Product',
          const EntityKey.scalar(),
        ),
      );
      final second = emit(
        const StoreBindingFactory().outboxCodec(
          'Product',
          const EntityKey.scalar(),
        ),
      );

      expect(second, first);
    });
  });

  group('mechanism parsing', () {
    test('parses the three declared mechanisms', () {
      expect(StorePersistence.parse('sqlite'), StorePersistence.sqlite);
      expect(StorePersistence.parse('fileWal'), StorePersistence.fileWal);
      expect(StorePersistence.parse('inMemory'), StorePersistence.inMemory);
    });

    test('rejects a mechanism the adapter set does not define', () {
      expect(
        () => StorePersistence.parse('hiveCe'),
        throwsA(isA<FormatException>()),
      );
    });

    test('every mechanism names the adapter class the facade exports', () {
      expect(StorePersistence.sqlite.adapterClassName, 'SqliteStoreDataSource');
      expect(
        StorePersistence.fileWal.adapterClassName,
        'FileWalStoreDataSource',
      );
      expect(
        StorePersistence.inMemory.adapterClassName,
        'InMemoryStoreDataSource',
      );
    });
  });
}
