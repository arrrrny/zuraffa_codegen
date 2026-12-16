/// The Layer 3 persistence-axis factory (ZCG-011 / issue #104).
///
/// [PersistenceFactory] emits the four persistent `ZfaStoreAdapter<T>`
/// implementations for Layer 3 (`package:zuraffa`):
/// - `lib/src/persistence/in_memory_store_datasource.dart`
/// - `lib/src/persistence/sqlite_store_datasource.dart`
/// - `lib/src/persistence/file_wal_store_datasource.dart`
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and routes every persisted payload through the schema-migration (`migrateWire`)
/// and strict boundary (`ZorphyWireMode.strict`) seam defined on
/// `ZorphyEntityDescriptor<T>` and `ZfaStore<T>`.
///
/// The three mechanism-backed adapters persist and hydrate for real (issue
/// #192): `_persist` serializes the entity through `_descriptor.toWire` and
/// hands the wire map to the adapter's [PersistentStoreRows] driver, `load()`
/// reads that driver's rows back and decodes them through the same strict
/// boundary, and `patch` / `delete` keep the backing rows in step. The driver
/// seam is mechanism-neutral, so no adapter depends on a backend package: a
/// a `sqlite3` table wrapper satisfies it, and
/// `lib/src/persistence/persistent_rows.dart` ships a real `dart:io` driver
/// (`FileWalRows`) for the write-ahead-log mechanism.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The three persistence mechanisms Layer 3 emits.
///
/// The enum is the **per-backend persistence axis** (zuraffa_codegen#619): a
/// facade states which backends it ships instead of always carrying all four,
/// so a backend that moved out to its own package (the sqlite extraction,
/// `arrrrny/zuraffa_storage#8`) is dropped from the emission by name. The
/// [wireName] is the CLI spelling (`in_memory`, `sqlite`, `file_wal`)
/// and is stable independently of the Dart identifier.
enum PersistenceMechanism {
  /// Reactive in-memory adapter over `ZfaStore<T>`.
  inMemory('in_memory'),

  /// Persistent `sqlite3` table adapter.
  sqlite('sqlite'),

  /// Persistent append-only write-ahead log adapter.
  fileWal('file_wal');

  const PersistenceMechanism(this.wireName);

  /// The CLI name of this backend, e.g. `file_wal`.
  final String wireName;

  /// The mechanism named [name], or `null` when no backend carries it.
  static PersistenceMechanism? fromWireName(String name) {
    for (final mechanism in values) {
      if (mechanism.wireName == name) return mechanism;
    }
    return null;
  }

  /// Parses a comma-separated backend [selection] such as
  /// `in_memory,sqlite,file_wal`.
  ///
  /// An empty name or an unknown backend throws [FormatException] instead of
  /// being dropped: a typo must never quietly narrow the facade to fewer
  /// backends than the caller asked for (the same contract as
  /// `SelfHostAxis.parse`, zuraffa_codegen#201). Duplicates collapse to their
  /// first occurrence.
  static List<PersistenceMechanism> parseSelection(String selection) {
    final selected = <PersistenceMechanism>[];
    for (final raw in selection.split(',')) {
      final name = raw.trim();
      if (name.isEmpty) {
        throw const FormatException('empty persistence backend name');
      }
      final mechanism = fromWireName(name);
      if (mechanism == null) {
        throw FormatException(
          'unknown persistence backend "$name" (expected '
          '${values.map((m) => m.wireName).join(', ')})',
        );
      }
      if (!selected.contains(mechanism)) selected.add(mechanism);
    }
    return selected;
  }
}

/// The deterministic Layer 3 persistence factory (ZCG-011 / issue #104).
final class PersistenceFactory {
  /// Creates a persistence factory.
  const PersistenceFactory();

