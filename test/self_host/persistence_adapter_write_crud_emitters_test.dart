import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteCrudEmitters] (AGENTS.md rule 11):
/// the delete and batch arms and their emitted bodies.
void main() {
  const factory = PersistenceFactory();

  test('delete emits one arm per mechanism', () {
    for (final mechanism in PersistenceMechanism.values) {
      expect(factory.deleteMethod(mechanism).name, 'delete');
    }
  });

  test('batch emits one arm per mechanism', () {
    for (final mechanism in PersistenceMechanism.values) {
      expect(factory.batchMethod(mechanism).name, 'batch');
    }
  });

  test(
    'the mechanism-backed batch body carries the flush and reconcile steps',
    () {
      final emitted = CodeBuilderFactory.emit(
        factory.batchMethod(PersistenceMechanism.sqlite),
      );
      expect(emitted, contains('_serializedAll'));
      expect(emitted, contains('_snapshotTouchedDurable'));
      expect(emitted, contains('_restoreDurableSnapshot'));
      expect(emitted, contains('_reconcileMirrorToDurable'));
      expect(emitted, contains('_flush'));
    },
  );

  test('the in-memory batch body is the atomic store commit', () {
    final emitted = CodeBuilderFactory.emit(
      factory.batchMethod(PersistenceMechanism.inMemory),
    );
    expect(emitted, contains('_store.batchResult(mutations)'));
    expect(emitted, contains('_notify()'));
  });
}
