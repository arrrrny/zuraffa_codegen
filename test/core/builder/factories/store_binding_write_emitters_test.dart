import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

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
      contains('_notify(); final failure = AppFailure.from(error, stackTrace);'),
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
    expect(
      normalized,
      isNot(contains('if (prior != null && outbox != null)')),
    );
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
}
