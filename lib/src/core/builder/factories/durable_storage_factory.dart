/// The durable-runtime storage factory (ZFC-023 / #79 rulings Q8, Q23).
///
/// [DurableStorageFactory] emits the single-owner durable storage backends a
/// generated `ZuraffaBootstrap` wires its durable runtime onto. They are the
/// DURABLE RUNTIME axis and are deliberately distinct artifacts from the
/// entity-CRUD axis (`PersistenceFactory`'s `*_store_datasource.dart`,
/// Q8): these implement the four runtime durability interfaces —
/// `ZfaTaskStorage`, `ZfaIdempotencyStorage`, `ZfaJournalStorage`,
/// `ZfaOutboxStorage` — under one single-owner fence, never
/// `ZfaStoreAdapter<T>`:
///
/// - `jsonl_durable_storage.dart` — `JsonlDurableStorage`, an append-only
///   JSON-lines log (one record envelope per line, write-ahead + flush before
///   every mutation returns, compaction rewrites atomically via temp + rename).
/// - `sqlite_durable_storage.dart` — `SqliteDurableStorage`, the same
///   single-owner, crash-safe engine behind the same contract, backed by the
///   native `package:sqlite3` driver in a table-per-interface layout under a
///   `durable_` namespace (`durable_tasks`, `durable_checkpoints`,
///   `durable_idempotency`, `durable_journal`, `durable_outbox`,
///   `durable_cursor`) plus `durable_meta` for the schema stamp. Every write
///   is a committed SQL statement, so durability is the database's, not a
///   text codec's (issue #104 / #419).
///
/// Every persisted payload round-trips through the record's own Zorphy wire
/// codec (`toWire()` / `fromWire(...).getOrThrow()`), so a schema change is
/// the archetype's, never this backend's. Emission is 100%
/// `package:code_builder` (zero `StringBuffer`), byte-deterministic, and the
/// emitted sources carry no `Impl` suffix.
library;

import 'package:code_builder/code_builder.dart';
import 'package:meta/meta.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

/// The two durable-runtime storage backends the factory emits.
enum DurableStorageBackend {
  /// Append-only JSON-lines log.
  jsonl,

  /// Table-partitioned store on the native `package:sqlite3` driver.
  sqlite;

  /// Every backend, as the shared default of the selection sets that gate
  /// emission (zuraffa_codegen#620).
  static const Set<DurableStorageBackend> all = {jsonl, sqlite};
}

/// The deterministic durable-runtime storage factory (ZFC-023, #79 Q8/Q23).
@immutable
final class DurableStorageFactory {
  /// Creates a durable storage factory.
  const DurableStorageFactory();

  /// The module stem for [backend] (Q8: distinct from `*_store_datasource`).
  String moduleStem(DurableStorageBackend backend) => switch (backend) {
    DurableStorageBackend.jsonl => 'jsonl_durable_storage',
    DurableStorageBackend.sqlite => 'sqlite_durable_storage',
  };

  /// The emitted class name for [backend].
  String className(DurableStorageBackend backend) => switch (backend) {
    DurableStorageBackend.jsonl => 'JsonlDurableStorage',
    DurableStorageBackend.sqlite => 'SqliteDurableStorage',
  };

  /// Emits `jsonl_durable_storage.dart` — the JSON-lines backend.
  String emitJsonlDurableStorage({String coreVersion = 'unversioned'}) =>
      emit(DurableStorageBackend.jsonl, coreVersion: coreVersion);

  /// Emits `sqlite_durable_storage.dart` — the table-partitioned backend.
  String emitSqliteDurableStorage({String coreVersion = 'unversioned'}) =>
      emit(DurableStorageBackend.sqlite, coreVersion: coreVersion);

  /// Emits the backend library for [backend].
  String emit(DurableStorageBackend backend, {required String coreVersion}) {
    final spec = buildLibrary(backend);
    return '${_header(backend, coreVersion)}\n\n'
        '${CodeBuilderFactory.emit(spec)}';
  }

  /// The pure `code_builder` library of [backend], before formatting.
  ///
  /// Public so a composing emitter (the `AppBootstrap` emitter embedding its
  /// storage class) merges the directives and declarations into ONE library
  /// instead of concatenating two formatted ones, which would place the second
  /// library's imports after the first one's declarations.
  Library buildLibrary(DurableStorageBackend backend) {
    final className = this.className(backend);
    return Library((lib) {
      lib.directives.addAll(_imports(backend));
      lib.body.add(_buildClass(className, backend));
    });
  }

  List<Directive> _imports(DurableStorageBackend backend) =>
      importUrisFor(backend).map(Directive.import).toList(growable: false);

  /// The import URIs the emitted backend needs, in emission order.
  ///
  /// Public so a composing emitter (the `AppBootstrap` emitter embedding its
  /// storage class) can union these with its own URIs without emitting the
  /// same import twice.
  static const List<String> importUris = <String>[
    'dart:convert',
    'dart:io',
    'package:zuraffa_core/durable.dart',
    // The typed failure every refused open answers with (a held lock, a
    // corrupt persisted record): `AppFailure` lives in the runtime domain.
    'package:zuraffa_core/runtime.dart',
  ];

