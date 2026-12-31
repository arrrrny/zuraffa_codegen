import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteEmitters] (AGENTS.md rule 11): the
/// serialized write chain and the flush arm.
void main() {
  const factory = PersistenceFactory();

  test('the serialized chain wraps the per-key and bulk bodies', () {
    expect(factory.serializedMethod().name, '_serialized');
    expect(factory.serializedAllMethod().name, '_serializedAll');
  });

  test('the serialized chain clears its own tail only', () {
    expect(
      CodeBuilderFactory.emit(factory.serializedMethod()),
      contains('if (identical(_mutations[identity], tail)) {'),
    );
    expect(
      CodeBuilderFactory.emit(factory.serializedAllMethod()),
      contains('if (identical(_barrier, tail)) {'),
    );
    expect(
      CodeBuilderFactory.emit(factory.serializedMethod()),
      contains('unawaited(_mutations.remove(identity));'),
    );
  });

  test('the batch and flush arms are emitted', () {
    expect(factory.batchMethod(PersistenceMechanism.sqlite).name, 'batch');
    expect(factory.flushMethod().name, '_flush');
  });

  test('the reconcile arm is emitted for mechanism-backed adapters', () {
    expect(
      factory.reconcileMirrorToDurableMethod().name,
      '_reconcileMirrorToDurable',
    );
  });

  test('reconciliation preflights strict decode before mutating the mirror', () {
    final emitted = CodeBuilderFactory.emit(
      factory.reconcileMirrorToDurableMethod(),
    );
    expect(emitted, contains('ZorphyWireMode.strict'));
    expect(emitted, contains('Preflight'));
    expect(emitted, contains('_store.delete<T>(_descriptor, key)'));
    expect(emitted, contains('_store.upsert<T>(_descriptor, entity)'));
  });
}
