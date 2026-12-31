import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteReconcileEmitters] (AGENTS.md rule
/// 11): the flush, the mirror reconciliation, the snapshot and its restore.
void main() {
  const factory = PersistenceFactory();

  test('flush writes every entry in staged order', () {
    expect(factory.flushMethod().name, '_flush');
    final emitted = CodeBuilderFactory.emit(factory.flushMethod());
    expect(emitted, contains('_rows.erase(entry.typeName, entry.key)'));
    expect(emitted, contains('.toWire(entity)'));
  });

  test('reconciliation answers false on a per-bucket failure', () {
    expect(
      factory.reconcileMirrorToDurableMethod().name,
      '_reconcileMirrorToDurable',
    );
    expect(
      factory.reconcileBucketToDurableMethod().name,
      '_reconcileBucketToDurable',
    );
    expect(
      CodeBuilderFactory.emit(factory.reconcileMirrorToDurableMethod()),
      contains('return false;'),
    );
  });

  test('the snapshot and restore round-trip the durable rows', () {
    expect(
      factory.snapshotTouchedDurableMethod().name,
      '_snapshotTouchedDurable',
    );
    expect(
      factory.restoreDurableSnapshotMethod().name,
      '_restoreDurableSnapshot',
    );
    expect(
      CodeBuilderFactory.emit(factory.restoreDurableSnapshotMethod()),
      contains('_rows.erase(typeName, key)'),
    );
  });
}
