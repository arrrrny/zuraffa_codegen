part of 'persistence_adapter_stream_emitters.dart';

extension PersistenceAdapterLoadEmitters on PersistenceFactoryTarget {
  /// The real hydration path (issue #192): the rows the mechanism's driver
  /// persisted, decoded through the strict boundary by [decodeAllMethod],
  /// then written into the in-memory mirror so [query] / [watch] read the same
  /// truth the durable side holds.
  ///
  /// Without the mirror write the two read surfaces disagreed: `[query().all()]`
  /// reads the store through `ZfaStore.readAll`, which `load()` never filled,
  /// so a cold-started adapter answered `Ok([p1, p2])` from `load()` and `[]`
  /// from `query()` for the same two rows (review #193). The durable rows are
  /// the authority after a load: the mirror is replaced, not merged.
  Method loadMethod(
    PersistenceMechanism mechanism, {
    bool coreTarget = false,
  }) => Method(
    (m) => m
      ..name = 'load'
      ..annotations.addAll(
        coreTarget ? [refer('override')] : const <Reference>[],
      )
      ..returns = refer('Future<Result<List<T>, AppFailure>>', zuraffaCoreUrl)
      ..modifier = MethodModifier.async
      ..docs.add(switch (mechanism) {
        PersistenceMechanism.inMemory =>
          '/// Answers [readAll] for the in-memory mechanism: no backing driver '
              'persists rows, so there is nothing to hydrate or mirror.',
        _ =>
          '/// Hydrates every row the backing driver persisted for this entity '
              'type, each one decoded through the schema-migration and strict '
              'boundary seam, and mirrors the decoded rows into the store so '
              '[query] and [watch] agree with what was loaded.',
      })
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'try {\n'
              '  return await _serializedAll(() async {\n'
              '    final List<Map<String, Object?>> rows;\n'
              '    try {\n'
              '      rows = await _rows.rows(_descriptor.typeName);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      return Result<List<T>, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'load failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.load.failed\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    final decoded = await _decodeAll(rows);\n'
              '    if (decoded case Ok(: final value)) {\n'
              '      for (final stale in _store.readAll<T>(_descriptor)) {\n'
              '        _store.delete<T>(\n'
              '          _descriptor,\n'
              '          _descriptor.zfaPrincipalKeyOf(stale),\n'
              '        );\n'
              '      }\n'
              '      for (final entity in value) {\n'
              '        _store.upsert<T>(_descriptor, entity);\n'
              '      }\n'
              '      _notify();\n'
              '    }\n'
              '    return decoded;\n'
              '  });\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<List<T>, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'load failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.load.failed\',\n'
              '    ),\n'
              '  );\n'
              '}',
        PersistenceMechanism.inMemory => 'return readAll();',
      }),
  );

  /// The `_decodeAll` helper the persistent [load] bodies call — decodes every
  /// raw row through the strict boundary and returns the unmodifiable list.
  Method decodeAllMethod({bool coreTarget = false}) => Method(
    (m) => m
      ..name = '_decodeAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', zuraffaCoreUrl)
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'rows'
            ..type = refer('List<Map<String, Object?>>'),
        ),
      )
      ..body = Code(
        'final decoded = <T>[];\n'
        'for (final raw in rows) {\n'
        '  final result = ${coreTarget ? '' : 'await '}_store.decode<T>('
        '_descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '  switch (result) {\n'
        '    case Ok(: final value):\n'
        '      decoded.add(value);\n'
        '    case Err(: final failure):\n'
        '      return Result<List<T>, AppFailure>.err(failure);\n'
        '  }\n'
        '}\n'
        'return Result<List<T>, AppFailure>.ok(\n'
        '  List<T>.unmodifiable(decoded),\n'
        ');',
      ),
  );

  /// The pure static strict decode the emitted `decode(computePool:)` closure
  /// calls (issue #2123): mirrors `ZfaStore.decode` but is static and takes
  /// the descriptor as a parameter, so the isolate closure captures only the
  /// descriptor and never `this` or the mutable store.
  Method decodeStrictHelperMethod() => Method(
    (m) => m
      ..name = '_decodeStrict'
      ..static = true
      ..docs.add(
        '/// Pure strict decode mirroring [ZfaStore.decode]: applies '
        '[ZorphyEntityDescriptor.migrateWire] for older schemas, wrapping a '
        'throw in [AppFailure.boundaryViolation], then decodes with '
        '[ZorphyWireMode.strict]. Static and descriptor-parameterised so the '
        '`computePool` closure captures only the descriptor (issue #2123).',
      )
      ..returns = refer('Result<E, AppFailure>')
      ..types.add(
        TypeReference(
          (t) => t
            ..symbol = 'E'
            ..bound = refer('ZorphyEntityBase<Object?>'),
        ),
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'descriptor'
            ..type = refer('ZorphyEntityDescriptor<E>'),
        ),
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'raw'
            ..type = refer('Map<String, Object?>'),
        ),
      )
      ..body = Code(
        'final current = descriptor.schemaVersion;\n'
        "final rawVersion = raw['schemaVersion'];\n"
        '// A non-int non-null `schemaVersion` is corrupt, not an older version:\n'
        '// fail closed here instead of coercing it to v1 and letting `migrateWire`\n'
        '// rewrite the record with `current` (issue #703).\n'
        'if (rawVersion != null && rawVersion is! int) {\n'
        '  return Result<E, AppFailure>.err(\n'
        '    AppFailure.boundaryViolation(\n'
        "      message: 'decode failed for \${descriptor.typeName}: /schemaVersion must be an int, got \${rawVersion.runtimeType}',\n"
        '      violations: <FieldViolation>[\n'
        '        FieldViolation(\n'
        "          path: '/schemaVersion',\n"
        "          expected: 'an int',\n"
        "          actual: '\${rawVersion.runtimeType}',\n"
        "          code: 'invalid_schema_version',\n"
        '        ),\n'
        '      ],\n'
        '    ),\n'
        '  );\n'
        '}\n'
        '// `rawVersion` is null (omitted, means v1) or an int here.\n'
        'final fromVersion = rawVersion is int ? rawVersion : 1;\n'
        'final migrate = descriptor.migrateWire;\n'
        'var effective = raw;\n'
        'if (migrate != null && fromVersion < current) {\n'
        '  try {\n'
        '    effective = <String, Object?>{\n'
        '      ...migrate(raw, fromVersion),\n'
        "      'schemaVersion': current,\n"
        '    };\n'
        '  } on Object catch (error) {\n'
        '    return Result<E, AppFailure>.err(\n'
        '      AppFailure.boundaryViolation(\n'
        "        message: 'decode failed for \${descriptor.typeName}: migrateWire threw \$error',\n"
        '        violations: <FieldViolation>[],\n'
        '      ),\n'
        '    );\n'
        '  }\n'
        '}\n'
        'return descriptor\n'
        '    .fromWire(effective, mode: ZorphyWireMode.strict)\n'
        '    .fold(\n'
        '      (value) => Result<E, AppFailure>.ok(value),\n'
        '      (error) => Result<E, AppFailure>.err(\n'
        '        AppFailure.boundaryViolation(\n'
        "          message: 'decode failed for \${descriptor.typeName}',\n"
        '          violations: error.violations,\n'
        '        ),\n'
        '      ),\n'
        '    );\n',
      ),
  );

  Method decodeMethod() => Method(
    (m) => m
      ..name = 'decode'
      ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Decodes a persisted wire row through the schema-migration seam '
        'and the strict boundary: a key the entity does not declare is a '
        'boundary violation, not an ignored extra.\n'
        '///\n'
        '/// [computePool] is the optional offload hook: when given, the same '
        'pure decode runs through its [ZfaComputePool.run].',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'raw'
            ..type = refer('Map<String, Object?>'),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'computePool'
            ..named = true
            ..type = refer('ZfaComputePool?', zuraffaCoreUrl),
        ),
      )
      ..body = Code(
        'final pool = computePool;\n'
        'if (pool == null) {\n'
        '  return _store.decode<T>(_descriptor, raw, mode: ZorphyWireMode.strict);\n'
        '}\n'
        'final outcome = await pool.run<\n'
        '  ({ZorphyEntityDescriptor<T> descriptor, Map<String, Object?> raw}),\n'
        '  Result<T, AppFailure>\n'
        '>(\n'
        '  (descriptor: _descriptor, raw: raw),\n'
        '  _decodePooled<T>,\n'
        ');\n'
        'return outcome.fold(\n'
        '  (decoded) => decoded,\n'
        '  (failure) => Result<T, AppFailure>.err(failure),\n'
        ');\n',
      ),
  );

  /// The record-taking static worker the emitted `decode(computePool:)` calls
  /// (issue #2691): the pool input is a record carrying the descriptor and the
  /// raw row, and this static tear-off captures nothing — not `this`, not the
  /// mutable store, not even the descriptor as a closure local — so the isolate
  /// closure is sendable end to end. It delegates to the static `_decodeStrict`
  /// (issue #2123).
  Method decodePooledHelperMethod() => Method(
    (m) => m
      ..name = '_decodePooled'
      ..static = true
      ..docs.add(
        '/// Record-taking strict decode worker for the `computePool` offload '
        '(issue #2691): the pool input is a record of the descriptor and the '
        'raw row and this static tear-off captures nothing, so the isolate '
        'closure cannot capture `this`, the mutable store, or the descriptor as '
        'a closure local. Delegates to the static `_decodeStrict` (issue #2123).',
      )
      ..returns = refer('Result<T, AppFailure>')
      ..types.add(
        TypeReference(
          (t) => t
            ..symbol = 'T'
            ..bound = refer('ZorphyEntityBase<Object?>'),
        ),
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'record'
            ..type = RecordType(
              (b) => b
                ..namedFieldTypes.addAll({
                  'descriptor': TypeReference(
                    (t) => t
                      ..symbol = 'ZorphyEntityDescriptor'
                      ..types.add(refer('T')),
                  ),
                  'raw': refer('Map<String, Object?>'),
                }),
            ),
        ),
      )
      ..body = Code('return _decodeStrict<T>(record.descriptor, record.raw);'),
  );

  /// The `_persist` entrypoint every mechanism-backed mutator calls.
  ///
  /// The rows write and its store-key preflight are
  /// [PersistenceAdapterMutationEmitters.persistWriteMethod], beside the
  /// chain that orders them; this keeps the write path one import.
  Method persistMethod(PersistenceMechanism mechanism) =>
      persistWriteMethod(mechanism);
}