  /// Plans the persistence modules in sorted path order.
  ///
  /// The rows seam ([_rowsModule]) is planned whenever any mechanism-backed
  /// adapter is asked for — those adapters are the only consumers of it.
  List<FileOperation> emit({
    required String coreVersion,
    List<PersistenceMechanism> mechanisms = PersistenceMechanism.values,
  }) {
    final persistent = mechanisms.any(
      (mechanism) => mechanism != PersistenceMechanism.inMemory,
    );
    final files = <String, String>{
      if (persistent) _rowsModule: _emitRows(coreVersion),
      for (final mechanism in mechanisms)
        'lib/src/persistence/${_moduleStem(mechanism)}_store_datasource.dart':
            _emitAdapter(coreVersion, mechanism),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The snake_case module stem for [mechanism].
  String _moduleStem(PersistenceMechanism mechanism) => switch (mechanism) {
    PersistenceMechanism.inMemory => 'in_memory',
    PersistenceMechanism.sqlite => 'sqlite',
    PersistenceMechanism.fileWal => 'file_wal',
  };

  /// The typed adapter class name for [mechanism].
  String _adapterClass(PersistenceMechanism mechanism) => switch (mechanism) {
    PersistenceMechanism.inMemory => 'InMemoryStoreDataSource',
    PersistenceMechanism.sqlite => 'SqliteStoreDataSource',
    PersistenceMechanism.fileWal => 'FileWalStoreDataSource',
  };

  /// Emits one `final class <Adapter>StoreDataSource<T extends ZorphyEntityBase>`
  /// implementing `ZfaStoreAdapter<T>`.
  String _emitAdapter(String coreVersion, PersistenceMechanism mechanism) {
    final adapterName = _adapterClass(mechanism);
    final persistent = mechanism != PersistenceMechanism.inMemory;
    final spec = Library((lib) {
      lib.directives.addAll([
        Directive.import('dart:async'),
        if (persistent) Directive.import(_rowsImport),
        Directive.import(_zuraffaCoreUrl),
        Directive.import(_zorphyAnnotationUrl),
      ]);
      lib.body.add(
        Class((b) {
          b
            ..name = adapterName
            ..modifier = ClassModifier.final$
            ..types.add(
              TypeReference(
                (t) => t
                  ..symbol = 'T'
                  ..bound = refer('ZorphyEntityBase', _zorphyAnnotationUrl),
              ),
            )
            ..implements.add(refer('ZfaStoreAdapter<T>', _zuraffaCoreUrl))
            ..docs.add(
              '/// Persistent `$adapterName<T>` adapter (Layer 3 / ZCG-011).',
            )
            ..fields.addAll([
              Field(
                (f) => f
                  ..name = '_store'
                  ..modifier = FieldModifier.final$
                  ..type = refer('ZfaStore', _zuraffaCoreUrl),
              ),
              Field(
                (f) => f
                  ..name = '_descriptor'
                  ..modifier = FieldModifier.final$
                  ..type = refer(
                    'ZorphyEntityDescriptor<T>',
                    _zorphyAnnotationUrl,
                  ),
              ),
              if (persistent)
                Field(
                  (f) => f
                    ..name = '_rows'
                    ..modifier = FieldModifier.final$
                    ..type = refer('PersistentStoreRows', _rowsImport),
                ),
              Field(
                (f) => f
                  ..name = '_changes'
                  ..modifier = FieldModifier.final$
                  ..type = refer('StreamController<Object?>')
                  ..assignment = Code(
                    'StreamController<Object?>.broadcast(sync: true)',
                  ),
              ),
              Field(
                (f) => f
                  ..name = '_watches'
                  ..modifier = FieldModifier.final$
                  ..type = refer(
                    'Map<StreamController<List<T>>, void Function()?>',
                  )
                  ..assignment = Code(
                    '<StreamController<List<T>>, void Function()?>{}',
                  ),
              ),
              if (persistent)
                Field(
                  (f) => f
                    ..name = '_mutations'
                    ..modifier = FieldModifier.final$
                    ..type = refer('Map<String, Future<void>>')
                    ..assignment = Code('<String, Future<void>>{}'),
                ),
            ])
            ..constructors.add(
              Constructor(
                (c) => c
                  ..requiredParameters.addAll([
                    Parameter(
                      (p) => p
                        ..name = 'store'
                        ..type = refer('ZfaStore', _zuraffaCoreUrl),
                    ),
                    Parameter(
                      (p) => p
                        ..name = 'descriptor'
                        ..type = refer(
                          'ZorphyEntityDescriptor<T>',
                          _zorphyAnnotationUrl,
                        ),
                    ),
                  ])
                  ..optionalParameters.addAll([
                    if (persistent)
                      Parameter(
                        (p) => p
                          ..name = 'rows'
                          ..named = true
                          ..required = true
                          ..type = refer('PersistentStoreRows', _rowsImport),
                      ),
                  ])
                  ..initializers.addAll([
                    refer('_store').assign(refer('store')).code,
                    refer('_descriptor').assign(refer('descriptor')).code,
                    if (persistent) refer('_rows').assign(refer('rows')).code,
                  ]),
              ),
            )
            ..methods.addAll([
              _descriptorGetter(),
              _readMethod(),
              _readAllMethod(),
              _decodeMethod(),
              _upsertMethod(mechanism),
              _patchMethod(mechanism),
              _compareAndSetMethod(mechanism),
              _deleteMethod(mechanism),
              _batchMethod(mechanism),
              _queryMethod(),
              _snapshotMethod(),
              _watchMethod(),
              _watchQueryMethod(),
              _disposeMethod(),
              _notifyMethod(),
              if (persistent) _serializedMethod(),
              _loadMethod(mechanism),
              if (persistent) ...[
                _decodeAllMethod(),
                _persistMethod(mechanism),
                _flushMethod(),
              ],
            ]);
        }),
      );
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  Method _descriptorGetter() => Method(
    (m) => m
      ..name = 'descriptor'
      ..type = MethodType.getter
      ..returns = refer('ZorphyEntityDescriptor<T>', _zorphyAnnotationUrl)
      ..annotations.add(refer('override'))
      ..body = Code('return _descriptor;'),
  );

  Method _readMethod() => Method(
    (m) => m
      ..name = 'read'
      ..returns = refer('Future<Result<T?, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
      )
      ..body = Code(
        'return Result<T?, AppFailure>.ok(_store.read<T>(_descriptor, key));',
      ),
  );

  Method _readAllMethod() => Method(
    (m) => m
      ..name = 'readAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..body = Code(
        'return Result<List<T>, AppFailure>.ok(\n'
        '  List<T>.unmodifiable(_store.readAll<T>(_descriptor)),\n'
        ');',
      ),
  );

  Method _decodeMethod() => Method(
    (m) => m
      ..name = 'decode'
      ..returns = refer('Future<Result<T, AppFailure>>', _zuraffaCoreUrl)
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
            ..type = refer('ZfaComputePool?', _zuraffaCoreUrl),
        ),
      )
      ..body = Code(
        'final pool = computePool;\n'
        'if (pool == null) {\n'
        '  return _store.decode<T>(\n'
        '    _descriptor,\n'
        '    raw,\n'
        '    mode: ZorphyWireMode.strict,\n'
        '  );\n'
        '}\n'
        'final outcome = await pool\n'
        '    .run<Map<String, Object?>, Result<T, AppFailure>>(\n'
        '  raw,\n'
        '  (input) => _store.decode<T>(\n'
        '    _descriptor,\n'
        '    input,\n'
        '    mode: ZorphyWireMode.strict,\n'
        '  ),\n'
        ');\n'
        'return outcome.fold(\n'
        '  (decoded) => decoded,\n'
        '  (failure) => Result<T, AppFailure>.err(failure),\n'
        ');',
      ),
  );

  Method _upsertMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'upsert'
      ..returns = refer('Future<Result<T, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'entity'
            ..type = refer('T'),
        ),
      )
      ..body = Code(
        'try {\n'
        '${mechanism == PersistenceMechanism.inMemory ? _inMemoryUpsertBlock : _persistentUpsertBlock}'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<T, AppFailure>.err(\n'
        '    AppFailure.storage(\n'
        '      message: \'upsert failed: \${AppFailure.from(error, stackTrace).message}\',\n'
        '      code: \'store.upsert.unsupported\',\n'
        '    ),\n'
        '  );\n'
        '}',
      ),
  );

  /// The `upsert` write of the in-memory adapter: no durable write to order
  /// against, so the store mutation is the whole body.
  static const String _inMemoryUpsertBlock =
      '  _store.upsert<T>(_descriptor, entity);\n'
      '  _notify();\n'
      '  return Result<T, AppFailure>.ok(entity);\n';

  /// The `upsert` write of a mechanism-backed adapter: persist first, then
  /// publish, with the whole section serialized per principal key so a newer
  /// mutation of the same key cannot land between the two.
  static const String _persistentUpsertBlock =
      '  return await _serialized(\n'
      '    _descriptor.zfaPrincipalKeyOf(entity),\n'
      '    () async {\n'
      '      await _persist(entity);\n'
      '      _store.upsert<T>(_descriptor, entity);\n'
      '      _notify();\n'
      '      return Result<T, AppFailure>.ok(entity);\n'
      '    },\n'
      '  );\n';

  /// The `patch` arm of [_emitAdapter].
  ///
  /// A mechanism-backed adapter never publishes a patch before its durable
  /// write succeeds: the patched entity is computed from the pre-image, the
  /// row is persisted, and only then does the store apply the patch and
  /// notify. A refused durable write therefore leaves the in-memory value
  /// exactly as a newer successful mutation left it, with no stale pre-image
  /// to restore over it. The read-persist-publish section is serialized per
  /// principal key ([_serializedMethod]), so a concurrent mutation of the
  /// same key cannot land in the middle of it.
  ///
  /// Every arm answers a typed `Result`, never an unhandled throw out of a
  /// method declared `Future<Result<T, AppFailure>>`.
  Method _patchMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'patch'
      ..returns = refer('Future<Result<T, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'patch'
            ..type = refer('ZorphyPatch<T>', _zorphyAnnotationUrl),
        ),
      ])
      ..body = Code(switch (mechanism) {
        PersistenceMechanism.inMemory =>
          'final T? next;\n'
              'try {\n'
              '  next = _store.patch<T>(_descriptor, key, patch);\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<T, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.patch.invalid\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'if (next == null) {\n'
              '  return Result<T, AppFailure>.err(\n'
              '    AppFailure.notFound(\n'
              '      message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
              '      code: \'store.missing\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              '_notify();\n'
              'return Result<T, AppFailure>.ok(next);',
        PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
          'try {\n'
              '  return await _serialized(key, () async {\n'
              '    final T? previous = _store.read<T>(_descriptor, key);\n'
              '    if (previous == null) {\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.notFound(\n'
              '          message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
              '          code: \'store.missing\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    final T next;\n'
              '    try {\n'
              '      next = _descriptor.applyPatch(previous, patch);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.patch.invalid\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    try {\n'
              '      await _persist(next);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      // Nothing was published: the store still holds whatever the\n'
              '      // last successful mutation left, so there is no pre-image to\n'
              '      // restore over a newer write.\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.patch.failed\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    final T? published;\n'
              '    try {\n'
              '      published = _store.patch<T>(_descriptor, key, patch);\n'
              '    } on Object catch (error, stackTrace) {\n'
              '      return Result<T, AppFailure>.err(\n'
              '        AppFailure.storage(\n'
              '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '          code: \'store.patch.invalid\',\n'
              '        ),\n'
              '      );\n'
              '    }\n'
              '    _notify();\n'
              '    return Result<T, AppFailure>.ok(published ?? next);\n'
              '  });\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<T, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.patch.invalid\',\n'
              '    ),\n'
              '  );\n'
              '}',
      }),
  );

  /// The `compareAndSet` arm of [_emitAdapter] — the kernel's atomic
  /// conditional write (`ZfaStoreAdapter.compareAndSet`, zuraffa_core#374).
  ///
  /// The read, the predicate, the builder and the in-memory write run with no
  /// suspension point between them, so no other task on this isolate can
  /// slip between the value the predicate accepted and the write of the
  /// replacement. A durable mechanism then mirrors the replacement through
  /// its rows driver, and a refused mirror restores the pre-image: RAM must
  /// never hold a change the durable write refused (the same rule `patch`
  /// follows).
  ///
  /// A replacement keyed elsewhere is refused before any write, the kernel's
  /// own `store.cas.key` contract: the row is addressed by the digest of
  /// [key], and a builder that moved the principal key would otherwise insert
  /// a second row instead of replacing this one.
  Method _compareAndSetMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'compareAndSet'
      ..returns = refer('Future<Result<T?, AppFailure>>', _zuraffaCoreUrl)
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
        '${mechanism == PersistenceMechanism.inMemory ? '' : '  await _persist(replacement);\n'}'
        '  _notify();\n'
        '  return Result<T?, AppFailure>.ok(replacement);\n'
        '} on Object catch (error, stackTrace) {\n'
        '  // Restore the pre-image: RAM must never hold a change the\n'
        '  // durable write refused.\n'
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
        '}',
      ),
  );

  /// The `delete` arm of [_emitAdapter].
  ///
  /// The in-memory arm notifies *after* the removal and wraps it, like the
  /// mechanism-backed arm below (review #193): a watcher woken before the
  /// removal re-reads the pre-delete state and emits the entity that is about
  /// to disappear, and an unwrapped `_store.delete` escape is an unhandled
  /// throw out of a method declared `Future<Result<bool, AppFailure>>`.
  Method _deleteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'delete'
      ..returns = refer('Future<Result<bool, AppFailure>>', _zuraffaCoreUrl)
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
              '  await _rows.erase(_descriptor.typeName, key);\n'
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
      }),
  );

  /// The `batch` arm of [_emitAdapter] — the kernel's `ZfaStoreAdapter.batch`
  /// (ZFC-012), which the four adapters owed and none implemented.
  ///
  /// The store's own `batchResult` is the unit: it stages every write, applies
  /// the whole set as ONE change, and answers the typed failure that names
  /// every rejected operation — so an `Err` here means nothing was applied,
  /// and the caller never re-derives what the commit applied.
  /// A mechanism-backed adapter then flushes exactly the entries the commit
  /// reports ([_flushMethod]), which is why the answer is the commit's own
  /// report and not a second read of the store.
  ///
  /// Both throws fold into a typed `Result.err`: a callback that throws before
  /// committing (the store discards its staging and rethrows what it caught)
  /// and a refused backing write both leave the method declared
  /// `Future<Result<ZfaStoreMutation, AppFailure>>` answering a `Result`.
  Method _batchMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'batch'
      ..returns = refer(
        'Future<Result<ZfaStoreMutation, AppFailure>>',
        _zuraffaCoreUrl,
      )
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Applies [mutations] as one store change, then persists exactly '
        'the writes the commit reports.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'mutations'
            ..type = refer('void Function(ZfaStoreBatch batch)'),
        ),
      )
      ..body = Code(
        'final Result<ZfaStoreMutation, AppFailure> applied;\n'
        'try {\n'
        '  applied = _store.batchResult(mutations);\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<ZfaStoreMutation, AppFailure>.err(\n'
        '    AppFailure.storage(\n'
        '      message: \'batch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
        '      code: \'store.batch.failed\',\n'
        '    ),\n'
        '  );\n'
        '}\n'
        'switch (applied) {\n'
        '  case Err(: final failure):\n'
        '    return Result<ZfaStoreMutation, AppFailure>.err(failure);\n'
        '  case Ok(: final value):\n'
        '${mechanism == PersistenceMechanism.inMemory ? '' : _flushBatchBlock}'
        '    _notify();\n'
        '    return Result<ZfaStoreMutation, AppFailure>.ok(value);\n'
        '}',
      ),
  );

  /// The durable-write half of `batch`: the entries the commit reports, written
  /// through the rows driver in the order the batch applied them.
  ///
  /// Kept as a named seam so the emitted `Ok` arm wraps the write once, in the
  /// same `try`/`catch` shape `upsert` and `patch` use.
  static const String _flushBatchBlock =
      '    try {\n'
      '      await _flush(value);\n'
      '    } on Object catch (error, stackTrace) {\n'
      '      return Result<ZfaStoreMutation, AppFailure>.err(\n'
      '        AppFailure.storage(\n'
      '          message: \'batch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
      '          code: \'store.batch.failed\',\n'
      '        ),\n'
      '      );\n'
      '    }\n';

  /// The flush a mechanism-backed `batch` runs after the commit: one rows write
  /// per applied entry, resolved through the store's own registry so a batch
  /// that spans entity types persists every one of them — the write is keyed by
  /// the entry's `typeName`, never by this adapter's descriptor alone.
  ///
  /// A delete has no entity to encode, so it erases the row the entry names.
  Method _flushMethod() => Method(
    (m) => m
      ..name = '_flush'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Persists every write [mutation] applied, in staged order.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'mutation'
            ..type = refer('ZfaStoreMutation', _zuraffaCoreUrl),
        ),
      )
      ..body = Code(
        'for (final entry in mutation.entries) {\n'
        '  if (entry.kind == ZfaStoreMutationKind.delete) {\n'
        '    await _rows.erase(entry.typeName, entry.key);\n'
        '    continue;\n'
        '  }\n'
        '  final entity = entry.entity;\n'
        '  if (entity == null) continue;\n'
        '  await _rows.put(\n'
        '    entry.typeName,\n'
        '    entry.key,\n'
        '    _store.registry.require(entry.typeName).toWire(entity),\n'
        '  );\n'
        '}',
      ),
  );

  /// The `ZfaQuery` translation surface (issue #192): the adapter exposes the
  /// store's typed query, so a consumer translates its predicate through the
  /// same generated `<Entity>Fields` descriptors instead of hand-filtering.
  Method _queryMethod() => Method(
    (m) => m
      ..name = 'query'
      ..docs.add(
        '/// A typed query over this adapter\'s entity type. The optional [where] '
        'predicate is translated into the store\'s `ZfaQuery`, so filtering and '
        'ordering run through the generated field descriptors.',
      )
      ..returns = refer('ZfaQuery<T>', _zuraffaCoreUrl)
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'where'
            ..named = true
            ..type = refer('ZorphyFilter<T>?', _zorphyAnnotationUrl),
        ),
      )
      ..body = Code(
        'final base = _store.query<T>(_descriptor);\n'
        'return where == null ? base : base.where(where);',
      ),
  );

  /// The current snapshot [watch] emits — the same translation [query] gives.
  Method _snapshotMethod() => Method(
    (m) => m
      ..name = '_snapshot'
      ..returns = refer('List<T>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'where'
            ..type = refer('ZorphyFilter<T>?', _zorphyAnnotationUrl),
        ),
      )
      ..body = Code('return query(where: where).all();'),
  );

  /// The reactive `watch` surface (issue #192): the current snapshot on listen,
  /// then a fresh one after every mutation this adapter performs.
  ///
  /// The snapshot is emitted from [StreamController.onListen] of a per-listen
  /// controller, never from an `async*` body: an `async*` body suspends at its
  /// `yield` with no subscriber on [_changes], and a broadcast controller
  /// discards an `add()` nobody is listening for — so a mutation landing
  /// between the first snapshot and the subscription was silently dropped
  /// (review #193). `onListen` runs before the consumer receives anything, so
  /// no mutation can fall in that gap.
  ///
  /// [_changes] is a *synchronous* broadcast controller: the snapshot is taken
  /// when the mutation notifies, not when the async delivery runs later. With
  /// async delivery an `upsert` followed by a `delete` before the event loop
  /// drained re-read the post-delete store for both events, so the watcher
  /// never saw the upserted entity (issue #401, kernel conformance suite).
  ///
  /// The synchronous notify means a listener runs inside the mutation call,
  /// so its snapshot is isolated: a throwing caller-supplied filter (or a
  /// failing store read) surfaces on the watcher's own stream via
  /// `addError`, never as the mutation's `Result.err` or an unhandled throw
  /// out of `patch` (review #429).
  Method _watchMethod() => Method(
    (m) => m
      ..name = 'watch'
      ..docs.add(
        '/// Emits the matching entities on listen and again after every '
        'mutation — the reactive sibling of [query].',
      )
      ..returns = refer('Stream<List<T>>')
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'where'
            ..named = true
            ..type = refer('ZorphyFilter<T>?', _zorphyAnnotationUrl),
        ),
      )
      ..body = Code(
        'final controller = StreamController<List<T>>();\n'
        'late final StreamSubscription<void> subscription;\n'
        'controller.onListen = () {\n'
        '  subscription = _changes.stream.listen(\n'
        '    (_) {\n'
        '      try {\n'
        '        controller.add(_snapshot(where));\n'
        '      } on Object catch (error, stackTrace) {\n'
        '        controller.addError(error, stackTrace);\n'
        '      }\n'
        '    },\n'
        '    onDone: () => controller.close(),\n'
        '  );\n'
        '  controller.add(_snapshot(where));\n'
        '};\n'
        'controller.onCancel = () => subscription.cancel();\n'
        'return controller.stream;',
      ),
  );

  /// The `watchQuery` arm of [_emitAdapter] (kernel #345): the reactive query
  /// stream the kernel interface declares.
  ///
  /// It mirrors the kernel's own `InMemoryZfaStore.watchQuery`:
  ///
  ///  * the initial window is emitted on listen;
  ///  * a paused subscription buffers one pending flag, flushed once on resume,
  ///    never one list per change;
  ///  * [debounce] restarts a timer per change, so a burst emits once;
  ///  * a re-evaluation deep-equal to the last emission is dropped.
  ///
  /// The window is read from `ZfaStore.watchQuery`, so the watch subscribes to
  /// the query's index/type scopes and a mutation outside them never
  /// re-evaluates it. A disposed adapter (`_changes` closed) completes a new
  /// watchQuery at once, as the kernel's conformance suite requires.
  Method _watchQueryMethod() => Method(
    (m) => m
      ..name = 'watchQuery'
      ..returns = refer('Stream<List<T>>')
      ..annotations.add(refer('override'))
      ..docs.add(
        '/// Emits [query]\'s window on listen and again whenever a mutation '
        'can change it.\n'
        '///\n'
        '/// A paused subscription coalesces to one pending re-evaluation, '
        '[debounce] folds a burst into one emission, and an unchanged window '
        'is not re-emitted.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = refer('ZfaQuery<T>', _zuraffaCoreUrl),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'debounce'
            ..named = true
            ..type = refer('Duration')
            ..defaultTo = const Code('Duration.zero'),
        ),
      )
      ..body = Code(
        'late final StreamController<List<T>> controller;\n'
        'ZfaWatch<List<T>>? watch;\n'
        'void Function()? stop;\n'
        'Timer? timer;\n'
        'List<T>? last;\n'
        'var pending = false;\n'
        '\n'
        'bool sameAsLast(List<T> next) {\n'
        '  final previous = last;\n'
        '  if (previous == null || previous.length != next.length) {\n'
        '    return false;\n'
        '  }\n'
        '  for (var index = 0; index < next.length; index++) {\n'
        '    if (previous[index] != next[index]) return false;\n'
        '  }\n'
        '  return true;\n'
        '}\n'
        '\n'
        'void emit() {\n'
        '  timer?.cancel();\n'
        '  timer = null;\n'
        '  if (controller.isClosed) return;\n'
        '  if (controller.isPaused) {\n'
        '    pending = true;\n'
        '    return;\n'
        '  }\n'
        '  pending = false;\n'
        '  final next = watch!.value;\n'
        '  if (sameAsLast(next)) return;\n'
        '  last = next;\n'
        '  controller.add(next);\n'
        '}\n'
        '\n'
        'void schedule() {\n'
        '  if (debounce == Duration.zero) {\n'
        '    emit();\n'
        '    return;\n'
        '  }\n'
        '  timer?.cancel();\n'
        '  timer = Timer(debounce, emit);\n'
        '}\n'
        '\n'
        'void detach() {\n'
        '  timer?.cancel();\n'
        '  timer = null;\n'
        '  stop?.call();\n'
        '  stop = null;\n'
        '  watch?.dispose();\n'
        '  watch = null;\n'
        '}\n'
        '\n'
        'controller = StreamController<List<T>>(\n'
        '  onListen: () {\n'
        '    if (_changes.isClosed) {\n'
        '      unawaited(controller.close());\n'
        '      return;\n'
        '    }\n'
        '    watch = _store.watchQuery(query);\n'
        '    stop = _store.onChange(schedule);\n'
        '    _watches[controller] = detach;\n'
        '    emit();\n'
        '  },\n'
        '  onResume: () {\n'
        '    if (pending) emit();\n'
        '  },\n'
        '  onCancel: () {\n'
        '    _watches.remove(controller);\n'
        '    detach();\n'
        '  },\n'
        ');\n'
        'if (_changes.isClosed) {\n'
        '  unawaited(controller.close());\n'
        '} else {\n'
        '  _watches[controller] = null;\n'
        '}\n'
        'return controller.stream;',
      ),
  );

  /// Notifies every [watch] listener that the adapter mutated the store.
  ///
  /// A disposed adapter has nothing to notify — [dispose] closed the stream —
  /// so a late mutation is a no-op instead of a `StateError` (review #193).
  Method _notifyMethod() => Method(
    (m) => m
      ..name = '_notify'
      ..returns = refer('void')
      ..body = Code(
        'if (_changes.isClosed) return;\n'
        '_changes.add(null);',
      ),
  );

  /// The per-key mutation chain the mechanism-backed `upsert` and `patch`
  /// run their writes through.
  ///
  /// A durable write suspends, and a mutation that suspends can be overtaken
  /// by a newer one for the same key: the older write then publishes over the
  /// newer value. Chaining per principal key keeps each key's upserts and
  /// patches in issue order without serializing unrelated keys.
  Method _serializedMethod() => Method(
    (m) => m
      ..name = '_serialized'
      ..returns = refer('Future<R>')
      ..types.add(refer('R'))
      ..docs.add(
        '/// Runs [body] after every upsert and patch already issued for [key]\n'
        '/// settled.\n',
      )
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'body'
            ..type = refer('Future<R> Function()'),
        ),
      ])
      ..body = Code(
        'final String identity;\n'
        'try {\n'
        '  identity = zfaPrincipalKeyDigest(_descriptor, key);\n'
        '} on Object {\n'
        '  // An unaddressable key: [body] refuses it exactly as before, and no\n'
        '  // mutation of it can ever be durable, so there is nothing to order.\n'
        '  return body();\n'
        '}\n'
        'final previous = _mutations[identity] ?? Future<void>.value();\n'
        'final result = previous.then((_) => body());\n'
        'final tail = result.then<void>((_) {}, onError: (Object _) {});\n'
        '_mutations[identity] = tail;\n'
        'unawaited(tail.whenComplete(() {\n'
        '  if (identical(_mutations[identity], tail)) {\n'
        '    _mutations.remove(identity);\n'
        '  }\n'
        '}));\n'
        'return result;',
      ),
  );

  /// The one method a container needs to release an adapter's mutation stream
  /// (review #193): without it a scoped adapter keeps the feeding half of every
  /// watcher it ever served reachable for as long as the adapter lives.
  ///
  /// Every live `watchQuery` controller is completed too, and its store
  /// listener released (closing a controller does not invoke `onCancel`): a
  /// listener awaiting the next window would otherwise wait forever on an
  /// adapter that is gone. A paused subscription defers its done event, so the
  /// closes are bounded instead of awaited one by one.
  Method _disposeMethod() => Method(
    (m) => m
      ..name = 'dispose'
      ..docs.add(
        '/// Closes the mutation stream and completes every live watchQuery\n'
        '/// stream; a disposed adapter serves no watchers.',
      )
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        'final watches = <StreamController<List<T>>>[..._watches.keys];\n'
        'for (final controller in watches) {\n'
        '  _watches.remove(controller)?.call();\n'
        '}\n'
        'await Future.wait<void>(<Future<void>>[\n'
        '  for (final controller in watches) controller.close(),\n'
        ']).timeout(const Duration(seconds: 1), onTimeout: () => const <void>[]);\n'
        'await _changes.close();',
      ),
  );

  /// The real hydration path (issue #192): the rows the mechanism's driver
  /// persisted, decoded through the strict boundary by [_decodeAllMethod],
  /// then written into the in-memory mirror so [query] / [watch] read the same
  /// truth the durable side holds.
  ///
  /// Without the mirror write the two read surfaces disagreed: `[query().all()]`
  /// reads the store through `ZfaStore.readAll`, which `load()` never filled,
  /// so a cold-started adapter answered `Ok([p1, p2])` from `load()` and `[]`
  /// from `query()` for the same two rows (review #193). The durable rows are
  /// the authority after a load: the mirror is replaced, not merged.
  Method _loadMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'load'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', _zuraffaCoreUrl)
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
          'final List<Map<String, Object?>> rows;\n'
              'try {\n'
              '  rows = await _rows.rows(_descriptor.typeName);\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Result<List<T>, AppFailure>.err(\n'
              '    AppFailure.storage(\n'
              '      message: \'load failed: \${AppFailure.from(error, stackTrace).message}\',\n'
              '      code: \'store.load.failed\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final decoded = await _decodeAll(rows);\n'
              'if (decoded case Ok(: final value)) {\n'
              '  for (final stale in _store.readAll<T>(_descriptor)) {\n'
              '    _store.delete<T>(\n'
              '      _descriptor,\n'
              '      _descriptor.zfaPrincipalKeyOf(stale),\n'
              '    );\n'
              '  }\n'
              '  for (final entity in value) {\n'
              '    _store.upsert<T>(_descriptor, entity);\n'
              '  }\n'
              '  _notify();\n'
              '}\n'
              'return decoded;',
        PersistenceMechanism.inMemory => 'return readAll();',
      }),
  );

  /// The `_decodeAll` helper the persistent [load] bodies call — decodes every
  /// raw row through the strict boundary and returns the unmodifiable list.
  Method _decodeAllMethod() => Method(
    (m) => m
      ..name = '_decodeAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', _zuraffaCoreUrl)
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
        '  final result = await _store.decode<T>('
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

  /// The real write path (issue #192): the entity is serialized through the
  /// descriptor's wire codec and handed to the mechanism's rows driver, so an
  /// `upsert` that reported success survives the process.
  ///
  /// The key is preflighted through the store's own canonicalization
  /// (`zfaPrincipalKeyDigest`) before it is handed to the driver: the store
  /// buckets a row by that digest and refuses a kind with no canonical form,
  /// so a row written first would survive the refusal, unreadable forever.
  Method _persistMethod(PersistenceMechanism mechanism) => Method(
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

  /// Emits `lib/src/persistence/persistent_rows.dart` (issue #192): the
  /// mechanism-neutral rows seam the three persistent adapters write through,
  /// plus the real `dart:io` write-ahead-log driver the `file_wal` mechanism
  /// needs. The seam names no backend package, so a `sqlite3` table wrapper and
  /// the emitted [FileWalRows] driver satisfy it without the emitted facade
  /// depending on either.
  String _emitRows(String coreVersion) {
    final spec = Library((lib) {
      lib.directives.addAll([
        Directive.import('dart:async'),
        Directive.import('dart:convert'),
        Directive.import('dart:io'),
      ]);
      lib.body.addAll([_rowsSeam(), _walCorruption(), _fileWalRows()]);
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  /// The `PersistentStoreRows` seam: three durable row operations, no backend.
  Class _rowsSeam() => Class(
    (b) => b
      ..name = 'PersistentStoreRows'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.add(
        '/// The durable rows a persistent store adapter reads and writes its '
        'wire maps through (ZCG-011 / issue #192).\n'
        '///\n'
        '/// The seam is deliberately mechanism-neutral: the `sqlite3` table '
        'wrapper and the emitted [FileWalRows] '
        'driver all satisfy it, so an adapter never names — and the emitted '
        'facade never depends on — a backend package.',
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'rows'
            ..returns = refer('Future<List<Map<String, Object?>>>')
            ..docs.add(
              '/// Every row persisted for [collection], in first-write order.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            ),
        ),
        Method(
          (m) => m
            ..name = 'put'
            ..returns = refer('Future<void>')
            ..docs.add(
              '/// Persists [row] under [key] in [collection], replacing any '
              'row previously stored under that key.\n'
              '///\n'
              '/// The key\'s JSON encoding identifies the row, never its '
              '`toString()`: `1` and `\'1\'` are distinct principal keys to '
              '[ZfaStore] and must stay distinct rows here. A driver may '
              'reject a key `jsonEncode` cannot represent.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
              Parameter(
                (p) => p
                  ..name = 'row'
                  ..type = refer('Map<String, Object?>'),
              ),
            ]),
        ),
        Method(
          (m) => m
            ..name = 'erase'
            ..returns = refer('Future<bool>')
            ..docs.add(
              '/// Erases the row stored under [key] in [collection], reporting '
              'whether one was present.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
            ]),
        ),
      ]),
  );

  /// The real `dart:io` rows driver: one append-only segment per collection,
  /// one JSON record per line, last record wins, `erased` records are
  /// tombstones, a torn tail is reported as [WalCorruption] (and repaired by
  /// the next write), and a segment that outgrows its threshold compacts back
  /// to its live rows.
  Class _fileWalRows() => Class(
    (b) => b
      ..name = 'FileWalRows'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('PersistentStoreRows'))
      ..docs.add(
        '/// An append-only, `dart:io`-backed [PersistentStoreRows].\n'
        '///\n'
        '/// Each collection lives in its own `<collection>.wal` segment under '
        '[directoryPath]; every write appends one JSON record, so a replay is '
        'the fold of that log — last record per key wins, an `erased` record '
        'removes the key. The directory is created on the first write.\n'
        '///\n'
        '/// The key is persisted as its JSON value, not as text: `1` and '
        "`'1'` are distinct principal keys to [ZfaStore], so flattening them "
        'through `toString()` would silently collapse two rows into one. A key '
        '`jsonEncode` cannot represent is rejected by the write rather than '
        'flattened.\n'
        '///\n'
        '/// The log is append-only between compactions: a segment grows with '
        'the number of writes, not the number of live rows, so [rows] '
        'compacts it automatically once it outgrows [_compactThresholdBytes] '
        'and carries dead records, and [compact] forces the same rewrite.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'directoryPath'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = '_compactThresholdBytes'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('int')
            ..assignment = Code('64 * 1024'),
        ),
        Field(
          (f) => f
            ..name = '_chunkBytes'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('int')
            ..assignment = Code('4096'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'directoryPath'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'rows'
            ..annotations.add(refer('override'))
            ..returns = refer('Future<List<Map<String, Object?>>>')
            ..modifier = MethodModifier.async
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'return List<Map<String, Object?>>.unmodifiable(\n'
              '  (await _replay(collection)).values,\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'put'
            ..annotations.add(refer('override'))
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
              Parameter(
                (p) => p
                  ..name = 'row'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..body = Code(
              'await _append(collection, <String, Object?>{\n'
              '  \'key\': key,\n'
              '  \'row\': row,\n'
              '});',
            ),
        ),
        Method(
          (m) => m
            ..name = 'erase'
            ..annotations.add(refer('override'))
            ..returns = refer('Future<bool>')
            ..modifier = MethodModifier.async
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
            ])
            ..body = Code(
              'if (!await _isLive(collection, jsonEncode(key))) return false;\n'
              'await _append(collection, <String, Object?>{\n'
              '  \'key\': key,\n'
              '  \'erased\': true,\n'
              '});\n'
              'return true;',
            ),
        ),
        Method(
          (m) => m
            ..name = '_replay'
            ..returns = refer('Future<Map<String, Map<String, Object?>>>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// The live rows of the collection\'s segment, compacting the '
              'segment first when it has outgrown its threshold and carries '
              'dead records.\n'
              '///\n'
              '/// The compaction is a best-effort side effect of this read: '
              'it is skipped when the segment cannot be written (a read-only '
              'directory, a failed swap), because the folded rows are valid '
              'either way. It is not a substitute for the caller\'s locking '
              'when several writers share one segment.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final (latest, records) = await _fold(collection);\n'
              'final segment = _segment(collection);\n'
              'if (records > latest.length &&\n'
              '    segment.existsSync() &&\n'
              '    segment.lengthSync() > _compactThresholdBytes) {\n'
              '  try {\n'
              '    await _writeLatest(segment, latest);\n'
              '  } on FileSystemException {\n'
              '    // Compaction is best-effort: the folded rows are still\n'
              '    // valid, and a read must not fail because the segment is\n'
              '    // not writable.\n'
              '  }\n'
              '}\n'
              'return <String, Map<String, Object?>>{\n'
              '  for (final entry in latest.entries)\n'
              '    entry.key: <String, Object?>{\n'
              '      for (final field in (entry.value[\'row\']! as Map).entries)\n'
              '        \'\${field.key}\': field.value,\n'
              '    },\n'
              '};',
            ),
        ),
        Method(
          (m) => m
            ..name = '_append'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Appends one durable record to the segment.\n'
              '///\n'
              '/// A crash-torn tail is dropped first: the segment is '
              'truncated back to its last complete record, so the repaired '
              'log replays cleanly.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'record'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..body = Code(
              'await Directory(directoryPath).create(recursive: true);\n'
              'final segment = _segment(collection);\n'
              'if (segment.existsSync() && segment.lengthSync() > 0) {\n'
              '  final complete = await _completeLength(segment);\n'
              '  if (complete < segment.lengthSync()) {\n'
              '    final repaired = await segment.open(mode: FileMode.append);\n'
              '    try {\n'
              '      await repaired.truncate(complete);\n'
              '    } finally {\n'
              '      await repaired.close();\n'
              '    }\n'
              '  }\n'
              '}\n'
              'await segment.writeAsString(\n'
              '  \'\${jsonEncode(record)}\\n\',\n'
              '  mode: FileMode.append,\n'
              '  flush: true,\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'compact'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Rewrites [collection]\'s segment as the live rows alone: '
              'one record per key, tombstones dropped, and the segment '
              'swapped atomically through a scratch file and a rename.\n'
              '///\n'
              '/// [rows] compacts automatically once a segment outgrows its '
              'threshold and carries dead records; call this to force the '
              'rewrite.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final segment = _segment(collection);\n'
              'if (!segment.existsSync()) return;\n'
              'final (latest, _) = await _fold(collection);\n'
              'await _writeLatest(segment, latest);',
            ),
        ),
        Method(
          (m) => m
            ..name = '_fold'
            ..returns = refer(
              'Future<(Map<String, Map<String, Object?>>, int)>',
            )
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Folds the collection\'s segment into its live records, '
              'with the number of records read.\n'
              '///\n'
              '/// The segment is decoded leniently, so bytes that are not '
              'valid UTF-8 reach the same fold as any other bad line instead '
              'of throwing a decode error past it. A line that is not a '
              'decodable record raises [WalCorruption] carrying its line '
              'number; the segment\'s last line is flagged as a torn tail '
              'instead of being skipped.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final latest = <String, Map<String, Object?>>{};\n'
              'final segment = _segment(collection);\n'
              'if (!segment.existsSync()) return (latest, 0);\n'
              'final lines = const LineSplitter().convert(\n'
              '  utf8.decode(await segment.readAsBytes(), allowMalformed: true),\n'
              ');\n'
              'var records = 0;\n'
              'for (var index = 0; index < lines.length; index++) {\n'
              '  final line = lines[index];\n'
              '  if (line.isEmpty) continue;\n'
              '  records++;\n'
              '  final Object? record;\n'
              '  try {\n'
              '    record = jsonDecode(line);\n'
              '  } on FormatException {\n'
              '    throw WalCorruption(\n'
              '      collection: collection,\n'
              '      lineNumber: index + 1,\n'
              '      line: line,\n'
              '      tornTail: index == lines.length - 1,\n'
              '    );\n'
              '  }\n'
              '  if (record is! Map) {\n'
              '    throw WalCorruption(\n'
              '      collection: collection,\n'
              '      lineNumber: index + 1,\n'
              '      line: line,\n'
              '      tornTail: index == lines.length - 1,\n'
              '    );\n'
              '  }\n'
              '  final slot = jsonEncode(record[\'key\']);\n'
              '  if (record[\'row\'] is Map) {\n'
              '    latest[slot] = <String, Object?>{\n'
              '      for (final entry in record.entries)\n'
              '        \'\${entry.key}\': entry.value,\n'
              '    };\n'
              '  } else {\n'
              '    latest.remove(slot);\n'
              '  }\n'
              '}\n'
              'return (latest, records);',
            ),
        ),
        Method(
          (m) => m
            ..name = '_writeLatest'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Rewrites [segment] as [latest] alone, swapped in atomically '
              'through a scratch file and a rename.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'segment'
                  ..type = refer('File'),
              ),
              Parameter(
                (p) => p
                  ..name = 'latest'
                  ..type = refer('Map<String, Map<String, Object?>>'),
              ),
            ])
            ..body = Code(
              'final scratch = File(\'\${segment.path}.tmp\');\n'
              'await scratch.writeAsString(\n'
              '  latest.isEmpty\n'
              '      ? \'\'\n'
              '      : \'\${latest.values.map((record) => jsonEncode(record)).join(\'\\n\')}\\n\',\n'
              '  flush: true,\n'
              ');\n'
              'await scratch.rename(segment.path);',
            ),
        ),
        Method(
          (m) => m
            ..name = '_completeLength'
            ..returns = refer('Future<int>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// The byte length of [segment] up to and including its last '
              'newline: the end of its last complete record, or zero when it '
              'has no newline at all.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'segment'
                  ..type = refer('File'),
              ),
            )
            ..body = Code(
              'final reader = await segment.open();\n'
              'try {\n'
              '  var end = await reader.length();\n'
              '  while (end > 0) {\n'
              '    final start = end > _chunkBytes ? end - _chunkBytes : 0;\n'
              '    await reader.setPosition(start);\n'
              '    final chunk = await reader.read(end - start);\n'
              '    for (var index = chunk.length - 1; index >= 0; index--) {\n'
              '      if (chunk[index] == 0x0A) return start + index + 1;\n'
              '    }\n'
              '    end = start;\n'
              '  }\n'
              '  return 0;\n'
              '} finally {\n'
              '  await reader.close();\n'
              '}',
            ),
        ),
        Method(
          (m) => m
            ..name = '_isLive'
            ..returns = refer('Future<bool>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Whether [slot]\'s newest record is a live row.\n'
              '///\n'
              '/// The segment is walked backwards from its tail and the walk '
              'stops at the key\'s newest record, so erasing a key that was '
              'just written reads one record, not the whole segment. A line '
              'that does not decode is skipped rather than thrown, so this '
              'answers a bool even on a corrupt segment.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'slot'
                  ..type = refer('String'),
              ),
            ])
            ..body = Code(
              'final segment = _segment(collection);\n'
              'if (!segment.existsSync()) return false;\n'
              'var live = false;\n'
              'await _walkBackwards(segment, (line) {\n'
              '  final Object? record;\n'
              '  try {\n'
              '    record = jsonDecode(line);\n'
              '  } on FormatException {\n'
              '    return false;\n'
              '  }\n'
              '  if (record is! Map || jsonEncode(record[\'key\']) != slot) {\n'
              '    return false;\n'
              '  }\n'
              '  live = record[\'row\'] is Map;\n'
              '  return true;\n'
              '});\n'
              'return live;',
            ),
        ),
        Method(
          (m) => m
            ..name = '_walkBackwards'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Calls [visit] on [segment]\'s lines from the last to the '
              'first, stopping as soon as it returns true.\n'
              '///\n'
              '/// A line is decoded leniently: bytes that are not valid UTF-8 '
              'become replacement characters instead of throwing, so the '
              'visitor decides what to do with an undecodable line.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'segment'
                  ..type = refer('File'),
              ),
              Parameter(
                (p) => p
                  ..name = 'visit'
                  ..type = refer('bool Function(String line)'),
              ),
            ])
            ..body = Code(
              'final reader = await segment.open();\n'
              'try {\n'
              '  var end = await reader.length();\n'
              '  final pending = <int>[];\n'
              '  while (end > 0) {\n'
              '    final start = end > _chunkBytes ? end - _chunkBytes : 0;\n'
              '    await reader.setPosition(start);\n'
              '    final chunk = await reader.read(end - start);\n'
              '    for (var index = chunk.length - 1; index >= 0; index--) {\n'
              '      if (chunk[index] != 0x0A) {\n'
              '        pending.add(chunk[index]);\n'
              '        continue;\n'
              '      }\n'
              '      if (pending.isEmpty) continue;\n'
              '      if (visit(\n'
              '        utf8.decode(pending.reversed.toList(), allowMalformed: true),\n'
              '      )) {\n'
              '        return;\n'
              '      }\n'
              '      pending.clear();\n'
              '    }\n'
              '    end = start;\n'
              '  }\n'
              '  if (pending.isNotEmpty) {\n'
              '    visit(utf8.decode(\n'
              '      pending.reversed.toList(),\n'
              '      allowMalformed: true,\n'
              '    ));\n'
              '  }\n'
              '} finally {\n'
              '  await reader.close();\n'
              '}',
            ),
        ),
        Method(
          (m) => m
            ..name = '_segment'
            ..returns = refer('File')
            ..docs.add('/// The segment file [collection] appends to.')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code('return File(\'\$directoryPath/\$collection.wal\');'),
        ),
      ]),
  );

  /// The typed failure a corrupt segment line raises (issue #418): a torn
  /// tail is reported, never silently skipped.
  Class _walCorruption() => Class(
    (b) => b
      ..name = 'WalCorruption'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('Exception'))
      ..docs.add(
        '/// A segment line that is not a decodable record.\n'
        '///\n'
        '/// [tornTail] is true when the offending line is the last one: a '
        'crash mid-append leaves a half-written record there, which is a '
        'different story from corruption in the middle of the log.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'collection'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = 'lineNumber'
            ..modifier = FieldModifier.final$
            ..type = refer('int'),
        ),
        Field(
          (f) => f
            ..name = 'line'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = 'tornTail'
            ..modifier = FieldModifier.final$
            ..type = refer('bool'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'lineNumber'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'line'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'tornTail'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toString'
            ..returns = refer('String')
            ..annotations.add(refer('override'))
            ..body = Code(
              "return 'WalCorruption(\$collection, line \$lineNumber'\n"
              "    '\${tornTail ? ', torn tail' : ''}): \$line';",
            ),
        ),
      ),
  );

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';
const String _zorphyAnnotationUrl =
    'package:zorphy_annotation/zorphy_annotation.dart';

/// The emitted rows module, relative to the emitted package root.
const String _rowsModule = 'lib/src/persistence/persistent_rows.dart';

/// The sibling import the persistent adapters use for [_rowsModule].
const String _rowsImport = 'persistent_rows.dart';
