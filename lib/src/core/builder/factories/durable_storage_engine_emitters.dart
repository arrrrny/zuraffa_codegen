part of 'durable_storage_factory.dart';

extension _DurableStorageEngineEmitters on DurableStorageFactory {
  List<Method> _engineMethods(DurableStorageBackend backend) => [
    _serializedMethod(),
    // The close-guard is JSONL-only (#2119/#2282): on SQLite every mutation
    // already runs inside serialized, which refuses a closed store with the
    // same typed AppFailure, so the explicit _lockReleased guard is dead there
    // and would need a coverage exemption. The SQLite facade relies on
    // serialized's closed refusal for its close-guard.
    if (backend == DurableStorageBackend.jsonl) _requireOpenMethod(),
    _appendMethod(backend),
    _replayMethod(backend),
    // The SQLite compaction deletes only the compacted rows (see
    // _deleteRowsById) and no longer re-emits the full-table _rewrite; the
    // JSONL path has no row-level delete, so it keeps rewriting the file.
    if (backend == DurableStorageBackend.sqlite) _deleteRowsByIdMethod(),
    if (backend == DurableStorageBackend.jsonl) _rewriteMethod(backend),
    if (backend == DurableStorageBackend.sqlite) _createTablesMethod(),
    if (backend == DurableStorageBackend.sqlite) _migrateMethod(),
    if (backend == DurableStorageBackend.sqlite) _migrateLegacyTablesMethod(),
    if (backend == DurableStorageBackend.sqlite) _migrateTerminalSeqMethod(),
    if (backend == DurableStorageBackend.sqlite) _hasLegacyShapeMethod(),
    if (backend == DurableStorageBackend.sqlite) _requireAutocommitMethod(),
    if (backend == DurableStorageBackend.sqlite) _decodeWireMethod(),
    if (backend == DurableStorageBackend.jsonl) _readLinesMethod(),
    // Issue #2098: the SQLite backend is SQL-backed and its replay/methods
    // no longer call `_apply` (it only existed to rebuild the removed maps);
    // `_apply` is JSONL-only (its log-envelope replay). Zuraffa_codegen#2010
    // split the two; #2098 drops the sqlite one entirely.
    if (backend == DurableStorageBackend.jsonl) _applyMethod(),
    _indexOutboxEntryMethod(),
    _dropOutboxKeyMethod(),
    if (backend == DurableStorageBackend.jsonl) _encodeEnvelopeMethod(),
    _isTerminalMethod(),
    if (backend == DurableStorageBackend.jsonl) _noteTerminalMethod(),
    _journalOrderedMethod(backend),
    _checkpointKeyMethod(),
    // The single-owner fence is backend-specific (#2097): SQLite claims it with
    // a side-owner database exclusive lock (no socket/probe/token), JSONL
    // keeps the loopback socket + `<lock>.owner.<port>` token arbiter (a
    // JSON-lines file has no database). Routing here keeps the JSONL emission
    // byte-identical while the SQLite emission carries the database arbiter.
    ...(backend == DurableStorageBackend.sqlite
        ? [
            _acquireOwnerDatabaseMethod(className(backend)),
            _releaseOwnerDatabaseMethod(),
          ]
        : [
            _acquireOwnerMethod(className(backend)),
            _ownerClaimRetryAfterMethod(),
            _ownerAnswersMethod(),
            _releaseOwnerMethod(),
          ]),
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
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "if (!_db.autocommit) {\n  throw AppFailure.storage(\n    message:\n        'SqliteDurableStorage refused: the shared connection has an open '\n        'transaction --> fix: commit or roll back before using the durable '\n        'runtime.',\n    code: 'storage.host_transaction',\n  );\n}\n",
          ),
        ),
      ),
  );

  /// Refuses a mutation the wrapper can no longer make durable.
  ///
  /// A retained reference outlives close(): without this guard its next write
  /// lands behind the lock's new owner, whose replay already ran and can never
  /// see the record (zuraffa_codegen#825).
  ///
  /// The predicate is [_lockReleased], not the `closed` flag, because the two
  /// mechanisms have to agree on the seam: `closed` stops NEW work from
  /// joining the write queue (zuraffa_codegen#824), while a mutation admitted
  /// before that still drains under this owner's lock. Refusing on `closed`
  /// would abort the very write `close` is waiting to finish; [_lockReleased]
  /// is only set once the queue and the in-flight writes have drained and the
  /// lock is about to change hands, so #825's guarantee and #824's drain
  /// guarantee hold at the same time.
  ///
  /// Emitted for the JSONL backend only (zuraffa_codegen#2119): the SQLite
  /// facade no longer emits this guard — its mutations run inside `serialized`,
  /// which refuses when `closed`, which is the #825 close-guard there.
  Method _requireOpenMethod() => Method(
    (m) => m
      ..name = '_requireOpen'
      ..returns = refer('void')
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "if (_lockReleased) {\n  throw AppFailure.storage(\n    message:\n        'durable storage refused: the storage is closed --> fix: open a new '\n        'storage instead of reusing a closed one.',\n    code: 'storage.closed',\n  );\n}\n",
          ),
        ),
      ),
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
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "_db.execute(\n  'CREATE TABLE IF NOT EXISTS durable_meta ('\n  'key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',\n);\nfinal stamp = _db.select(\n  \"SELECT value FROM durable_meta WHERE key = 'schema_version'\",\n);\nfinal rawStamp = stamp.isEmpty ? null : stamp.first.columnAt(0) as String?;\nfinal current = rawStamp == null ? 0 : int.tryParse(rawStamp);\nif (current == null) {\n  throw AppFailure.storage(\n    message:\n        'SqliteDurableStorage.open refused: the durable schema stamp in '\n        'durable_meta.schema_version is not an integer (\$rawStamp) --> fix: '\n        'restore a valid schema_version.',\n    code: 'storage.corrupt_record',\n  );\n}\nif (current > _schemaVersion) {\n  throw AppFailure.storage(\n    message:\n        'SqliteDurableStorage.open refused: the durable schema is newer '\n        '(\${current.toString()}) than this build (\${_schemaVersion.toString()}) '\n        '--> fix: upgrade the application; never downgrade the durable tables.',\n    code: 'storage.schema_newer',\n  );\n}\nif (current < _schemaVersion) {\n  _createTables();\n  // The copy and the stamp are ONE unit: a crash between them would leave\n  // the store stamped as migrated while rows still lived only in the legacy\n  // tables, and every later open would skip them forever.\n  _db.execute('SAVEPOINT durable_migrate');\n  try {\n    if (current == 0) {\n      _migrateLegacyTables();\n    }\n    _migrateTerminalSeq();\n    _db.execute(\n      \"INSERT OR REPLACE INTO durable_meta (key, value) VALUES ('schema_version', ?)\",\n      <Object?>[_schemaVersion.toString()],\n    );\n    _db.execute('RELEASE durable_migrate');\n  } on Object {\n    try {\n      _db.execute('ROLLBACK TO durable_migrate');\n      _db.execute('RELEASE durable_migrate');\n    } on Object {\n      // SQLite already released the savepoint with the failed transaction\n      // (SQLITE_FULL rolls the whole transaction back); the original\n      // failure below is the one worth reporting.\n    }\n    rethrow;\n  }\n}\n",
          ),
        ),
      ),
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
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "if (_hasLegacyShape('tasks', const <String>['id', 'wire'])) {\n  _db.execute(\n    'INSERT OR REPLACE INTO durable_tasks (id, wire) '\n    'SELECT id, wire FROM tasks',\n  );\n}\nif (_hasLegacyShape('checkpoints', const <String>['id', 'wire'])) {\n  _db.execute(\n    'INSERT OR REPLACE INTO durable_checkpoints (id, wire) '\n    'SELECT id, wire FROM checkpoints',\n  );\n}\nif (_hasLegacyShape('idempotency', const <String>['id', 'wire'])) {\n  _db.execute(\n    'INSERT OR REPLACE INTO durable_idempotency (id, wire) '\n    'SELECT id, wire FROM idempotency',\n  );\n}\nif (_hasLegacyShape('journal', const <String>['id', 'wire'])) {\n  _db.execute(\n    'INSERT OR REPLACE INTO durable_journal (id, wire) '\n    'SELECT id, wire FROM journal',\n  );\n}\nif (_hasLegacyShape('outbox', const <String>['id', 'wire', 'delivered'])) {\n  _db.execute(\n    'INSERT OR REPLACE INTO durable_outbox (id, wire, delivered) '\n    'SELECT id, wire, delivered FROM outbox',\n  );\n}\nif (_hasLegacyShape('cursor', const <String>['id', 'wire'])) {\n  _db.execute(\n    'INSERT OR REPLACE INTO durable_cursor (id, wire) '\n    'SELECT id, wire FROM cursor',\n  );\n}\n",
          ),
        ),
      ),
  );

  /// Adds the `terminalSeq` side column and backfills it from `updatedAtMillis`
  /// for terminal rows, so a store opened before the retention-ordering fix
  /// (issue #2712) can order compaction by the terminal transition. Runs only
  /// inside a schema migration (`current < _schemaVersion`), never on a steady
  /// state open, and is idempotent: it only touches terminal rows still at the
  /// default `0`. Pre-existing transition order is unrecoverable without a task
  /// write log (the #2098 pure-SQLite has none); the backfill is the best
  /// available and new writes carry the correct monotonic order.
  Method _migrateTerminalSeqMethod() => Method(
    (m) => m
      ..name = '_migrateTerminalSeq'
      ..returns = refer('void')
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "\n          final cols = _db.select(\"SELECT name FROM pragma_table_info('durable_tasks')\");\n"
            "          if (!cols.any((r) => r['name'] == 'terminalSeq')) {\n"
            "            _db.execute('ALTER TABLE durable_tasks ADD COLUMN terminalSeq INTEGER NOT NULL DEFAULT 0');\n"
            '          }\n'
            '          _db.execute(\n'
            "            \"UPDATE durable_tasks SET terminalSeq = CAST(json_extract(wire, '\x5c\x24.updatedAtMillis') AS INTEGER) \"\n"
            "            \"WHERE terminalSeq = 0 AND json_extract(wire, '\x5c\x24.status') IN ('completed', 'failed', 'aborted')\",\n"
            '          );\n'
            '        ',
          ),
        ),
      ),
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
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "final info = _db.select(\n  'SELECT name FROM pragma_table_info(?)',\n  <Object?>[table],\n);\nif (info.length != columns.length) {\n  return false;\n}\nfor (var index = 0; index < columns.length; index++) {\n  if (info[index]['name'] != columns[index]) {\n    return false;\n  }\n}\nreturn true;\n",
          ),
        ),
      ),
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
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "_db.execute(\n  'CREATE TABLE IF NOT EXISTS durable_tasks ('\n  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL, terminalSeq INTEGER NOT NULL DEFAULT 0)',\n);_db.execute(\n  'CREATE TABLE IF NOT EXISTS durable_checkpoints ('\n  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',\n);\n_db.execute(\n  'CREATE TABLE IF NOT EXISTS durable_idempotency ('\n  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',\n);\n_db.execute(\n  'CREATE TABLE IF NOT EXISTS durable_journal ('\n  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',\n);\n_db.execute(\n  'CREATE TABLE IF NOT EXISTS durable_outbox ('\n  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL, '\n  'delivered INTEGER NOT NULL DEFAULT 0)',\n);\n_db.execute(\n  'CREATE TABLE IF NOT EXISTS durable_cursor ('\n  'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',\n);\n",
          ),
        ),
      ),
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

  /// Streams the JSONL file one line at a time instead of loading the whole
  /// file plus a split list into RAM at once (issue #2126). Invalid UTF-8
  /// throws a `FormatException` from the strict decoder, which `_replay` maps
  /// to `storage.corrupt_record`; an absent file is an empty stream.
  Method _readLinesMethod() => Method(
    (m) => m
      ..name = '_readLines'
      ..returns = refer('Future<Stream<String>>')
      ..modifier = MethodModifier.async
      ..body = Block(
        (b) => b.statements.add(
          Code(
            r'''if (!await _file.exists()) {
  return const Stream<String>.empty();
}
final bytes = await _file.readAsBytes();
final lines = <String>[];
var start = 0;
for (var i = 0; i < bytes.length; i++) {
  if (bytes[i] == 0x0A) {
    lines.add(utf8.decode(bytes.sublist(start, i)));
    start = i + 1;
  }
}
if (start < bytes.length) {
  lines.add(utf8.decode(bytes.sublist(start), allowMalformed: true));
}
return Stream<String>.fromIterable(lines);''',
          ),
        ),
      ),
  );

  /// Records [entry]'s `(entityType, keyDigest)` row in the keyed-read index.
  Method _indexOutboxEntryMethod() => Method(
    (m) => m
      ..name = 'indexOutboxEntry'
      ..returns = refer('void')
      ..requiredParameters.add(_param('entry', 'ZfaOutboxEntry'))
      ..body = Block(
        (b) => b.statements.add(
          Code(
            'final byKey = entryIdByKey[entry.entityType] ??= <String, String>{};\nbyKey[zfaPrincipalKeyWireDigest(entry.entityKeyWire)] = entry.entryId;\n',
          ),
        ),
      ),
  );

  /// Drops [entry]'s keyed-read row, but only while it still names [entry] —
  /// a delivered tombstone and a newer entry can share the same key.
  Method _dropOutboxKeyMethod() => Method(
    (m) => m
      ..name = 'dropOutboxKey'
      ..returns = refer('void')
      ..requiredParameters.add(_param('entry', 'ZfaOutboxEntry'))
      ..body = Block(
        (b) => b.statements.add(
          Code(
            'final byKey = entryIdByKey[entry.entityType];\nif (byKey == null) {\n  return;\n}\nfinal digest = zfaPrincipalKeyWireDigest(entry.entityKeyWire);\nif (byKey[digest] == entry.entryId) {\n  byKey.remove(digest);\n}\nif (byKey.isEmpty) {\n  entryIdByKey.remove(entry.entityType);\n}\n',
          ),
        ),
      ),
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
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "return jsonEncode(<String, Object?>{\n  'kind': kind,\n  'op': op,\n  'id': id,\n  'wire': wire,\n});\n",
          ),
        ),
      ),
  );

  Method _noteTerminalMethod() => Method(
    (m) => m
      ..name = 'noteTerminal'
      ..returns = refer('void')
      ..requiredParameters.add(_param('record', 'ZfaTaskRecord'))
      ..body = Block(
        (b) => b.statements.add(
          Code(
            'final terminal = isTerminal(record.status);\nterminalOrder.remove(record.taskId);\nif (terminal) {\n  terminalOrder.add(record.taskId);\n}\n',
          ),
        ),
      ),
  );

  /// The one terminal-status predicate: the kernel keeps a single
  /// `isTerminal`, and re-encoding its set per call site drifts the moment a
  /// kernel release adds a terminal status.
  Method _isTerminalMethod() => Method(
    (m) => m
      ..name = 'isTerminal'
      ..returns = refer('bool')
      ..requiredParameters.add(_param('status', 'ZfaTaskStatus'))
      ..body = Block(
        (b) => b.statements.add(
          Code(
            'return status == ZfaTaskStatus.completed ||\n'
            '    status == ZfaTaskStatus.failed ||\n'
            '    status == ZfaTaskStatus.aborted;',
          ),
        ),
      ),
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
      ..name = 'serialized'
      ..types.add(refer('T'))
      ..returns = refer('Future<T>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'action'
            ..type = refer('Future<T> Function()'),
        ),
      )
      ..body = Block(
        (b) => b.statements.add(
          Code(
            "if (closed) {\n  return Future<T>.error(\n    AppFailure.storage(\n      message:\n          'durable storage refused: the storage is closed --> fix: open a new '\n          'storage instead of reusing a closed one.',\n      code: 'storage.closed',\n    ),\n  );\n}\nfinal result = writeTail.then((_) => action());\n// A failed mutation reaches its own caller, but never wedges the queue:\n// the next queued action still runs.\nwriteTail = result.then<void>((_) {}, onError: (Object _) {});\nreturn result;\n",
          ),
        ),
      ),
  );
}
