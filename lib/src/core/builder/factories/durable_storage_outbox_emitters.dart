part of 'durable_storage_factory.dart';

extension _DurableStorageOutboxEmitters on DurableStorageFactory {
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
          // retry time inside the wire. The page limit is applied in the
          // query (ORDER BY + LIMIT) so only the page is decoded — the full
          // backlog is never materialized into entries (review finding).
          r'''
final rows = _db.select(
  'SELECT wire FROM durable_outbox '
  'WHERE delivered = 0 '
  "AND (json_extract(wire, '\$.nextRetryAtMillis') IS NULL "
  "OR CAST(json_extract(wire, '\$.nextRetryAtMillis') AS INTEGER) <= ?) "
  'ORDER BY '
  "CAST(json_extract(wire, '\$.createdAtMillis') AS INTEGER) ASC, "
  "json_extract(wire, '\$.entryId') ASC LIMIT ?",
  <Object?>[nowMillis, limit ?? (1 << 62)],
);
final due = rows
    .map((r) => ZfaOutboxEntry.fromWire(_decodeWire(r['wire']! as String)).getOrThrow())
    .toList();
return List<ZfaOutboxEntry>.unmodifiable(due);''',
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
}