  /// The import URIs [backend]'s emitted library needs, derived from
  /// [importUris] plus the backend's own driver insertion.
  ///
  /// The SQLite backend adds the native driver after `dart:io`; the JSONL
  /// backend is pure `dart:io`. Deriving from the shared list keeps the two
  /// backends from drifting when a shared import is added. Public for the
  /// same reason as [importUris]: a composing emitter unions the backend's
  /// own directives into its library.
  static List<String> importUrisFor(DurableStorageBackend backend) {
    if (backend != DurableStorageBackend.sqlite) return importUris;
    final uris = <String>[...importUris];
    uris.insert(uris.indexOf('dart:io') + 1, 'package:sqlite3/sqlite3.dart');
    return List<String>.unmodifiable(uris);
  }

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
    _mutableField('_closed', 'bool', 'false'),
    // Set by [close] once the write queue and the in-flight writes have
    // drained, immediately before the single-owner lock changes hands: from
    // then on every mutation refuses instead of writing behind the next owner
    // (zuraffa_codegen#825), while work admitted before close still drained.
    _mutableField('_lockReleased', 'bool', 'false'),
    // The write queue: every mutation (and every compaction rewrite) runs to
    // completion before the next one starts (zuraffa_codegen#824).
    _mutableField('_writeTail', 'Future<void>', 'Future<void>.value()'),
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
    _finalMapField('_tasks', 'String', 'ZfaTaskRecord'),
    _finalMapField('_checkpoints', 'String', 'ZfaTaskCheckpoint'),
    _finalMapField('_idempotency', 'String', 'ZfaIdempotencyRecord'),
    _finalMapField('_journal', 'String', 'ZfaWalRecord'),
    _finalMapField('_outbox', 'String', 'ZfaOutboxEntry'),
    _finalField('_delivered', 'Set<String>', '<String>{}'),
    _finalField(
      '_entryIdByKey',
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
    _finalField('_terminalOrder', 'List<String>', '<String>[]'),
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
final ownerSocket = await _acquireOwner(file);
final RandomAccessFile lockHandle;
try {
  lockHandle = await lockFile.open(mode: FileMode.writeOnly);
} on Object {
  await _releaseOwner(lockFile, ownerSocket);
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
    await _releaseOwner(lockFile, ownerSocket);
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
    await _releaseOwner(lockFile, ownerSocket);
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
      await _releaseOwner(lockFile, ownerSocket);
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

  Method _closeMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = 'close'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code('''
if (_closed) return;
_closed = true;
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
// setting `_closed` first stops new work joining the tail, and the queue then
// drains to completion (#824).
await _writeTail;
// An in-flight write or rewrite drains BEFORE the lock is released: its
// awaited file I/O must never land behind the replay of the next owner, and a
// late rename must never clobber records that owner already wrote (#825).
while (_inFlight > 0) {
  await Future<void>.delayed(Duration.zero);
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
      _lockReleased = true;
      await _releaseOwner(_lockFile, _ownerSocket);
    }
  }
}
''';

  // ---------------------------------------------------------------------------
  // ZfaTaskStorage
  // ---------------------------------------------------------------------------

  List<Method> _taskMethods() => [
    Method(
      (m) => m
        ..name = 'upsertTask'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaTaskRecord'))
        ..body = _serializedBody('''
await _append('task', 'upsert', record.taskId, record.toWire());
_tasks[record.taskId] = record;
_noteTerminal(record);
'''),
    ),
    Method(
      (m) => m
        ..name = 'loadTask'
        ..returns = refer('Future<ZfaTaskRecord?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('taskId', 'String'))
        ..body = Code('return _tasks[taskId];'),
    ),
    Method(
      (m) => m
        ..name = 'updateTaskStatus'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          _param('taskId', 'String'),
          _param('status', 'ZfaTaskStatus'),
        ])
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedBody('''
final existing = _tasks[taskId];
if (existing == null || existing.ownerId != ownerId) return false;
final updated = existing.copyWith(status: status);
await _append('task', 'upsert', taskId, updated.toWire());
_tasks[taskId] = updated;
_noteTerminal(updated);
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'renewLease'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..optionalParameters.addAll([
          _requiredNamed('taskId', 'String'),
          _requiredNamed('ownerId', 'String'),
          _requiredNamed('newLeaseExpiresAtMillis', 'int'),
        ])
        ..body = _serializedBody('''
final existing = _tasks[taskId];
if (existing == null ||
    _isTerminal(existing.status) ||
    existing.ownerId != ownerId) {
  return false;
}
final renewed =
    existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('task', 'upsert', taskId, renewed.toWire());
_tasks[taskId] = renewed;
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'loadCheckpoints'
        ..returns = refer('Future<List<ZfaTaskCheckpoint>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('taskId', 'String'))
        ..body = Code('''
final hits = _checkpoints.values.where((c) => c.taskId == taskId).toList()
  ..sort((a, b) => a.phaseIndex.compareTo(b.phaseIndex));
return List<ZfaTaskCheckpoint>.unmodifiable(hits);
'''),
    ),
    Method(
      (m) => m
        ..name = 'listIncompleteTasks'
        ..returns = refer('Future<List<ZfaTaskRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = Code('''
final pending = _tasks.values
    .where((t) => !_isTerminal(t.status))
    .toList()
  ..sort((a, b) => a.taskId.compareTo(b.taskId));
return List<ZfaTaskRecord>.unmodifiable(pending);
'''),
    ),
    Method(
      (m) => m
        ..name = 'listDueTasks'
        ..returns = refer('Future<List<ZfaTaskRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('nowMillis', 'int'))
        ..body = Code('''
final due = _tasks.values
    .where((t) {
      if (t.status != ZfaTaskStatus.waiting) return false;
      final next = t.nextAttemptAtMillis;
      return next != null && next <= nowMillis;
    })
    .toList()
  ..sort((a, b) {
    final byDue = a.nextAttemptAtMillis!.compareTo(b.nextAttemptAtMillis!);
    return byDue != 0 ? byDue : a.taskId.compareTo(b.taskId);
  });
return List<ZfaTaskRecord>.unmodifiable(due);
'''),
    ),
    Method(
      (m) => m
        ..name = 'recordAttempt'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..optionalParameters.addAll([
          _requiredNamed('taskId', 'String'),
          _requiredNamed('ownerId', 'String'),
          _requiredNamed('attemptCount', 'int'),
          _requiredNamed('nextAttemptAtMillis', 'int?'),
          _requiredNamed('lastFailure', 'Map<String, Object?>'),
          _requiredNamed('updatedAtMillis', 'int'),
        ])
        ..body = _serializedBody('''
final existing = _tasks[taskId];
if (existing == null || existing.ownerId != ownerId) return false;
final parked = nextAttemptAtMillis != null;
final recorded = existing.copyWith(
  attemptCount: attemptCount,
  nextAttemptAtMillis: nextAttemptAtMillis,
  lastFailure: lastFailure,
  updatedAtMillis: updatedAtMillis,
  status: parked ? ZfaTaskStatus.waiting : existing.status,
  leaseExpiresAtMillis: parked ? 0 : existing.leaseExpiresAtMillis,
);
await _append('task', 'upsert', taskId, recorded.toWire());
_tasks[taskId] = recorded;
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'saveCheckpoint'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('checkpoint', 'ZfaTaskCheckpoint'))
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedBody('''
final task = _tasks[checkpoint.taskId];
if (task == null || task.ownerId != ownerId) return false;
final key = _checkpointKey(checkpoint.taskId, checkpoint.phaseIndex);
await _append('cp', 'upsert', key, checkpoint.toWire());
_checkpoints[key] = checkpoint;
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'compactCompletedBefore'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('maxRetainedCompleted', 'int'))
        ..body = _serializedBody('''
final keepCount = maxRetainedCompleted < 0 ? 0 : maxRetainedCompleted;
if (_terminalOrder.length <= keepCount) return;
final evictCount = _terminalOrder.length - keepCount;
final toEvict = _terminalOrder.sublist(0, evictCount);
for (final taskId in toEvict) {
  await _append('task', 'evict', taskId, const <String, Object?>{});
  _tasks.remove(taskId);
  _checkpoints.removeWhere((key, _) => key.startsWith('\$taskId|'));
}
_terminalOrder.removeRange(0, evictCount);
'''),
    ),
  ];

  // ---------------------------------------------------------------------------
  // The shared leased acquire
  // ---------------------------------------------------------------------------

  /// The one `tryAcquire` both leased interfaces declare.
  ///
  /// `ZfaTaskStorage.tryAcquire` takes a `ZfaTaskRecord` and
  /// `ZfaIdempotencyStorage.tryAcquire` a `ZfaIdempotencyRecord`; one class
  /// implementing both can only override them with a parameter type that is a
  /// supertype of both, so the emitted method takes `Object` and dispatches on
  /// what it was handed (an unrelated record is refused).
  Method _tryAcquireMethod() => Method(
    (m) => m
      ..name = 'tryAcquire'
      ..returns = refer('Future<bool>')
      ..annotations.add(refer('override'))
      ..requiredParameters.add(_param('record', 'Object'))
      ..optionalParameters.add(_requiredNamed('nowMillis', 'int'))
      ..body = _serializedBody('''
if (record is ZfaTaskRecord) {
  final existing = _tasks[record.taskId];
  if (existing == null) {
    await _append('task', 'upsert', record.taskId, record.toWire());
    _tasks[record.taskId] = record;
    _noteTerminal(record);
    return true;
  }
  if (existing.status == ZfaTaskStatus.completed) return false;
  final sameOwner = existing.ownerId == record.ownerId;
  final leaseExpired = existing.leaseExpiresAtMillis <= nowMillis;
  final parkedForRecovery =
      existing.status == ZfaTaskStatus.compensationFailed;
  if (!sameOwner && !leaseExpired && !parkedForRecovery) return false;
  // The wait is over the moment a runner owns the task again: keeping the
  // instant would leave an acquired task looking parked to listDueTasks.
  // `copyWith` sentinel-defaults this parameter, so omitting it KEEPS the
  // parked instant and the clear is an explicit null. It travels through a
  // local because `avoid_redundant_argument_values` reads a null argument as
  // the default (it cannot see the sentinel), and the proof rules forbid a
  // suppression comment.
  int? clearedInstant;
  final acquired = existing.copyWith(
    ownerId: record.ownerId,
    leaseExpiresAtMillis: record.leaseExpiresAtMillis,
    status: record.status,
    nextAttemptAtMillis: clearedInstant,
  );
  await _append('task', 'upsert', record.taskId, acquired.toWire());
  _tasks[record.taskId] = acquired;
  _noteTerminal(acquired);
  return true;
}
if (record is ZfaIdempotencyRecord) {
  final existing = _idempotency[record.requestId];
  if (existing != null &&
      (existing.status == ZfaIdempotencyStatus.committed ||
          existing.replayPolicy == ZfaReplayPolicy.unsafe ||
          existing.leaseExpiresAtMillis > nowMillis)) {
    return false;
  }
  await _append('idem', 'upsert', record.requestId, record.toWire());
  _idempotency[record.requestId] = record;
  return true;
}
return false;
'''),
  );

  // ---------------------------------------------------------------------------
  // ZfaIdempotencyStorage
  // ---------------------------------------------------------------------------

  List<Method> _idempotencyMethods() => [
    Method(
      (m) => m
        ..name = 'load'
        ..returns = refer('Future<ZfaIdempotencyRecord?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('requestId', 'String'))
        ..body = Code('return _idempotency[requestId];'),
    ),
    Method(
      (m) => m
        ..name = 'renew'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..optionalParameters.addAll([
          _requiredNamed('requestId', 'String'),
          _requiredNamed('ownerId', 'String'),
          _requiredNamed('newLeaseExpiresAtMillis', 'int'),
        ])
        ..body = _serializedBody('''
final existing = _idempotency[requestId];
if (existing == null ||
    existing.status != ZfaIdempotencyStatus.inFlight ||
    existing.ownerId != ownerId) {
  return false;
}
final renewed = existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('idem', 'upsert', requestId, renewed.toWire());
_idempotency[requestId] = renewed;
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'commit'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaIdempotencyRecord'))
        ..body = _serializedBody('''
await _append('idem', 'upsert', record.requestId, record.toWire());
_idempotency[record.requestId] = record;
'''),
    ),
    Method(
      (m) => m
        ..name = 'release'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('requestId', 'String'))
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedBody('''
final existing = _idempotency[requestId];
if (existing == null ||
    existing.status != ZfaIdempotencyStatus.inFlight ||
    existing.ownerId != ownerId) {
  return;
}
await _append('idem', 'delete', requestId, const <String, Object?>{});
_idempotency.remove(requestId);
'''),
    ),
    Method(
      (m) => m
        ..name = 'compactExpired'
        ..returns = refer('Future<int>')
        ..annotations.add(refer('override'))
        ..optionalParameters.add(_requiredNamed('beforeMillis', 'int'))
        ..body = _serializedBody('''
final doomed = <String>[];
for (final entry in _idempotency.entries) {
  final record = entry.value;
  if (record.status == ZfaIdempotencyStatus.committed &&
      record.completedAtMillis != null &&
      record.completedAtMillis! < beforeMillis) {
    doomed.add(entry.key);
  }
}
for (final requestId in doomed) {
  await _append('idem', 'delete', requestId, const <String, Object?>{});
  _idempotency.remove(requestId);
}
return doomed.length;
'''),
    ),
  ];

  // ---------------------------------------------------------------------------
  // ZfaJournalStorage
  // ---------------------------------------------------------------------------

  List<Method> _journalMethods() => [
    Method(
      (m) => m
        ..name = 'append'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaWalRecord'))
        ..body = _serializedBody('''
await _append('wal', 'upsert', record.recordId, record.toWire());
if (record.sequence > _walMaxSequence) {
  _walMaxSequence = record.sequence;
}
_journal[record.recordId] = record;
'''),
    ),
    Method(
      (m) => m
        ..name = 'markCommitted'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('recordId', 'String'))
        ..optionalParameters.add(
          Parameter(
            (p) => p
              ..name = 'commitMetadata'
              ..named = true
              ..type = refer('Map<String, Object?>?'),
          ),
        )
        ..body = _serializedBody('''
final existing = _journal[recordId];
if (existing == null) return;
final committed = existing.copyWith(status: ZfaWalStatus.committed);
await _append('wal', 'upsert', recordId, committed.toWire());
_journal[recordId] = committed;
'''),
    ),
    Method(
      (m) => m
        ..name = 'readUncommitted'
        ..returns = refer('Future<List<ZfaWalRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = Code(
          'return _journalOrdered()'
          '.where((r) => r.status == ZfaWalStatus.pending)'
          '.toList(growable: false);',
        ),
    ),
    Method(
      (m) => m
        ..name = 'readAll'
        ..returns = refer('Future<List<ZfaWalRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = Code(
          'return List<ZfaWalRecord>.unmodifiable(_journalOrdered());',
        ),
    ),
    Method(
      (m) => m
        ..name = 'compactThrough'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('sequenceNumber', 'int'))
        ..body = _serializedBody('''
final doomed = _journal.values
    .where((r) => r.sequence <= sequenceNumber)
    .map((r) => r.recordId)
    .toList();
final removed = <String, ZfaWalRecord>{};
for (final recordId in doomed) {
  final record = _journal.remove(recordId);
  if (record != null) {
    removed[recordId] = record;
  }
}
try {
  await _rewrite();
} on Object {
  // The rewrite is the durable half: a failure restores the in-memory entries
  // so RAM never claims a compaction the file does not hold.
  _journal.addAll(removed);
  rethrow;
}
'''),
    ),
    Method(
      (m) => m
        ..name = 'maxSequence'
        ..returns = refer('Future<int>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = Code('return _walMaxSequence;'),
    ),
  ];

  // ---------------------------------------------------------------------------
  // ZfaOutboxStorage
  // ---------------------------------------------------------------------------

  List<Method> _outboxMethods() => [
    Method(
      (m) => m
        ..name = 'enqueue'
        ..returns = refer('Future<void>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('entry', 'ZfaOutboxEntry'))
        ..body = Code('return upsert(entry);'),
    ),
    Method(
      (m) => m
        ..name = 'upsert'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('entry', 'ZfaOutboxEntry'))
        ..body = _serializedBody('''
await _append('out', 'upsert', entry.entryId, entry.toWire());
final previous = _outbox[entry.entryId];
if (previous != null) {
  _dropOutboxKey(previous);
}
_outbox[entry.entryId] = entry;
_delivered.remove(entry.entryId);
_indexOutboxEntry(entry);
'''),
    ),
    Method(
      (m) => m
        ..name = 'findByKey'
        ..returns = refer('Future<ZfaOutboxEntry?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          _param('entityType', 'String'),
          _param('entityKeyWire', 'Map<String, Object?>'),
        ])
        ..body = Code('''
final entryId =
    _entryIdByKey[entityType]?[zfaPrincipalKeyWireDigest(entityKeyWire)];
if (entryId == null) return null;
return _outbox[entryId];
'''),
    ),
    Method(
      (m) => m
        ..name = 'readPending'
        ..returns = refer('Future<List<ZfaOutboxEntry>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = Code('''
final pending = _outbox.values
    .where((e) => !_delivered.contains(e.entryId))
    .toList()
  ..sort((a, b) {
    final byTime = a.createdAtMillis.compareTo(b.createdAtMillis);
    return byTime != 0 ? byTime : a.entryId.compareTo(b.entryId);
  });
return List<ZfaOutboxEntry>.unmodifiable(pending);
'''),
    ),
    Method(
      (m) => m
        ..name = 'readDue'
        ..returns = refer('Future<List<ZfaOutboxEntry>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('nowMillis', 'int'))
        ..optionalParameters.add(
          Parameter(
            (p) => p
              ..name = 'limit'
              ..named = true
              ..type = refer('int?'),
          ),
        )
        ..body = Code('''
final due = _outbox.values
    .where((e) => !_delivered.contains(e.entryId))
    .where((e) {
      final retryAt = e.nextRetryAtMillis;
      return retryAt == null || retryAt <= nowMillis;
    })
    .toList()
  ..sort((a, b) {
    final byTime = a.createdAtMillis.compareTo(b.createdAtMillis);
    return byTime != 0 ? byTime : a.entryId.compareTo(b.entryId);
  });
return List<ZfaOutboxEntry>.unmodifiable(
  limit == null ? due : due.take(limit),
);
'''),
    ),
    Method(
      (m) => m
        ..name = 'markDelivered'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('entryId', 'String'))
        ..body = _serializedBody('''
final entry = _outbox[entryId];
if (entry == null || _delivered.contains(entryId)) return;
await _append('out', 'deliver', entryId, const <String, Object?>{});
_delivered.add(entryId);
_dropOutboxKey(entry);
'''),
    ),
    Method(
      (m) => m
        ..name = 'stampAttempt'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('entryIds', 'Iterable<String>'))
        ..optionalParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'attemptDelta'
              ..named = true
              ..required = true
              ..type = refer('int'),
          ),
          Parameter(
            (p) => p
              ..name = 'nextRetryAtMillis'
              ..named = true
              ..required = true
              ..type = refer('int'),
          ),
          Parameter(
            (p) => p
              ..name = 'lastError'
              ..named = true
              ..required = true
              ..type = refer('String'),
          ),
        ])
        ..body = _serializedBody('''
for (final entryId in entryIds) {
  final entry = _outbox[entryId];
  if (entry == null || _delivered.contains(entryId)) continue;
  final stamped = entry.copyWith(
    attemptCount: entry.attemptCount + attemptDelta,
    nextRetryAtMillis: nextRetryAtMillis,
    lastError: lastError,
  );
  await _append('out', 'upsert', entryId, stamped.toWire());
  _outbox[entryId] = stamped;
}
'''),
    ),
    Method(
      (m) => m
        ..name = 'compactDelivered'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..body = _serializedBody('''
final removed = <String, ZfaOutboxEntry>{
  for (final id in _delivered) id: ?_outbox[id],
};
_outbox.removeWhere((id, _) => _delivered.contains(id));
_delivered.clear();
try {
  await _rewrite();
} on Object {
  // The rewrite is the durable half: a failure restores the in-memory entries
  // so RAM never claims a compaction the file does not hold.
  _outbox.addAll(removed);
  _delivered.addAll(removed.keys);
  rethrow;
}
'''),
    ),
    ..._cursorMethods(),
  ];

  // ---------------------------------------------------------------------------
  // ZfaOutboxStorage.cursor — the sync pull base
  // ---------------------------------------------------------------------------

  /// The three cursor members the kernel added to `ZfaOutboxStorage` after this
  /// backend shipped (the sync worker's committed pull base).
  ///
  /// The cursor is DURABLE, not a field the engine keeps in memory: the worker
  /// writes it in the same step as the retire of the batch it covers, so a
  /// backend that answered `loadCursor()` from a warmed-up field would report a
  /// base a crash had already lost and skip every delta the base hides. It is
  /// therefore persisted as one more engine record — `_append('cursor', …)` —
  /// replayed by [_applyMethod], re-emitted by [_rewriteMethod], and held in a
  /// table of its own on the SQLite backend.
  ///
  /// The id is fixed because the interface carries exactly one cursor: the base
  /// the next pull advances from is a property of the outbox, not of an entry.
  List<Method> _cursorMethods() => [
    Method(
      (m) => m
        ..name = 'loadCursor'
        ..returns = refer('Future<String?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..docs.add(
          '/// The base the last committed pull advanced to, or `null` when no '
          'pull has committed one.',
        )
        ..body = Code('return _cursor;'),
    ),
    Method(
      (m) => m
        ..name = 'saveCursor'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('cursor', 'String'))
        ..docs.add(
          '/// Commits [cursor] as the base the next pull advances from, ahead '
          'of the call returning.',
        )
        ..body = _serializedBody('''
await _append(
  'cursor',
  'save',
  _cursorRecordId,
  <String, Object?>{'cursor': cursor},
);
_cursor = cursor;
'''),
    ),
    Method(
      (m) => m
        ..name = 'clearCursor'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..docs.add(
          '/// Clears the stored cursor, so the next pull asks for the whole '
          'remote state.',
        )
        ..body = _serializedBody('''
await _append('cursor', 'clear', _cursorRecordId, const <String, Object?>{});
_cursor = null;
'''),
    ),
  ];

  // ---------------------------------------------------------------------------
  // Engine: append / replay / rewrite / lock liveness
  // ---------------------------------------------------------------------------

  List<Method> _engineMethods(DurableStorageBackend backend) => [
    _serializedMethod(),
    _requireOpenMethod(),
    _appendMethod(backend),
    _replayMethod(backend),
    _rewriteMethod(backend),
    if (backend == DurableStorageBackend.sqlite) _createTablesMethod(),
    if (backend == DurableStorageBackend.sqlite) _migrateMethod(),
    if (backend == DurableStorageBackend.sqlite) _migrateLegacyTablesMethod(),
    if (backend == DurableStorageBackend.sqlite) _hasLegacyShapeMethod(),
    if (backend == DurableStorageBackend.sqlite) _requireAutocommitMethod(),
    if (backend == DurableStorageBackend.sqlite) _decodeWireMethod(),
    if (backend == DurableStorageBackend.jsonl) _readLinesMethod(),
    _applyMethod(),
    _indexOutboxEntryMethod(),
    _dropOutboxKeyMethod(),
    if (backend == DurableStorageBackend.jsonl) _encodeEnvelopeMethod(),
    _isTerminalMethod(),
    _noteTerminalMethod(),
    _journalOrderedMethod(),
    _checkpointKeyMethod(),
    _acquireOwnerMethod(className(backend)),
    _ownerAnswersMethod(),
    _releaseOwnerMethod(),
  ];

  /// Refuses a mutation while the shared connection carries an open
  /// transaction.
  ///
  /// The in-memory model is updated as each durable statement runs, so a host
  /// transaction held across a storage call would leave `loadTask` /
  /// `listIncompleteTasks` / recovery ahead of the file the moment the host
  /// rolled back. The storage cannot observe a host's commit or rollback, so
  /// it refuses instead of silently desyncing: the host commits or rolls back
  /// first, then calls the durable runtime.
  Method _requireAutocommitMethod() => Method(
    (m) => m
      ..name = '_requireAutocommit'
      ..returns = refer('void')
      ..body = Code(r'''
if (!_db.autocommit) {
  throw AppFailure.storage(
    message:
        'SqliteDurableStorage refused: the shared connection has an open '
        'transaction --> fix: commit or roll back before using the durable '
        'runtime.',
    code: 'storage.host_transaction',
  );
}
'''),
  );

  /// Refuses a mutation the wrapper can no longer make durable.
  ///
  /// A retained reference outlives close(): without this guard its next write
  /// lands behind the lock's new owner, whose replay already ran and can never
  /// see the record (zuraffa_codegen#825).
  ///
  /// The predicate is [_lockReleased], not the `_closed` flag, because the two
  /// mechanisms have to agree on the seam: `_closed` stops NEW work from
  /// joining the write queue (zuraffa_codegen#824), while a mutation admitted
  /// before that still drains under this owner's lock. Refusing on `_closed`
  /// would abort the very write `close` is waiting to finish; [_lockReleased]
  /// is only set once the queue and the in-flight writes have drained and the
  /// lock is about to change hands, so #825's guarantee and #824's drain
  /// guarantee hold at the same time.
  Method _requireOpenMethod() => Method(
    (m) => m
      ..name = '_requireOpen'
      ..returns = refer('void')
      ..body = Code(r'''
if (_lockReleased) {
  throw AppFailure.storage(
    message:
        'durable storage refused: the storage is closed --> fix: open a new '
        'storage instead of reusing a closed one.',
    code: 'storage.closed',
  );
}
'''),
  );

  /// Runs the SQLite schema migrations this build knows, forward only.
  ///
  /// The stamp lives in `durable_meta`, never in `PRAGMA user_version`: the
  /// connection may be the host's own, and `user_version` is database-global,
  /// so a host stamped by its own migrations would be misread as ours (refused
  /// as newer, assumed already migrated, or have its stamp rewritten). A
  /// durable schema written by a newer build is still refused (a downgrade
  /// would drop columns a newer reader depends on), and an older one is
  /// brought up by the idempotent table creation before the stamp advances.
  ///
  /// A database written by the pre-namespace build carries no `durable_meta`
  /// stamp, so it reads as version 0 even though its rows are all there under
  /// the legacy names: the legacy rows are copied forward BEFORE the stamp,
  /// in the same savepoint, so a crash can never stamp as migrated a store
  /// that still replays empty (#814).
  Method _migrateMethod() => Method(
    (m) => m
      ..name = '_migrate'
      ..returns = refer('void')
      ..body = Code(r'''
_db.execute(
  'CREATE TABLE IF NOT EXISTS durable_meta ('
  'key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',
);
final stamp = _db.select(
  "SELECT value FROM durable_meta WHERE key = 'schema_version'",
);
final current = stamp.isEmpty
    ? 0
    : int.parse(stamp.first.columnAt(0) as String);
if (current > _schemaVersion) {
  throw AppFailure.storage(
    message:
        'SqliteDurableStorage.open refused: the durable schema is newer '
        '(${current.toString()}) than this build (${_schemaVersion.toString()}) '
        '--> fix: upgrade the application; never downgrade the durable tables.',
    code: 'storage.schema_newer',
  );
}
if (current < _schemaVersion) {
  _createTables();
  // The copy and the stamp are ONE unit: a crash between them would leave
  // the store stamped as migrated while rows still lived only in the legacy
  // tables, and every later open would skip them forever.
  _db.execute('SAVEPOINT durable_migrate');
  try {
    if (current == 0) {
      _migrateLegacyTables();
    }
    _db.execute(
      "INSERT OR REPLACE INTO durable_meta (key, value) VALUES ('schema_version', ?)",
      <Object?>[_schemaVersion.toString()],
    );
    _db.execute('RELEASE durable_migrate');
  } on Object {
    try {
      _db.execute('ROLLBACK TO durable_migrate');
      _db.execute('RELEASE durable_migrate');
    } on Object {
      // SQLite already released the savepoint with the failed transaction
      // (SQLITE_FULL rolls the whole transaction back); the original
      // failure below is the one worth reporting.
    }
    rethrow;
  }
}
'''),
  );

  /// Carries a database written by the pre-namespace build forward: its rows
  /// live in `tasks`, `checkpoints`, `idempotency`, `journal`, `outbox` and
  /// `cursor`, and its stamp in `PRAGMA user_version`, which this build never
  /// reads. Without the copy the new stamp would declare migrated a store
  /// that then replays empty (#814).
  ///
  /// A legacy table is copied only when its shape is exactly the one this
  /// store wrote. The `durable_` prefix exists so a host's own `tasks` table
  /// is never adopted, and a name alone cannot tell the two apart: copying a
  /// host table with other columns would fail the open, and one that happens
  /// to carry a `wire` column would import foreign rows. `INSERT OR REPLACE`
  /// makes the copy idempotent, so a re-run after a crash is harmless.
  Method _migrateLegacyTablesMethod() => Method(
    (m) => m
      ..name = '_migrateLegacyTables'
      ..returns = refer('void')
      ..body = Code(r'''
if (_hasLegacyShape('tasks', const <String>['id', 'wire'])) {
  _db.execute(
    'INSERT OR REPLACE INTO durable_tasks (id, wire) '
    'SELECT id, wire FROM tasks',
  );
}
if (_hasLegacyShape('checkpoints', const <String>['id', 'wire'])) {
  _db.execute(
    'INSERT OR REPLACE INTO durable_checkpoints (id, wire) '
    'SELECT id, wire FROM checkpoints',
  );
}
if (_hasLegacyShape('idempotency', const <String>['id', 'wire'])) {
  _db.execute(
    'INSERT OR REPLACE INTO durable_idempotency (id, wire) '
    'SELECT id, wire FROM idempotency',
  );
}
if (_hasLegacyShape('journal', const <String>['id', 'wire'])) {
  _db.execute(
    'INSERT OR REPLACE INTO durable_journal (id, wire) '
    'SELECT id, wire FROM journal',
  );
}
if (_hasLegacyShape('outbox', const <String>['id', 'wire', 'delivered'])) {
  _db.execute(
    'INSERT OR REPLACE INTO durable_outbox (id, wire, delivered) '
    'SELECT id, wire, delivered FROM outbox',
  );
}
if (_hasLegacyShape('cursor', const <String>['id', 'wire'])) {
  _db.execute(
    'INSERT OR REPLACE INTO durable_cursor (id, wire) '
    'SELECT id, wire FROM cursor',
  );
}
'''),
  );

  /// Whether [table] carries exactly [columns], in order: the shape the
  /// pre-namespace durable store wrote, and the only thing that distinguishes
  /// it from a host's same-named table.
  Method _hasLegacyShapeMethod() => Method(
    (m) => m
      ..name = '_hasLegacyShape'
      ..returns = refer('bool')
      ..requiredParameters.addAll([
        _param('table', 'String'),
        _param('columns', 'List<String>'),
      ])
      ..body = Code(r'''
final info = _db.select(
  'SELECT name FROM pragma_table_info(?)',
  <Object?>[table],
);
if (info.length != columns.length) return false;
for (var index = 0; index < columns.length; index++) {
  if (info[index]['name'] != columns[index]) return false;
}
return true;
'''),
  );

  /// The schema: one `durable_`-prefixed table per durability interface, each
  /// holding the latest committed wire record per id. `durable_outbox`
  /// carries the delivered flag the in-memory model keeps in a separate set,
  /// so a delivered entry survives a reopen without a second table. The
  /// prefix keeps the store a guest in a host database: a host `tasks` table
  /// is neither adopted by `CREATE TABLE IF NOT EXISTS`, copied by the legacy
  /// migration, nor overwritten.
  Method _createTablesMethod() => Method(
    (m) => m
      ..name = '_createTables'
      ..returns = refer('void')
      ..body = Code(r'''
_db.execute(
  'CREATE TABLE IF NOT EXISTS durable_tasks ('
  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
);
_db.execute(
  'CREATE TABLE IF NOT EXISTS durable_checkpoints ('
  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
);
_db.execute(
  'CREATE TABLE IF NOT EXISTS durable_idempotency ('
  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
);
_db.execute(
  'CREATE TABLE IF NOT EXISTS durable_journal ('
  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
);
_db.execute(
  'CREATE TABLE IF NOT EXISTS durable_outbox ('
  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL, '
  'delivered INTEGER NOT NULL DEFAULT 0)',
);
_db.execute(
  'CREATE TABLE IF NOT EXISTS durable_cursor ('
  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
);
'''),
  );

  /// Decodes one stored wire column back into the record's wire map.
  Method _decodeWireMethod() => Method(
    (m) => m
      ..name = '_decodeWire'
      ..returns = refer('Map<String, Object?>')
      ..requiredParameters.add(_param('encoded', 'String'))
      ..body = Code(
        'final decoded = jsonDecode(encoded);\n'
        'return Map<String, Object?>.from(decoded as Map<Object?, Object?>);',
      ),
  );

  Method _readLinesMethod() => Method(
    (m) => m
      ..name = '_readLines'
      ..returns = refer('Future<List<String>>')
      ..modifier = MethodModifier.async
      ..body = Code(r'''
if (!await _file.exists()) return const <String>[];
final content = await _file.readAsString();
return content.split('\n');
'''),
  );

  Method _applyMethod() => Method(
    (m) => m
      ..name = '_apply'
      ..returns = refer('void')
      ..requiredParameters.addAll([
        _param('kind', 'String'),
        _param('op', 'String'),
        _param('id', 'String'),
        _param('wire', 'Map<String, Object?>'),
      ])
      ..body = Code('''
switch (kind) {
  case 'task':
    if (op == 'evict') {
      _tasks.remove(id);
      _terminalOrder.remove(id);
      _checkpoints.removeWhere((key, _) => key.startsWith('\$id|'));
      return;
    }
    if (op == 'status') {
      final existing = _tasks[id];
      if (existing != null) {
        final status = ZfaTaskStatus.values.byName(wire['status']! as String);
        final updated = existing.copyWith(status: status);
        _tasks[id] = updated;
        _noteTerminal(updated);
      }
      return;
    }
    final task = zfaDecodeTaskRecord(wire).getOrThrow();
    _tasks[id] = task;
    _noteTerminal(task);
  case 'cp':
    _checkpoints[id] = ZfaTaskCheckpoint.fromWire(wire).getOrThrow();
  case 'idem':
    if (op == 'delete') {
      _idempotency.remove(id);
      return;
    }
    _idempotency[id] = ZfaIdempotencyRecord.fromWire(wire).getOrThrow();
  case 'wal':
    _journal[id] = ZfaWalRecord.fromWire(wire).getOrThrow();
  case 'out':
    if (op == 'deliver') {
      _delivered.add(id);
      final deliveredEntry = _outbox[id];
      if (deliveredEntry != null) {
        _dropOutboxKey(deliveredEntry);
      }
      return;
    }
    final previousEntry = _outbox[id];
    if (previousEntry != null) {
      _dropOutboxKey(previousEntry);
    }
    final appliedEntry = ZfaOutboxEntry.fromWire(wire).getOrThrow();
    _outbox[id] = appliedEntry;
    _delivered.remove(id);
    _indexOutboxEntry(appliedEntry);
  case 'cursor':
    _cursor = op == 'clear' ? null : wire['cursor']! as String;
}
'''),
  );

  /// Records [entry]'s `(entityType, keyDigest)` row in the keyed-read index.
  Method _indexOutboxEntryMethod() => Method(
    (m) => m
      ..name = '_indexOutboxEntry'
      ..returns = refer('void')
      ..requiredParameters.add(_param('entry', 'ZfaOutboxEntry'))
      ..body = Code('''
final byKey = _entryIdByKey[entry.entityType] ??= <String, String>{};
byKey[zfaPrincipalKeyWireDigest(entry.entityKeyWire)] = entry.entryId;
'''),
  );

  /// Drops [entry]'s keyed-read row, but only while it still names [entry] —
  /// a delivered tombstone and a newer entry can share the same key.
  Method _dropOutboxKeyMethod() => Method(
    (m) => m
      ..name = '_dropOutboxKey'
      ..returns = refer('void')
      ..requiredParameters.add(_param('entry', 'ZfaOutboxEntry'))
      ..body = Code('''
final byKey = _entryIdByKey[entry.entityType];
if (byKey == null) return;
final digest = zfaPrincipalKeyWireDigest(entry.entityKeyWire);
if (byKey[digest] == entry.entryId) {
  byKey.remove(digest);
}
if (byKey.isEmpty) {
  _entryIdByKey.remove(entry.entityType);
}
'''),
  );

  Method _encodeEnvelopeMethod() => Method(
    (m) => m
      ..name = '_encodeEnvelope'
      ..returns = refer('String')
      ..static = true
      ..requiredParameters.addAll([
        _param('kind', 'String'),
        _param('op', 'String'),
        _param('id', 'String'),
        _param('wire', 'Map<String, Object?>'),
      ])
      ..body = Code('''
return jsonEncode(<String, Object?>{
  'kind': kind,
  'op': op,
  'id': id,
  'wire': wire,
});
'''),
  );

  Method _noteTerminalMethod() => Method(
    (m) => m
      ..name = '_noteTerminal'
      ..returns = refer('void')
      ..requiredParameters.add(_param('record', 'ZfaTaskRecord'))
      ..body = Code('''
final terminal = _isTerminal(record.status);
_terminalOrder.remove(record.taskId);
if (terminal) {
  _terminalOrder.add(record.taskId);
}
'''),
  );

  /// The one terminal-status predicate: the kernel keeps a single
  /// `_isTerminal`, and re-encoding its set per call site drifts the moment a
  /// kernel release adds a terminal status.
  Method _isTerminalMethod() => Method(
    (m) => m
      ..name = '_isTerminal'
      ..returns = refer('bool')
      ..requiredParameters.add(_param('status', 'ZfaTaskStatus'))
      ..body = Code('''
return status == ZfaTaskStatus.completed ||
    status == ZfaTaskStatus.failed ||
    status == ZfaTaskStatus.aborted;
'''),
  );

  /// The one write queue every mutation and every compaction rewrite runs on.
  ///
  /// Dart runs one isolate, but an `async` body yields at every `await`:
  /// without a queue two callers read the same in-memory eligibility state,
  /// both await their durable write, and both win the lease; and a rewrite
  /// that snapshots the maps while an append is between its write and its
  /// cache update replaces the acknowledged record with a stale snapshot.
  /// Serializing the WHOLE check-write-update unit closes every such window,
  /// on both backends, without changing a public signature.
  /// A serialized body must never await another serialized method on the
  /// same instance: the inner action queues behind the outer one, so the
  /// queue deadlocks with no error (the lease simply expires). Compose such
  /// work inside one body instead.
  ///
  /// After [close] the queue refuses new work with the same typed
  /// [AppFailure] (`storage.closed`) the write paths raise, so a closed
  /// wrapper answers one contract however the caller reaches it; the actions
  /// already queued before it are drained by `close` itself.
  Method _serializedMethod() => Method(
    (m) => m
      ..name = '_serialized'
      ..types.add(refer('T'))
      ..returns = refer('Future<T>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'action'
            ..type = refer('Future<T> Function()'),
        ),
      )
      ..body = Code('''
if (_closed) {
  return Future<T>.error(
    AppFailure.storage(
      message:
          'durable storage refused: the storage is closed --> fix: open a new '
          'storage instead of reusing a closed one.',
      code: 'storage.closed',
    ),
  );
}
final result = _writeTail.then((_) => action());
// A failed mutation reaches its own caller, but never wedges the queue:
// the next queued action still runs.
_writeTail = result.then<void>((_) {}, onError: (Object _) {});
return result;
'''),
  );

  /// Runs [body] as one queued mutation, so no other mutation or compaction
  /// interleaves with its eligibility check, durable write and cache update.
  Code _serializedBody(String body) => Code('''
return _serialized(() async {
$body
});
''');

  Method _appendMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = '_append'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        _param('kind', 'String'),
        _param('op', 'String'),
        _param('id', 'String'),
        _param('wire', 'Map<String, Object?>'),
      ])
      ..body = Code(
        backend == DurableStorageBackend.jsonl
            ? '''
_requireOpen();
_inFlight++;
try {
  final envelope = <String, Object?>{
    'kind': kind,
    'op': op,
    'id': id,
    'wire': wire,
  };
  await _file.writeAsString('\${jsonEncode(envelope)}\\n', mode: FileMode.writeOnlyAppend, flush: true);
} finally {
  _inFlight--;
}
'''
            : _sqliteAppendBody(),
      ),
  );

  /// One committed SQL statement per mutation: an upsert into the interface's
  /// table, a delete for a tombstone, a delivered flag for the outbox.
  String _sqliteAppendBody() => r'''
_requireOpen();
_requireAutocommit();
final encoded = jsonEncode(wire);
switch (kind) {
  case 'task':
    if (op == 'evict') {
      _db.execute('DELETE FROM durable_tasks WHERE id = ?', <Object?>[id]);
      // The task's checkpoint rows are keyed `$id|<phaseIndex>` and `_apply`
      // drops them too: leaving them in the table would replay them back into
      // _checkpoints on the next open and grow the table without bound.
      // substr, not LIKE: task ids may contain `%` or `_`.
      _db.execute(
        'DELETE FROM durable_checkpoints WHERE substr(id, 1, ?) = ?',
        <Object?>[id.length + 1, '$id|'],
      );
      return;
    }
    _db.execute(
      'INSERT OR REPLACE INTO durable_tasks (id, wire) VALUES (?, ?)',
      <Object?>[id, encoded],
    );
  case 'cp':
    _db.execute(
      'INSERT OR REPLACE INTO durable_checkpoints (id, wire) VALUES (?, ?)',
      <Object?>[id, encoded],
    );
  case 'idem':
    if (op == 'delete') {
      _db.execute('DELETE FROM durable_idempotency WHERE id = ?', <Object?>[id]);
      return;
    }
    _db.execute(
      'INSERT OR REPLACE INTO durable_idempotency (id, wire) VALUES (?, ?)',
      <Object?>[id, encoded],
    );
  case 'wal':
    _db.execute(
      'INSERT OR REPLACE INTO durable_journal (id, wire) VALUES (?, ?)',
      <Object?>[id, encoded],
    );
  case 'out':
    if (op == 'deliver') {
      _db.execute(
        'UPDATE durable_outbox SET delivered = 1 WHERE id = ?',
        <Object?>[id],
      );
      return;
    }
    _db.execute(
      'INSERT OR REPLACE INTO durable_outbox (id, wire, delivered) '
      'VALUES (?, ?, 0)',
      <Object?>[id, encoded],
    );
  case 'cursor':
    // A cleared cursor is a row DELETED, not a row holding `null`: the next
    // open must replay "no committed base", and an empty wire map cannot spell
    // that without a second sentinel this engine would have to decode.
    if (op == 'clear') {
      _db.execute('DELETE FROM durable_cursor WHERE id = ?', <Object?>[id]);
      return;
    }
    _db.execute(
      'INSERT OR REPLACE INTO durable_cursor (id, wire) VALUES (?, ?)',
      <Object?>[id, encoded],
    );
}''';

  Method _replayMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = '_replay'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        backend == DurableStorageBackend.jsonl
            ? _strictReplayBody()
            : _sqliteReplayBody(),
      ),
  );

  /// JSONL is the journal file itself, so every record must decode: a torn
  /// tail is the crash-interrupted write, anything else is corruption the
  /// caller must hear about instead of a silent gap in the replayed state.
  String _strictReplayBody() => '''
final lines = await _readLines();
final lastContentIndex = lines.lastIndexWhere((line) => line.trim().isNotEmpty);
var discardedTornTail = false;
for (var index = 0; index < lines.length; index++) {
  final trimmed = lines[index].trim();
  if (trimmed.isEmpty) continue;
  Object? decoded;
  try {
    decoded = jsonDecode(trimmed);
  } on FormatException {
    // A torn last write: the crash-interrupted tail is discarded, the
    // committed prefix replays exactly.
    if (index == lastContentIndex) {
      discardedTornTail = true;
      continue;
    }
    throw AppFailure.storage(
      message: 'Corrupt durable record at line \${index + 1} of '
          '\${_file.path}: not JSON',
      code: 'storage.corrupt_record',
    );
  }
  if (decoded is! Map<String, Object?>) {
    throw AppFailure.storage(
      message: 'Corrupt durable record at line \${index + 1} of '
          '\${_file.path}: not an envelope object',
      code: 'storage.corrupt_record',
    );
  }
  final kind = decoded['kind'];
  final op = decoded['op'];
  final id = decoded['id'];
  if (kind is! String || op is! String || id is! String) {
    throw AppFailure.storage(
      message: 'Corrupt durable record at line \${index + 1} of '
          '\${_file.path}: envelope without kind/op/id',
      code: 'storage.corrupt_record',
    );
  }
  final wire = decoded['wire'];
  if (wire is! Map<String, Object?>) {
    throw AppFailure.storage(
      message: 'Corrupt durable record "\$id" at line \${index + 1} of '
          '\${_file.path}: envelope without a wire map',
      code: 'storage.corrupt_record',
    );
  }
  try {
    _apply(kind, op, id, wire);
  } on Object catch (error) {
    throw AppFailure.storage(
      message: 'Corrupt durable record "\$id" at line \${index + 1} of '
          '\${_file.path}: \$error',
      code: 'storage.corrupt_record',
    );
  }
}
_walMaxSequence = _journal.values.fold<int>(
  0,
  (max, r) => r.sequence > max ? r.sequence : max,
);
// The torn tail is gone from MEMORY, so it must leave the FILE too: `_append`
// only ever appends, so a torn line left in place stops being last the moment
// the next record lands after it, and every later open would read it as
// corruption forever. One crash mid-write plus one write would brick the store.
if (discardedTornTail) await _rewrite();
''';

  /// SQLite replays its committed rows, one table per interface, in rowid
  /// order so the terminal-order list matches the append order the JSONL log
  /// preserves.
  ///
  /// A row that fails to decode is collected, not silently skipped: a crashed
  /// write cannot leave a partial row behind a committed transaction, so a
  /// failure means corruption or wire-schema drift, and opening must surface
  /// it instead of quietly losing the record.
  String _sqliteReplayBody() => r'''
final skipped = <String>[];
for (final row in _db.select(
  'SELECT id, wire FROM durable_tasks ORDER BY rowid',
)) {
  try {
    _apply(
      'task',
      'upsert',
      row['id']! as String,
      _decodeWire(row['wire']! as String),
    );
  } on Object catch (error) {
    skipped.add('durable_tasks ${row['id']}: $error');
  }
}
for (final row in _db.select(
  'SELECT id, wire FROM durable_checkpoints ORDER BY rowid',
)) {
  try {
    _apply(
      'cp',
      'upsert',
      row['id']! as String,
      _decodeWire(row['wire']! as String),
    );
  } on Object catch (error) {
    skipped.add('durable_checkpoints ${row['id']}: $error');
  }
}
for (final row in _db.select(
  'SELECT id, wire FROM durable_idempotency ORDER BY rowid',
)) {
  try {
    _apply(
      'idem',
      'upsert',
      row['id']! as String,
      _decodeWire(row['wire']! as String),
    );
  } on Object catch (error) {
    skipped.add('durable_idempotency ${row['id']}: $error');
  }
}
for (final row in _db.select(
  'SELECT id, wire FROM durable_journal ORDER BY rowid',
)) {
  try {
    _apply(
      'wal',
      'upsert',
      row['id']! as String,
      _decodeWire(row['wire']! as String),
    );
  } on Object catch (error) {
    skipped.add('durable_journal ${row['id']}: $error');
  }
}
for (final row in _db.select(
  'SELECT id, wire, delivered FROM durable_outbox ORDER BY rowid',
)) {
  final id = row['id']! as String;
  try {
    _apply('out', 'upsert', id, _decodeWire(row['wire']! as String));
  } on Object catch (error) {
    skipped.add('durable_outbox $id: $error');
    continue;
  }
  if ((row['delivered']! as int) != 0) {
    _apply('out', 'deliver', id, const <String, Object?>{});
  }
}
for (final row in _db.select(
  'SELECT id, wire FROM durable_cursor ORDER BY rowid',
)) {
  try {
    _apply(
      'cursor',
      'save',
      row['id']! as String,
      _decodeWire(row['wire']! as String),
    );
  } on Object catch (error) {
    skipped.add('durable_cursor ${row['id']}: $error');
  }
}
if (skipped.isNotEmpty) {
  throw AppFailure.storage(
    message: 'Replay skipped ${skipped.length} undecodable durable row(s): '
        '${skipped.join(', ')}',
    code: 'storage.corrupt_record',
  );
}
_walMaxSequence = _journal.values.fold<int>(
  0,
  (max, r) => r.sequence > max ? r.sequence : max,
);
''';

  Method _rewriteMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = '_rewrite'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..body = Code(
        backend == DurableStorageBackend.jsonl
            ? _jsonlRewriteBody()
            : _sqliteRewriteBody(),
      ),
  );

  String _jsonlRewriteBody() => '''
_requireOpen();
_inFlight++;
try {
  final lines = <String>[];
  for (final e in _tasks.entries) {
    lines.add(_encodeEnvelope('task', 'upsert', e.key, e.value.toWire()));
  }
  for (final e in _checkpoints.entries) {
    lines.add(_encodeEnvelope('cp', 'upsert', e.key, e.value.toWire()));
  }
  for (final e in _idempotency.entries) {
    lines.add(_encodeEnvelope('idem', 'upsert', e.key, e.value.toWire()));
  }
  for (final e in _journal.entries) {
    lines.add(_encodeEnvelope('wal', 'upsert', e.key, e.value.toWire()));
  }
  for (final e in _outbox.entries) {
    lines.add(_encodeEnvelope('out', 'upsert', e.key, e.value.toWire()));
    if (_delivered.contains(e.key)) {
      lines.add(_encodeEnvelope('out', 'deliver', e.key, const <String, Object?>{}));
    }
  }
  final cursor = _cursor;
  if (cursor != null) {
    lines.add(_encodeEnvelope(
      'cursor',
      'save',
      _cursorRecordId,
      <String, Object?>{'cursor': cursor},
    ));
  }
  final tmp = File('\${_file.path}.tmp');
  await tmp.writeAsString(lines.join('\\n') + (lines.isEmpty ? '' : '\\n'), flush: true);
  await tmp.rename(_file.path);
} finally {
  _inFlight--;
}
''';

  /// Rebuilds every table from the in-memory model inside one atomic unit:
  /// compaction is all-or-nothing, never a half-emptied database.
  ///
  /// A `SAVEPOINT` rather than `BEGIN IMMEDIATE`: savepoints nest, so the
  /// rewrite stays correct even when it runs inside a transaction the caller
  /// opened (a plain `BEGIN` there throws `cannot start a transaction within a
  /// transaction`). The caller-transaction precondition itself is enforced by
  /// [_requireAutocommit] at every mutation.
  String _sqliteRewriteBody() => r'''
_requireOpen();
_requireAutocommit();
_db.execute('SAVEPOINT durable_rewrite');
try {
  _db.execute('DELETE FROM durable_tasks');
  _db.execute('DELETE FROM durable_checkpoints');
  _db.execute('DELETE FROM durable_idempotency');
  _db.execute('DELETE FROM durable_journal');
  _db.execute('DELETE FROM durable_outbox');
  _db.execute('DELETE FROM durable_cursor');
  for (final e in _tasks.entries) {
    _db.execute(
      'INSERT OR REPLACE INTO durable_tasks (id, wire) VALUES (?, ?)',
      <Object?>[e.key, jsonEncode(e.value.toWire())],
    );
  }
  for (final e in _checkpoints.entries) {
    _db.execute(
      'INSERT OR REPLACE INTO durable_checkpoints (id, wire) VALUES (?, ?)',
      <Object?>[e.key, jsonEncode(e.value.toWire())],
    );
  }
  for (final e in _idempotency.entries) {
    _db.execute(
      'INSERT OR REPLACE INTO durable_idempotency (id, wire) VALUES (?, ?)',
      <Object?>[e.key, jsonEncode(e.value.toWire())],
    );
  }
  for (final e in _journal.entries) {
    _db.execute(
      'INSERT OR REPLACE INTO durable_journal (id, wire) VALUES (?, ?)',
      <Object?>[e.key, jsonEncode(e.value.toWire())],
    );
  }
  for (final e in _outbox.entries) {
    _db.execute(
      'INSERT OR REPLACE INTO durable_outbox (id, wire, delivered) '
      'VALUES (?, ?, ?)',
      <Object?>[
        e.key,
        jsonEncode(e.value.toWire()),
        _delivered.contains(e.key) ? 1 : 0,
      ],
    );
  }
  final cursor = _cursor;
  if (cursor != null) {
    _db.execute(
      'INSERT OR REPLACE INTO durable_cursor (id, wire) VALUES (?, ?)',
      <Object?>[_cursorRecordId, jsonEncode(<String, Object?>{'cursor': cursor})],
    );
  }
  _db.execute('RELEASE durable_rewrite');
} on Object {
  _db.execute('ROLLBACK TO durable_rewrite');
  _db.execute('RELEASE durable_rewrite');
  rethrow;
}
''';

  Method _journalOrderedMethod() => Method(
    (m) => m
      ..name = '_journalOrdered'
      ..returns = refer('List<ZfaWalRecord>')
      ..body = Code('''
final records = _journal.values.toList()
  ..sort((a, b) => a.sequence.compareTo(b.sequence));
return records;
'''),
  );

  Method _checkpointKeyMethod() => Method(
    (m) => m
      ..name = '_checkpointKey'
      ..returns = refer('String')
      ..static = true
      ..requiredParameters.addAll([
        _param('taskId', 'String'),
        _param('phaseIndex', 'int'),
      ])
      ..body = Code("return '\$taskId|\$phaseIndex';"),
  );

  // ---------------------------------------------------------------------------
  // Process-wide single-owner arbiter
  // ---------------------------------------------------------------------------

  /// The process-wide single-owner arbiter for [file]'s lock file.
  ///
  /// The OS record lock alone is not a single-owner fence. On POSIX it is an
  /// advisory `fcntl` lock: per-PROCESS, so every isolate of this process
  /// passes it, and closing ANY handle to the file drops it for the whole
  /// process. A bound loopback socket is exclusive even inside one process,
  /// is released by the OS when the process dies (no stale-lock cleanup), and
  /// its port is an identity every isolate can probe.
  ///
  /// The claim is a token file named `<lock>.owner.<port>` beside the
  /// persistent lock file: the lock file stays, so different processes still
  /// contend on the same inode. A token whose port no longer answers is a
  /// crashed holder's and is reclaimed by the exact name that was probed, so
  /// a live claimant can never be mistaken for a dead one.
  Method _acquireOwnerMethod(String className) => Method(
    (m) => m
      ..name = '_acquireOwner'
      ..static = true
      ..returns = refer('Future<ServerSocket>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(_param('file', 'File'))
      ..docs.addAll([
        '/// Claims the process-wide single-owner fence for [file] and',
        '/// returns the socket that holds it.',
        '///',
        '/// Refused with `storage.lock_held` when another isolate or',
        '/// process owns the store; the token of a crashed holder is',
        '/// reclaimed instead.',
      ])
      ..body = Code('''
final lockFile = File('\${file.path}.lock');
// The identity of the lock is the file, not the spelling of its path:
// File.absolute does not normalize, so './store.db' and 'store.db' would
// mint two different token prefixes. One canonical spelling keeps every
// claimant, probe and release on the same token.
final lockPath = lockFile.absolute.uri.normalizePath().toFilePath();
final tokenPrefix = '\$lockPath.owner.';
for (var attempt = 0; attempt < 8; attempt++) {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  // The owner must answer probes: a full backlog would refuse a connect and
  // make a live claim look dead. The answer carries the lock path, so a probe
  // can tell a claimant from an unrelated listener that reused the port of a
  // crashed holder: a bare connect proves a listener, not a claimant.
  socket.listen((client) {
    client.write(lockPath);
    client.close();
  });
  final token = File('\$tokenPrefix\${socket.port}');
  try {
    await token.create(exclusive: true);
  } on FileSystemException {
    // A leftover token already holds this exact port: take another one.
    await socket.close();
    continue;
  }
  var refused = false;
  await for (final entity in File(lockPath).parent.list()) {
    if (entity is! File) continue;
    final path = entity.path;
    if (!path.startsWith(tokenPrefix)) continue;
    final port = int.tryParse(path.substring(tokenPrefix.length));
    if (port == null || port == socket.port) continue;
    if (!await _ownerAnswers(port, lockPath)) {
      try {
        await entity.delete();
      } on FileSystemException {
        // Another isolate reclaimed it first; the listing is the truth.
      }
      continue;
    }
    // A live rival. The OLDEST claim wins, so a simultaneous claim resolves
    // to exactly one owner instead of every claimant backing off at once.
    final rivalCreated = (await entity.stat()).modified;
    final claimCreated = (await token.stat()).modified;
    if (!rivalCreated.isAfter(claimCreated)) {
      refused = true;
      break;
    }
  }
  if (!refused) return socket;
  try {
    await token.delete();
  } on FileSystemException {
    // Already gone: nothing to release.
  }
  await socket.close();
  break;
}
throw AppFailure.storage(
  message: ${_lockMessage(className)},
  code: 'storage.lock_held',
);
'''),
  );

  /// Whether the claimant that bound [port] is still alive: it answers a
  /// probe with [identity], the lock path it owns.
  ///
  /// A bare connect proves a listener, not a claimant: after a crash the
  /// token stays behind, and any unrelated process can later reuse its
  /// ephemeral port. That listener cannot answer with [identity], so its
  /// token is stale and reclaimable. Only connection-refused proves nobody
  /// listens; any other socket error (fd exhaustion, permissions) says
  /// nothing about the claimant and must never make a live token reclaimable.
  Method _ownerAnswersMethod() => Method(
    (m) => m
      ..name = '_ownerAnswers'
      ..static = true
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        _param('port', 'int'),
        _param('identity', 'String'),
      ])
      ..body = Code(r'''
try {
  final probe = await Socket.connect(InternetAddress.loopbackIPv4, port);
  try {
    final answer = await utf8
        .decodeStream(probe)
        .timeout(const Duration(seconds: 2), onTimeout: () => '');
    return answer == identity;
  } finally {
    probe.destroy();
  }
} on SocketException catch (error) {
  final code = error.osError?.errorCode;
  // Connection refused is the only failure that proves nobody listens on the
  // port (111 on Linux, 61 on macOS, 10061 on Windows). Any other failure is
  // local and transient while the owner may still be alive.
  return code != 111 && code != 61 && code != 10061;
}
'''),
  );

  /// Releases the arbiter [socket] and its token.
  Method _releaseOwnerMethod() => Method(
    (m) => m
      ..name = '_releaseOwner'
      ..static = true
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        _param('lockFile', 'File'),
        _param('socket', 'ServerSocket'),
      ])
      ..body = Code(r'''
final lockPath = lockFile.absolute.uri.normalizePath().toFilePath();
try {
  await File('$lockPath.owner.${socket.port}').delete();
} on FileSystemException {
  // Already reclaimed: a dead port let the next owner in after a crash.
}
await socket.close();
'''),
  );

  // ---------------------------------------------------------------------------
  // Shared builders
  // ---------------------------------------------------------------------------

  Field _finalField(String name, String type, [String? initial]) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type)
      ..assignment = initial == null ? null : Code(initial),
  );

  Field _lateFinalField(String name, String type) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..late = true
      ..type = refer(type),
  );

  /// A non-final field; [initial] is omitted when null, so a nullable field
  /// is not written as the `= null` the analyzer flags (`avoid_init_to_null`).
  Field _mutableField(String name, String type, String? initial) => Field(
    (f) => f
      ..name = name
      ..type = refer(type)
      ..assignment = initial == null ? null : Code(initial),
  );

  Field _finalMapField(String name, String keyType, String valueType) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer('Map<$keyType, $valueType>')
      ..assignment = Code('<$keyType, $valueType>{}'),
  );

  Parameter _param(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );

  Parameter _requiredNamed(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = true
      ..type = refer(type),
  );

  String _header(DurableStorageBackend backend, String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:host | layer:runtime | '
      'backend:${moduleStem(backend)} | '
      'source:zuraffa_core@$coreVersion';
}
