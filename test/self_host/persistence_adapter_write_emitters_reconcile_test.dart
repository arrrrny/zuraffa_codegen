import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterReconcileEmitters] (AGENTS.md rule 11):
/// the reconciliation and undo arms that live in
/// `persistence_adapter_write_emitters_reconcile.dart`.
void main() {
  const factory = PersistenceFactory();

  test('the reconciliation arms name their methods and answer Future<bool> or the snapshot map', () {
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
    expect(
      CodeBuilderFactory.emit(factory.reconcileMirrorToDurableMethod()),
      contains('Future<bool>'),
    );
  });

  test('the mirror reconcile loops the touched buckets and stops at the first failure', () {
    final source = CodeBuilderFactory.emit(
      factory.reconcileMirrorToDurableMethod(),
    );
    expect(source, contains('for (final typeName in typeNames)'));
    expect(
      source,
      contains('if (!await _reconcileBucketToDurable(typeName)) return false;'),
    );
    expect(source, contains('return true;'));
    expect(source, contains('return false;'));
  });

  test('the bucket reconcile strict-decodes in a preflight before mutating the mirror', () {
    final source = CodeBuilderFactory.emit(
      factory.reconcileBucketToDurableMethod(),
    );
    expect(source, contains('ZorphyWireMode.strict'));
    expect(
      source,
      contains('Preflight: a row that fails strict decode is not an absent'),
    );
    expect(
      source,
      contains('_store.readAll<ZorphyEntityBase<Object?>>(descriptor)'),
    );
    expect(
      source,
      contains('_store.upsert<ZorphyEntityBase<Object?>>(descriptor, entity)'),
    );
  });

  test('the snapshot and restore arms round-trip the touched buckets', () {
    final snapshot = CodeBuilderFactory.emit(
      factory.snapshotTouchedDurableMethod(),
    );
    expect(
      snapshot,
      contains(
        'final snapshot = <String, Map<Object, Map<String, Object?>>>{};',
      ),
    );
    expect(
      snapshot,
      contains('byKey[descriptor.zfaPrincipalKeyOf(value)] = raw;'),
    );

    final restore = CodeBuilderFactory.emit(
      factory.restoreDurableSnapshotMethod(),
    );
    expect(restore, contains('_rows.erase(typeName, key)'));
    expect(restore, contains('_rows.put(typeName, keyed.key, keyed.value)'));
  });
}
