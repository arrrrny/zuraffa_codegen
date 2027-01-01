part of 'durable_storage_factory.dart';

extension _DurableStorageRewriteTailEmitters on DurableStorageFactory {
  String _sqliteRewriteBody() => '\n// The sqlite backend writes every mutation straight to the database, so there\n// is no in-memory model to re-sync and no file to rewrite: compaction uses\n// targeted deletes (_deleteRowsById), and a full rewrite is unreachable on this\n// backend (issue #2098 removed the record maps the rewrite used to rebuild\n// from). Kept as a documented no-op so the emitted engine surface is stable.\n_requireAutocommit();\n';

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
if (idList.isEmpty) {
  return;
}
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
