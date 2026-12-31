import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterReconcileEmitters] (AGENTS.md rule 11):
/// the durable reconciliation/restore emitters a failed batch runs
/// (zuraffa_codegen#2279) — the snapshot, restore and mirror-to-durable steps.
void main() {
  const factory = PersistenceFactory();

  test('the reconciliation emitters are emitted under their private names', () {
    expect(
      factory.reconcileMirrorToDurableMethod().name,
      '_reconcileMirrorToDurable',
    );
    expect(
      factory.reconcileBucketToDurableMethod().name,
      '_reconcileBucketToDurable',
    );
    expect(
      factory.snapshotTouchedDurableMethod().name,
      '_snapshotTouchedDurable',
    );
    expect(
      factory.restoreDurableSnapshotMethod().name,
      '_restoreDurableSnapshot',
    );
  });

  test('the snapshot emitter keys the durable rows by principal key', () {
    final emitted = CodeBuilderFactory.emit(
      factory.snapshotTouchedDurableMethod(),
    );
    expect(emitted, contains('_rows.rows(typeName)'));
    expect(
      emitted,
      contains('byKey[descriptor.zfaPrincipalKeyOf(value)] = raw'),
    );
    expect(emitted, contains('return snapshot;'));
  });

  test(
    'the restore emitter erases rows the snapshot did not hold, then rewrites',
    () {
      final emitted = CodeBuilderFactory.emit(
        factory.restoreDurableSnapshotMethod(),
      );
      expect(emitted, contains('_rows.erase(typeName, key)'));
      expect(emitted, contains('_rows.put(typeName, keyed.key, keyed.value)'));
      expect(emitted, contains('currentKeys'));
    },
  );

  test('the bucket reconcile strict-decodes before mutating the mirror', () {
    final emitted = CodeBuilderFactory.emit(
      factory.reconcileBucketToDurableMethod(),
    );
    expect(emitted, contains('ZorphyWireMode.strict'));
    expect(emitted, contains('_store.readAll<ZorphyEntityBase<Object?>>'));
    expect(emitted, contains('_store.delete<ZorphyEntityBase<Object?>>'));
    expect(emitted, contains('_store.upsert<ZorphyEntityBase<Object?>>'));
  });

  test('the mirror reconcile re-reads every touched bucket and answers false best-effort', () {
    final emitted = CodeBuilderFactory.emit(
      factory.reconcileMirrorToDurableMethod(),
    );
    expect(emitted, contains('_reconcileBucketToDurable(typeName)'));
    expect(emitted, contains('return false;'));
    expect(emitted, contains('return true;'));
  });
}
