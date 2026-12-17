import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// Pairing test for the store-bound data source emitter (AGENTS.md rule 11):
/// the composed class shape is asserted here, while the per-method bodies are
/// paired with the read/write emitter tests.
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

  test(
    'the data source takes the store adapter as its only mechanism seam',
    () {
      final source = emit(const StoreBindingFactory().dataSource('Product'));

      expect(
        source,
        contains(
          'final class StoreProductDataSource implements ProductRepository',
        ),
      );
      // A concrete datasource field would be ZFA005's drift: the adapter IS the
      // seam, so the app chooses the mechanism.
      expect(source, contains('final ZfaStoreAdapter<Product> adapter;'));
      expect(source, contains('this.adapter'));
    },
  );

  test('a composite key data source carries the key destructor', () {
    final source = emit(
      const StoreBindingFactory().dataSource(
        'Listing',
        key: EntityKey(type: 'ListingKey', components: ['sellerId', 'sku']),
      ),
    );

    expect(source, contains('Map<String, Object?> _storeKey('));
  });

  test('a scalar data source has no key destructor', () {
    final source = emit(const StoreBindingFactory().dataSource('Product'));

    expect(source, isNot(contains('_storeKey(')));
  });

  test('--sync takes the outbox as an initializing formal of the key type', () {
    final source = emit(
      const StoreBindingFactory().dataSource(
        'Product',
        sync: true,
        key: const EntityKey.scalar('int'),
      ),
    );

    expect(source, contains('ZfaSyncOutbox<Product, int>? outbox'));
    expect(source, contains('{this.outbox}'));
    expect(source, isNot(contains('_outbox')));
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
}
