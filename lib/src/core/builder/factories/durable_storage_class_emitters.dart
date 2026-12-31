part of 'durable_storage_factory.dart';

extension _DurableStorageClassEmitters on DurableStorageFactory {
  Class _buildClass(String className, DurableStorageBackend backend) =>
      Class((b) {
        b
          ..name = className
          ..modifier = ClassModifier.final$
          ..docs.addAll(_classDocs(backend))
          ..implements.addAll([
            refer('ZfaTaskStorage'),
            refer('ZfaIdempotencyStorage'),
            refer('ZfaJournalStorage'),
            refer('ZfaOutboxStorage'),
          ])
          ..fields.addAll(_fields(backend))
          ..constructors.add(_privateConstructor())
          ..methods.addAll([
            _openMethod(className, backend),
            if (backend == DurableStorageBackend.sqlite) _databaseGetter(),
            _closeMethod(backend),
            if (backend == DurableStorageBackend.jsonl) _leaveInFlightMethod(),
            ..._taskMethods(),
            _tryAcquireMethod(),
            ..._idempotencyMethods(),
            ..._journalMethods(),
            ..._outboxMethods(),
            ..._engineMethods(backend),
          ]);
      });

  List<String> _classDocs(DurableStorageBackend backend) => switch (backend) {
    DurableStorageBackend.jsonl => [
      '/// A single-owner, crash-safe durable runtime store backed by an',
      '/// append-only JSON-lines file.',
      '///',
      '/// Every mutation is written ahead as one record envelope and flushed',
      '/// before the call returns, so a crash leaves a prefix that replay',
      '/// reconstructs exactly; compaction rewrites the log atomically',
      '/// (temp file + rename). The four runtime durability interfaces share',
      '/// one file and one single-owner lock (`<file>.lock`): a second',
      '/// [open] while the lock is held is refused, never silently shared,',
      '/// in any isolate of this process or any other process.',
    ],
    DurableStorageBackend.sqlite => [
      '/// A single-owner, crash-safe durable runtime store backed by the',
      '/// native `package:sqlite3` driver.',
      '///',
      '/// The contract is identical to [JsonlDurableStorage] — the four',
      '/// runtime durability interfaces under one single-owner lock — with',
      '/// one `durable_`-prefixed table per interface (`durable_tasks`,',
      '/// `durable_checkpoints`, `durable_idempotency`, `durable_journal`,',
      '/// `durable_outbox` and `durable_cursor`) plus `durable_meta` for the',
      '/// schema stamp: the store can share a host database without adopting',
      '/// (or being refused by) the host\'s own tables or `user_version`.',
      '/// A database written by the pre-namespace build is carried forward on',
      '/// first open: its rows move into the `durable_` tables before the stamp',
      '/// advances, so an existing store never replays empty.',
      '/// Every mutation is a committed SQL statement, so a crash leaves the',
      '/// database at its last committed transaction.',
    ],
  };

  // ---------------------------------------------------------------------------
  // Fields + constructor
  // ---------------------------------------------------------------------------

