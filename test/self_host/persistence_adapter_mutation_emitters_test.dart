import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterMutationEmitters] (AGENTS.md rule 11):
/// the serialized write chain — the `upsert` / `patch` / `_persist` writes,
/// the per-key and bulk chains they ride, and the `delete` / `batch` / `flush`
/// arms — as `persistence_adapter_emitters.dart` no longer owns them.
void main() {
  const factory = PersistenceFactory();

  test('each mutation member names its kernel port method', () {
    expect(
      factory.upsertWriteMethod(PersistenceMechanism.sqlite).name,
      'upsert',
    );
    expect(
      factory
          .patchWriteMethod(PersistenceMechanism.sqlite, '8.0.0-dev.67')
          .name,
      'patch',
    );
    expect(factory.deleteMethod(PersistenceMechanism.sqlite).name, 'delete');
    expect(factory.batchMethod(PersistenceMechanism.sqlite).name, 'batch');
    expect(factory.flushMethod().name, '_flush');
    expect(factory.serializedMethod().name, '_serialized');
    expect(factory.serializedAllMethod().name, '_serializedAll');
    expect(
      factory.persistWriteMethod(PersistenceMechanism.sqlite).name,
      '_persist',
    );
  });

  test('the mechanism-backed members take the mechanism into account', () {
    final sqlite = factory.deleteMethod(PersistenceMechanism.sqlite);
    final inMemory = factory.deleteMethod(PersistenceMechanism.inMemory);
    expect(sqlite.body.toString(), isNot(inMemory.body.toString()));
  });

  test('the persistent upsert and patch ride the per-key chain, the '
      'in-memory arms do not', () {
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final upsert = factory.upsertWriteMethod(mechanism).body.toString();
      expect(upsert, contains('_serialized('), reason: mechanism.wireName);
      expect(
        upsert,
        contains('_descriptor.zfaPrincipalKeyOf(entity)'),
        reason: '${mechanism.wireName} must key the chain by the principal key',
      );

      final patch = factory
          .patchWriteMethod(mechanism, '8.0.0-dev.67')
          .body
          .toString();
      expect(patch, contains('_serialized(key'), reason: mechanism.wireName);
      expect(
        patch.indexOf('await _persist(next)'),
        lessThan(patch.indexOf('_store.patch<T>')),
        reason:
            '${mechanism.wireName} must commit the row before it publishes '
            'the patched entity',
      );
    }

    for (final mechanism in PersistenceMechanism.values) {
      if (mechanism != PersistenceMechanism.inMemory) continue;
      expect(
        factory.upsertWriteMethod(mechanism).body.toString(),
        isNot(contains('_serialized(')),
      );
      expect(
        factory.patchWriteMethod(mechanism, '8.0.0-dev.67').body.toString(),
        isNot(contains('_serialized(')),
      );
    }
  });

  test('the rows write preflights the store key before it writes the row', () {
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final body = factory.persistWriteMethod(mechanism).body.toString();
      expect(
        body,
        contains('zfaPrincipalKeyDigest(_descriptor, key);'),
        reason: mechanism.wireName,
      );
      expect(
        body.indexOf('zfaPrincipalKeyDigest(_descriptor, key);'),
        lessThan(body.indexOf('_rows.put(')),
        reason:
            '${mechanism.wireName} must refuse an unaddressable key before '
            'the row is written, or the row is unreadable forever',
      );
    }
  });

  test('the per-key chain keys, chains and releases its entry', () {
    final body = factory.serializedMethod().body.toString();
    expect(body, contains('_mutations[identity] ?? Future<void>.value()'));
    expect(body, contains('_barrier'));
    expect(body, contains('_mutations[identity] = tail;'));
    expect(body, contains('unawaited(_mutations.remove(identity));'));
  });

  test(
    'the bulk chain waits for every issued mutation and holds later ones',
    () {
      final body = factory.serializedAllMethod().body.toString();
      expect(body, contains('..._mutations.values'));
      expect(body, contains('_barrier = tail;'));
    },
  );

  test('the patch reconciles the row when the mirror published something '
      'else than the value it persisted', () {
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final patch = factory
          .patchWriteMethod(mechanism, '8.0.0-dev.67')
          .body
          .toString();
      expect(
        patch,
        contains('if (published != next) {'),
        reason:
            '${mechanism.wireName} must reconcile when a bulk mutation moved '
            'the mirror under its durable write',
      );
      expect(
        patch.indexOf('await _persist(published);'),
        greaterThan(patch.indexOf('if (published != next) {')),
        reason:
            '${mechanism.wireName} must make the row agree with what the '
            'store published, never leave [next] on disk',
      );
    }
  });

  test(
    'the patch rebuilds the bucket from durable when the post-republish '
    'persist fails (issue #2219)',
    () {
      for (final mechanism in [
        PersistenceMechanism.sqlite,
        PersistenceMechanism.fileWal,
      ]) {
        final patch = factory
            .patchWriteMethod(mechanism, '8.0.0-dev.67')
            .body
            .toString();
        // The re-persist that makes the row agree with the published value is
        // guarded: when it throws the bucket is rebuilt from the durable rows
        // so RAM cannot stay ahead of disk, and the patch answers the failure
        // it saw instead of leaving the divergence silent.
        expect(
          patch,
          contains('if (published != next) {'),
          reason: mechanism.wireName,
        );
        expect(
          patch.indexOf('_reconcileBucketToDurable(_descriptor.typeName)'),
          greaterThan(patch.indexOf('if (published != next) {')),
          reason:
              '${mechanism.wireName} must reconcile the bucket on the '
              'post-republish persist failure, never leave RAM/disk diverged',
        );
        expect(
          patch,
          contains("code: 'store.patch.failed'"),
          reason: '${mechanism.wireName} must answer the patch failure',
        );
      }
    },
  );
}
