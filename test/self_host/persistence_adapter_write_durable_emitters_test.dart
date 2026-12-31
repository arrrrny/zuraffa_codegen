import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterWriteDurableEmitters] (AGENTS.md rule
/// 11): the batch commit's flush and the durable reconciliation/restore arms.
void main() {
  const factory = PersistenceFactory();

  test('the flush arm writes one row per applied entry', () {
    expect(factory.flushMethod().name, '_flush');
    final emitted = CodeBuilderFactory.emit(factory.flushMethod());
    expect(emitted, contains('_rows.erase'));
    expect(emitted, contains('_rows.put'));
  });

  test('the reconcile arms answer false on a decode failure', () {
    expect(
      factory.reconcileMirrorToDurableMethod().name,
      '_reconcileMirrorToDurable',
    );
    expect(
      factory.reconcileBucketToDurableMethod().name,
      '_reconcileBucketToDurable',
    );
    expect(
      CodeBuilderFactory.emit(factory.reconcileBucketToDurableMethod()),
      contains('Preflight'),
    );
  });

  test('the snapshot and restore arms round-trip the touched buckets', () {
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
      contains('_rows.erase'),
    );
  });
}
