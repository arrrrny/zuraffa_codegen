import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteReconcileEmitters] (AGENTS.md
/// rule 11): the flush/reconcile/snapshot/restore arms a failed batch undoes.
void main() {
  const factory = PersistenceFactory();

  test('the reconcile arms are emitted under their kernel names', () {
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

  test(
    'the bucket reconcile preflights strict decode before touching the mirror',
    () {
      expect(
        CodeBuilderFactory.emit(factory.reconcileBucketToDurableMethod()),
        contains('mode: ZorphyWireMode.strict'),
      );
      expect(
        CodeBuilderFactory.emit(factory.reconcileMirrorToDurableMethod()),
        contains('return false;'),
      );
    },
  );

  test(
    'the snapshot keys by principal key and the restore erases then re-writes',
    () {
      final snapshot = CodeBuilderFactory.emit(
        factory.snapshotTouchedDurableMethod(),
      );
      expect(
        snapshot,
        contains('byKey[descriptor.zfaPrincipalKeyOf(value)] = raw;'),
      );
      final restore = CodeBuilderFactory.emit(
        factory.restoreDurableSnapshotMethod(),
      );
      expect(restore, contains('await _rows.erase(typeName, key);'));
      expect(
        restore,
        contains('await _rows.put(typeName, keyed.key, keyed.value);'),
      );
    },
  );
}
