import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// Pairing test for the store-bound read emitters (AGENTS.md rule 11): the
/// point read, the snapshot shared by query/watch, and the watcher lifecycle.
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

  test('the point read folds a missing row onto store.missing', () {
    final source = emit(const StoreBindingFactory().dataSource('Product'));

    expect(source, contains('final result = await adapter.read(id);'));
    expect(source, contains('AppFailure.notFound('));
    expect(source, contains("code: 'store.missing'"));
  });

  test('query and watch answer through the one adapter snapshot', () {
    final source = emit(const StoreBindingFactory().dataSource('Product'));

    expect(source, contains('Result<List<Product>, AppFailure>> query('));
    expect(
      source,
      contains('Stream<Result<List<Product>, AppFailure>> watch('),
    );
    expect(source, contains('return _snapshot(query);'));
    expect(
      source,
      contains('Result<List<Product>, AppFailure>.ok(query.all())'),
    );
  });

  test('the snapshot folds a query failure instead of throwing', () {
    final source = emit(const StoreBindingFactory().dataSource('Product'));

    expect(source, contains('on Object catch (error, stackTrace)'));
    expect(source, contains('AppFailure.from(error, stackTrace)'));
  });

  test('a watch completes when the data source is disposed', () {
    final source = emit(const StoreBindingFactory().dataSource('Product'));

    expect(
      source.replaceAll(RegExp(r'\s+'), ' '),
      contains('onDone: () { controller.close(); },'),
    );
    expect(source, contains('Future<void> dispose()'));
  });

  test('a notify never writes to a closed stream', () {
    final source = emit(const StoreBindingFactory().dataSource('Product'));

    expect(source, contains('void _notify()'));
    expect(source, contains('if (_changes.isClosed) return;'));
    expect(source, contains('_changes.add(null);'));
  });

  test('a composite row is addressed by its components map', () {
    final source = emit(
      const StoreBindingFactory().dataSource(
        'Listing',
        key: EntityKey(type: 'ListingKey', components: ['sellerId', 'sku']),
      ),
    );

    expect(source, contains('await adapter.read(_storeKey(id))'));
    expect(source, contains("'sellerId': key.sellerId"));
    expect(source, contains("'sku': key.sku"));
  });
}
