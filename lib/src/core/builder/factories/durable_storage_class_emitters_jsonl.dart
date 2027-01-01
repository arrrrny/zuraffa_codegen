part of 'durable_storage_factory.dart';

extension _DurableStorageJsonlSplitEmitters on DurableStorageFactory {
  /// Splits the jsonl emission into a root + three part files (see
  /// [DurableStorageFactory.emitJsonlDurableStorageFiles]). Throws if the
  /// engine method set ever gains a member the buckets below don't cover, so a
  /// new engine method can't silently land in the wrong file.
  ///
  /// Layout (mixin chaining, so a part can call the WAL path it doesn't
  /// declare itself):
  /// - root: header/imports/parts, the private state base (fields only), and
  ///   the `JsonlDurableStorage` facade (`open`/`close`);
  /// - task_records.dart: `_JsonlHelpers` (the engine primitives every mixin
  ///   calls, incl. `_leaveInFlight`) + `_JsonlTaskPart` (task CRUD / claims /
  ///   leases);
  /// - wal_and_idempotency.dart: `_JsonlJournalWalPart` (idempotency + journal
  ///   plus the WAL append/replay/rewrite path);
  /// - sync_outbox.dart: `_JsonlOutboxPart` (the outbox + its cursor) and the
  ///   single-owner arbiter statics as top-level functions (a mixin cannot
  ///   hold `static`).
  ///
  /// Every emitted file is `<= 600` LOC (target 200-500) and the public API
  /// is unchanged: `JsonlDurableStorage` stays the exported class with the
  /// same members, so this is a pure move. The relative keys are root-first,
  /// to be joined onto the emission directory by the caller.
  Map<String, String> _buildJsonlSplitFiles(String coreVersion) {
    final engine = _engineMethods(DurableStorageBackend.jsonl);
    final walEngine = <Method>[
      for (final m in engine)
        if (_jsonlWalEngineMethodNames.contains(m.name)) m,
    ];
    final topLevelStatics = <Method>[
      for (final m in engine)
        if (_jsonlTopLevelStaticMethodNames.contains(m.name) &&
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
    // mixin calls, including the backend-specific `_apply`.
    // `_leaveInFlight` is jsonl-only and lives here too (the WAL path calls
    // it; it is not part of the shared engine set).
    final helperMethods = <Method>[
      for (final m in engine)
        if (!_jsonlWalEngineMethodNames.contains(m.name) &&
            !_jsonlTopLevelStaticMethodNames.contains(m.name) &&
            !_sharedTopLevelStaticNames.contains(m.name) &&
            !_sharedProjectionMethodNames.contains(m.name))
          m,
      _leaveInFlightMethod(),
    ];
    // Every engine method must be bucketed exactly once across the WAL path,
    // the per-backend statics, the helpers, and the shared core members.
    final bucketedNames = <String>{
      for (final m in engine)
        if (_jsonlWalEngineMethodNames.contains(m.name) ||
            _jsonlTopLevelStaticMethodNames.contains(m.name))
          m.name!,
      ...helperMethods.map((m) => m.name!),
      ...sharedProjection.map((m) => m.name!),
      ...sharedStatics.map((m) => m.name!),
    };
    if (bucketedNames.length != engine.length + 1) {
      throw StateError(
        'jsonl split: engine methods not bucketed exactly once '
        '(${engine.length} methods, ${bucketedNames.length - 1} bucketed '
        'plus the jsonl-only _leaveInFlight)',
      );
    }

    String withHeader(String content) =>
        '${_header(DurableStorageBackend.jsonl, coreVersion)}\n\n$content';

    return <String, String>{
      'durable_shared.dart':
          '${_sharedLibraryHeader(coreVersion)}\n\n${CodeBuilderFactory.emit(emitDurableSharedLibrary())}',
      'jsonl_durable_storage.dart': withHeader(
        CodeBuilderFactory.emit(_jsonlSplitRoot(coreVersion)),
      ),
      'jsonl_durable_storage/task_records.dart': withHeader(
        CodeBuilderFactory.emit(
          _jsonlSplitPart('../jsonl_durable_storage.dart', [
            _jsonlHelpersMixin(helperMethods),
            _jsonlTaskPartMixin(coreVersion),
          ]),
        ),
      ),
      'jsonl_durable_storage/wal_and_idempotency.dart': withHeader(
        CodeBuilderFactory.emit(
          _jsonlSplitPart('../jsonl_durable_storage.dart', [
            _jsonlJournalWalPartMixin(
              walEngine,
              idempotencyMethods: _idempotencyMethods(
                DurableStorageBackend.jsonl,
              ),
              journalMethods: _journalMethods(DurableStorageBackend.jsonl),
            ),
          ]),
        ),
      ),
      'jsonl_durable_storage/sync_outbox.dart': withHeader(
        CodeBuilderFactory.emit(
          _jsonlSplitPart('../jsonl_durable_storage.dart', [
            _jsonlOutboxPartMixin(
              outboxMethods: _outboxMethods(DurableStorageBackend.jsonl),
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
  /// (fields only) and the facade class (`open`/`close`).
  Library _jsonlSplitRoot(String coreVersion) {
    final facade = Class(
      (b) => b
        ..name = 'JsonlDurableStorage'
        ..modifier = ClassModifier.final$
        ..docs.addAll(_classDocs(DurableStorageBackend.jsonl))
        ..extend = refer('_JsonlDurableStorageBase')
        ..mixins.addAll(<Reference>[
          refer('_JsonlHelpers'),
          refer('_JsonlJournalWalPart'),
          refer('_JsonlTaskPart'),
          refer('_JsonlOutboxPart'),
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
          _openMethod('JsonlDurableStorage', DurableStorageBackend.jsonl),
          _closeMethod(DurableStorageBackend.jsonl),
          _fsyncMethod(DurableStorageBackend.jsonl),
        ]),
    );
    return Library(
      (lib) => lib
        ..directives.addAll(
          DurableStorageFactory.importUrisFor(DurableStorageBackend.jsonl)
              .map(Directive.import)
              .toList(growable: false),
        )
        ..directives.addAll(<Directive>[
          Directive.import('durable_shared.dart'),
          Directive.part('jsonl_durable_storage/task_records.dart'),
          Directive.part('jsonl_durable_storage/wal_and_idempotency.dart'),
          Directive.part('jsonl_durable_storage/sync_outbox.dart'),
        ])
        ..body.addAll(<Spec>[
          _jsonlSplitBase(),
          facade,
          ..._jsonlRewriteStatics(),
        ]),
    );
  }

  /// The two library-private variables the emitted `_rewrite` stages its temp
  /// file through: a per-isolate tag (`identityHashCode` of a fresh object,
  /// stable for the isolate's lifetime) and a monotonic sequence. Top-level
  /// — not statics on `_JsonlDurableStorageBase` — because the emitted
  /// `_rewrite` lives in the `_JsonlJournalWalPart` mixin, and a mixin cannot
  /// reference its `on`-type's statics unqualified (verified: the analyzer
  /// rejects it). Parts share the root library's top-level namespace, so the
  /// unqualified references in the emitted body resolve here. Private (underscore)
  /// so the public API is unchanged.
  List<Spec> _jsonlRewriteStatics() => [
    Code('final int _rewriteIsolateTag = identityHashCode(Object());'),
    Code('int _rewriteSeq = 0;'),
  ];

  /// The private state base: every instance field (the former static
  /// `_cursorRecordId` becomes an instance final so the mixin parts reach it
  /// unqualified; no static method reads it). It carries no constructor and
  /// no methods — the facade's private `._()` implicitly calls the base's
  /// default, and all behaviour lives in the mixins.
  Class _jsonlSplitBase() => Class(
    (b) => b
      ..name = '_JsonlDurableStorageBase'
      ..docs.add(
        '/// The shared state of [JsonlDurableStorage], hoisted out of the '
        'facade so the emission splits into a root plus part files '
        '(#1871). The projection state and primitives come from the shared '
        '`DurableProjectionCore` (durable_shared.dart, #2282); this base '
        'carries only the backend-specific fields and mixes the core in. '
        'The mixins constrain on this base.',
      )
      ..mixins.addAll(<Reference>[refer('DurableProjectionCore')])
      ..fields.addAll(<Field>[
        for (final f in _fields(DurableStorageBackend.jsonl))
          if (!f.static && !_sharedProjectionFields.contains(f.name)) f,
        _finalField('_cursorRecordId', 'String', "'pull'"),
      ]),
  );

  Library _jsonlSplitPart(String partOf, List<Spec> body) => Library(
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
  Mixin _jsonlHelpersMixin(List<Method> helpers) => Mixin(
    (m) => m
      ..name = '_JsonlHelpers'
      ..on = refer('_JsonlDurableStorageBase')
      ..docs.add(
        '/// The engine primitives every part calls: the WAL-free core engine '
        'methods and the in-flight bookkeeping.',
      )
      ..methods.addAll(<Method>[...helpers].map(_withoutOverride)),
  );

  /// The task CRUD / claims / leases mixin (task_records.dart).
  ///
  /// Chained on `_JsonlJournalWalPart` so the append calls it makes resolve to
  /// the WAL path declared there.
  Mixin _jsonlTaskPartMixin(String coreVersion) => Mixin(
    (m) => m
      ..name = '_JsonlTaskPart'
      ..on = refer('_JsonlJournalWalPart')
      ..docs.add('/// Task records: CRUD, claims and leases.')
      ..methods.addAll(
        <Method>[
          ..._taskMethods(DurableStorageBackend.jsonl),
          _tryAcquireMethod(DurableStorageBackend.jsonl, coreVersion),
        ].map(_withoutOverride),
      ),
  );

  /// The journal + idempotency part mixin (wal_and_idempotency.dart).
  ///
  /// Chained on `_JsonlHelpers` so the append/replay/rewrite primitives it
  /// calls resolve, and it declares the WAL path the task/outbox parts chain
  /// onto.
  Mixin _jsonlJournalWalPartMixin(
    List<Method> engineMethods, {
    required List<Method> idempotencyMethods,
    required List<Method> journalMethods,
  }) => Mixin(
    (m) => m
      ..name = '_JsonlJournalWalPart'
      ..on = refer('_JsonlHelpers')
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
  /// Chained on `_JsonlJournalWalPart` so the append/rewrite calls it makes
  /// resolve. `_outboxMethods()` already carries the cursor methods, so none
  /// are added here.
  Mixin _jsonlOutboxPartMixin({required List<Method> outboxMethods}) => Mixin(
    (m) => m
      ..name = '_JsonlOutboxPart'
      ..on = refer('_JsonlJournalWalPart')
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
  /// `static`, so the arbiter/envelope helpers move to top level with the
  /// body unchanged (they are pure statics — no instance access). A
  /// library-level `Method` drops the `static` keyword under code_builder
  /// while keeping `async`, so the emitted function is a plain async function.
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

// ---------------------------------------------------------------------------
// Split emission (issue #1864 / #1868): the sqlite backend as a library root
// + part files. The helpers live here so the method groups stay reachable from
// one place; the public entry point is `DurableStorageFactory
// .emitSqliteDurableStorageFiles`.
// ---------------------------------------------------------------------------

/// The engine methods emitted into the `wal_and_idempotency` part: the WAL
/// append/replay/rewrite path and the ordered journal read. Everything else
/// in the engine set is a primitive the mixins call and therefore lives on
/// the shared base (`_baseEngineMethodNames` is the complement).
const Set<String> _walEngineMethodNames = <String>{
  '_append',
  '_replay',
  '_rewrite',
  '_journalOrdered',
};

/// The engine statics emitted as top-level functions (a mixin cannot hold
/// `static`, so the single-owner arbiter and envelope helper move to library
/// level).
const Set<String> _topLevelStaticMethodNames = <String>{
  '_encodeEnvelope',
  'checkpointKey',
  '_acquireOwner',
  '_ownerAnswers',
  '_releaseOwner',
};
