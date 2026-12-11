/// Builds the store-binding specs: the `<Entity>Repository` implementation that
/// answers through a `ZfaStoreAdapter<T>`, and the DI registration that binds
/// the entity's descriptor and resolves the generated persistence adapter
/// (zuraffa_codegen#231).
///
/// The gap this closes: `zfa make` emitted a repository *contract* and nothing
/// that bound it to the v8 store, so every consumer app hand-wrote the glue
/// between "I declared an entity" and "its data lives in a `ZfaStore`, is
/// persisted by a generated adapter, and syncs through the outbox".
///
/// Three axes, each independent:
///
///  * the data source takes `ZfaStoreAdapter<T>` — never a concrete datasource,
///    so `ZFA005` stays satisfied and the app chooses the mechanism;
///  * `ZfaStoreAdapter<T>` carries `read` / `readAll` / `decode` / `upsert` /
///    `patch` / `delete` only (`zuraffa_core` 8.0.0-dev.14/15). `query` /
///    `watch` / `load` are the *generated adapter's* extras
///    (`SqliteStoreDataSource`, `FileWalStoreDataSource`), so the registration
///    unit calls `load()` on the concrete adapter it constructs while the data
///    source answers `query` from the store-bound `ZfaQuery` it is handed;
///  * every write reports through `Result`, and a missing row is
///    `AppFailure.notFound(code: 'store.missing')` — never a throw.
library;

import 'package:code_builder/code_builder.dart';

import '../shared/zfa_references.dart';

/// The persistence mechanism a `--persistence=<name>` axis selects.
///
/// The names are the flag's values, and each one names a store adapter the
/// emitted `zuraffa` facade exports (ZCG-011), so the registration resolves a
/// real class rather than a name this generator invented.
enum StorePersistence {
  /// `SqliteStoreDataSource<T>` — durable rows behind the sqlite driver.
  sqlite('SqliteStoreDataSource', requiresRows: true),

  /// `FileWalStoreDataSource<T>` — durable rows behind the append-only WAL.
  fileWal('FileWalStoreDataSource', requiresRows: true),

  /// `InMemoryStoreDataSource<T>` — reactive, process-lifetime only.
  inMemory('InMemoryStoreDataSource', requiresRows: false);

  const StorePersistence(this.adapterClassName, {required this.requiresRows});

  /// The adapter class the registration constructs.
  final String adapterClassName;

  /// Whether the adapter needs a `PersistentStoreRows` driver.
  ///
  /// The two durable mechanisms read and write wire maps through the seam; the
  /// in-memory one keeps them in its store and has nothing to persist.
  final bool requiresRows;

  /// Parses a `--persistence=<name>` value.
  ///
  /// An unknown name is a `FormatException` — the CLI maps it onto a usage
  /// error — never a silently defaulted mechanism: a wrong persistence choice
  /// is a data-loss bug, not a cosmetic default.
  static StorePersistence parse(String value) {
    for (final mechanism in values) {
      if (mechanism.name == value) return mechanism;
    }
    throw FormatException(
      'unknown persistence "$value" (expected '
      '${values.map((mechanism) => mechanism.name).join(', ')})',
    );
  }
}

