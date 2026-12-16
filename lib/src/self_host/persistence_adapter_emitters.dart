/// The persistent adapter emitters: the adapter class, its descriptor getter,
/// the read/decode members, the atomic conditional write and the patch
/// reconciliation (split out of `PersistenceFactory`).
///
/// The serialized write arms live in
/// `persistence_adapter_mutation_emitters.dart` and the query/stream members in
/// `persistence_adapter_stream_emitters.dart`; this file keeps the entrypoints
/// `emitAdapter` calls, so the adapter surface is one import.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_mutation_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_stream_emitters.dart';

extension PersistenceAdapterEmitters on PersistenceFactory {
  /// The typed adapter class name for [mechanism].
  String adapterClass(PersistenceMechanism mechanism) => switch (mechanism) {
    PersistenceMechanism.inMemory => 'InMemoryStoreDataSource',
    PersistenceMechanism.sqlite => 'SqliteStoreDataSource',
    PersistenceMechanism.fileWal => 'FileWalStoreDataSource',
  };

  /// Emits one `final class <Adapter>StoreDataSource<T extends ZorphyEntityBase>`
  /// implementing `ZfaStoreAdapter<T>`.
  String emitAdapter(String coreVersion, PersistenceMechanism mechanism) {
    final adapterName = adapterClass(mechanism);
    final persistent = mechanism != PersistenceMechanism.inMemory;
    final spec = Library((lib) {
      lib.directives.addAll([
        Directive.import('dart:async'),
        if (persistent) Directive.import(rowsImport),
        Directive.import(zuraffaCoreUrl),
        Directive.import(zorphyAnnotationUrl),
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
                  ..bound = refer('ZorphyEntityBase', zorphyAnnotationUrl),
              ),
            )
            ..implements.add(refer('ZfaStoreAdapter<T>', zuraffaCoreUrl))
            ..docs.add(
              '/// Persistent `$adapterName<T>` adapter (Layer 3 / ZCG-011).',
            )
            ..fields.addAll([
              Field(
                (f) => f
                  ..name = '_store'
                  ..modifier = FieldModifier.final$
                  ..type = refer('ZfaStore', zuraffaCoreUrl),
              ),
              Field(
                (f) => f
                  ..name = '_descriptor'
                  ..modifier = FieldModifier.final$
                  ..type = refer(
                    'ZorphyEntityDescriptor<T>',
                    zorphyAnnotationUrl,
                  ),
              ),
              if (persistent)
                Field(
                  (f) => f
                    ..name = '_rows'
                    ..modifier = FieldModifier.final$
                    ..type = refer('PersistentStoreRows', rowsImport),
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
              if (persistent)
                Field(
                  (f) => f
                    ..name = '_barrier'
                    ..type = refer('Future<void>')
                    ..assignment = Code('Future<void>.value()'),
                ),
              if (persistent)
                Field(
                  (f) => f
                    ..name = '_disposed'
                    ..type = refer('bool')
                    ..assignment = Code('false'),
                ),
            ])
            ..constructors.add(
              Constructor(
                (c) => c
                  ..requiredParameters.addAll([
                    Parameter(
                      (p) => p
                        ..name = 'store'
                        ..type = refer('ZfaStore', zuraffaCoreUrl),
                    ),
                    Parameter(
                      (p) => p
                        ..name = 'descriptor'
                        ..type = refer(
                          'ZorphyEntityDescriptor<T>',
                          zorphyAnnotationUrl,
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
                          ..type = refer('PersistentStoreRows', rowsImport),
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
              descriptorGetter(),
              readMethod(),
              readAllMethod(),
              decodeMethod(),
              upsertMethod(mechanism),
              patchMethod(mechanism),
              compareAndSetMethod(mechanism),
              deleteMethod(mechanism),
              batchMethod(mechanism),
              queryMethod(),
              snapshotMethod(),
              watchMethod(),
              watchQueryMethod(),
              disposeMethod(mechanism),
              notifyMethod(),
              if (persistent) serializedMethod(),
              if (persistent) serializedAllMethod(),
              if (persistent) reconcileMethod(),
              loadMethod(mechanism),
              if (persistent) ...[
                decodeAllMethod(),
                persistMethod(mechanism),
                flushMethod(),
              ],
            ]);
        }),
      );
    });
    return '${header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  Method descriptorGetter() => Method(
    (m) => m
      ..name = 'descriptor'
      ..type = MethodType.getter
      ..returns = refer('ZorphyEntityDescriptor<T>', zorphyAnnotationUrl)
      ..annotations.add(refer('override'))
      ..body = Code('return _descriptor;'),
  );

  Method readMethod() => Method(
    (m) => m
      ..name = 'read'
      ..returns = refer('Future<Result<T?, AppFailure>>', zuraffaCoreUrl)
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

  Method readAllMethod() => Method(
    (m) => m
      ..name = 'readAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..body = Code(
        'return Result<List<T>, AppFailure>.ok(\n'
        '  List<T>.unmodifiable(_store.readAll<T>(_descriptor)),\n'
        ');',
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

  /// The `upsert` arm of [emitAdapter].
  ///
  /// The write itself is
  /// [PersistenceAdapterMutationEmitters.upsertWriteMethod], beside the
  /// per-key chain it rides.
  Method upsertMethod(PersistenceMechanism mechanism) =>
      upsertWriteMethod(mechanism);

  /// The `patch` arm of [emitAdapter].
  ///
  /// The write itself is
  /// [PersistenceAdapterMutationEmitters.patchWriteMethod], beside the
  /// per-key chain it rides.
  Method patchMethod(PersistenceMechanism mechanism) =>
      patchWriteMethod(mechanism);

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
        '    _descriptor.zfaPrincipalKeyOf(written),\n'
        '  );\n'
        '  final T? mirror = _store.read<T>(_descriptor, key);\n'
        '  if (mirror != null) await _persist(mirror);\n'
        '} on Object catch (_) {\n'
        '  // Best effort: the caller answers the patch failure it saw.\n'
        '}',
      ),
  );
}
