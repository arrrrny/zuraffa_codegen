part of 'store_binding_factory.dart';

extension StoreBindingReadEmitters on StoreBindingFactory {
  /// The point read: the adapter read, folded onto `Result`.
  ///
  /// For a composite key the parameter is the entity's whole key record, and
  /// the store is addressed with its components map — the shape a written row
  /// is keyed by ([ZfaStoreAdapter] digests `Map<String, Object?>` keys, and
  /// refuses a record).
  Method pointRead(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) {
    final argument = key.composite ? '_storeKey(id)' : 'id';
    return Method(
      (b) => b
        ..name = key.readName
        ..returns = ZfaReferences.future(ZfaReferences.result(entityType))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'id'
              ..type = refer(key.type),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          'final abort = ctx.abortFailure;\n'
          'if (abort != null) return Result.err(abort);\n'
          'final result = await adapter.read($argument);\n'
          'switch (result) {\n'
          '  case Ok(:final value):\n'
          '    if (value != null) {\n'
          '      return Result<$entityType, AppFailure>.ok(value);\n'
          '    }\n'
          '    return Result<$entityType, AppFailure>.err(\n'
          '      AppFailure.notFound(\n'
          "        message: 'No $entityType is stored under \$id',\n"
          "        code: 'store.missing',\n"
          '      ),\n'
          '    );\n'
          '  case Err(:final failure):\n'
          '    return Result<$entityType, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// The components map a composite key record addresses the store with.
  ///
  /// A record has no canonical key form, so it is destructured into the same
  /// `Map<String, Object?>` the descriptor's `encodeKey` produces for a written
  /// row; a partial key cannot even reach this method (the record type requires
  /// every named field).
  Method _storeKey(EntityKey key) => Method(
    (b) => b
      ..name = '_storeKey'
      ..returns = refer('Map<String, Object?>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer(key.type),
        ),
      )
      ..body = Code(
        'return <String, Object?>{\n'
        '${key.components.map((component) => "  '$component': key.$component,\n").join()}'
        '};',
      ),
  );

  /// The `query` method: the store-bound query the contract hands in.
  Method query(String entityType) => Method(
    (b) => b
      ..name = 'query'
      ..returns = ZfaReferences.future(
        ZfaReferences.result('List<$entityType>'),
      )
      ..modifier = MethodModifier.async
      ..annotations.add(refer('override'))
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = ZfaReferences.zfaQuery(entityType),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = ZfaReferences.zfaContext(),
        ),
      ])
      ..body = const Code(
        'final abort = ctx.abortFailure;\n'
        'if (abort != null) return Result.err(abort);\n'
        'return _snapshot(query);',
      ),
  );

  /// The `watch` method: the snapshot on listen, and again after every write
  /// this data source performs.
  Method watch(String entityType) => Method(
    (b) => b
      ..name = 'watch'
      ..returns = ZfaReferences.stream(
        ZfaReferences.result('List<$entityType>'),
      )
      ..annotations.add(refer('override'))
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = ZfaReferences.zfaQuery(entityType),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = ZfaReferences.zfaContext(),
        ),
      ])
      ..body = Code(
        'final abort = ctx.abortFailure;\n'
        'if (abort != null) {\n'
        '  return Stream<Result<List<$entityType>, AppFailure>>.value(\n'
        '    Result.err(abort),\n'
        '  );\n'
        '}\n'
        'final controller = '
        'StreamController<Result<List<$entityType>, AppFailure>>();\n'
        'late final StreamSubscription<void> subscription;\n'
        'controller.onListen = () {\n'
        '  subscription = _changes.stream.listen(\n'
        '    (_) => controller.add(_snapshot(query)),\n'
        '    onDone: () {\n'
        '      controller.close();\n'
        '    },\n'
        '  );\n'
        '  controller.add(_snapshot(query));\n'
        '};\n'
        'controller.onCancel = () => subscription.cancel();\n'
        'return controller.stream;',
      ),
  );

  /// Notifies every live `watch` subscription.
  Method notify() => Method(
    (b) => b
      ..name = '_notify'
      ..returns = refer('void')
      ..body = const Code(
        'if (_changes.isClosed) return;\n'
        '_changes.add(null);',
      ),
  );

  /// Closes the mutation stream; a disposed data source serves no watchers.
  /// Closes the watch controller this data source owns.
  ///
  /// `@override` of the repository contract's lifecycle release: the domain
  /// interface declares `dispose()`, so a watcher is closed through it
  /// (zuraffa_codegen#1338).
  Method dispose() => Method(
    (b) => b
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..annotations.add(refer('override'))
      ..body = const Code('return _changes.close();'),
  );

  /// The one place a query is evaluated, so `query` and `watch` cannot drift.
  Method _snapshot(String entityType) => Method(
    (b) => b
      ..name = '_snapshot'
      ..returns = ZfaReferences.result('List<$entityType>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'query'
            ..type = ZfaReferences.zfaQuery(entityType),
        ),
      )
      ..body = Code(
        'try {\n'
        '  return Result<List<$entityType>, AppFailure>.ok(query.all());\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<List<$entityType>, AppFailure>.err(\n'
        '    AppFailure.from(error, stackTrace),\n'
        '  );\n'
        '}',
      ),
  );
}
