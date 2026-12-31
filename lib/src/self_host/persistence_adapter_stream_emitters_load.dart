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
                          ..body = refer('_store').property('decode').call(
                            [refer('_descriptor'), refer('input')],
                            {
                              'mode': refer('ZorphyWireMode')
                                  .property('strict'),
                            },
                            [refer('T')],
                          ).code,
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

  /// The `_persist` entrypoint every mechanism-backed mutator calls.
  ///
  /// The rows write and its store-key preflight are
  /// [PersistenceAdapterMutationEmitters.persistWriteMethod], beside the
  /// chain that orders them; this keeps the write path one import.
  Method persistMethod(PersistenceMechanism mechanism) =>
      persistWriteMethod(mechanism);
}
