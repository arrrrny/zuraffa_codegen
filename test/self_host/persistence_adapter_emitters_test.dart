import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterEmitters] (AGENTS.md rule 11): the
/// adapter class and its core members are asserted directly.
void main() {
  const factory = PersistenceFactory();

  test('adapterClass names one adapter per mechanism', () {
    expect(
      factory.adapterClass(PersistenceMechanism.inMemory),
      'InMemoryStoreDataSource',
    );
    expect(
      factory.adapterClass(PersistenceMechanism.sqlite),
      'SqliteStoreDataSource',
    );
    expect(
      factory.adapterClass(PersistenceMechanism.fileWal),
      'FileWalStoreDataSource',
    );
  });

  test('emitAdapter emits the mechanism adapter over the store port', () {
    for (final mechanism in PersistenceMechanism.values) {
      final source = factory.emitAdapter('9.9.9', mechanism);
      expect(
        source,
        contains('final class ${factory.adapterClass(mechanism)}'),
      );
      if (mechanism == PersistenceMechanism.inMemory) {
        expect(source, contains('ZfaStoreAdapter<T>'));
      } else {
        // Issue #1197: the durable body is emitted once in the shared base,
        // and a mechanism file is a thin wrapper naming the backend.
        expect(
          source,
          contains('extends PersistentStoreDataSource<T>'),
          reason: mechanism.name,
        );
        expect(
          source,
          isNot(contains('persistent_rows.dart')),
          reason:
              '${mechanism.name}: a super formal carries no type, so the '
              'wrapper must not import the rows type it never names (#1281)',
        );
        expect(
          source,
          contains('persistent_store_adapter.dart'),
          reason: mechanism.name,
        );
        expect(
          source,
          isNot(contains('_serialized(')),
          reason: '${mechanism.name} must not carry its own durable body',
        );
      }
    }
  });

  test('every durable mechanism emits the same adapter body', () {
    String body(PersistenceMechanism mechanism) => factory
        .emitAdapter('9.9.9', mechanism)
        .replaceAll(factory.adapterClass(mechanism), '<Adapter>')
        // The shared hide list names both durable wrapper classes (preserving
        // the CommonView hide of the kernel's exports); normalize the other
        // mechanism's name so the comparison stays a body comparison.
        .replaceAll('SqliteStoreDataSource', '<Adapter>')
        .replaceAll('FileWalStoreDataSource', '<Adapter>');

    expect(
      body(PersistenceMechanism.sqlite),
      body(PersistenceMechanism.fileWal),
      reason:
          'the shared durable base is emitted from one representative '
          'mechanism; a mechanism-specific emitter branch would silently '
          'leave one wrapper inheriting the other mechanism body',
    );
  });

  test('the durable wrapper forwards with super parameters (issue #1281)', () {
    for (final mechanism in [
      PersistenceMechanism.sqlite,
      PersistenceMechanism.fileWal,
    ]) {
      final source = factory.emitAdapter('9.9.9', mechanism);
      expect(
        source,
        contains('super.store'),
        reason:
            '${mechanism.name}: the store is a positional super formal, not a '
            'typed ordinary parameter',
      );
      expect(
        source,
        contains('super.descriptor'),
        reason:
            '${mechanism.name}: the descriptor is a positional super formal',
      );
      expect(
        source,
        contains('required super.rows'),
        reason: '${mechanism.name}: rows is a required named super formal',
      );
      expect(
        source,
        contains('super.disposeTimeout = const Duration(seconds: 30)'),
        reason:
            '${mechanism.name}: disposeTimeout is an optional super formal '
            'keeping the existing default',
      );
      expect(
        source,
        isNot(contains('ZfaStore super.store')),
        reason:
            '${mechanism.name}: a super formal cannot carry a type annotation',
      );
      expect(
        source,
        isNot(contains('super(store')),
        reason:
            '${mechanism.name}: the explicit forwarding initializer is '
            'redundant once every parameter is a super formal',
      );
    }
  });

  test('the shared root delegates through untyped super formals (no '
      'type_init_formals) (#1916)', () {
    // #1916: the root+part split must forward through super formals WITHOUT a
    // type annotation. A type on a super formal is redundant (the type comes
    // from the superclass constructor) and fires the consumer's
    // type_init_formals lint, which red the emitted zuara facade.
    final files = factory.emitPersistentAdapterFiles('9.9.9');
    final root = files['lib/src/persistence/persistent_store_adapter.dart']!;
    expect(root, contains('super.store'));
    expect(root, contains('super.descriptor'));
    expect(root, contains('required super.rows'));
    expect(
      root,
      contains('super.disposeTimeout = const Duration(seconds: 30)'),
    );
    expect(root, isNot(contains('ZfaStore super.store')));
    expect(root, isNot(contains('ZorphyEntityDescriptor<T> super.descriptor')));
    expect(root, isNot(contains('PersistentStoreRows super.rows')));
    expect(root, isNot(contains('Duration super.disposeTimeout')));
  });

  test('the durable implementation is emitted once, in the shared root+part', () {
    // Split emission (zuraffa_codegen#2598): the public surface on the single
    // root class, the private helpers in the store_internals.dart part mixin —
    // one shared adapter library, not per-backend copies.
    final files = factory.emitPersistentAdapterFiles('9.9.9');
    final root = files['lib/src/persistence/persistent_store_adapter.dart']!;
    final part =
        files['lib/src/persistence/persistent_store_adapter/store_internals.dart']!;
    expect(
      root,
      contains('T extends ZorphyEntityBase<Object?>'),
      reason: 'the adapter bound must be explicit, never raw (#1225)',
    );
    expect(root, isNot(contains('ZorphyEntityBase>')));
    expect(root, contains('abstract base class PersistentStoreDataSource'));
    expect(root, isNot(contains('_PersistentStoreDataSourceBase')));
    expect(root, contains('implements ZfaStoreAdapter<T>'));
    expect(root, contains('Future<void> dispose() async {'));
    expect(root, contains('persistent_rows.dart'));
    expect(
      root,
      contains('extends _PersistentStoreState<T>'),
      reason: 'the root extends the part state base (#2598)',
    );
    expect(root, isNot(contains('with _PersistentStoreQuerySync')));
    expect(part, contains('abstract class _PersistentStoreState'));
    expect(part, isNot(contains('mixin _PersistentStoreQuerySync')));
    expect(
      part,
      contains('Future<R> _serialized<R>('),
      reason: 'the private serialization helper moved to the part base',
    );
  });

  test('adapterMethods carries every member, persistence members included', () {
    List<String> names(PersistenceMechanism mechanism) => factory
        .adapterMethods(mechanism, '8.0.0-dev.67')
        .map((method) => method.name ?? '<unnamed>')
        .toList();

    expect(names(PersistenceMechanism.inMemory), [
      'descriptor',
      'read',
      'readAll',
      'decode',
      '_decodeStrict',
      '_decodePooled',
      'upsert',
      'patch',
      'compareAndSet',
      'delete',
      'batch',
      'query',
      '_snapshot',
      'watch',
      'watchQuery',
      'dispose',
      '_notify',
      'load',
    ]);
    // The durable root is a single class extending the
    // store_internals.dart state base (zuraffa_codegen#2598); its members are
    // asserted in the split-contract test, not via adapterMethods (which is
    // the in-memory single-class list).
    final durable = factory.emitPersistentAdapterFiles('9.9.9');
    expect(
      durable['lib/src/persistence/persistent_store_adapter.dart']!,
      contains('extends _PersistentStoreState<T>'),
      reason: 'the durable root extends the state base',
    );
  });

  test('the core members name their kernel port methods', () {
    expect(factory.descriptorGetter('8.0.0-dev.67').name, 'descriptor');
    expect(factory.readMethod().name, 'read');
    expect(factory.readAllMethod().name, 'readAll');
    expect(factory.disposeMethod(PersistenceMechanism.fileWal).name, 'dispose');
    expect(factory.notifyMethod().name, '_notify');
    expect(factory.upsertMethod(PersistenceMechanism.sqlite).name, 'upsert');
    expect(
      factory.patchMethod(PersistenceMechanism.sqlite, '8.0.0-dev.67').name,
      'patch',
    );
    expect(
      factory.compareAndSetMethod(PersistenceMechanism.sqlite).name,
      'compareAndSet',
    );
  });
  test(
    'dispose drains the chain through a configurable timeout (issue #1197)',
    () {
      final source = factory
          .disposeMethod(PersistenceMechanism.fileWal)
          .body
          .toString();
      expect(
        source,
        contains('.timeout(_disposeTimeout)'),
        reason: 'the mutation drain timeout must be configurable',
      );
      expect(
        source,
        contains('on TimeoutException'),
        reason: 'an undrained chain must be reported, never silently dropped',
      );
      expect(source, contains('throw TimeoutException('));
      expect(
        RegExp(r'const Duration\(seconds: 1\)').allMatches(source).length,
        1,
        reason:
            'only the watch-controller close stays bounded at 1s (a paused '
            'subscription defers its done event); the mutation drain no longer '
            'truncates at 1s',
      );
    },
  );

  test('every mechanism marks disposal started before its first await', () {
    for (final mechanism in PersistenceMechanism.values) {
      final body = factory.disposeMethod(mechanism).body.toString();
      expect(
        body,
        startsWith('_disposed = true;'),
        reason:
            '$mechanism: a query stream obtained but not yet listened must '
            'not attach during disposal and survive it',
      );
    }
  });

  test('the emitted dispose documents its timeout (issue #1197)', () {
    final durableDocs = factory
        .disposeMethod(PersistenceMechanism.fileWal)
        .docs
        .join('\n');
    expect(
      durableDocs,
      contains('disposeTimeout'),
      reason: 'a caller must learn the drain bound is configurable',
    );
    expect(
      durableDocs,
      contains('TimeoutException'),
      reason: 'a shutdown path must know dispose can throw',
    );
    final inMemoryDocs = factory
        .disposeMethod(PersistenceMechanism.inMemory)
        .docs
        .join('\n');
    expect(
      inMemoryDocs,
      isNot(contains('TimeoutException')),
      reason: 'an in-memory adapter has no mutation chain to drain',
    );
  });

  test('the split contract: single-class root + store_internals.dart part, '
      'wired, public API on the root, helpers in the part, in-memory single '
      '(#2598)', () {
    final files = factory.emitPersistentAdapterFiles('9.9.9');
    const root = 'lib/src/persistence/persistent_store_adapter.dart';
    const part =
        'lib/src/persistence/persistent_store_adapter/store_internals.dart';
    final rootSrc = files[root]!;
    final partSrc = files[part]!;
    expect(rootSrc.split('\n').length, lessThanOrEqualTo(600));
    expect(partSrc.split('\n').length, lessThanOrEqualTo(600));
    // root: a single abstract base class (no base+facade split) that
    // extends the part's private state base; the public surface is here, and
    // the flush-failure reconcile+notify is in the emitted batch body.
    expect(
      rootSrc,
      contains("part 'persistent_store_adapter/store_internals.dart'"),
    );
    expect(rootSrc, contains('abstract base class PersistentStoreDataSource'));
    expect(rootSrc, isNot(contains('_PersistentStoreDataSourceBase')));
    expect(rootSrc, contains('extends _PersistentStoreState<T>'));
    expect(rootSrc, isNot(contains('with _PersistentStoreQuerySync')));
    expect(rootSrc, contains('implements ZfaStoreAdapter<T>'));
    expect(rootSrc, contains('ZfaQuery<T> query'));
    expect(rootSrc, contains('Future<Result<T?, AppFailure>> read('));
    // #2279: the emitted batch body snapshots the touched buckets before the
    // per-row flush, restores them on failure, and reconciles EVERY touched
    // bucket — not just the adapter's own type — so a failed multi-entity
    // batch leaves mirror and durable at pre-batch state.
    expect(rootSrc, contains('_snapshotTouchedDurable(value)'));
    expect(rootSrc, contains('_restoreDurableSnapshot(snapshot)'));
    expect(rootSrc, contains('_reconcileMirrorToDurable(touchedTypeNames)'));
    // #1912/#2713: re-pinned — the batch body binds the restore result and
    // gates the reconcile (and notify) on it, so a failed reconcile OR restore
    // never publishes the unreconciled mirror as committed. The emitter
    // formatter wraps the condition across lines, so assert the bound result
    // and the gate, and the absence of the ungated immediate form, rather than
    // one exact line (the precise single-line form is pinned in
    // persistence_adapter_write_batch_test.dart on the raw emitter body).
    expect(
      rootSrc,
      contains('final restored = await _restoreDurableSnapshot(snapshot)'),
    );
    expect(rootSrc, contains('restored &&'));
    expect(
      rootSrc,
      isNot(contains('if (await _reconcileMirrorToDurable(touchedTypeNames))')),
      reason: '#2713: the reconcile must not run ungated after a flush throw',
    );
    expect(rootSrc, contains('_notify();'));
    // the reconcile is a per-type loop over the touched buckets, in the part
    // with the snapshot/undo helpers; not a mixin over the root.
    expect(partSrc, contains('part of'));
    expect(partSrc, contains('abstract class _PersistentStoreState'));
    expect(partSrc, isNot(contains('mixin _PersistentStoreQuerySync')));
    expect(partSrc, contains('_serialized'));
    expect(partSrc, contains('_reconcilePatch'));
    expect(partSrc, contains('_reconcileMirrorToDurable'));
    expect(partSrc, contains('_reconcileBucketToDurable'));
    expect(partSrc, contains('_snapshotTouchedDurable'));
    expect(partSrc, contains('_restoreDurableSnapshot'));
    expect(partSrc, contains('_persist'));
    // the in-memory adapter is not split: a single file that still exposes query.
    final inMemory = factory.emitAdapter(
      '9.9.9',
      PersistenceMechanism.inMemory,
    );
    expect(inMemory, isNot(contains('part of')));
    expect(inMemory, contains('ZfaQuery<T> query({ZorphyFilter<T>? where})'));
  });

  test('the zorphy_annotation import seam keeps a durable adapter on a '
      'dev.68+ kernel (builtin.or_0 survivor, #2361)', () {
    // The mutant flips the seam's `||` to `&&`, which answers false for a
    // durable adapter on a re-exporting kernel. The allocator dedups that
    // import away in the emitted bytes, so the bytes are identical under the
    // mutant and the seam is what kills it (rule 14: the predicate seam,
    // asserted directly).
    expect(
      zorphyAnnotationImportNeeded(
        persistent: true,
        coreVersion: '8.0.0-dev.70',
      ),
      isTrue,
      reason:
          'durable on dev.68+: the wrapper imports no zuraffa_core, so the '
          'annotation import is required',
    );
    // Negative control: in-memory on the same kernel imports the umbrella and
    // must not carry the redundant annotation import.
    expect(
      zorphyAnnotationImportNeeded(
        persistent: false,
        coreVersion: '8.0.0-dev.70',
      ),
      isFalse,
    );
    // pre-dev.68 durable still needs it through the kernel predicate.
    expect(
      zorphyAnnotationImportNeeded(
        persistent: true,
        coreVersion: '8.0.0-dev.67',
      ),
      isTrue,
    );
  });

  test(
    'the seam drives the real emission: pre-dev.68 durable carries the '
    'annotation import, dev.68+ durable is deduped to the umbrella (#2361)',
    () {
      // The bytes pin what the seam actually produces, so the seam is not a
      // stand-in for the emission: pre-dev.68 the annotation import is
      // load-bearing, and dev.68+ is deduped to the umbrella (identical under
      // the mutant — documented, not asserted as the discriminator).
      const pre = '8.0.0-dev.67';
      final preDurable = factory.emitAdapter(pre, PersistenceMechanism.sqlite);
      expect(
        preDurable,
        contains('package:zorphy_annotation/zorphy_annotation.dart'),
      );
      expect(
        preDurable,
        isNot(contains('package:zuraffa_core/zuraffa_core.dart')),
      );

      const post = '8.0.0-dev.70';
      final postDurable = factory.emitAdapter(
        post,
        PersistenceMechanism.sqlite,
      );
      expect(postDurable, contains('package:zuraffa_core/zuraffa_core.dart'));
      expect(
        postDurable,
        isNot(contains('package:zorphy_annotation/zorphy_annotation.dart')),
        reason:
            'the allocator dedups the redundant annotation import to the '
            'umbrella on dev.68+; that is why the seam test above carries the '
            'discriminator and not this byte assertion',
      );
    },
  );

  test('row-seam keys the canonical principal-key text, not the re-keyed digest (#2714)', () {
    // The core persists every row under the principal key and buckets by the
    // canonical text; the re-keyed digest is the in-memory identity form
    // (_serialized barrier) and the #2219 reconcile-mirror membership set —
    // never the row-storage key. Emitting the adapter must mirror that: no
    // _rows.put/erase may take the digest as its key, and the canonical
    // principal-key text must appear where the core writes
    // (zuraffa_core 8.0.0-dev.75 store_internals.dart: _persist L204,
    // _flush L211/216, _reconcilePatch L118; root delete erase L275).
    final files = factory.emitPersistentAdapterFiles('9.9.9');
    const part =
        'lib/src/persistence/persistent_store_adapter/store_internals.dart';
    const root = 'lib/src/persistence/persistent_store_adapter.dart';
    final p = _squash(files[part]!);
    final r = _squash(files[root]!);

    // Bans: the digest-as-row-key forms (present pre-fix, absent after).
    expect(
      p,
      isNot(contains('await_rows.put(_descriptor.typeName,keyDigest,')),
    );
    expect(
      p,
      isNot(contains('await_rows.erase(entry.typeName,zfaPrincipalKeyDigest')),
    );
    expect(
      p,
      isNot(contains('await_rows.put(entry.typeName,zfaPrincipalKeyDigest')),
    );
    expect(
      p,
      isNot(contains('await_rows.erase(typeName,zfaPrincipalKeyDigest')),
    );
    expect(p, isNot(contains('await_rows.put(typeName,zfaPrincipalKeyDigest')));
    expect(
      p,
      isNot(
        contains('await_rows.erase(_descriptor.typeName,zfaPrincipalKeyDigest'),
      ),
    );
    expect(
      r,
      isNot(
        contains(
          'finalkeyDigest=zfaPrincipalKeyDigest(_descriptor,key);'
          'await_rows.erase(_descriptor.typeName,keyDigest)',
        ),
      ),
    );

    // Positives: the canonical principal-key text the core stores under
    // (absent pre-fix, present after) — never the re-keyed digest. Substrings
    // stop at the key expression so code_builder's trailing commas in the
    // formatted multi-line calls don't affect the match.
    expect(
      p,
      contains(
        'finalstorageKey=zfaCanonicalKeyText(zfaEncodePrincipalKey(_descriptor,key)',
      ),
    );
    expect(p, contains('await_rows.put(_descriptor.typeName,storageKey,'));
    expect(
      p,
      contains(
        'await_rows.erase(entry.typeName,zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor,entry.key)',
      ),
    );
    expect(
      p,
      contains(
        'await_rows.put(entry.typeName,zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor,entry.key)',
      ),
    );
    expect(
      p,
      contains(
        'await_rows.erase(typeName,zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor,key)',
      ),
    );
    expect(
      p,
      contains(
        'zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor,keyed.key)',
      ),
    );
    expect(
      p,
      contains(
        'await_rows.erase(_descriptor.typeName,zfaCanonicalKeyText(zfaEncodePrincipalKey(_descriptor,_descriptor.zfaPrincipalKeyOf(written)',
      ),
    );
    expect(
      RegExp(r'await_rows\.erase\(_descriptor\.typeName,storageKey[,)]\)?')
          .hasMatch(r),
      isTrue,
    );

    // Negative controls: the legitimate digests stay (_serialized barrier +
    // the #2219 reconcile-mirror membership) — out of scope, not removed.
    expect(p, contains('identity=zfaPrincipalKeyDigest(_descriptor,key)'));
    expect(
      p,
      contains(
        'zfaPrincipalKeyDigest(descriptor,descriptor.zfaPrincipalKeyOf(value)',
      ),
    );
  });
}

String _squash(String src) => src.replaceAll(RegExp(r'\s+'), '');
