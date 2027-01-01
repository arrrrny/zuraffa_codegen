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
_commitMetadata[recordId] = commitMetadata;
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

  // ---------------------------------------------------------------------------
  // ZfaOutboxStorage
  // ---------------------------------------------------------------------------

  List<Method> _outboxMethods(DurableStorageBackend backend) => [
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
        ..body = _serializedSplit(
          backend,
          // SQLite: the outbox row is the store (`delivered` column); the key
          // index `entryIdByKey` is updated, no `_outbox`/`_delivered` maps.
          // Read the previous row BEFORE the upsert (the upsert overwrites it)
          // so its key can be dropped.
          '''
final previousRow = _db.select(
  'SELECT wire FROM durable_outbox WHERE id = ?',
  <Object?>[entry.entryId],
);
final previous = previousRow.isNotEmpty
    ? ZfaOutboxEntry.fromWire(
        _decodeWire(previousRow.first['wire']! as String),
      ).getOrThrow()
    : null;
await _append('out', 'upsert', entry.entryId, entry.toWire());
if (previous != null) {
  dropOutboxKey(previous);
}
indexOutboxEntry(entry);''',
          '''
await _append('out', 'upsert', entry.entryId, entry.toWire());
final previous = _outbox[entry.entryId];
if (previous != null) {
  dropOutboxKey(previous);
}
_outbox[entry.entryId] = entry;
_delivered.remove(entry.entryId);
indexOutboxEntry(entry);
''',
        ),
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
        ..body = _split(
          backend,
          // SQLite: resolve the id from the key index, then read the row.
          '''
final entryId =
    entryIdByKey[entityType]?[zfaPrincipalKeyWireDigest(entityKeyWire)];
if (entryId == null) {
  return null;
}
final row = _db.select(
  'SELECT wire FROM durable_outbox WHERE id = ?',
  <Object?>[entryId],
);
if (row.isEmpty) {
  return null;
}
return ZfaOutboxEntry.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();''',
          '''
final entryId =
    entryIdByKey[entityType]?[zfaPrincipalKeyWireDigest(entityKeyWire)];
if (entryId == null) {
  return null;
}
return _outbox[entryId];''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'readPending'
        ..returns = refer('Future<List<ZfaOutboxEntry>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = _split(
          backend,
          // SQLite: the `delivered = 0` index is the pending set; sort to
          // match the JSONL order (createdAt, entryId).
          '''
final rows = _db.select(
  'SELECT wire FROM durable_outbox WHERE delivered = 0',
);
final pending = rows
    .map((r) => ZfaOutboxEntry.fromWire(_decodeWire(r['wire']! as String)).getOrThrow())
    .toList()
  ..sort((a, b) {
    final byTime = a.createdAtMillis.compareTo(b.createdAtMillis);
    return byTime != 0 ? byTime : a.entryId.compareTo(b.entryId);
  });
return List<ZfaOutboxEntry>.unmodifiable(pending);''',
          '''
final pending = _outbox.values
    .where((e) => !_delivered.contains(e.entryId))
    .toList()
  ..sort((a, b) {
    final byTime = a.createdAtMillis.compareTo(b.createdAtMillis);
    return byTime != 0 ? byTime : a.entryId.compareTo(b.entryId);
  });
return List<ZfaOutboxEntry>.unmodifiable(pending);''',
        ),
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
        ..body = _split(
          backend,
          // SQLite: the due set is `delivered = 0` and the (optional) next
          // retry time inside the wire; the limit applies after the sort.
          r'''
final rows = _db.select(
  'SELECT wire FROM durable_outbox '
  'WHERE delivered = 0 '
  "AND (json_extract(wire, '\$.nextRetryAtMillis') IS NULL "
  "OR CAST(json_extract(wire, '\$.nextRetryAtMillis') AS INTEGER) <= ?)",
  <Object?>[nowMillis],
);
final due = rows
    .map((r) => ZfaOutboxEntry.fromWire(_decodeWire(r['wire']! as String)).getOrThrow())
    .toList()
  ..sort((a, b) {
    final byTime = a.createdAtMillis.compareTo(b.createdAtMillis);
    return byTime != 0 ? byTime : a.entryId.compareTo(b.entryId);
  });
return List<ZfaOutboxEntry>.unmodifiable(
  limit == null ? due : due.take(limit),
);''',
          '''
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
);''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'markDelivered'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('entryId', 'String'))
        ..body = _serializedSplit(
          backend,
          // SQLite: flip the `delivered` column and drop the key index entry.
          '''
final row = _db.select(
  'SELECT wire FROM durable_outbox WHERE id = ? AND delivered = 0',
  <Object?>[entryId],
);
if (row.isEmpty) {
  return;
}
final entry = ZfaOutboxEntry.fromWire(
  _decodeWire(row.first['wire']! as String),
).getOrThrow();
await _append('out', 'deliver', entryId, const <String, Object?>{});
dropOutboxKey(entry);''',
          '''
final entry = _outbox[entryId];
if (entry == null || _delivered.contains(entryId)) {
  return;
}
await _append('out', 'deliver', entryId, const <String, Object?>{});
_delivered.add(entryId);
dropOutboxKey(entry);
''',
        ),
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
        ..body = _serializedSplit(
          backend,
          // SQLite: re-stamp each undelivered row in place (key unchanged, so
          // the index stays valid); no `_outbox`/`_delivered` maps.
          '''
for (final entryId in entryIds) {
  final row = _db.select(
    'SELECT wire FROM durable_outbox WHERE id = ? AND delivered = 0',
    <Object?>[entryId],
  );
  if (row.isEmpty) {
    continue;
  }
  final entry = ZfaOutboxEntry.fromWire(
    _decodeWire(row.first['wire']! as String),
  ).getOrThrow();
  final stamped = entry.copyWith(
    attemptCount: entry.attemptCount + attemptDelta,
    nextRetryAtMillis: nextRetryAtMillis,
    lastError: lastError,
  );
  await _append('out', 'upsert', entryId, stamped.toWire());
}''',
          '''
for (final entryId in entryIds) {
  final entry = _outbox[entryId];
  if (entry == null || _delivered.contains(entryId)) {
    continue;
  }
  final stamped = entry.copyWith(
    attemptCount: entry.attemptCount + attemptDelta,
    nextRetryAtMillis: nextRetryAtMillis,
    lastError: lastError,
  );
  await _append('out', 'upsert', entryId, stamped.toWire());
  _outbox[entryId] = stamped;
}''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'compactDelivered'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..body = _serializedBody(
          backend == DurableStorageBackend.sqlite
              ? _sqliteCompactDeliveredBody()
              : _jsonlCompactDeliveredBody(),
        ),
    ),
    ..._cursorMethods(),
  ];

  String _jsonlCompactDeliveredBody() => '''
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
''';

  String _sqliteCompactDeliveredBody() => r'''
// The shared connection is a guest in a host database: a mutation while a
// host transaction is open would apply to RAM and be discarded by the host's
// rollback, so it is refused (storage.host_transaction) — #782. Every SQLite
// mutation body carries this guard; the split emission's outbox part must not
// drop it.
_requireAutocommit();
// SQLite: the outbox `delivered` column is the store, so compaction deletes
// the delivered rows directly. There is no `_outbox`/`_delivered` map to
// restore. Like every mutation it refuses under a host transaction
// (`storage.host_transaction`): the in-memory maps cannot observe a host
// rollback, so a delete inside one would be applied to RAM and discarded from
// the file by the host's rollback.
_requireAutocommit();
final deliveredIds = _db
    .select('SELECT id FROM durable_outbox WHERE delivered = 1')
    .map((r) => r['id']! as String)
    .toList();
if (deliveredIds.isEmpty) {
  return;
}
_deleteRowsById('durable_outbox', deliveredIds);
''';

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
  /// replayed by [_applyMethod] and re-emitted by [_rewriteMethod] on the JSONL
  /// backend; held in a table of its own on the SQLite backend (the SQLite
  /// cursor row is never removed by compaction).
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
}
