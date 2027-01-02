import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteBatchEmitters] (AGENTS.md rule 11):
/// the batch commit, its in-memory and persistent bodies and the flush.
void main() {
  const factory = PersistenceFactory();

  test('the batch and flush arms name their methods', () {
    expect(factory.batchMethod(PersistenceMechanism.sqlite).name, 'batch');
    expect(factory.batchMethod(PersistenceMechanism.inMemory).name, 'batch');
    expect(factory.flushMethod().name, '_flush');
  });

  test('the batch arm picks the in-memory or the persistent body', () {
    final memory = factory
        .batchMethod(PersistenceMechanism.inMemory)
        .body
        .toString();
    expect(memory, contains('_store.batchResult'));
    expect(memory, isNot(contains('_serializedAll')));
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final source = factory.batchMethod(mechanism).body.toString();
      expect(source, contains('_serializedAll'));
      expect(source, contains('_flush'));
    }
  });

  test(
    'the persistent body snapshots, flushes and restores the touched buckets',
    () {
      final source = factory
          .batchMethod(PersistenceMechanism.sqlite)
          .body
          .toString();
      expect(source, contains('_snapshotTouchedDurable'));
      expect(source, contains('_restoreDurableSnapshot'));
      expect(source, contains('_reconcileMirrorToDurable'));
      expect(source, contains('#2279'));
    },
  );

  test('the flush writes one row per applied entry and erases deletes', () {
    final source = factory.flushMethod().body.toString();
    expect(source, contains('ZfaStoreMutationKind.delete'));
    expect(source, contains('_rows.erase'));
    expect(source, contains('_rows.put'));
  });

  test(
    'the persistent batch gates the reconcile (and notify) on the restore '
    'succeeding (#2713)',
    () {
      final source = factory
          .batchMethod(PersistenceMechanism.sqlite)
          .body
          .toString();
      // #2713: the restore must report its outcome and the reconcile must run
      // only when the restore succeeded, so a failed restore never reconciles
      // (which would re-promote the un-restored flushed prefix) or publishes.
      expect(
        source,
        contains('final restored = await _restoreDurableSnapshot(snapshot)'),
      );
      expect(
        source,
        contains(
          'if (restored && await _reconcileMirrorToDurable(touchedTypeNames))',
        ),
      );
    },
  );
}
