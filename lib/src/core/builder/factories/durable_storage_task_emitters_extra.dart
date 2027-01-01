part of 'durable_storage_factory.dart';

// The ZfaIdempotencyStorage builder moved out to keep this file under
// the 600-line ceiling (pure relocation; same library, same extension
// receiver, so call sites resolve unchanged).

extension _DurableStorageTaskEmittersExtra on DurableStorageFactory {
  // ---------------------------------------------------------------------------
  // ZfaIdempotencyStorage
  // ---------------------------------------------------------------------------

  List<Method> _idempotencyMethods(DurableStorageBackend backend) => [
    Method(
      (m) => m
        ..name = 'load'
        ..returns = refer('Future<ZfaIdempotencyRecord?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('requestId', 'String'))
        ..body = _split(
          backend,
          r'''
final row = _db.select(
  'SELECT wire FROM durable_idempotency WHERE id = ?',
  <Object?>[requestId],
);
if (row.isEmpty) { return null; }
return ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();''',
          'return _idempotency[requestId];',
        ),
    ),
    Method(
      (m) => m
        ..name = 'renew'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..optionalParameters.addAll([
          _requiredNamed('requestId', 'String'),
          _requiredNamed('ownerId', 'String'),
          _requiredNamed('newLeaseExpiresAtMillis', 'int'),
        ])
        ..body = _serializedSplit(
          backend,
          r'''
final row = _db.select(
  'SELECT wire FROM durable_idempotency WHERE id = ?',
  <Object?>[requestId],
);
if (row.isEmpty) { return false; }
final existing = ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (existing.status != ZfaIdempotencyStatus.inFlight || existing.ownerId != ownerId) { return false; }
final renewed = existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('idem', 'upsert', requestId, renewed.toWire());
return true;''',
          '''
final existing = _idempotency[requestId];
if (existing == null ||
    existing.status != ZfaIdempotencyStatus.inFlight ||
    existing.ownerId != ownerId) {
  return false;
}
final renewed = existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('idem', 'upsert', requestId, renewed.toWire());
_idempotency[requestId] = renewed;
return true;''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'commit'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaIdempotencyRecord'))
        ..body = _serializedSplit(
          backend,
          r'''
final committed = record.copyWith(status: ZfaIdempotencyStatus.committed);
await _append('idem', 'upsert', record.requestId, committed.toWire());''',
          '''
final committed = record.copyWith(status: ZfaIdempotencyStatus.committed);
await _append('idem', 'upsert', record.requestId, committed.toWire());
_idempotency[record.requestId] = committed;''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'release'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('requestId', 'String'))
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedSplit(
          backend,
          r'''
final row = _db.select(
  'SELECT wire FROM durable_idempotency WHERE id = ?',
  <Object?>[requestId],
);
if (row.isEmpty) { return; }
final existing = ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (existing.status != ZfaIdempotencyStatus.inFlight || existing.ownerId != ownerId) { return; }
await _append('idem', 'delete', requestId, const <String, Object?>{});''',
          '''
final existing = _idempotency[requestId];
if (existing == null ||
    existing.status != ZfaIdempotencyStatus.inFlight ||
    existing.ownerId != ownerId) {
  return;
}
await _append('idem', 'delete', requestId, const <String, Object?>{});
_idempotency.remove(requestId);''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'compactExpired'
        ..returns = refer('Future<int>')
        ..annotations.add(refer('override'))
        ..optionalParameters.add(_requiredNamed('beforeMillis', 'int'))
        ..body = _serializedSplit(
          backend,
          // SQLite: one indexed select for the doomed rows, then a delete per
          // id through the append path; returns the count, as before.
          r'''
final doomed = _db
    .select(
      'SELECT id FROM durable_idempotency '
      "WHERE json_extract(wire, '\$.status') = 'committed' "
      "AND (json_extract(wire, '\$.completedAtMillis') IS NULL "
      "OR CAST(json_extract(wire, '\$.completedAtMillis') AS INTEGER) < ?)",
      <Object?>[beforeMillis],
    )
    .map((r) => r['id']! as String)
    .toList();
for (final requestId in doomed) {
  await _append('idem', 'delete', requestId, const <String, Object?>{});
}
return doomed.length;''',
          '''
final doomed = <String>[];
for (final entry in _idempotency.entries) {
  final record = entry.value;
  if (record.status == ZfaIdempotencyStatus.committed &&
      (record.completedAtMillis == null ||
       record.completedAtMillis! < beforeMillis)) {
    doomed.add(entry.key);
  }
}
for (final requestId in doomed) {
  await _append('idem', 'delete', requestId, const <String, Object?>{});
  _idempotency.remove(requestId);
}
return doomed.length;''',
        ),
    ),
  ];
}