  List<Field> _fields(DurableStorageBackend backend) => [
    if (backend == DurableStorageBackend.jsonl)
      _lateFinalField('_file', 'File'),
    _lateFinalField('_lockFile', 'File'),
    _lateFinalField('_lockHandle', 'RandomAccessFile'),
    if (backend == DurableStorageBackend.sqlite)
      _lateFinalField('_db', 'Database'),
    // Whether `_db` was opened here (closed by [close]) or injected by the
    // host (the host owns its lifetime, zuraffa_codegen#782).
    if (backend == DurableStorageBackend.sqlite)
      _lateFinalField('_ownsDatabase', 'bool'),
    if (backend == DurableStorageBackend.sqlite)
      Field(
        (f) => f
          ..name = '_schemaVersion'
          ..static = true
          ..modifier = FieldModifier.constant
          ..type = refer('int')
          ..assignment = literalNum(1).code,
      ),
    _mutableField('closed', 'bool', 'false'),
    // Set by [close] once the write queue and the in-flight writes have
    // drained, immediately before the single-owner lock changes hands: from
    // then on every mutation refuses instead of writing behind the next owner
    // (zuraffa_codegen#825), while work admitted before close still drained.
    if (backend == DurableStorageBackend.jsonl)
      _mutableField('_lockReleased', 'bool', 'false'),
    // The write queue: every mutation (and every compaction rewrite) runs to
    // completion before the next one starts (zuraffa_codegen#824).
    _mutableField('writeTail', 'Future<void>', 'Future<void>.value()'),
    // The process-wide owner arbiter (#823): the bound loopback socket that
    // outlives the OS record lock, which POSIX scopes per process.
    _lateFinalField('_ownerSocket', 'ServerSocket'),
    // Mutations that passed the guard but have not finished their awaited
    // file I/O: [close] drains them before it releases the single-owner lock,
    // so no write or rename lands behind the next owner's replay (#825).
    // It complements the queue rather than repeating it: the queue orders
    // admitted work, this counts writes still inside their awaits, which is
    // what [close] must observe before the lock can change hands.
    if (backend == DurableStorageBackend.jsonl)
      _mutableField('_inFlight', 'int', '0'),
    // Wakes [close] once the last in-flight write leaves: a Completer the
    // decrement completes, so close() awaits a real event instead of
    // spinning the event loop on zero-duration delays.
    if (backend == DurableStorageBackend.jsonl)
      _mutableField('_drained', 'Completer<void>?', null),
    _finalMapField('_tasks', 'String', 'ZfaTaskRecord'),
    _finalMapField('_checkpoints', 'String', 'ZfaTaskCheckpoint'),
    _finalMapField('_idempotency', 'String', 'ZfaIdempotencyRecord'),
    _finalMapField('_journal', 'String', 'ZfaWalRecord'),
    _finalMapField('_outbox', 'String', 'ZfaOutboxEntry'),
    _finalField('_delivered', 'Set<String>', '<String>{}'),
    _finalField(
      'entryIdByKey',
      'Map<String, Map<String, String>>',
      '<String, Map<String, String>>{}',
    ),
    _mutableField('_cursor', 'String?', null),
    Field(
      (f) => f
        ..name = '_cursorRecordId'
        ..static = true
        ..modifier = FieldModifier.constant
        ..type = refer('String')
        ..assignment = Code("'pull'"),
    ),

    _mutableField('_walMaxSequence', 'int', '0'),
    _finalField('terminalOrder', 'List<String>', '<String>[]'),
  ];

  Constructor _privateConstructor() => Constructor((c) => c..name = '_');

