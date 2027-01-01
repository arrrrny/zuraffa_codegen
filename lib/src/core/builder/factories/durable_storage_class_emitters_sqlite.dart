part of 'durable_storage_factory.dart';

extension _DurableStorageSplitEmitters on DurableStorageFactory {
  /// Splits the sqlite emission into a root + three part files (see
  /// [DurableStorageFactory.emitSqliteDurableStorageFiles]). Throws if the
  /// engine method set ever gains a member the buckets below don't cover, so a
  /// new engine method can't silently land in the wrong file.
  ///
  /// Layout (mixin chaining, so a part can call the WAL path it doesn't
  /// declare itself):
  /// - root: header/imports/parts, the private state base (fields only), and
  ///   the `SqliteDurableStorage` facade (`open`/`close`/`database`);
  /// - task_records.dart: `_Helpers` (the engine primitives every mixin calls)
  ///   + `_TaskPart` (task CRUD / claims / leases);
  /// - wal_and_idempotency.dart: `_JournalWalPart` (journal + idempotency plus
  ///   the WAL append/replay/rewrite path);
  /// - sync_outbox.dart: `_OutboxPart` (the outbox + its cursor) and the
  ///   single-owner arbiter statics as top-level functions (a mixin cannot
  ///   hold `static`).
  ///
  /// Every emitted file is `<= 600` LOC (target 200-500); the public API is
  /// unchanged — the facade stays the exported class with the same members.
  Map<String, String> _buildSqliteSplitFiles(String coreVersion) {
    final engine = _engineMethods(DurableStorageBackend.sqlite);
    final walEngine = <Method>[
      for (final m in engine)
        if (_walEngineMethodNames.contains(m.name)) m,
    ];
    final topLevelStatics = <Method>[
      for (final m in engine)
        if (_topLevelStaticMethodNames.contains(m.name) &&
            !_sharedTopLevelStaticNames.contains(m.name))
          _asTopLevel(m),
    ];
    // The shared projection core and the shared arbiter statics are emitted
    // ONCE in durable_shared.dart and mixed/imported by both facades; they
    // must not also be emitted per-backend (zuraffa_codegen#2282).
    final sharedProjection = <Method>[
      for (final m in engine)
        if (_sharedProjectionMethodNames.contains(m.name)) m,
    ];
    final sharedStatics = <Method>[
      for (final m in engine)
        if (_sharedTopLevelStaticNames.contains(m.name)) m,
    ];
    // The helpers bucket is everything that is neither the WAL path, nor a
    // shared core member, nor a per-backend static: the primitives every
    // mixin calls. (SQLite emits no `_apply` after #2098 — its replay is
    // SQL-backed.) They live on the shared `_Helpers` mixin so the root stays
    // a thin facade over the parts.
    final helperMethods = <Method>[
      for (final m in engine)
        if (!_walEngineMethodNames.contains(m.name) &&
            !_topLevelStaticMethodNames.contains(m.name) &&
            !_sharedTopLevelStaticNames.contains(m.name) &&
            !_sharedProjectionMethodNames.contains(m.name))
          m,
    ];
    final bucketedNames = <String>{
      for (final m in engine)
        if (_walEngineMethodNames.contains(m.name) ||
            _topLevelStaticMethodNames.contains(m.name) ||
            !_walEngineMethodNames.contains(m.name) &&
                !_topLevelStaticMethodNames.contains(m.name))
          m.name!,
      ...sharedProjection.map((m) => m.name!),
      ...sharedStatics.map((m) => m.name!),
    };
    if (bucketedNames.length != engine.length) {
      throw StateError(
        'sqlite split: engine methods not bucketed exactly once '
        '(${engine.length} methods, ${bucketedNames.length} bucketed)',
      );
    }

    String withHeader(String content) =>
        '${_header(DurableStorageBackend.sqlite, coreVersion)}\n\n$content';

    return <String, String>{
      'durable_shared.dart':
          '${_sharedLibraryHeader(coreVersion)}\n\n${CodeBuilderFactory.emit(emitDurableSharedLibrary())}',
      'sqlite_durable_storage.dart': withHeader(
        CodeBuilderFactory.emit(_splitRoot(coreVersion)),
      ),
      'sqlite_durable_storage/task_records.dart': withHeader(
        CodeBuilderFactory.emit(
          _splitPart('../sqlite_durable_storage.dart', [
            _helpersMixin(helperMethods),
            _taskMixin(coreVersion),
          ]),
        ),
      ),
      'sqlite_durable_storage/wal_and_idempotency.dart': withHeader(
        CodeBuilderFactory.emit(
          _splitPart('../sqlite_durable_storage.dart', [
            _journalWalPartMixin(
              walEngine,
              idempotencyMethods: _idempotencyMethods(
                DurableStorageBackend.sqlite,
              ),
              journalMethods: _journalMethods(DurableStorageBackend.sqlite),
            ),
          ]),
        ),
      ),
      'sqlite_durable_storage/sync_outbox.dart': withHeader(
        CodeBuilderFactory.emit(
          _splitPart('../sqlite_durable_storage.dart', [
            _outboxPartMixin(
              outboxMethods: _outboxMethods(DurableStorageBackend.sqlite),
            ),
            // The single-owner arbiter statics move to library level (a mixin
            // cannot hold `static`); they live here to keep the journal part
            // under the 600-LOC ceiling.
            ...topLevelStatics,
          ]),
        ),
      ),
    };
  }

