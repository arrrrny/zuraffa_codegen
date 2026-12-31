part of 'durable_storage_factory.dart';

extension _DurableStorageRewriteEmitters on DurableStorageFactory {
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
  _leaveInFlight();
}
'''
            : _sqliteAppendBody(),
      ),
  );

  /// One committed SQL statement per mutation: an upsert into the interface's
  /// table, a delete for a tombstone, a delivered flag for the outbox.
  String _sqliteAppendBody() => r'''
_requireAutocommit();
final encoded = jsonEncode(wire);
switch (kind) {
  case 'task':
    if (op == 'evict') {
      _db.execute('DELETE FROM durable_tasks WHERE id = ?', <Object?>[id]);
      // The task's checkpoint rows are keyed `$id|<phaseIndex>` and `_apply`
      // drops them too: leaving them in the table would replay them back into
      // _checkpoints on the next open and grow the table without bound.
      // substr, not LIKE: task ids may contain `%` or `_`. The `instr(...)`
      // guard keeps a sibling id with a `|` in it ('a|b' when evicting 'a'):
      // the key is `$id|<phaseIndex>` and `phaseIndex` is an integer with no
      // `|`, so after the matched prefix any second `|` would mean a sibling
      // task id and the row must be kept.
      _db.execute(
        "DELETE FROM durable_checkpoints "
        "WHERE substr(id, 1, ?) = ? AND instr(substr(id, ?), '|') = 0",
        <Object?>[id.length + 1, '$id|', id.length + 2],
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
  ///
  /// The lines are STREAMED (see [_readLines] in the engine emitter) and
  /// processed with a 1-line lookahead: every non-final non-empty line is
  /// applied immediately, and only the final non-empty line is held back so a
  /// JSON `FormatException` on it alone can be discarded as the torn tail and
  /// trigger the rewrite. Invalid UTF-8 surfaces from the stream as a
  /// `FormatException` and is mapped to `storage.corrupt_record` (issue #2126).
  String _strictReplayBody() => '''
String? pending;
int pendingLine = 0;
int lineNumber = 0;
var discardedTornTail = false;

void applyLine(String line, int number, bool isLast) {
  Object? decoded;
  try {
    decoded = jsonDecode(line.trim());
  } on FormatException {
    // A torn last write: the crash-interrupted tail is discarded, the
    // committed prefix replays exactly.
    if (isLast) {
      discardedTornTail = true;
      return;
    }
    throw AppFailure.storage(
      message: 'Corrupt durable record at line \$number of '
          '\${_file.path}: not JSON',
      code: 'storage.corrupt_record',
    );
  }
  if (decoded is! Map<String, Object?>) {
    // A crash-truncated trailing line that parses as valid JSON (e.g. "123")
    // is a torn tail, not corruption: discard it and return. A non-Map
    // before the last content line is still corruption and throws below.
    if (isLast) {
      discardedTornTail = true;
      return;
    }
    throw AppFailure.storage(
      message: 'Corrupt durable record at line \$number of '
          '\${_file.path}: not an envelope object',
      code: 'storage.corrupt_record',
    );
  }
  final kind = decoded['kind'];
  final op = decoded['op'];
  final id = decoded['id'];
  if (kind is! String || op is! String || id is! String) {
    throw AppFailure.storage(
      message: 'Corrupt durable record at line \$number of '
          '\${_file.path}: envelope without kind/op/id',
      code: 'storage.corrupt_record',
    );
  }
  final wire = decoded['wire'];
  if (wire is! Map<String, Object?>) {
    throw AppFailure.storage(
      message: 'Corrupt durable record "\$id" at line \$number of '
          '\${_file.path}: envelope without a wire map',
      code: 'storage.corrupt_record',
    );
  }
  try {
    _apply(kind, op, id, wire);
  } on Object catch (error) {
    throw AppFailure.storage(
      message: 'Corrupt durable record "\$id" at line \$number of '
          '\${_file.path}: \$error',
      code: 'storage.corrupt_record',
    );
  }
}

try {
  await for (final line in await _readLines()) {
    lineNumber++;
    if (line.trim().isEmpty) continue;
    if (pending != null) applyLine(pending, pendingLine, false);
    pending = line;
    pendingLine = lineNumber;
  }
} on FormatException {
  // Invalid UTF-8 from the strict decoder (the JSON Parse exceptions are
  // already converted inside applyLine, so anything reaching here is bytes).
  throw AppFailure.storage(
    message: 'Corrupt durable record in \${_file.path}: invalid UTF-8 '
        '--> fix: restore the log or rewrite the store from a known-good '
        'copy.',
    code: 'storage.corrupt_record',
  );
}
if (pending != null) applyLine(pending, pendingLine, true);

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
// _sqliteReplayBody — replay committed rows via _apply with replay ops only.
// Issue #2098: every row read here is materialised into a record map and
// counted in rowsMaterialisedOnOpen; once the maps are gone this replay no
// longer materialises them and the counter stays 0.
final skipped = <String>[];
for (final row in _db.select(
  'SELECT id, wire FROM durable_tasks ORDER BY rowid',
)) {
  rowsMaterialisedOnOpen++;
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
  rowsMaterialisedOnOpen++;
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
  rowsMaterialisedOnOpen++;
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
  rowsMaterialisedOnOpen++;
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
  rowsMaterialisedOnOpen++;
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
  rowsMaterialisedOnOpen++;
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
  // Prune metadata for records compaction removed, so a reused id can never
  // be re-emitted with a stale commit envelope (#2093).
  _commitMetadata.removeWhere((key, _) => !_journal.containsKey(key));
  for (final e in _journal.entries) {
    lines.add(_encodeEnvelope('wal', 'upsert', e.key, e.value.toWire()));
    final metadata = _commitMetadata[e.key];
    if (metadata != null) {
      lines.add(
        _encodeEnvelope('wal', 'commit', e.key, <String, Object?>{
          'commitMetadata': metadata,
        }),
      );
    }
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
  final tmp = File('\${_file.path}.\$_rewriteIsolateTag.\${_rewriteSeq++}.tmp');
  try {
    await tmp.writeAsString(lines.join('\\n') + (lines.isEmpty ? '' : '\\n'), flush: true);
    await tmp.rename(_file.path);
  } finally {
    try {
      if (await tmp.exists()) await tmp.delete();
    } on FileSystemException {
      // Cleanup is best effort: never mask the rewrite/rename failure.
    }
  }
} finally {
  _leaveInFlight();
}
''';

  /// Rebuilds every table from the in-memory model inside one atomic unit:
  /// compaction is all-or-nothing, never a half-emptied database.
  ///
  /// A `SAVEPOINT` rather than `BEGIN IMMEDIATE`: savepoints nest, so the
  /// rewrite stays correct even when it runs inside a transaction the caller
  /// opened (a plain `BEGIN` there throws `cannot start a transaction within a
  /// transaction`). The caller-transaction precondition itself is enforced by
  /// [_requireAutocommit] at every mutation. The close-guard is `_serialized`'s
  /// `_closed` refusal, not a `_requireOpen` call (zuraffa_codegen#2119).
  String _sqliteRewriteBody() => r'''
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

  /// Emits the targeted compaction delete the SQLite facade uses instead of
  /// the six-table `_rewrite`: it removes only the given ids from one table
  /// inside one savepoint, so compaction touches O(R_del) rows instead of
  /// re-inserting every row of all six tables. The savepoint/rollback pair is
  /// fail-safe: a savepoint SQLite auto-rolled back (SQLITE_FULL/IOERR) must
  /// not mask the original storage failure.
  Method _deleteRowsByIdMethod() => Method(
    (m) => m
      ..name = '_deleteRowsById'
      ..returns = refer('void')
      ..requiredParameters.addAll([
        _param('table', 'String'),
        _param('ids', 'Iterable<String>'),
      ])
      ..body = Code(r'''
_requireAutocommit();
final idList = ids.toList(growable: false);
if (idList.isEmpty) return;
_db.execute('SAVEPOINT durable_compact');
try {
  // Per-id DELETE through the statement API, matching the existing _append
  // style: no prepared statement to dispose (Statement.dispose() is deprecated
  // in current sqlite3), still O(R_del) and still atomic inside the savepoint.
  for (final id in idList) {
    _db.execute('DELETE FROM $table WHERE id = ?', <Object?>[id]);
  }
  _db.execute('RELEASE durable_compact');
} on Object {
  try {
    _db.execute('ROLLBACK TO durable_compact');
    _db.execute('RELEASE durable_compact');
  } on Object {
    // Preserve original failure if SQLite already auto-rolled back.
  }
  rethrow;
}
'''),
  );
}
