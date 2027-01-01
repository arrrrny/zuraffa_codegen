import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterReconcileEmitters] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test('all reconciliation arms remain emitted', () {
    expect(
      factory.reconcileMirrorToDurableMethod().name,
      '_reconcileMirrorToDurable',
    );
    expect(
      factory.reconcileBucketToDurableMethod().name,
      '_reconcileBucketToDurable',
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