  /// The root library: imports, part directives, the private state base
  /// (fields only) and the facade class (`open`/`close`/`database`).
  Library _splitRoot(String coreVersion) {
    final facade = Class(
      (b) => b
        ..name = 'SqliteDurableStorage'
        ..modifier = ClassModifier.final$
        ..docs.addAll(_classDocs(DurableStorageBackend.sqlite))
        ..extend = refer('_SqliteDurableStorageBase')
        ..mixins.addAll(<Reference>[
          refer('_Helpers'),
          refer('_JournalWalPart'),
          refer('_TaskPart'),
          refer('_OutboxPart'),
        ])
        ..implements.addAll(<Reference>[
          refer('ZfaTaskStorage'),
          refer('ZfaIdempotencyStorage'),
          refer('ZfaJournalStorage'),
          refer('ZfaOutboxStorage'),
          refer('ZfaJournalStorageDurability'),
        ])
        ..constructors.add(Constructor((c) => c..name = '_'))
        ..methods.addAll(<Method>[
          _openMethod('SqliteDurableStorage', DurableStorageBackend.sqlite),
          _closeMethod(DurableStorageBackend.sqlite),
          _fsyncMethod(DurableStorageBackend.sqlite),
          _databaseGetter(),
        ]),
    );
    return Library(
      (lib) => lib
        ..directives.addAll(
          DurableStorageFactory.importUrisFor(DurableStorageBackend.sqlite)
              .map(Directive.import)
              .toList(growable: false),
        )
        ..directives.addAll(<Directive>[
          Directive.import('durable_shared.dart'),
          Directive.part('sqlite_durable_storage/task_records.dart'),
          Directive.part('sqlite_durable_storage/wal_and_idempotency.dart'),
          Directive.part('sqlite_durable_storage/sync_outbox.dart'),
        ])
        ..body.addAll(<Spec>[_splitBase(), facade]),
    );
  }

  /// The private state base: every instance field (the two former static
  /// constants become instance finals so the mixin parts reach them
  /// unqualified; no static method reads them). It carries no constructor and
  /// no methods — the facade's private `._()` implicitly calls the base's
  /// default, and all behaviour lives in the mixins.
  Class _splitBase() => Class(
    (b) => b
      ..name = '_SqliteDurableStorageBase'
      ..docs.add(
        '/// The shared state of [SqliteDurableStorage], hoisted out of the '
        'facade so the emission splits into a root plus part files '
        '(#1864/#1868). The projection state and primitives come from the '
        'shared `DurableProjectionCore` (durable_shared.dart, #2282); this '
        'base carries only the backend-specific fields and mixes the core '
        'in. The mixins constrain on this base.',
      )
      ..mixins.addAll(<Reference>[refer('DurableProjectionCore')])
      ..fields.addAll(<Field>[
        for (final f in _fields(DurableStorageBackend.sqlite))
          if (!f.static && !_sharedProjectionFields.contains(f.name)) f,
        _finalField('_schemaVersion', 'int', '1'),
        _finalField('_cursorRecordId', 'String', "'pull'"),
      ]),
  );

