part of 'durable_storage_factory.dart';

extension _DurableStorageJournalOutboxEmitters on DurableStorageFactory {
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
}
