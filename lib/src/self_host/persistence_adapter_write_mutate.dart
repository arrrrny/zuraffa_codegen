part of 'persistence_adapter_mutation_emitters.dart';

extension PersistenceAdapterWriteMutateEmitters on PersistenceFactory {
  /// The real write path (issue #192): the entity is serialized through the
  /// descriptor's wire codec and handed to the mechanism's rows driver, so an
  /// `upsert` that reported success survives the process.
  ///
  /// The key is preflighted through the store's own canonicalization
  /// (`zfaPrincipalKeyDigest`) before it is handed to the driver: the store
  /// buckets a row by that digest and refuses a kind with no canonical form,
  /// so a row written first would survive the refusal, unreadable forever.
  Method persistWriteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = '_persist'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'entity'
            ..type = refer('T'),
        ),
      )
      ..docs.add('/// Persists [entity] through the mechanism\'s rows driver.')
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'final key = _descriptor.zfaPrincipalKeyOf(entity);\n'
              '// The store buckets by this digest and refuses a key kind it has\n'
              '// no canonical form for, so refuse it before the row is written:\n'
              '// a persisted row under such a key can never be read back.\n'
              'zfaPrincipalKeyDigest(_descriptor, key);\n'
              'await _rows.put(\n'
              '  _descriptor.typeName,\n'
              '  key,\n'
              '  _descriptor.toWire(entity),\n'
              ');',
        PersistenceMechanism.inMemory => 'await Future<void>.value();',
      }),
  );

  /// The `delete` arm of [emitAdapter].
  ///
  /// The in-memory arm notifies *after* the removal and wraps it, like the
  /// mechanism-backed arm below (review #193): a watcher woken before the
  /// removal re-reads the pre-delete state and emits the entity that is about
  /// to disappear, and an unwrapped `_store.delete` escape is an unhandled
  /// throw out of a method declared `Future<Result<bool, AppFailure>>`.
  Method deleteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'delete'
      ..returns = refer('Future<Result<bool, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
      )
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.inMemory =>
          'try {\n'
              '  final removed = _store.delete<T>(_descriptor, key);\n'
              '  _notify();\n'
              '  return Result<bool, AppFailure>.ok(removed);\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<bool, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'delete failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.delete.failed\',\n'
              '    ),\n'
              '  );\n'
              '}',
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'try {\n'
              '  return await _serialized(key, () async {\n'
              '    await _rows.erase(_descriptor.typeName, key);\n'
              '    final removed = _store.delete<T>(_descriptor, key);\n'
              '    _notify();\n'
              '    return Result<bool, AppFailure>.ok(removed);\n'
              '  });\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<bool, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'delete failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.delete.failed\',\n'
              '    ),\n'
              '  );\n'
              '}',
      }),
  );
}
