import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteReconcileEmitters] (AGENTS.md rule
/// 11): the reconciliation, snapshot and restore helpers behind a failed batch.
void main() {
  const factory = PersistenceFactory();

  test('the reconciliation helpers name their methods', () {
    expect(
      factory.reconcileMirrorToDurableMethod().name,
      '_reconcileMirrorToDurable',
    );
    expect(
      factory.reconcileBucketToDurableMethod().name,
      '_reconcileBucketToDurable',
    );
  });

  test('the bucket reconcile strict-decodes before touching the mirror', () {
    final source = factory.reconcileBucketToDurableMethod().body.toString();
    expect(source, contains('ZorphyWireMode.strict'));
    expect(source, contains('return false;'));
    expect(source, contains('_store.delete'));
    expect(source, contains('_store.upsert'));
  });

  test(
    'the mirror reconcile covers every bucket and answers false on failure',
    () {
      final source = factory.reconcileMirrorToDurableMethod().body.toString();
      expect(source, contains('_reconcileBucketToDurable'));
      expect(source, contains('return false;'));
    },
  );
}
