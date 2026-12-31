part of 'durable_storage_factory.dart';

extension _DurableStorageRewriteTailEmitters on DurableStorageFactory {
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
  try {
    _db.execute('ROLLBACK TO durable_rewrite');
    _db.execute('RELEASE durable_rewrite');
  } on Object {
    // The savepoint may already have been auto-rolled-back by SQLite on
    // SQLITE_FULL/SQLITE_IOERR, so `ROLLBACK TO` throws `no such savepoint`
    // and would mask the original failure. Swallow it so the original error
    // propagates untouched (mirrors the guard _migrateMethod uses).
  }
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
