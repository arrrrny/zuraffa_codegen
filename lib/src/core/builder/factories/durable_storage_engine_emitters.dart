part of 'durable_storage_factory.dart';

extension _DurableStorageEngineEmitters on DurableStorageFactory {
  List<Method> _engineMethods(DurableStorageBackend backend) => [
    _serializedMethod(),
    if (backend == DurableStorageBackend.jsonl) _requireOpenMethod(),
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
    _applyMethod(backend),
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

  Method _applyMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = '_apply'
      ..returns = refer('void')
      ..requiredParameters.addAll([
        _param('kind', 'String'),
        _param('op', 'String'),
        _param('id', 'String'),
        _param('wire', 'Map<String, Object?>'),
      ])
      ..body = Code(
        backend == DurableStorageBackend.sqlite
            ? _sqliteApplyBody()
            : _jsonlApplyBody(),
      ),
  );

  /// The full op surface, emitted for the JSONL engine: its replay parses
  /// `kind`/`op` from the record envelope, so every branch is live there.
  String _jsonlApplyBody() => '''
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
''';

  /// The SQLite op surface: only what [_sqliteReplayBody] passes —
  /// task/cp/idem/wal upserts, out upsert/deliver, cursor save. A cleared
  /// cursor is a deleted row (never a 'clear' op), and task evict/status,
  /// idempotency delete and the outbox previousEntry guard are
  /// JSONL-replay-only, so they are absent here (zuraffa_codegen#2010).
  String _sqliteApplyBody() => '''
switch (kind) {
  case 'task':
    final task = zfaDecodeTaskRecord(wire).getOrThrow();
    _tasks[id] = task;
    _noteTerminal(task);
  case 'cp':
    _checkpoints[id] = ZfaTaskCheckpoint.fromWire(wire).getOrThrow();
  case 'idem':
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
    final appliedEntry = ZfaOutboxEntry.fromWire(wire).getOrThrow();
    _outbox[id] = appliedEntry;
    _delivered.remove(id);
    _indexOutboxEntry(appliedEntry);
  case 'cursor':
    _cursor = wire['cursor']! as String;
}''';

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
}