/// Builds the store-bound data source and its DI registration.
abstract final class StoreBindingFactory {
  /// The `<Entity>Repository` implementation answered by a store adapter.
  ///
  /// [sync] adds the outbox axis: every write enqueues the change it applied
  /// under the context's trace id. An update enqueues
  /// `<Entity>Patch.diff(prior, next)`; a create enqueues the entity's own wire
  /// decoded as a patch (`<Entity>Patch.fromWire(next.toWire())`), because
  /// there is no prior row to diff against. A write that changed nothing
  /// enqueues nothing. When the enqueue fails the adapter write is rolled back
  /// (a created row is deleted, an updated one restored), so an `Err` always
  /// means nothing changed locally.
  ///
  /// A delete still enqueues nothing: the outbox carries `ZorphyPatch`es and
  /// the kernel has no tombstone patch form, so a plane removal cannot be
  /// expressed through it (zuraffa_codegen#411).
  static Class dataSource(String entityType, {bool sync = false}) {
    final patchType = '${entityType}Patch';
    return Class(
      (b) => b
        ..name = 'Store${entityType}DataSource'
        ..modifier = ClassModifier.final$
        ..implements.add(refer('${entityType}Repository'))
        ..docs.add(
          '/// The store-bound `$entityType` repository: every read and write\n'
          '/// answers through a `ZfaStoreAdapter<$entityType>`, so the app\n'
          '/// chooses the mechanism and the repository never names one.',
        )
        ..constructors.add(_constructor(entityType, sync: sync))
        ..fields.addAll([
          Field(
            (f) => f
              ..name = 'adapter'
              ..modifier = FieldModifier.final$
              ..type = refer('ZfaStoreAdapter<$entityType>'),
          ),
          if (sync)
            Field(
              (f) => f
                ..name = '_outbox'
                ..modifier = FieldModifier.final$
                ..type = refer('ZfaSyncOutbox<$entityType, Object>?'),
            ),
          Field(
            (f) => f
              ..name = '_changes'
              ..modifier = FieldModifier.final$
              ..type = refer('StreamController<void>')
              ..assignment = const Code('StreamController<void>.broadcast()'),
          ),
        ])
        ..methods.addAll([
          getById(entityType),
          query(entityType),
          watch(entityType),
          save(entityType, patchType, sync: sync),
          patch(entityType, sync: sync),
          _delete(entityType),
          _snapshot(entityType),
          notify(),
          dispose(),
        ]),
    );
  }

