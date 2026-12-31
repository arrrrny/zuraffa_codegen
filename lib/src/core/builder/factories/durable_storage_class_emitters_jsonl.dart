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
        if (_jsonlTopLevelStaticMethodNames.contains(m.name)) _asTopLevel(m),
    ];
    // The helpers bucket is everything that is neither the WAL path nor a
    // static: the primitives every mixin calls. They live on the shared
    // `_JsonlHelpers` mixin so the root stays a thin facade over the parts.
    // `_leaveInFlight` is jsonl-only and lives here too (the WAL path calls
    // it; it is not part of the shared engine set).
    final helperMethods = <Method>[
      for (final m in engine)
        if (!_jsonlWalEngineMethodNames.contains(m.name) &&
            !_jsonlTopLevelStaticMethodNames.contains(m.name))
          m,
      _leaveInFlightMethod(),
    ];
    // Every engine method must be bucketed exactly once, and the two buckets
    // are disjoint by construction (WAL / static / complement), so the guard
    // is a total-count check: engine methods + the one jsonl-only helper.
    final bucketedNames = <String>{
      for (final m in engine)
        if (_jsonlWalEngineMethodNames.contains(m.name) ||
            _jsonlTopLevelStaticMethodNames.contains(m.name))
          m.name!,
      ...helperMethods.map((m) => m.name!),
    };
    if (bucketedNames.length != engine.length + 1) {
      throw StateError(
        'jsonl split: engine methods not bucketed exactly once '
        '(${engine.length} methods, ${bucketedNames.length - 1} bucketed '
        'engine methods)',
      );
    }

    String withHeader(String content) =>
        '${_header(DurableStorageBackend.jsonl, coreVersion)}\n\n$content';

    return <String, String>{
      'jsonl_durable_storage.dart': withHeader(
        CodeBuilderFactory.emit(_jsonlSplitRoot(coreVersion)),
      ),
      'jsonl_durable_storage/task_records.dart': withHeader(
        CodeBuilderFactory.emit(
          _jsonlSplitPart('../jsonl_durable_storage.dart', [
            _jsonlHelpersMixin(helperMethods),
            _jsonlTaskPartMixin(),
          ]),
        ),
      ),
      'jsonl_durable_storage/wal_and_idempotency.dart': withHeader(
        CodeBuilderFactory.emit(
          _jsonlSplitPart('../jsonl_durable_storage.dart', [
            _jsonlJournalWalPartMixin(
              walEngine,
              idempotencyMethods: _idempotencyMethods(),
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
        '(#1871). The mixins constrain on this base.',
      )
      ..fields.addAll(<Field>[
        for (final f in _fields(DurableStorageBackend.jsonl))
          if (!f.static) f,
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
  Mixin _jsonlTaskPartMixin() => Mixin(
    (m) => m
      ..name = '_JsonlTaskPart'
      ..on = refer('_JsonlJournalWalPart')
      ..docs.add('/// Task records: CRUD, claims and leases.')
      ..methods.addAll(
        <Method>[..._taskMethods(), _tryAcquireMethod()].map(_withoutOverride),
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
/// `static`, so the single-owner arbiter moves to library level).
const Set<String> _topLevelStaticMethodNames = <String>{
  '_checkpointKey',
  '_acquireOwner',
  '_ownerAnswers',
  '_releaseOwner',
};

extension _ClassCloseFsync on DurableStorageFactory {
  /// The JSONL close: the OS handle goes before the arbiter.
  ///
  /// Closing the handle drops this process's record lock, and a new owner
  /// must never be able to claim the arbiter while a stale handle of ours
  /// could still be closed under it (closing ANY handle releases the
  /// process's fcntl lock).
  String _jsonlCloseBody() => '''
// A mutation queued just before close still writes under this owner's lock:
// setting `_closed` first stops new work joining the tail, and the queue then
// drains to completion (#824).
await _writeTail;
// An in-flight write or rewrite drains BEFORE the lock is released: its
// awaited file I/O must never land behind the replay of the next owner, and a
// late rename must never clobber records that owner already wrote (#825).
if (_inFlight > 0) {
  // Woken by the last _leaveInFlight(), never by a spin: close() must not
  // burn the event loop while it waits for in-flight I/O.
  _drained ??= Completer<void>();
  await _drained!.future;
}
try {
  await _lockHandle.unlock();
} on FileSystemException {
  // Closing the handle releases the lock even when unlock fails.
} finally {
  // The arbiter is released even when a close throws: _closed is already
  // true, so an orphaned socket would answer storage.lock_held to every
  // later open of this store for the rest of the process.
  try {
    await _lockHandle.close();
  } finally {
    _lockReleased = true;
    await _releaseOwner(_lockFile, _ownerSocket);
  }
}
''';

  /// The SQLite close, under the same ordering: database, handle, arbiter.
  ///
  /// Unlike the JSONL close it does not set `_lockReleased`: that field is
  /// JSONL-only (zuraffa_codegen#2119) and the SQLite close-guard is
  /// `_serialized`'s `_closed` refusal, not a `_requireOpen` call.
  String _sqliteCloseBody() => '''
// A mutation queued just before close still writes under this owner's lock:
// setting `_closed` first stops new work joining the tail, and the queue then
// drains to completion (#824).
await _writeTail;
try {
  // A connection the host injected outlives this storage: the host
  // opened it for its rows store too (zuraffa_codegen#782).
  if (_ownsDatabase) {
    _db.close();
  }
} finally {
  // The lock handle is released even when closing the database throws, so
  // a failed close can never orphan the single-owner lock.
  try {
    await _lockHandle.unlock();
  } on FileSystemException {
    // Closing the handle releases the lock even when unlock fails.
  } finally {
    try {
      await _lockHandle.close();
    } finally {
      await _releaseOwner(_lockFile, _ownerDatabase);
    }
  }
}
''';

  // ---------------------------------------------------------------------------
  // ZfaJournalStorageDurability (issue #2226)
  // ---------------------------------------------------------------------------

  /// The facade's `ZfaJournalStorageDurability.fsync`, serialized on the write
  /// queue so a checkpoint/flush never lands mid-mutation. After [close] the
  /// queue refuses new work with `storage.closed`, so a journal must be
  /// flushed before it is closed — the same ordering `ZfaWalJournal.close`
  /// documents.
  Method _fsyncMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = 'fsync'
      ..returns = refer('Future<void>')
      ..annotations.add(refer('override'))
      ..docs.addAll([
        '/// Flushes every written byte to durable storage.',
        '///',
        '/// SQLite checkpoints and truncates the WAL; JSONL re-opens and',
        '/// flushes the log handle. Serialized on the write queue so the',
        '/// flush never lands mid-mutation.',
      ])
      ..body = _serializedBody(
        backend == DurableStorageBackend.sqlite
            ? _sqliteFsyncBody()
            : _jsonlFsyncBody(),
      ),
  );

  /// The SQLite fsync: a `TRUNCATE` checkpoint moves every WAL frame the
  /// connection can see into the main database and truncates the WAL, so a
  /// coordinated shutdown leaves nothing committed only in the WAL. A reader
  /// the host still holds makes the checkpoint report busy instead of
  /// blocking; the WAL it leaves behind is still durable (`synchronous =
  /// FULL`), and the PRAGMA reports busy rather than throwing, so a flush
  /// cannot fail a shutdown over a host reader. (PASSIVE is the
  /// non-blocking variant; TRUNCATE is the strongest checkpoint.)
  String _sqliteFsyncBody() => r'''
_db.execute('PRAGMA wal_checkpoint(TRUNCATE);');
''';

  /// The JSONL fsync: every append already passes `flush: true`, so no Dart
  /// buffer holds a pending byte; re-opening the log and flushing it pushes
  /// any buffered tail (for example the renamed compaction output) out to the
  /// OS before a shutdown returns. `dart:io` exposes `flush`, not `fsync(2)`,
  /// on a handle, so the flush is the durable-media step the platform allows.
  String _jsonlFsyncBody() => r'''
final handle = await _file.open();
try {
  await handle.flush();
} finally {
  await handle.close();
}
''';

  // ---------------------------------------------------------------------------
  // ZfaTaskStorage
  // ---------------------------------------------------------------------------
}
