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
part 'persistence_adapter_cas_emitters.dart';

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
      ..body = refer('Result<List<T>, AppFailure>')
          .property('ok')
          .call([
            refer('List<T>').property('unmodifiable').call([
              refer('_store').property('readAll').call(
                [refer('_descriptor')],
                {},
                [refer('T')],
              ),
            ]),
          ])
          .returned
          .statement,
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
      ..body = Block.of([
        declareFinal('pool').assign(refer('computePool')).statement,
        Conditional(
          (b) => b
            ..branches.add(
              Branch(
                (br) => br
                  ..condition = Condition.expression(
                    refer('pool').equalTo(literalNull),
                  )
                  ..body = refer('_store')
                      .property('decode')
                      .call(
                        [refer('_descriptor'), refer('raw')],
                        {'mode': refer('ZorphyWireMode').property('strict')},
                        [refer('T')],
                      )
                      .returned
                      .statement,
              ),
            ),
        ),
        declareFinal('outcome')
            .assign(
              refer('pool')
                  .property('run')
                  .call(
                    [
                      refer('raw'),
                      Method(
                        (m) => m
                          ..requiredParameters.add(
                            Parameter((p) => p..name = 'input'),
                          )
                          ..lambda = true
                          ..body = refer('_store')
                              .property('decode')
                              .call(
                                [refer('_descriptor'), refer('input')],
                                {
                                  'mode': refer(
                                    'ZorphyWireMode',
                                  ).property('strict'),
                                },
                                [refer('T')],
                              )
                              .code,
                      ).closure,
                    ],
                    {},
                    [
                      refer('Map<String, Object?>'),
                      refer('Result<T, AppFailure>'),
                    ],
                  )
                  .awaited,
            )
            .statement,
        refer('outcome')
            .property('fold')
            .call([
              Method(
                (m) => m
                  ..requiredParameters.add(
                    Parameter((p) => p..name = 'decoded'),
                  )
                  ..lambda = true
                  ..body = refer('decoded').code,
              ).closure,
              Method(
                (m) => m
                  ..requiredParameters.add(
                    Parameter((p) => p..name = 'failure'),
                  )
                  ..lambda = true
                  ..body = refer('Result<T, AppFailure>')
                      .property('err')
                      .call([refer('failure')])
                      .code,
              ).closure,
            ])
            .returned
            .statement,
      ]),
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
}
