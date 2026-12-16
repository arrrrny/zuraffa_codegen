/// The persistent adapter emitters: the adapter class, its descriptor getter and the read/upsert/patch members (split out of `PersistenceFactory`).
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
              disposeMethod(),
              notifyMethod(),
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

  Method upsertMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'upsert'
      ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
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
        '${mechanism == PersistenceMechanism.inMemory ? '' : '  await _persist(entity);\n'}'
        '  _store.upsert<T>(_descriptor, entity);\n'
        '  _notify();\n'
        '  return Result<T, AppFailure>.ok(entity);\n'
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

  /// The `patch` arm of [emitAdapter].
  ///
  /// The durable write sits inside its own `try`/`catch` (review #193), mirroring
  /// `upsert` and the persistent `delete` arm: a durable-write failure —
  /// `ENOSPC`, `EACCES`, a read-only volume — is a `Result.err` from every arm
  /// of the adapter, never an unhandled throw out of a method declared
  /// `Future<Result<T, AppFailure>>`.
  Method patchMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'patch'
      ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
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
            ..type = refer('ZorphyPatch<T>', zorphyAnnotationUrl),
        ),
      ])
      ..body = Code(
        '${mechanism == PersistenceMechanism.inMemory ? '' : 'final previous = _store.read<T>(_descriptor, key);\n'}'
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
        '${mechanism == PersistenceMechanism.inMemory ? '' : _persistPatchBlock}'
        '_notify();\n'
        'return Result<T, AppFailure>.ok(next);',
      ),
  );

  /// The `compareAndSet` arm of [emitAdapter] — the kernel's atomic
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

  /// The durable-write half of `patch` for the mechanism-backed adapters.
  ///
  /// Kept as a named seam so the emitted arm wraps the write once, in the same
  /// `try`/`catch` shape `upsert` uses (review #193).
  static const String _persistPatchBlock =
      'try {\n'
      '  await _persist(next);\n'
      '} on Object catch (error, stackTrace) {\n'
      '  // Restore the pre-patch state: RAM must never hold a change the\n'
      '  // durable write refused.\n'
      '  if (previous == null) {\n'
      '    _store.delete<T>(_descriptor, key);\n'
      '  } else {\n'
      '    _store.upsert<T>(_descriptor, previous);\n'
      '  }\n'
      '  return Result<T, AppFailure>.err(\n'
      '    AppFailure.storage(\n'
      '      message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
      '      code: \'store.patch.failed\',\n'
      '    ),\n'
      '  );\n'
      '}\n';

  /// The `delete` arm of [emitAdapter].
  ///
  /// The in-memory arm notifies *after* the removal and wraps it, like the
}
