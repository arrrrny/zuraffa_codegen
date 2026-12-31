import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterReconcileEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('all reconciliation and snapshot arms remain emitted', () {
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
    'bucket reconciliation preflights strict decode before mirror writes',
    () {
      final emitted = CodeBuilderFactory.emit(
        factory.reconcileBucketToDurableMethod(),
      );
      expect(emitted, contains('ZorphyWireMode.strict'));
      expect(emitted, contains('Preflight'));
    },
  );
}
