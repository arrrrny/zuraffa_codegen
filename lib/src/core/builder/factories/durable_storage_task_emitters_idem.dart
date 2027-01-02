part of 'durable_storage_factory.dart';

extension _DurableStorageTaskEmittersIdem on DurableStorageFactory {
  // ---------------------------------------------------------------------------
  // The shared leased acquire
  // ---------------------------------------------------------------------------

  /// The one `tryAcquire` both leased interfaces declare.
  ///
  /// `ZfaTaskStorage.tryAcquire` takes a `ZfaTaskRecord` and
  /// `ZfaIdempotencyStorage.tryAcquire` a `ZfaIdempotencyRecord`; one class
  /// implementing both can only override them with a parameter type that is a
  /// supertype of both, so the emitted method takes `Object` and dispatches on
  /// what it was handed (an unrelated record is refused).
  Method _tryAcquireMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = 'tryAcquire'
      ..returns = refer('Future<bool>')
      ..annotations.add(refer('override'))
      ..requiredParameters.add(_param('record', 'Object'))
      ..optionalParameters.add(_requiredNamed('nowMillis', 'int'))
      ..body = _serializedSplit(
        backend,
        // SQLite: indexed lookups by id; no record maps.
        r'''
if (record is ZfaTaskRecord) {
  final row = _db.select(
    'SELECT wire FROM durable_tasks WHERE id = ?',
    <Object?>[record.taskId],
  );
  if (row.isEmpty) {
    await _append('task', 'upsert', record.taskId, record.toWire());
    return true;
  }
  final existing = zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();
  if (existing.status == ZfaTaskStatus.completed) {
    return false;
  }
  // A non-due waiting task is not acquireable before its retry schedule allows:
  // stealing it early would run the task before its next attempt is due, and a
  // lease-released (parked) record is still non-due, so the non-due check does
  // not gate on lease expiry (issue #680). A DUE task with an expired lease is
  // reclaimable and stays acquirable. A recovery park (compensationFailed) is
  // the reclaimable recovery case and is not refused here.
  final sameOwner = existing.ownerId == record.ownerId;
  final leaseExpired = existing.leaseExpiresAtMillis <= nowMillis;
  final parkedForRecovery =
      existing.status == ZfaTaskStatus.compensationFailed;
  if (existing.status == ZfaTaskStatus.waiting &&
      (existing.nextAttemptAtMillis ?? 0) > nowMillis &&
      !parkedForRecovery) {
    return false;
  }
  // A parked/aborting record is never downgraded by a stale candidate that
  // loaded before cancellation: aborting/compensationFailed never become
  // running through this stale candidate.
  final freshParked =
      existing.status == ZfaTaskStatus.aborting ||
      existing.status == ZfaTaskStatus.compensationFailed;
  if (freshParked && record.status == ZfaTaskStatus.running) {
    return false;
  }
  if (!sameOwner && !leaseExpired && !parkedForRecovery) {
    return false;
  }
  // The wait is over the moment a runner owns the task again: keeping the
  // instant would leave an acquired task looking parked to listDueTasks.
  // `copyWith` sentinel-defaults this parameter, so omitting it KEEPS the
  // parked instant and the clear is an explicit null. It travels through a
  // local because `avoid_redundant_argument_values` reads a null argument as
  // the default (it cannot see the sentinel), and the proof rules forbid a
  // suppression comment.
  int? clearedInstant;
  final acquired = existing.copyWith(
    ownerId: record.ownerId,
    leaseExpiresAtMillis: record.leaseExpiresAtMillis,
    status: record.status,
    nextAttemptAtMillis: clearedInstant,
  );
  await _append('task', 'upsert', record.taskId, acquired.toWire());
  return true;
}
if (record is ZfaIdempotencyRecord) {
  final row = _db.select(
    'SELECT wire FROM durable_idempotency WHERE id = ?',
    <Object?>[record.requestId],
  );
  if (row.isNotEmpty) {
    final existing = ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();
    if (existing.status == ZfaIdempotencyStatus.committed ||
        existing.replayPolicy == ZfaReplayPolicy.unsafe ||
        existing.leaseExpiresAtMillis > nowMillis) {
      return false;
    }
  }
  await _append('idem', 'upsert', record.requestId, record.toWire());
  return true;
}
return false;''',
        '''
if (record is ZfaTaskRecord) {
  final existing = _tasks[record.taskId];
  if (existing == null) {
    await _append('task', 'upsert', record.taskId, record.toWire());
    _tasks[record.taskId] = record;
    noteTerminal(record);
    return true;
  }
  if (existing.status == ZfaTaskStatus.completed) {
    return false;
  }
  // A non-due waiting task is not acquireable before its retry schedule allows:
  // stealing it early would run the task before its next attempt is due and
  // defeat the backoff, and a lease-released (parked) record is still non-due,
  // so the non-due check does not gate on lease expiry (issue #680). A DUE
  // task with an expired lease is reclaimable and stays acquirable. A recovery
  // park (compensationFailed) is the reclaimable recovery case and is not
  // refused here.
  final sameOwner = existing.ownerId == record.ownerId;
  final leaseExpired = existing.leaseExpiresAtMillis <= nowMillis;
  final parkedForRecovery =
      existing.status == ZfaTaskStatus.compensationFailed;
  if (existing.status == ZfaTaskStatus.waiting &&
      (existing.nextAttemptAtMillis ?? 0) > nowMillis &&
      !parkedForRecovery) {
    return false;
  }
  // A parked/aborting record is never downgraded by a stale candidate that
  // loaded before the cancellation: aborting is never overwritten back to
  // running, and neither is a compensationFailed park run forward from. The
  // lease manager's own recovery path carries an aborting candidate over a
  // compensationFailed park - the intended forward conversion - and stays
  // allowed because its candidate is not running (issue #680).
  final freshParked =
      existing.status == ZfaTaskStatus.aborting ||
      existing.status == ZfaTaskStatus.compensationFailed;
  if (freshParked && record.status == ZfaTaskStatus.running) {
    return false;
  }
  if (!sameOwner && !leaseExpired && !parkedForRecovery) {
    return false;
  }
  // The wait is over the moment a runner owns the task again: keeping the
  // instant would leave an acquired task looking parked to listDueTasks.
  // `copyWith` sentinel-defaults this parameter, so omitting it KEEPS the
  // parked instant and the clear is an explicit null. It travels through a
  // local because `avoid_redundant_argument_values` reads a null argument as
  // the default (it cannot see the sentinel), and the proof rules forbid a
  // suppression comment.
  int? clearedInstant;
  final acquired = existing.copyWith(
    ownerId: record.ownerId,
    leaseExpiresAtMillis: record.leaseExpiresAtMillis,
    status: record.status,
    nextAttemptAtMillis: clearedInstant,
  );
  await _append('task', 'upsert', record.taskId, acquired.toWire());
  _tasks[record.taskId] = acquired;
  noteTerminal(acquired);
  return true;
}
if (record is ZfaIdempotencyRecord) {
  final existing = _idempotency[record.requestId];
  if (existing != null &&
      (existing.status == ZfaIdempotencyStatus.committed ||
          existing.replayPolicy == ZfaReplayPolicy.unsafe ||
          existing.leaseExpiresAtMillis > nowMillis)) {
    return false;
  }
  await _append('idem', 'upsert', record.requestId, record.toWire());
  _idempotency[record.requestId] = record;
  return true;
}
return false;''',
      ),
  );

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
if (row.isEmpty) {
  return null;
}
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
if (row.isEmpty) {
  return false;
}
final existing = ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (existing.status != ZfaIdempotencyStatus.inFlight || existing.ownerId != ownerId) {
  return false;
}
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
// commit persists the record as given (commit-as-is, matching core and the
// .72 facade): the caller sets the status, so committing an inFlight record
// leaves it inFlight and renewable. Forcing `committed` here made renew
// return false on .77 (#2728 regression).
await _append('idem', 'upsert', record.requestId, record.toWire());''',
          '''
await _append('idem', 'upsert', record.requestId, record.toWire());
_idempotency[record.requestId] = record;''',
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
if (row.isEmpty) {
    return;
  }
  final existing = ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();
  if (existing.status != ZfaIdempotencyStatus.inFlight || existing.ownerId != ownerId) {
    return;
  }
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

  // ---------------------------------------------------------------------------
  // ZfaJournalStorage
  // ---------------------------------------------------------------------------
}
