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
      ..body = Code(
        mechanism == PersistenceMechanism.inMemory
            ? _inMemoryCasBody
            : _persistentCasBody,
      ),
  );

  /// The `compareAndSet` body of the in-memory adapter: one synchronous
  /// section, and a pre-image restore that cannot race because nothing can
  /// interleave with it.
  static String get _inMemoryCasBody =>
      _casPrecondition(0) + _casWriteInMemory(0);

  /// The `compareAndSet` body of a mechanism-backed adapter: the whole
  /// read-check-write runs as one chained mutation, and the durable write is
  /// ordered before the publish so a refused write has nothing to restore.
  static String get _persistentCasBody =>
      _casPersistentOpen +
      _casPrecondition(4) +
      _casWritePersistent(4) +
      _casPersistentClose;

  /// Indents every line of [text] by [n] spaces. The two mechanisms run the
  /// same emitted sections, one nesting level deeper inside the mutation
  /// chain, so each section is written once and offset per mechanism.
  static String _indent(String text, int n) {
    if (n == 0) return text;
    final pad = ' ' * n;
    return text
        .split('\n')
        .map((line) => line.isEmpty ? line : '$pad$line')
        .join('\n');
  }

  /// The emitted `compareAndSet` failure return for [code] at indent 0: the
  /// wrapped `compareAndSet failed: …` message and the typed reason code.
  /// Both mechanisms run this same block for their refused write; the caller
  /// offsets it into place with [_indent].
  static String _casFailureBase(String code) =>
      'return Result<T?, AppFailure>.err(\n'
      '  AppFailure.storage(\n'
      "    message: 'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "    code: '$code',\n"
      '  ),\n'
      ');';

  /// The shared CAS precondition both mechanisms run, at indent 0: the key
  /// digest, the read, the predicate/build and the principal-key refusal,
  /// with the unsupported and invalid failures. The in-memory and
  /// mechanism-backed adapters run this identical section — only the wrapper
  /// around it and the write that follows differ.
  static String _casPreconditionBase() =>
      'final T? current;\n'
      'final String keyDigest;\n'
      'try {\n'
      '  keyDigest = zfaPrincipalKeyDigest(_descriptor, key);\n'
      '  current = zfaUntracked(() => _store.read<T>(_descriptor, key));\n'
      '} on Object catch (error, stackTrace) {\n'
      "${_indent(_casFailureBase('store.cas.unsupported'), 2)}\n"
      '}\n'
      'final T replacement;\n'
      'try {\n'
      '  if (!predicate(current)) {\n'
      '    return Result<T?, AppFailure>.ok(null);\n'
      '  }\n'
      '  replacement = next(current);\n'
      '  if (keyDigest !=\n'
      '      zfaPrincipalKeyDigest(\n'
      '        _descriptor,\n'
      '        _descriptor.zfaPrincipalKeyOf(replacement),\n'
      '      )) {\n'
      '    return Result<T?, AppFailure>.err(\n'
      '      AppFailure.storage(\n'
      "        message: 'compareAndSet under \"\$key\" built a \${_descriptor.typeName} keyed elsewhere',\n"
      "        code: 'store.cas.key',\n"
      '      ),\n'
      '    );\n'
      '  }\n'
      '} on Object catch (error, stackTrace) {\n'
      "${_indent(_casFailureBase('store.cas.invalid'), 2)}\n"
      '}\n';

  /// The shared precondition at [indent].
  static String _casPrecondition(int indent) =>
      _indent(_casPreconditionBase(), indent);

  /// The in-memory write section at [indent]: the in-memory upsert and the
  /// pre-image restore a refused write cannot race.
  static String _casWriteInMemory(int indent) =>
      _indent(_casWriteInMemoryBase(), indent);

  /// The in-memory write body at indent 0.
  static String _casWriteInMemoryBase() =>
      'try {\n'
      '  _store.upsert<T>(_descriptor, replacement);\n'
      '  _notify();\n'
      '  return Result<T?, AppFailure>.ok(replacement);\n'
      '} on Object catch (error, stackTrace) {\n'
      '  // Restore the pre-image: RAM must never hold a change the write\n'
      '  // refused. Nothing can interleave here, so the pre-image is exact.\n'
      '  if (current == null) {\n'
      '    _store.delete<T>(_descriptor, key);\n'
      '  } else {\n'
      '    _store.upsert<T>(_descriptor, current);\n'
      '  }\n'
      "${_indent(_casFailureBase('store.cas.failed'), 2)}\n"
      '}';

  /// The mechanism-backed write section at [indent]: the durable write before
  /// the publish, with nothing to restore.
  static String _casWritePersistent(int indent) =>
      _indent(_casWritePersistentBase(), indent);

  /// The mechanism-backed write body at indent 0.
  static String _casWritePersistentBase() =>
      'try {\n'
      '  // Durable first: a refused write leaves the mirror untouched,\n'
      '  // so there is no pre-image to restore over a newer value.\n'
      '  await _persist(replacement);\n'
      '} on Object catch (error, stackTrace) {\n'
      "${_indent(_casFailureBase('store.cas.failed'), 2)}\n"
      '}\n'
      '_store.upsert<T>(_descriptor, replacement);\n'
      '_notify();\n'
      'return Result<T?, AppFailure>.ok(replacement);\n';

  /// The mechanism-backed wrapper opening: the whole body runs as one chained
  /// mutation so no other mutation of the key can interleave.
  static const String _casPersistentOpen =
      'try {\n'
      '  return await _serialized(key, () async {\n';

  /// The mechanism-backed wrapper closing: the mutation chain closes, and a
  /// throw out of it answers the typed failure.
  static String get _casPersistentClose =>
      '  });\n'
      '} on Object catch (error, stackTrace) {\n'
      "${_indent(_casFailureBase('store.cas.failed'), 2)}\n"
      '}';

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