  Method _openMethod(String className, DurableStorageBackend backend) {
    final lockMessage = _lockMessage(className);
    final openDocs = <String>[
      '/// Opens the single-owner durable store on [file].',
      if (backend == DurableStorageBackend.sqlite) ...<String>[
        '///',
        '/// [database] is the host\'s ONE SQLite connection when the host',
        '/// also keeps rows in the same file: it must back [file] and be in',
        '/// autocommit mode. A host transaction held across a storage call is',
        '/// refused (`storage.host_transaction`): the in-memory model cannot',
        '/// observe a host rollback, so the host commits or rolls back first.',
      ],
    ];
    return Method(
      (m) => m
        ..name = 'open'
        ..static = true
        ..returns = refer('Future<$className>')
        ..modifier = MethodModifier.async
        ..docs.addAll(openDocs)
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'file'
              ..type = refer('File'),
          ),
        )
        ..optionalParameters.addAll([
          // A host that also keeps rows in the same file passes its ONE
          // connection here instead of opening a second handle: SQLite's write
          // lock is per connection, so two handles over one file is exactly
          // how a durable write answers SQLITE_BUSY while the rows handle
          // holds a write (zuraffa_codegen#782).
          if (backend == DurableStorageBackend.sqlite)
            Parameter(
              (p) => p
                ..name = 'database'
                ..named = true
                ..type = refer('Database?'),
            ),
        ])
        ..body = Code('''
if (!await file.exists()) {
  await file.create(recursive: true);
}
final lockFile = File('\${file.path}.lock');
// The OS record lock alone is NOT the single-owner fence: on POSIX it is a
// per-process fcntl lock (a second isolate of this process passes it), and
// closing ANY handle to the file drops it for the whole process. The
// process-wide arbiter is acquired first, and it is the only thing that may
// open a lock handle:
final ownerSocket = await acquireOwner(file, '$className');
final RandomAccessFile lockHandle;
try {
  lockHandle = await lockFile.open(mode: FileMode.writeOnly);
} on Object {
  await releaseOwner(lockFile, ownerSocket);
  rethrow;
}
try {
  // The OS owns the lock while this handle is open: a crashed holder releases
  // it with its process, so no pid probe (and no TOCTOU race) is needed.
  await lockHandle.lock();
} on Object {
  // Each close is guarded so a throwing one can neither skip the next nor
  // orphan the arbiter: the process-wide fence outlives this refusal, and a
  // leaked socket would answer storage.lock_held to every later open.
  try {
    await lockHandle.close();
  } finally {
    await releaseOwner(lockFile, ownerSocket);
  }
  throw AppFailure.storage(
    message: $lockMessage,
    code: 'storage.lock_held',
  );
}
${backend == DurableStorageBackend.sqlite ? _sqliteOpenTail(className) : _jsonlOpenTail(className)}
'''),
    );
  }

  /// The `AppFailure` message both the arbiter and the OS-lock refusal share.
  String _lockMessage(String className) =>
      "'$className.open refused: the single-owner lock is already held for "
      "'\n"
      "        '\$file --> fix: close the current handle before '\n"
      "        'opening another.'";

  String _jsonlOpenTail(String className) =>
      '''
final storage = $className._();
storage._file = file;
storage._lockFile = lockFile;
storage._lockHandle = lockHandle;
storage._ownerSocket = ownerSocket;
try {
  await storage._replay();
} on Object {
  // A refused open must not leak the single-owner lock: every step after
  // acquisition runs under this ONE cleanup, so a caller that receives the
  // failure can never be told `storage.lock_held` by its own retry.
  try {
    await lockHandle.close();
  } finally {
    await releaseOwner(lockFile, ownerSocket);
  }
  rethrow;
}
return storage;''';

  String _sqliteOpenTail(String className) =>
      '''
Database? db;
final ownsDatabase = database == null;
try {
  db = database ?? sqlite3.open(file.path);
  db.execute('PRAGMA journal_mode = WAL;');
  db.execute('PRAGMA synchronous = FULL;');
  // A second connection waits for a busy database instead of failing a
  // write at once, and foreign keys are enforced for every table. Set on
  // the injected connection too: the wait policy belongs to the store.
  db.execute('PRAGMA busy_timeout = 5000;');
  db.execute('PRAGMA foreign_keys = ON;');
  // The file is the identity of the store, and it is what the single-owner
  // lock was taken on: a connection backing a DIFFERENT database would lock
  // one file while writing another, so two processes injecting one host
  // database under different paths could both believe they are the owner.
  if (database != null) {
    final main = db.select('PRAGMA database_list;').firstWhere(
      (row) => row['name'] == 'main',
    );
    final actual = main['file']! as String;
    // An in-memory connection answers an EMPTY `file`: there is no path to
    // compare, and resolving `''` throws an untyped FileSystemException, so
    // the identity check is skipped instead.
    if (actual.isNotEmpty) {
      // The identity of the store is the file, not the spelling of its path:
      // `PRAGMA database_list` answers the resolved path, and macOS reaches
      // the temp directory through `/private`, so comparing the raw strings
      // refused a connection that backed the file it was opened for.
      final actualPath = File(actual).resolveSymbolicLinksSync();
      final expectedPath = file.absolute.existsSync()
          ? file.absolute.resolveSymbolicLinksSync()
          : file.absolute.path;
      if (actualPath != expectedPath) {
        throw AppFailure.storage(
          message:
              '$className.open refused: the injected connection backs '
              '\$actual, not \${file.path} --> fix: pass the matching path.',
          code: 'storage.database_path_mismatch',
        );
      }
    }
  }
  final storage = $className._();
  storage._lockFile = lockFile;
  storage._lockHandle = lockHandle;
  storage._ownerSocket = ownerSocket;
  storage._db = db;
  storage._ownsDatabase = ownsDatabase;
  storage._requireAutocommit();
  storage._migrate();
  await storage._replay();
  return storage;
} on Object {
  // A refused open must not leak the lock or a database handle IT opened:
  // the caller's injected connection stays the caller's, and it has no
  // storage object to close it with. Each close is guarded so a throwing one
  // can neither skip the next nor orphan the arbiter.
  try {
    if (ownsDatabase) {
      db?.close();
    }
  } finally {
    try {
      await lockHandle.close();
    } finally {
      await releaseOwner(lockFile, ownerSocket);
    }
  }
  rethrow;
}''';

  /// The live SQLite connection, so a host keeping rows in the same file
  /// reuses it instead of opening a second handle (#782).
  Method _databaseGetter() => Method(
    (m) => m
      ..name = 'database'
      ..type = MethodType.getter
      ..returns = refer('Database')
      ..docs.add(
        '/// The live connection backing this storage.\n'
        '///\n'
        '/// A host that also keeps rows in the same file reads this instead '
        'of\n'
        '/// opening a second handle: one connection means a write on either '
        'side\n'
        '/// can never answer `SQLITE_BUSY` to the other. A connection the '
        'host\n'
        '/// injected is still the host\'s to close.\n'
        '///\n'
        '/// Keep it in autocommit mode between storage calls: a host\n'
        '/// transaction held across one is refused '
        '(`storage.host_transaction`),\n'
        '/// because this storage updates its in-memory model as it writes '
        'and\n'
        '/// cannot observe a host rollback.',
      )
      ..body = const Code('return _db;'),
  );

  /// Leaves the in-flight set and wakes [close]'s drain on the last one.
  Method _leaveInFlightMethod() => Method(
    (m) => m
      ..name = '_leaveInFlight'
      ..returns = refer('void')
      ..docs.add(
        '/// Leaves the in-flight set, completing the drain [close] awaits\n'
        '/// when the last awaited write finishes.',
      )
      ..body = const Code('''
_inFlight--;
if (_inFlight > 0) return;
final drained = _drained;
_drained = null;
if (drained != null && !drained.isCompleted) drained.complete();
'''),
  );

  Method _closeMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = 'close'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code('''
if (closed) return;
closed = true;
${backend == DurableStorageBackend.sqlite ? _sqliteCloseBody() : _jsonlCloseBody()}
'''),
  );

  /// The JSONL close: the OS handle goes before the arbiter.
  ///
  /// Closing the handle drops this process's record lock, and a new owner
  /// must never be able to claim the arbiter while a stale handle of ours
  /// could still be closed under it (closing ANY handle releases the
  /// process's fcntl lock).
  String _jsonlCloseBody() => '''
// A mutation queued just before close still writes under this owner's lock:
// setting `closed` first stops new work joining the tail, and the queue then
// drains to completion (#824).
await writeTail;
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
  // The arbiter is released even when a close throws: closed is already
  // true, so an orphaned socket would answer storage.lock_held to every
  // later open of this store for the rest of the process.
  try {
    await _lockHandle.close();
  } finally {
    _lockReleased = true;
    await releaseOwner(_lockFile, _ownerSocket);
  }
}
''';

  /// The SQLite close, under the same ordering: database, handle, arbiter.
  String _sqliteCloseBody() => '''
// A mutation queued just before close still writes under this owner's lock:
// setting `closed` first stops new work joining the tail, and the queue then
// drains to completion (#824).
await writeTail;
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
      await releaseOwner(_lockFile, _ownerSocket);
    }
  }
}
''';

  // ---------------------------------------------------------------------------
  // ZfaTaskStorage
  // ---------------------------------------------------------------------------
}

