part of 'durable_storage_factory.dart';

extension _DurableStorageJournalEmitters on DurableStorageFactory {
  List<Method> _journalMethods(DurableStorageBackend backend) => [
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
final doomed = _journal.values
    .where((r) =>
        r.sequence <= sequenceNumber && r.status != ZfaWalStatus.pending)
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

  String _sqliteCompactThroughBody() => '''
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
  _deleteRowsById('durable_journal', doomed);
} on Object {
  // The delete is the durable half: a failure restores the in-memory entries
  // so RAM never claims a compaction the file does not hold.
  _journal.addAll(removed);
  rethrow;
}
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
if (existing == null) return;
final committed = existing.copyWith(status: ZfaWalStatus.committed);
if (commitMetadata == null) {
  _commitMetadata.remove(recordId);
  await _append(
    'wal',
    'commit',
    recordId,
    <String, Object?>{'commitMetadata': null},
  );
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
  String _sqliteMarkCommittedBody() => '''
final existing = _journal[recordId];
if (existing == null) return;
final committed = existing.copyWith(status: ZfaWalStatus.committed);
await _append('wal', 'upsert', recordId, committed.toWire());
_journal[recordId] = committed;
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
        ..body = Code(
          '\nfinal entryId =\n    _entryIdByKey[entityType]?[zfaPrincipalKeyWireDigest(entityKeyWire)];\nif (entryId == null) return null;\nreturn _outbox[entryId];\n',
        ),
    ),
    Method(
      (m) => m
        ..name = 'readPending'
        ..returns = refer('Future<List<ZfaOutboxEntry>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = Code(
          '\nfinal pending = _outbox.values\n    .where((e) => !_delivered.contains(e.entryId))\n    .toList()\n  ..sort((a, b) {\n    final byTime = a.createdAtMillis.compareTo(b.createdAtMillis);\n    return byTime != 0 ? byTime : a.entryId.compareTo(b.entryId);\n  });\nreturn List<ZfaOutboxEntry>.unmodifiable(pending);\n',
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
        ..body = Code(
          '\nfinal due = _outbox.values\n    .where((e) => !_delivered.contains(e.entryId))\n    .where((e) {\n      final retryAt = e.nextRetryAtMillis;\n      return retryAt == null || retryAt <= nowMillis;\n    })\n    .toList()\n  ..sort((a, b) {\n    final byTime = a.createdAtMillis.compareTo(b.createdAtMillis);\n    return byTime != 0 ? byTime : a.entryId.compareTo(b.entryId);\n  });\nreturn List<ZfaOutboxEntry>.unmodifiable(\n  limit == null ? due : due.take(limit),\n);\n',
        ),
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

  String _sqliteCompactDeliveredBody() => '''
final removed = <String, ZfaOutboxEntry>{
  for (final id in _delivered) id: ?_outbox[id],
};
final deliveredIds = _delivered.toList();
_outbox.removeWhere((id, _) => _delivered.contains(id));
_delivered.clear();
try {
  _deleteRowsById('durable_outbox', deliveredIds);
} on Object {
  // The delete is the durable half: a failure restores the in-memory entries
  // so RAM never claims a compaction the file does not hold.
  _outbox.addAll(removed);
  _delivered.addAll(removed.keys);
  rethrow;
}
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