  Library _splitPart(String partOf, List<Spec> body) => Library(
    (lib) => lib
      ..directives.add(Directive.partOf(partOf))
      ..body.addAll(body),
  );

  /// The engine primitives every mixin calls (task_records.dart).
  ///
  /// The group methods carry an `override` annotation (they implement the four
  /// storage interfaces in the single-file emission); a mixin constrained on
  /// the state base declares no such supertype, so the annotation is stripped
  /// here — the facade still implements the interfaces through these mixins,
  /// and the single-file emission keeps the annotations.
  Mixin _helpersMixin(List<Method> helpers) => Mixin(
    (m) => m
      ..name = '_Helpers'
      ..on = refer('_SqliteDurableStorageBase')
      ..docs.add(
        '/// The engine primitives every part calls: the WAL-free core '
        'engine methods.',
      )
      ..methods.addAll(<Method>[...helpers].map(_withoutOverride)),
  );

  /// The task CRUD / claims / leases mixin (task_records.dart).
  ///
  /// Chained on `_JournalWalPart` so the append calls it makes resolve to the
  /// WAL path declared there.
  Mixin _taskMixin(String coreVersion) => Mixin(
    (m) => m
      ..name = '_TaskPart'
      ..on = refer('_JournalWalPart')
      ..docs.add('/// Task records: CRUD, claims and leases.')
      ..methods.addAll(
        <Method>[
          ..._taskMethods(DurableStorageBackend.sqlite),
          _tryAcquireMethod(DurableStorageBackend.sqlite, coreVersion),
        ].map(_withoutOverride),
      ),
  );

  /// The journal + idempotency part mixin (wal_and_idempotency.dart).
  ///
  /// Chained on `_Helpers` so the append/replay/rewrite primitives it calls
  /// resolve, and it declares the WAL path the task/outbox parts chain onto.
  Mixin _journalWalPartMixin(
    List<Method> engineMethods, {
    required List<Method> idempotencyMethods,
    required List<Method> journalMethods,
  }) => Mixin(
    (m) => m
      ..name = '_JournalWalPart'
      ..on = refer('_Helpers')
      ..docs.add(
        '/// Journal, idempotency and the WAL append/replay/rewrite path.',
      )
      ..methods.addAll(
        <Method>[
          ...idempotencyMethods,
          ...journalMethods,
          ...engineMethods,
        ].map(_withoutOverride),
      ),
  );

  /// The outbox + cursor part mixin (sync_outbox.dart).
  ///
  /// Chained on `_JournalWalPart` so the append/rewrite calls it makes
  /// resolve. `_outboxMethods()` already carries the cursor methods, so none
  /// are added here.
  Mixin _outboxPartMixin({required List<Method> outboxMethods}) => Mixin(
    (m) => m
      ..name = '_OutboxPart'
      ..on = refer('_JournalWalPart')
      ..docs.add('/// The sync outbox, its cursor and the row mapping.')
      ..methods.addAll(<Method>[...outboxMethods].map(_withoutOverride)),
  );

  /// A method copy without the `override` annotation (for mixins/the base,
  /// which cannot override the interfaces they only help the facade implement).
  Method _withoutOverride(Method m) => Method(
    (m2) => m2
      ..name = m.name
      ..returns = m.returns
      ..requiredParameters.addAll(m.requiredParameters)
      ..optionalParameters.addAll(m.optionalParameters)
      ..modifier = m.modifier
      ..docs.addAll(m.docs)
      ..annotations.addAll(
        m.annotations.where((a) => !(a is Reference && a.symbol == 'override')),
      )
      ..types.addAll(m.types)
      ..body = m.body,
  );

  /// A static method as a library-level function: a mixin cannot hold
  /// `static`, so the arbiter moves to top level with the body unchanged
  /// (they are pure statics — no instance access).
  Method _asTopLevel(Method m) => Method(
    (m2) => m2
      ..name = m.name
      ..returns = m.returns
      ..requiredParameters.addAll(m.requiredParameters)
      ..optionalParameters.addAll(m.optionalParameters)
      ..modifier = m.modifier
      ..docs.addAll(m.docs)
      ..annotations.addAll(m.annotations)
      ..types.addAll(m.types)
      ..body = m.body,
  );
}