// ---------------------------------------------------------------------------
// Split emission (issue #1871): the jsonl backend as a library root + part
// files. The helpers live here so the method groups stay reachable from one
// place; the public entry point is `DurableStorageFactory
// .emitJsonlDurableStorageFiles`.
// ---------------------------------------------------------------------------

/// The engine methods emitted into the `wal_and_idempotency` part: the WAL
/// append/replay/rewrite path and the ordered journal read. Everything else
/// in the engine set is a primitive the mixins call and therefore lives on
/// the shared base (`_jsonlHelpersMethodNames` is the complement).
const Set<String> _jsonlWalEngineMethodNames = <String>{
  '_append',
  '_replay',
  '_rewrite',
  '_journalOrdered',
};

/// The engine statics emitted as top-level functions (a mixin cannot hold
/// `static`, so the single-owner arbiter and the envelope/key helpers move
/// to library level).
const Set<String> _jsonlTopLevelStaticMethodNames = <String>{
  '_encodeEnvelope',
  'checkpointKey',
  'acquireOwner',
  'ownerAnswers',
  'releaseOwner',
};

// ---------------------------------------------------------------------------
// Shared owner-lock + projection core (zuraffa_codegen#2282)
// ---------------------------------------------------------------------------

/// Engine methods that are byte-identical across backends: they live in the
/// shared projection core instead of each facade's `_Helpers` mixin.
const Set<String> _sharedProjectionMethodNames = <String>{
  'serialized',
  'indexOutboxEntry',
  'dropOutboxKey',
  'isTerminal',
  'noteTerminal',
};

/// Engine statics emitted once in the shared library (the single-owner
/// arbiter + the checkpoint key) instead of per facade. `_encodeEnvelope` is
/// jsonl-only and stays per-backend.
const Set<String> _sharedTopLevelStaticNames = <String>{
  'acquireOwner',
  'ownerAnswers',
  'releaseOwner',
  'checkpointKey',
};

