part of 'persistence_adapter_emitters.dart';

extension PersistenceAdapterCasEmitters on PersistenceFactory {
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
  static const String _inMemoryCasBody =
      'final T? current;\n'
      'final String keyDigest;\n'
      'try {\n'
      '  keyDigest = zfaPrincipalKeyDigest(_descriptor, key);\n'
      '  current = zfaUntracked(() => _store.read<T>(_descriptor, key));\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.unsupported',\n"
      '    ),\n'
      '  );\n'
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
      '        message: '
      "'compareAndSet under \"\$key\" built a \${_descriptor.typeName} keyed elsewhere',\n"
      "        code: 'store.cas.key',\n"
      '      ),\n'
      '    );\n'
      '  }\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.invalid',\n"
      '    ),\n'
      '  );\n'
      '}\n'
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
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.failed',\n"
      '    ),\n'
      '  );\n'
      '}';

  /// The `compareAndSet` body of a mechanism-backed adapter: the whole
  /// read-check-write runs as one chained mutation, and the durable write is
  /// ordered before the publish so a refused write has nothing to restore.
  static const String _persistentCasBody =
      'try {\n'
      '  return await _serialized(key, () async {\n'
      '    final T? current;\n'
      '    final String keyDigest;\n'
      '    try {\n'
      '      keyDigest = zfaPrincipalKeyDigest(_descriptor, key);\n'
      '      current = zfaUntracked(() => _store.read<T>(_descriptor, key));\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<T?, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "          code: 'store.cas.unsupported',\n"
      '        ),\n'
      '      );\n'
      '    }\n'
      '    final T replacement;\n'
      '    try {\n'
      '      if (!predicate(current)) {\n'
      '        return Result<T?, AppFailure>.ok(null);\n'
      '      }\n'
      '      replacement = next(current);\n'
      '      if (keyDigest !=\n'
      '          zfaPrincipalKeyDigest(\n'
      '            _descriptor,\n'
      '            _descriptor.zfaPrincipalKeyOf(replacement),\n'
      '          )) {\n'
      '        return Result<T?, AppFailure>.err(\n'
      '          AppFailure.storage(\n'
      '            message: '
      "'compareAndSet under \"\$key\" built a \${_descriptor.typeName} keyed elsewhere',\n"
      "            code: 'store.cas.key',\n"
      '          ),\n'
      '        );\n'
      '      }\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<T?, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "          code: 'store.cas.invalid',\n"
      '        ),\n'
      '      );\n'
      '    }\n'
      '    try {\n'
      '      // Durable first: a refused write leaves the mirror untouched,\n'
      '      // so there is no pre-image to restore over a newer value.\n'
      '      await _persist(replacement);\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<T?, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "          code: 'store.cas.failed',\n"
      '        ),\n'
      '      );\n'
      '    }\n'
      '    _store.upsert<T>(_descriptor, replacement);\n'
      '    _notify();\n'
      '    return Result<T?, AppFailure>.ok(replacement);\n'
      '  });\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<T?, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: '
      "'compareAndSet failed: \${AppFailure.from(error, stackTrace).message}',\n"
      "      code: 'store.cas.failed',\n"
      '    ),\n'
      '  );\n'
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
