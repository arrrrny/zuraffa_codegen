part of 'durable_storage_factory.dart';

extension _DurableStorageJournalEmitters on DurableStorageFactory {
  List<Method> _journalMethods(DurableStorageBackend backend) => [
    Method(
      (m) => m
        ..name = 'append'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaWalRecord'))
        ..body = _serializedSplit(
          backend,
          // SQLite: the journal row is the store; no `_journal` map. The
          // high-water mark is a scalar, set here and restored from the table
          // by the replay.
          '''
await _append('wal', 'upsert', record.recordId, record.toWire());
if (record.sequence > _walMaxSequence) {
  _walMaxSequence = record.sequence;
}''',
          '''
await _append('wal', 'upsert', record.recordId, record.toWire());
if (record.sequence > _walMaxSequence) {
  _walMaxSequence = record.sequence;
}
_journal[record.recordId] = record;
  // A replacement upsert supersedes committed metadata for this id (issue
  // #2704): clear it after the successful append so a retained rewrite does
  // not emit the old commit envelope.
  _commitMetadata.remove(record.recordId);''',
        ),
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
        ..body = _serializedBody(
          backend == DurableStorageBackend.jsonl
              ? _jsonlMarkCommittedBody()
              : _sqliteMarkCommittedBody(),
        ),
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
        ..body = _serializedBody(
          backend == DurableStorageBackend.sqlite
              ? _sqliteCompactThroughBody()
              : _jsonlCompactThroughBody(),
        ),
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

  String _jsonlCompactThroughBody() => '''
// Compaction is inclusive through [sequenceNumber] for EVERY record at or
// below it, pending included: the shared contract (zuraffa_core's journal
// conformance suite, and the SQLite backend which deletes rows without a
// status filter) drops all of them. A pending record below the compact point
// is superseded by the same id's later commit or is dead, and keeping it would
// diverge the JSONL log from the SQL store on the same contract.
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
''';

  String _sqliteCompactThroughBody() => r'''
// SQLite: the journal table is the store, so compaction deletes every row at
// or below the sequence — pending included (the conformance contracts that:
// compactThrough(2) with a pending seq-2 still yields only seq-3). The delete
// is atomic inside _deleteRowsById's savepoint, so a rollback leaves the table
// intact.
final doomed = _db
    .select(
      'SELECT id FROM durable_journal '
      "WHERE CAST(json_extract(wire, '\$.sequence') AS INTEGER) <= ?",
      <Object?>[sequenceNumber],
    )
    .map((r) => r['id']! as String)
    .toList();
if (doomed.isEmpty) {
  return;
}
_deleteRowsById('durable_journal', doomed);
''';

  /// JSONL `markCommitted`: appends a dedicated `commit` envelope carrying
  /// [commitMetadata] when it is non-null (and records it in the in-memory
  /// map), so the metadata survives a rewrite/replay instead of being dropped
  /// into a record upsert — the bug this replaces (zuraffa_codegen#2093). With
  /// no metadata it appends a commit envelope carrying explicit null metadata
  /// so replay can observe the clear — a plain upsert would leave any stale
  /// metadata replay (the review finding on #2335).
  String _jsonlMarkCommittedBody() => '''
final existing = _journal[recordId];
if (existing == null) {
  return;
}
final committed = existing.copyWith(status: ZfaWalStatus.committed);
if (commitMetadata == null) {
  await _append(
    'wal',
    'commit',
    recordId,
    <String, Object?>{'commitMetadata': null},
  );
  // Move the removal AFTER the successful append so a failed append still
  // leaves the in-memory metadata intact for the next rewrite (issue #2704).
  _commitMetadata.remove(recordId);
  _journal[recordId] = committed;
  return;
}
await _append(
  'wal',
  'commit',
  recordId,
  <String, Object?>{'commitMetadata': commitMetadata},
);
// Deep-copy before caching (review finding #2756 F4): Map.from would only
// copy the outer map, leaving nested mutable objects shared with the caller's
// map, so a later caller edit or compaction would rewrite the commit envelope
// from aliased state. json round-trip deep-copies the JSON-compatible metadata.
_commitMetadata[recordId] =
    jsonDecode(jsonEncode(commitMetadata)) as Map<String, Object?>;
_journal[recordId] = committed;
''';

  /// SQLite `markCommitted`: the row store has no log envelope to attach
  /// metadata to, so it keeps the previous committed upsert. Persisting
  /// metadata here needs a `durable_journal` schema change and is a separate
  /// concern (zuraffa_codegen#2093 follows up on the JSONL log backend, whose
  /// commit envelope carries it).
  String _sqliteMarkCommittedBody() => r'''
// SQLite: the journal row is the store, so commit is an upsert of the
// committed wire (no `_journal` map). The sqlite backend has no log envelope
// to attach commit metadata to (zuraffa_codegen#2093 follows up on the JSONL
// log backend, whose commit envelope carries it).
final existing = _db.select(
  'SELECT wire FROM durable_journal WHERE id = ?',
  <Object?>[recordId],
);
if (existing.isEmpty) {
  return;
}
final committed = ZfaWalRecord.fromWire(
  _decodeWire(existing.first['wire']! as String),
).getOrThrow().copyWith(status: ZfaWalStatus.committed);
await _append('wal', 'upsert', recordId, committed.toWire());
''';
}