/// State fields that live in the shared projection core (mixed into each
/// backend's state base) rather than duplicated in the per-backend base.
const Set<String> _sharedProjectionFields = <String>{
  'closed',
  'writeTail',
  'entryIdByKey',
  'terminalOrder',
};

/// Emits `durable_shared.dart`: the projection mixin and the process-wide
/// arbiter, emitted once and shared by both durable facades so the verbatim
/// duplication collapses to one copy (zuraffa_codegen#2282).
///
/// The mixin carries the four shared state fields and the five backend-
/// agnostic projection primitives; the top-levels carry the single-owner
/// arbiter and the checkpoint key. Both backends import this one library
/// instead of each emitting their own copies.
extension _DurableStorageSharedEmitters on DurableStorageFactory {
  /// Emits `durable_shared.dart`: the projection mixin and the process-wide
  /// arbiter, emitted once and shared by both durable facades so the verbatim
  /// duplication collapses to one copy (zuraffa_codegen#2282).
  ///
  /// The mixin carries the four shared state fields and the five backend-
  /// agnostic projection primitives; the top-levels carry the single-owner
  /// arbiter and the checkpoint key. Both backends import this one library
  /// instead of each emitting their own copies.
  Library emitDurableSharedLibrary() => Library(
    (lib) => lib
      ..directives.addAll([
        Directive.import('dart:async'),
        Directive.import('dart:convert'),
        Directive.import('dart:io'),
        Directive.import('package:zuraffa_core/durable.dart'),
        Directive.import('package:zuraffa_core/runtime.dart'),
      ])
      ..body.addAll([
        _sharedProjectionMixin(),
        // The process-wide single-owner arbiter + checkpoint key, shared by
        // both backends (identical bodies; the acquire takes the owner name
        // for the refusal message).
        _sharedAsTopLevel(_acquireOwnerMethod()),
        _sharedAsTopLevel(_ownerAnswersMethod()),
        _sharedAsTopLevel(_releaseOwnerMethod()),
        _sharedAsTopLevel(_checkpointKeyMethod()),
      ]),
  );

  /// The shared projection mixin: the four shared state fields and the five
  /// backend-agnostic projection primitives, emitted ONCE in
  /// `durable_shared.dart` and mixed into each backend's state base
  /// (zuraffa_codegen#2282).
  Mixin _sharedProjectionMixin() => Mixin(
    (m) => m
      ..name = 'DurableProjectionCore'
      ..docs.add(
        '/// The projection state and primitives every durable facade runs: '
        'the write queue, the keyed-read index and the terminal-order '
        'bookkeeping. Emitted once and mixed into each backend\'s state '
        'base, so the SQLite and JSONL facades share it instead of '
        'duplicating it (#2282).',
      )
      ..fields.addAll([
        _mutableField('closed', 'bool', 'false'),
        _mutableField('writeTail', 'Future<void>', 'Future<void>.value()'),
        _finalField(
          'entryIdByKey',
          'Map<String, Map<String, String>>',
          '<String, Map<String, String>>{}',
        ),
        _finalField('terminalOrder', 'List<String>', '<String>[]'),
      ])
      ..methods.addAll(
        <Method>[
          _serializedMethod(),
          _indexOutboxEntryMethod(),
          _dropOutboxKeyMethod(),
          _isTerminalMethod(),
          _noteTerminalMethod(),
        ].map(_sharedWithoutOverride),
      ),
  );
}

/// A method copy without the `override` annotation (a mixin cannot override
/// the interfaces it only helps the facade implement).
Method _sharedWithoutOverride(Method m) => Method(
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

/// A static method as a library-level function (a mixin cannot hold `static`,
/// so the shared arbiter moves to top level with the body unchanged).
Method _sharedAsTopLevel(Method m) => Method(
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

/// The header for the shared durable core library (backend-neutral: it is
/// emitted once and imported by both facades, #2282). It carries the same
/// proof.v2 provenance as every other emitted file — a `backend:` token and
/// the `source:zuraffa_core@<coreVersion>` line — so it passes the header
/// conformance gates; without the core version it broke the self-host and
/// core-target provenance tests (#2282 review).
String _sharedLibraryHeader(String coreVersion) =>
    '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
    '// proof.v2 | package:host | layer:runtime | backend:shared | '
    'source:zuraffa_core@$coreVersion';
