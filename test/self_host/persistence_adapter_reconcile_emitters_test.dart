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
    final mirrorBody = factory.reconcileMirrorToDurableMethod().body.toString();
    expect(
      mirrorBody,
      contains('if (!await _reconcileBucketToDurable(typeName)) {'),
      reason: 'single-statement if bodies must be braced (#2668)',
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

  test('bucket reconciliation compares principal keys by canonical digest, not '
      'raw identity (issue #2219)', () {
    final body = factory.reconcileBucketToDurableMethod().body.toString();
    // The durable key set is keyed by the canonical digest so a composite
    // Map key (which compares by identity) still matches its re-read twin.
    expect(body, contains('final durableKeys = <String>{};'));
    expect(
      body,
      contains(
        'durableKeys.add(zfaPrincipalKeyDigest(descriptor, '
        'descriptor.zfaPrincipalKeyOf(value)));',
      ),
      reason: 'durable rows must be indexed by their key digest',
    );
    // Mirror keys are digested before any mutation, so an unaddressable key
    // aborts the bucket before the deletion loop and the stale membership
    // test is a digest lookup, not a raw `contains`.
    expect(
      body,
      contains('staleKeys[zfaPrincipalKeyDigest(descriptor, key)] = key;'),
    );
    expect(body, contains('if (!durableKeys.contains(entry.key)) {'));
    expect(
      body,
      isNot(contains('final durableKeys = <Object>{};')),
      reason: 'the raw-identity key set must be gone',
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

  test('the restore emitter matches by digest and stores rows under the canonical key text (#2714)', () {
    final emitted = CodeBuilderFactory.emit(
      factory.restoreDurableSnapshotMethod(),
    );
    // Membership by the canonical digest (a composite Map key compares by
    // identity, so the snapshot is matched by digest, not raw key) ...
    expect(emitted, contains('final snapshotDigests = <String>{};'));
    expect(
      emitted,
      contains(
        'snapshotDigests.contains(zfaPrincipalKeyDigest(descriptor, key))',
      ),
    );
    // ... while rows are stored/erased under the canonical principal-key
    // text, never the re-keyed digest (issue #2714).
    expect(
      emitted,
      contains('zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor, key))'),
    );
    expect(
      emitted,
      contains(
        'zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor, keyed.key))',
      ),
    );
    expect(emitted, contains('currentKeys'));
    expect(
      emitted,
      isNot(
        contains(
          '_rows.erase(typeName, zfaPrincipalKeyDigest(descriptor, key))',
        ),
      ),
    );
  });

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

  test(
    'the restore emitter reports success so the caller can gate the reconcile '
    '(#2713)',
    () {
      final emitted = CodeBuilderFactory.emit(
        factory.restoreDurableSnapshotMethod(),
      );
      // #2713: the restore must report whether it fully succeeded so the batch
      // can gate the reconcile on it; a void restore cannot.
      expect(emitted, contains('Future<bool>'));
      expect(emitted, contains('return true;'));
      expect(emitted, contains('return false;'));
    },
  );
}
