import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterBatchEmitters] (AGENTS.md rule 11): the
/// `batch` arm and the `_flush` helper that live in
/// `persistence_adapter_write_emitters_batch.dart`.
void main() {
  const factory = PersistenceFactory();

  test('the batch arm names its method and is async on every mechanism', () {
    for (final mechanism in PersistenceMechanism.values) {
      final method = factory.batchMethod(mechanism);
      expect(method.name, 'batch');
      expect(method.modifier.toString(), contains('async'));
    }
  });

  test('the in-memory batch body commits through the store and never touches the chain', () {
    final source = CodeBuilderFactory.emit(
      factory.batchMethod(PersistenceMechanism.inMemory),
    );
    expect(source, contains('_store.batchResult(mutations)'));
    expect(source, contains('store.batch.failed'));
    expect(source, isNot(contains('_serializedAll')));
  });

  test('the persistent batch body flushes inside the bulk chain and undoes a mid-batch failure', () {
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final source = CodeBuilderFactory.emit(factory.batchMethod(mechanism));
      expect(source, contains('_serializedAll(() async {'));
      expect(source, contains('_snapshotTouchedDurable(value)'));
      expect(source, contains('_flush(value)'));
      expect(source, contains('_restoreDurableSnapshot(snapshot)'));
      expect(source, contains('_reconcileMirrorToDurable(touchedTypeNames)'));
      expect(source, contains('store.batch.failed'));
    }
  });

  test(
    'the flush helper erases deletes and encodes the rest through the registry',
    () {
      final source = CodeBuilderFactory.emit(factory.flushMethod());
      expect(source, contains('for (final entry in mutation.entries)'));
      expect(source, contains('ZfaStoreMutationKind.delete'));
      expect(source, contains('_rows.erase(entry.typeName, entry.key)'));
      expect(
        source,
        contains('_store.registry.require(entry.typeName).toWire(entity)'),
      );
    },
  );
}
