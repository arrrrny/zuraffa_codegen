import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// A composite principal key: the generated `ListingKey` record over
/// `sellerId` / `sku`, the shape issue #2146 fixes.
final EntityKey _compositeListingKey = EntityKey(
  type: 'ListingKey',
  components: <String>['sellerId', 'sku'],
);

/// Pairing test for the store-bound write emitters (AGENTS.md rule 11): each
/// write, and the outbox compensation the sync axis folds into it.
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

  test('writes go through the adapter and notify watchers', () {
    final source = emit(const StoreBindingFactory().dataSource('Product'));

    expect(source, contains('await adapter.upsert(entity)'));
    expect(source, contains('await adapter.patch(id, delta)'));
    expect(source, contains('await adapter.delete(id)'));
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

  test('--sync keys a patch by the row it patched, not the patched value', () {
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

    expect(
      normalized,
      contains(
        'final patch = prior == null ? '
        'ProductPatch.fromWire(value.toWire()).getOrThrow() : '
        'ProductPatch.diff(prior, value);',
      ),
    );
    expect(normalized, isNot(contains('if (prior != null && outbox != null)')));
  });

  test('an unchanged save or an empty delta enqueues nothing', () {
    final source = emit(
      const StoreBindingFactory().dataSource('Product', sync: true),
    );

    expect(source, contains('if (patch.isNotEmpty) {'));
    expect(source, contains('if (outbox != null && delta.isNotEmpty) {'));
  });

  test('a failed enqueue rolls the save write back', () {
    final source = emit(
      const StoreBindingFactory().dataSource('Product', sync: true),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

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

  test('a patch reads the prior row and inverts the delta surgically', () {
    final source = emit(
      const StoreBindingFactory().dataSource('Product', sync: true),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

    expect(
      normalized,
      contains(
        'Result<Product, AppFailure>? rollback; if (prior != null) { '
        'rollback = await adapter.patch(id, delta.invert(prior)); }',
      ),
    );
  });

  // --- issue #2146: composite keys in the synced save/patch outbox enqueue ---

  test('a composite save enqueues the typed record, not the map cast', () {
    final source = emit(
      StoreBindingFactory().dataSource(
        'Listing',
        sync: true,
        key: _compositeListingKey,
      ),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

    // The outbox is generic over the typed key: the enqueue carries the record
    // built from the entity's components...
    expect(
      normalized,
      contains('(sellerId: entity.sellerId, sku: entity.sku)'),
    );
    // ...and never the broken `Map as record` cast that threw on 100% of
    // composite synced writes.
    expect(normalized, isNot(contains('as ListingKey')));
    // The adapter still addresses the row with the components map.
    expect(normalized, contains('adapter.read(key)'));
    expect(normalized, contains('adapter.delete(key)'));
    // ...and the row it wrote is the entity, unchanged.
    expect(normalized, contains('await adapter.upsert(entity)'));
  });

  test('a composite patch enqueues the typed record built from the prior row', () {
    final source = emit(
      StoreBindingFactory().dataSource(
        'Listing',
        sync: true,
        key: _compositeListingKey,
      ),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

    expect(normalized, contains('sellerId: (prior ?? value).sellerId'));
    expect(normalized, contains('sku: (prior ?? value).sku'));
    expect(normalized, isNot(contains('as ListingKey')));
    // The cast form is gone: the record is built, not cast from the map.
    expect(normalized, isNot(contains('zfaPrincipalKeyOf(prior ?? value) as')));
    // The adapter still addresses the row with the components map derived from
    // the key argument, not the pre-patch entity.
    expect(normalized, contains('final storeKey = _storeKey(id);'));
    expect(normalized, contains('adapter.patch(storeKey, delta)'));
    expect(
      normalized,
      contains('adapter.patch(storeKey, delta.invert(prior))'),
    );
  });

  test('save and patch prepend the abortFailure guard before any work', () {
    final source = emit(
      StoreBindingFactory().dataSource(
        'Listing',
        sync: true,
        key: _compositeListingKey,
      ),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

    const guard =
        'final abort = ctx.abortFailure; if (abort != null) '
        'return Result.err(abort);';
    // save: the guard precedes the key computation, which is wrapped so a bad
    // key is an Err, never a throw; then the adapter read.
    expect(
      normalized,
      contains(
        '$guard final Object key; try { key = '
        'Listing.descriptor.zfaPrincipalKeyOf(entity); }',
      ),
    );
    expect(normalized, contains('on AppFailure catch (error, stackTrace)'));
    expect(normalized, contains('final previous = await adapter.read(key);'));
    // patch: the guard precedes the key normalization and the adapter patch.
    expect(
      normalized,
      contains(
        '$guard final storeKey = _storeKey(id); '
        'final previous = await adapter.read(storeKey);',
      ),
    );
  });

  test('a sync save wraps the key computation in try/on AppFailure', () {
    final source = emit(
      StoreBindingFactory().dataSource(
        'Listing',
        sync: true,
        key: _compositeListingKey,
      ),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

    // A null key component would raise key.absent; the wrap turns it into an
    // Err instead of a throw escaping the repository call.
    expect(
      normalized,
      contains(
        'final Object key; try { key = '
        'Listing.descriptor.zfaPrincipalKeyOf(entity); } '
        'on AppFailure catch (error, stackTrace) { '
        'return Result<Listing, AppFailure>.err( '
        'AppFailure.from(error, stackTrace), ); }',
      ),
    );
  });

  test('negative control: a non-sync save computes no key (no try wrap)', () {
    final source = emit(
      StoreBindingFactory().dataSource('Listing', key: _compositeListingKey),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

    // Non-sync saves never compute a principal key, so there is no key
    // computation to wrap — the abort guard is still there, but no
    // `on AppFailure catch` around a key lookup.
    expect(normalized, contains('final abort = ctx.abortFailure'));
    expect(normalized, isNot(contains('on AppFailure catch')));
    expect(normalized, isNot(contains('zfaPrincipalKeyOf(entity)')));
  });

  test(
    'a non-sync composite save and patch guard before the adapter write',
    () {
      final source = emit(
        StoreBindingFactory().dataSource('Listing', key: _compositeListingKey),
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      const guard =
          'final abort = ctx.abortFailure; if (abort != null) '
          'return Result.err(abort);';
      expect(
        normalized,
        contains('$guard final saved = await adapter.upsert(entity);'),
      );
      expect(
        normalized,
        contains(
          '$guard final storeKey = _storeKey(id); '
          'final result = await adapter.patch(storeKey, delta);',
        ),
      );
    },
  );

  test('negative control: a scalar save still enqueues the cast key', () {
    final source = emit(
      const StoreBindingFactory().dataSource('Product', sync: true),
    );
    final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

    // The scalar path is unchanged: the cast form, no record construction.
    expect(normalized, contains('key as String'));
    expect(normalized, isNot(contains('(id: entity.id)')));
  });
}