  /// The `register<Entity>` DI unit that binds the descriptor and keeps the
  /// generated [mechanism] adapter on the container.
  ///
  /// The durable mechanisms hydrate the persisted rows with the adapter's own
  /// `load()` and fail loudly when that hydration reports an `Err`: a
  /// registration that silently serves an empty store is the failure this
  /// artifact exists to prevent.
  ///
  /// An adapter a previous registration (or `run(storeAdapters:)`) already
  /// hydrated is REUSED, never rebuilt: two adapters over one set of rows is
  /// the defect zuraffa_codegen#393 closes.
  ///
  /// [sync] threads the outbox axis through the registration: the unit takes
  /// an optional `ZfaSyncOutbox<Entity, Object>` and registers it on the
  /// container, so an app that wires itself through the registration can
  /// resolve the outbox without constructing it by hand.
  static Method registration(
    String entityType,
    StorePersistence mechanism, {
    bool sync = false,
  }) {
    final arguments = mechanism.requiresRows
        ? 'container.requireStore(), $entityType.descriptor, rows: rows'
        : 'container.requireStore(), $entityType.descriptor';
    final adapterLines = <String>[
      'final adapter = ${mechanism.adapterClassName}<$entityType>(',
      '  $arguments',
      ');',
      if (mechanism.requiresRows) ...[
        'final hydrated = await adapter.load();',
        'final failure = hydrated.errorOrNull;',
        'if (failure != null) {',
        "  throw StateError('$entityType registration could not hydrate its "
            "store: \${failure.message}');",
        '}',
      ],
      'container.registerStoreAdapter(adapter);',
    ];
    final lines = <String>[
      'container.registry.register($entityType.descriptor);',
      'if (container.storeAdapter<$entityType>($entityType.descriptor) == '
          'null) {',
      for (final line in adapterLines) '  $line',
      '}',
      if (sync) ...[
        'if (outbox != null) {',
        '  container.registerSyncOutbox($entityType.descriptor, outbox);',
        '}',
      ],
    ];
    // A list joined with newlines, not a StringBuffer: AGENTS rule 2 bans
    // StringBuffer anywhere under lib/ (code_builder is the only emitter), and
    // the join reproduces exactly the bytes the buffer accumulated.
    final docs = <String>[
      '/// Registers `$entityType` with [container]: the descriptor is bound and\n'
          '/// its `${mechanism.adapterClassName}<$entityType>` adapter is resolved\n'
          '/// once and kept on the container.\n'
          '///\n'
          '/// An adapter a previous registration (or `run(storeAdapters:)`)\n'
          '/// already hydrated is reused, never rebuilt.',
      if (sync)
        '///\n'
            '/// The optional `outbox` enables the sync axis: it is registered on\n'
            '/// the container for the app to resolve.',
    ].join('\n');
    return Method(
      (b) => b
        ..name = 'register$entityType'
        ..returns = refer(mechanism.requiresRows ? 'Future<void>' : 'void')
        ..modifier = mechanism.requiresRows ? MethodModifier.async : null
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'container'
              ..type = refer('ZfaContainer'),
          ),
        )
        ..optionalParameters.addAll([
          if (mechanism.requiresRows)
            Parameter(
              (p) => p
                ..name = 'rows'
                ..named = true
                ..required = true
                ..type = refer('PersistentStoreRows'),
            ),
          if (sync)
            Parameter(
              (p) => p
                ..name = 'outbox'
                ..named = true
                ..type = refer('ZfaSyncOutbox<$entityType, Object>?'),
            ),
        ])
        ..docs.add(docs.toString())
        ..body = Code(lines.join('\n')),
    );
  }

  /// The `getById` method: the adapter read, folded onto `Result`.
  static Method getById(String entityType) => Method(
    (b) => b
      ..name = 'getById'
      ..returns = ZfaReferences.future(ZfaReferences.result(entityType))
      ..modifier = MethodModifier.async
      ..annotations.add(refer('override'))
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'id'
            ..type = refer('String'),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = ZfaReferences.zfaContext(),
        ),
      ])
      ..body = Code(
        'final result = await adapter.read(id);\n'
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

  /// The `query` method: the store-bound query the contract hands in.
  static Method query(String entityType) => Method(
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
      ..body = const Code('return _snapshot(query);'),
  );

  /// The `watch` method: the snapshot on listen, and again after every write
  /// this data source performs.
  static Method watch(String entityType) => Method(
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

  /// The `save` method: upsert, then (with `--sync`) the outbox delta.
  static Method save(
    String entityType,
    String patchType, {
    required bool sync,
  }) {
    final previous = sync
        ? 'final previous = await adapter.read(key);\n'
              'final $entityType? prior;\n'
              'switch (previous) {\n'
              '  case Ok(:final value):\n'
              '    prior = value;\n'
              '  case Err(:final failure):\n'
              '    return Result<$entityType, AppFailure>.err(failure);\n'
              '}\n'
        : '';
    final enqueue = sync
        ? 'final outbox = _outbox;\n'
              'if (outbox != null) {\n'
              '  try {\n'
              '    final patch = prior == null\n'
              '        ? $patchType.fromWire(value.toWire()).getOrThrow()\n'
              '        : $patchType.diff(prior, value);\n'
              '    if (patch.isNotEmpty) {\n'
              '      await outbox.enqueue(\n'
              '        key,\n'
              '        patch,\n'
              '        requestId: ctx.traceId,\n'
              '        context: ctx,\n'
              '      );\n'
              '    }\n'
              '  } on Object catch (error, stackTrace) {\n'
              '    if (prior == null) {\n'
              '      await adapter.delete(key);\n'
              '    } else {\n'
              '      await adapter.upsert(prior);\n'
              '    }\n'
              '    _notify();\n'
              '    return Result<$entityType, AppFailure>.err(\n'
              '      AppFailure.from(error, stackTrace),\n'
              '    );\n'
              '  }\n'
              '}\n'
        : '';
    return Method(
      (b) => b
        ..name = 'save'
        ..returns = ZfaReferences.future(ZfaReferences.result(entityType))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'entity'
              ..type = refer(entityType),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          'final key = $entityType.descriptor.zfaPrincipalKeyOf(entity);\n'
          '$previous'
          'final saved = await adapter.upsert(entity);\n'
          'switch (saved) {\n'
          '  case Ok(:final value):\n'
          '$enqueue'
          '    _notify();\n'
          '    return Result<$entityType, AppFailure>.ok(value);\n'
          '  case Err(:final failure):\n'
          '    return Result<$entityType, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// The `patch` method: the adapter applies the delta, and `--sync` queues
  /// that same delta when it changed anything.
  ///
  /// The prior row is read first so a failed enqueue can restore it: the
  /// adapter write happens before the outbox write, and an `Err` must not
  /// leave the local row changed with nothing queued.
  static Method patch(String entityType, {required bool sync}) {
    final prior = sync
        ? 'final previous = await adapter.read(id);\n'
              'final $entityType? prior;\n'
              'switch (previous) {\n'
              '  case Ok(:final value):\n'
              '    prior = value;\n'
              '  case Err(:final failure):\n'
              '    return Result<$entityType, AppFailure>.err(failure);\n'
              '}\n'
        : '';
    final enqueue = sync
        ? 'final outbox = _outbox;\n'
              'if (outbox != null && delta.isNotEmpty) {\n'
              '  try {\n'
              '    await outbox.enqueue(\n'
              '      id,\n'
              '      delta,\n'
              '      requestId: ctx.traceId,\n'
              '      context: ctx,\n'
              '    );\n'
              '  } on Object catch (error, stackTrace) {\n'
              '    if (prior != null) {\n'
              '      await adapter.upsert(prior);\n'
              '    }\n'
              '    _notify();\n'
              '    return Result<$entityType, AppFailure>.err(\n'
              '      AppFailure.from(error, stackTrace),\n'
              '    );\n'
              '  }\n'
              '}\n'
        : '';
    return Method(
      (b) => b
        ..name = 'patch'
        ..returns = ZfaReferences.future(ZfaReferences.result(entityType))
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'id'
              ..type = refer('String'),
          ),
          Parameter(
            (p) => p
              ..name = 'delta'
              ..type = ZfaReferences.zorphyPatch(entityType),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = ZfaReferences.zfaContext(),
          ),
        ])
        ..body = Code(
          '$prior'
          'final result = await adapter.patch(id, delta);\n'
          'switch (result) {\n'
          '  case Ok(:final value):\n'
          '$enqueue'
          '    _notify();\n'
          '    return Result<$entityType, AppFailure>.ok(value);\n'
          '  case Err(:final failure):\n'
          '    return Result<$entityType, AppFailure>.err(failure);\n'
          '}',
        ),
    );
  }

  /// Notifies every live `watch` subscription.
  static Method notify() => Method(
    (b) => b
      ..name = '_notify'
      ..returns = refer('void')
      ..body = const Code(
        'if (_changes.isClosed) return;\n'
        '_changes.add(null);',
      ),
  );

  /// Closes the mutation stream; a disposed data source serves no watchers.
  static Method dispose() => Method(
    (b) => b
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..body = const Code('return _changes.close();'),
  );

  /// The constructor: the adapter is the only mechanism seam.
  ///
  /// The outbox is a named optional so a `--sync` data source is still
  /// constructible without one — a read-only host wires the adapter alone.
  static Constructor _constructor(String entityType, {required bool sync}) =>
      Constructor(
        (c) => c
          ..requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'adapter'
                ..toThis = true,
            ),
          )
          ..optionalParameters.addAll([
            if (sync)
              Parameter(
                (p) => p
                  ..name = 'outbox'
                  ..named = true
                  ..type = refer('ZfaSyncOutbox<$entityType, Object>?'),
              ),
          ])
          ..initializers.addAll([if (sync) const Code('_outbox = outbox')]),
      );

  /// The `delete` method: the adapter removes the row and reports the outcome.
  static Method _delete(String entityType) => Method(
    (b) => b
      ..name = 'delete'
      ..returns = ZfaReferences.future(ZfaReferences.result('void'))
      ..modifier = MethodModifier.async
      ..annotations.add(refer('override'))
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'id'
            ..type = refer('String'),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = ZfaReferences.zfaContext(),
        ),
      ])
      ..body = Code(
        'final result = await adapter.delete(id);\n'
        'switch (result) {\n'
        '  case Ok():\n'
        '    _notify();\n'
        '    return Result<void, AppFailure>.ok(null);\n'
        '  case Err(:final failure):\n'
        '    return Result<void, AppFailure>.err(failure);\n'
        '}',
      ),
  );

  /// The one place a query is evaluated, so `query` and `watch` cannot drift.
  static Method _snapshot(String entityType) => Method(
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
