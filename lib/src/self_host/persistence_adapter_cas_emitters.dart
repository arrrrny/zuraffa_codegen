part of 'persistence_adapter_emitters.dart';

extension PersistenceAdapterCasEmitters on PersistenceFactoryTarget {
  /// The `compareAndSet` arm of [emitAdapter] — the kernel's atomic
  /// conditional write (`ZfaStoreAdapter.compareAndSet`, zuraffa_core#374).
  ///
  /// The in-memory adapter runs the read, the predicate, the builder and the
  /// write with no suspension point between them, so no other task on this
  /// isolate can slip between the value the predicate accepted and the write
  /// of the replacement.
  ///
  /// A mechanism-backed adapter runs the same section inside the per-key
  /// mutation chain ([serializedMethod]), so no other mutation of the key can
  /// interleave, and mirrors the replacement durably BEFORE publishing it: a
  /// refused durable write leaves the mirror untouched, so there is no
  /// pre-image to restore over a newer value (the same rule `patch` follows).
  ///
  /// A replacement keyed elsewhere is refused before any write, the kernel's
  /// own `store.cas.key` contract: the row is addressed by the digest of
  /// [key], and a builder that moved the principal key would otherwise insert
  /// a second row instead of replacing this one.
  Method compareAndSetMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'compareAndSet'
      ..returns = refer('Future<Result<T?, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Compares and swaps one entity: [predicate] sees the row stored '
        'under [key] and [next] builds its replacement, with no suspension '
        'point between the read, the check and the write.\n'
        '///\n'
        '/// Answers the stored replacement when the swap happened, `null` '
        'when [predicate] refused, and the typed failure when the key cannot '
        'be addressed or a callback throws.',
      )
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'predicate'
            ..type = refer('bool Function(T? current)'),
        ),
        Parameter(
          (p) => p
            ..name = 'next'
            ..type = refer('T Function(T? current)'),
        ),
      ])
      ..body = mechanism == PersistenceMechanism.inMemory
          ? EmissionPatterns.casInMemoryBody()
          : EmissionPatterns.casPersistentBody(),
  );

  /// The reconciliation a mechanism-backed `patch` runs when the store did
  /// not publish the row the durable write committed.
  ///
  /// The mirror is the authority: the row written for [written] is dropped,
  /// and the entity the mirror holds under [key] (when there is one) is
  /// written back. Best effort by design — the caller answers the failure it
  /// already saw.
  Method reconcileMethod() => Method(
    (m) => m
      ..name = '_reconcilePatch'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'written'
            ..type = refer('T'),
        ),
      ])
      ..docs.add(
        '/// Makes the durable row agree with the mirror after a patch whose\n'
        '/// publication did not match the row it wrote.\n',
      )
      ..body = Code(
        'try {\n'
        '  await _rows.erase(\n'
        '    _descriptor.typeName,\n'
        '    zfaPrincipalKeyDigest(\n'
        '      _descriptor,\n'
        '      _descriptor.zfaPrincipalKeyOf(written),\n'
        '    ),\n'
        '  );\n'
        '  final T? mirror = _store.read<T>(_descriptor, key);\n'
        '  if (mirror != null) await _persist(mirror);\n'
        '} on Object catch (_) {\n'
        '  // Best effort: the caller answers the patch failure it saw.\n'
        '}',
      ),
  );
}
