part of 'durable_storage_factory.dart';

extension _DurableStorageTaskEmitters on DurableStorageFactory {
  /// Splits a method body: SQLite reads/writes go through indexed SQL on the
  /// existing tables (issue #2098 — no record maps materialised on open or
  /// held process-lifetime), the JSONL backend keeps its in-memory maps and the
  /// log-rewrite path (out of scope for #2098). SQLite inners are raw strings
  /// (the emitted SQL contains `$` json paths and single quotes; a non-raw
  /// emitter string would try to interpolate them) and double-quote the emitted
  /// Dart strings that carry SQL single quotes.
  Code _split(DurableStorageBackend backend, String sqlite, String jsonl) =>
      Code(backend == DurableStorageBackend.sqlite ? sqlite : jsonl);

  /// The serialized inner body for a write, split per backend.
  Code _serializedSplit(
    DurableStorageBackend backend,
    String sqliteInner,
    String jsonlInner,
  ) => _serializedBody(
    backend == DurableStorageBackend.sqlite ? sqliteInner : jsonlInner,
  );

  List<Method> _taskMethods(DurableStorageBackend backend) => [
    Method(
      (m) => m
        ..name = 'upsertTask'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaTaskRecord'))
        ..body = _serializedSplit(
          backend,
          // SQLite: one committed INSERT OR REPLACE; no in-memory record map.
          r'''
await _append('task', 'upsert', record.taskId, record.toWire());''',
          '''
await _append('task', 'upsert', record.taskId, record.toWire());
_tasks[record.taskId] = record;
noteTerminal(record);
''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'loadTask'
        ..returns = refer('Future<ZfaTaskRecord?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('taskId', 'String'))
        ..body = _split(
          backend,
          // SQLite: indexed PRIMARY KEY lookup; the row is decoded on demand
          // and never held in a map.
          r'''
final row = _db.select(
  'SELECT wire FROM durable_tasks WHERE id = ?',
  <Object?>[taskId],
);
if (row.isEmpty) return null;
return zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();''',
          'return _tasks[taskId];',
        ),
    ),
    Method(
      (m) => m
        ..name = 'updateTaskStatus'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..requiredParameters.addAll([
          _param('taskId', 'String'),
          _param('status', 'ZfaTaskStatus'),
        ])
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedSplit(
          backend,
          r'''
final row = _db.select(
  'SELECT wire FROM durable_tasks WHERE id = ?',
  <Object?>[taskId],
);
if (row.isEmpty) return false;
final existing = zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (isTerminal(existing.status) || existing.ownerId != ownerId) return false;
final updated = existing.copyWith(status: status);
await _append('task', 'upsert', taskId, updated.toWire());
return true;''',
          '''
final existing = _tasks[taskId];
if (existing == null ||
    isTerminal(existing.status) ||
    existing.ownerId != ownerId) {
  return false;
}
final updated = existing.copyWith(status: status);
await _append('task', 'upsert', taskId, updated.toWire());
_tasks[taskId] = updated;
noteTerminal(updated);
return true;
''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'renewLease'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..optionalParameters.addAll([
          _requiredNamed('taskId', 'String'),
          _requiredNamed('ownerId', 'String'),
          _requiredNamed('newLeaseExpiresAtMillis', 'int'),
        ])
        ..body = _serializedSplit(
          backend,
          r'''
final row = _db.select(
  'SELECT wire FROM durable_tasks WHERE id = ?',
  <Object?>[taskId],
);
if (row.isEmpty) return false;
final existing = zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (isTerminal(existing.status) || existing.ownerId != ownerId) return false;
final renewed = existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('task', 'upsert', taskId, renewed.toWire());
return true;''',
          '''
final existing = _tasks[taskId];
if (existing == null ||
    isTerminal(existing.status) ||
    existing.ownerId != ownerId) {
  return false;
}
final renewed =
    existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('task', 'upsert', taskId, renewed.toWire());
_tasks[taskId] = renewed;
return true;''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'loadCheckpoints'
        ..returns = refer('Future<List<ZfaTaskCheckpoint>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('taskId', 'String'))
        ..body = _split(
          backend,
          // SQLite: indexed by the wire's taskId, ordered by phaseIndex —
          // exactly the map filter/sort it replaces, with no map scan. The query
          // text is a double-quoted Dart string (it carries SQL single
          // quotes); the json path `\$.taskId` stays a literal `$`.
          r'''
final rows = _db.select(
  "SELECT wire FROM durable_checkpoints "
  "WHERE json_extract(wire, '\$.taskId') = ? "
  "ORDER BY CAST(json_extract(wire, '\$.phaseIndex') AS INTEGER)",
  <Object?>[taskId],
);
return List<ZfaTaskCheckpoint>.unmodifiable(
  rows
      .map((r) => ZfaTaskCheckpoint.fromWire(_decodeWire(r['wire']! as String)).getOrThrow())
      .toList(growable: false),
);''',
          '''
final hits = _checkpoints.values.where((c) => c.taskId == taskId).toList()
  ..sort((a, b) => a.phaseIndex.compareTo(b.phaseIndex));
return List<ZfaTaskCheckpoint>.unmodifiable(hits);''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'listIncompleteTasks'
        ..returns = refer('Future<List<ZfaTaskRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = _split(
          backend,
          // SQLite: the terminal set is the same three statuses isTerminal
          // uses; ordered by taskId to match the map sort it replaces.
          r'''
final rows = _db.select(
  "SELECT wire FROM durable_tasks "
  "WHERE json_extract(wire, '\$.status') NOT IN "
  "('completed', 'failed', 'aborted') "
  "ORDER BY json_extract(wire, '\$.taskId')",
);
return List<ZfaTaskRecord>.unmodifiable(
  rows
      .map((r) => zfaDecodeTaskRecord(_decodeWire(r['wire']! as String)).getOrThrow())
      .toList(growable: false),
);''',
          '''
final pending = _tasks.values
    .where((t) => !isTerminal(t.status))
    .toList()
  ..sort((a, b) => a.taskId.compareTo(b.taskId));
return List<ZfaTaskRecord>.unmodifiable(pending);''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'listDueTasks'
        ..returns = refer('Future<List<ZfaTaskRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('nowMillis', 'int'))
        ..body = _split(
          backend,
          // SQLite: indexed due scan — waiting, due, oldest first, ties by
          // taskId — matching the map filter/sort it replaces exactly.
          r'''
final rows = _db.select(
  "SELECT wire FROM durable_tasks "
  "WHERE json_extract(wire, '\$.status') = 'waiting' "
  "AND json_extract(wire, '\$.nextAttemptAtMillis') IS NOT NULL "
  "AND CAST(json_extract(wire, '\$.nextAttemptAtMillis') AS INTEGER) <= ? "
  "ORDER BY CAST(json_extract(wire, '\$.nextAttemptAtMillis') AS INTEGER), "
  "json_extract(wire, '\$.taskId')",
  <Object?>[nowMillis],
);
return List<ZfaTaskRecord>.unmodifiable(
  rows
      .map((r) => zfaDecodeTaskRecord(_decodeWire(r['wire']! as String)).getOrThrow())
      .toList(growable: false),
);''',
          '''
final due = _tasks.values
    .where((t) {
      if (t.status != ZfaTaskStatus.waiting) return false;
      final next = t.nextAttemptAtMillis;
      return next != null && next <= nowMillis;
    })
    .toList()
  ..sort((a, b) {
    final byDue = a.nextAttemptAtMillis!.compareTo(b.nextAttemptAtMillis!);
    return byDue != 0 ? byDue : a.taskId.compareTo(b.taskId);
  });
return List<ZfaTaskRecord>.unmodifiable(due);''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'recordAttempt'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..optionalParameters.addAll([
          _requiredNamed('taskId', 'String'),
          _requiredNamed('ownerId', 'String'),
          _requiredNamed('attemptCount', 'int'),
          _requiredNamed('nextAttemptAtMillis', 'int?'),
          _requiredNamed('lastFailure', 'Map<String, Object?>'),
          _requiredNamed('updatedAtMillis', 'int'),
        ])
        ..body = _serializedSplit(
          backend,
          r'''
final row = _db.select(
  'SELECT wire FROM durable_tasks WHERE id = ?',
  <Object?>[taskId],
);
if (row.isEmpty) return false;
final existing = zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (isTerminal(existing.status) || existing.ownerId != ownerId) return false;
final parked = nextAttemptAtMillis != null;
final recorded = existing.copyWith(
  attemptCount: attemptCount,
  nextAttemptAtMillis: nextAttemptAtMillis,
  lastFailure: lastFailure,
  updatedAtMillis: updatedAtMillis,
  status: parked ? ZfaTaskStatus.waiting : existing.status,
  leaseExpiresAtMillis: parked ? 0 : existing.leaseExpiresAtMillis,
);
await _append('task', 'upsert', taskId, recorded.toWire());
return true;''',
          '''
final existing = _tasks[taskId];
if (existing == null ||
    isTerminal(existing.status) ||
    existing.ownerId != ownerId) {
  return false;
}
final parked = nextAttemptAtMillis != null;
final recorded = existing.copyWith(
  attemptCount: attemptCount,
  nextAttemptAtMillis: nextAttemptAtMillis,
  lastFailure: lastFailure,
  updatedAtMillis: updatedAtMillis,
  status: parked ? ZfaTaskStatus.waiting : existing.status,
  leaseExpiresAtMillis: parked ? 0 : existing.leaseExpiresAtMillis,
);
await _append('task', 'upsert', taskId, recorded.toWire());
_tasks[taskId] = recorded;
return true;''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'saveCheckpoint'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('checkpoint', 'ZfaTaskCheckpoint'))
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedSplit(
          backend,
          r'''
final task = _db.select(
  'SELECT wire FROM durable_tasks WHERE id = ?',
  <Object?>[checkpoint.taskId],
);
if (task.isEmpty) return false;
final existing = zfaDecodeTaskRecord(_decodeWire(task.first['wire']! as String)).getOrThrow();
  // Owner fence only, matching the core contract (zuraffa_core
  // InMemoryTaskStorage.saveCheckpoint refuses only a missing task or a foreign
  // owner — not a terminal one): a completed task owned by [ownerId] still
  // accepts its checkpoints, so compactCompletedBefore can seed a terminal
  // task's phases before sweeping it.
  if (existing.ownerId != ownerId) return false;
  final key = checkpointKey(checkpoint.taskId, checkpoint.phaseIndex);
  await _append('cp', 'upsert', key, checkpoint.toWire());
  return true;''',
          '''
final task = _tasks[checkpoint.taskId];
  // Owner fence only, matching the core contract (no terminal refusal).
  if (task == null || task.ownerId != ownerId) {
    return false;
  }
  final key = checkpointKey(checkpoint.taskId, checkpoint.phaseIndex);
  await _append('cp', 'upsert', key, checkpoint.toWire());
  _checkpoints[key] = checkpoint;
  return true;''',
        ),
    ),
    Method(
      (m) => m
        ..name = 'compactCompletedBefore'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('maxRetainedCompleted', 'int'))
        ..body = _serializedSplit(
          backend,
          // SQLite: evict the oldest terminal tasks by updatedAtMillis (the
          // completion time the wire carries), each through the evict append
          // which also removes that task's checkpoint rows. The in-memory
          // terminalOrder list is gone; the database is the order.
          // Guard before the early return: a no-op compaction under a host
          // transaction is still a mutation call and must be refused, not
          // silently skipped.
          r'''
_requireAutocommit();
final total = _db.select(
  "SELECT COUNT(*) AS c FROM durable_tasks "
  "WHERE json_extract(wire, '\$.status') IN ('completed', 'failed', 'aborted')",
).first['c'] as int;
final keepCount = maxRetainedCompleted < 0 ? 0 : maxRetainedCompleted;
if (total <= keepCount) return;
final evictCount = total - keepCount;
final doomed = _db
    .select(
      'SELECT id FROM durable_tasks '
      "WHERE json_extract(wire, '\$.status') IN ('completed', 'failed', 'aborted') "
      "ORDER BY CAST(json_extract(wire, '\$.updatedAtMillis') AS INTEGER) ASC, id ASC "
      'LIMIT ?',
      <Object?>[evictCount],
    )
    .map((r) => r['id']! as String)
    .toList();
for (final taskId in doomed) {
  await _append('task', 'evict', taskId, const <String, Object?>{});
}''',
          '''
final keepCount = maxRetainedCompleted < 0 ? 0 : maxRetainedCompleted;
if (terminalOrder.length <= keepCount) return;
final evictCount = terminalOrder.length - keepCount;
final toEvict = terminalOrder.sublist(0, evictCount);
var evicted = 0;
try {
  for (final taskId in toEvict) {
    await _append('task', 'evict', taskId, const <String, Object?>{});
    _tasks.remove(taskId);
    // Match the checkpoint's task id, not a `'\$taskId|'` key prefix: a task id
    // legitimately embeds `|` (the canonical JSON embeds it), so evicting 'a'
    // must not drop the checkpoints of 'a|b' (keys 'a|b|0', 'a|b|1').
    _checkpoints.removeWhere((_, checkpoint) => checkpoint.taskId == taskId);
    evicted++;
  }
} finally {
  // Trim only what was actually evicted. If `_append` throws mid-loop, earlier
  // tasks are already gone from disk and memory; trimming the full count would
  // leave ghost IDs in `terminalOrder` (#2168).
  terminalOrder.removeRange(0, evicted);
}
''',
        ),
    ),
  ];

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
        // SQLite: indexed lookups by id; no record maps. Refuse a mutation under
        // a host transaction (the shared-connection #782 contract): the
        // in-memory model cannot observe a host rollback, so the write would
        // be silently dropped.
        r'''
_requireAutocommit();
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
  if (existing.status == ZfaTaskStatus.completed) return false;
  // A non-due waiting task that is still actively leased (not reclaimable by
  // an expired lease or a recovery park) is not acquireable: stealing it early
  // would run the task before its retry schedule allows. A reclaimable parked
  // task (expired lease) IS acquirable, so the non-due check is gated on it not
  // being reclaimable (issue #680; the parked-due conformance case).
  final sameOwner = existing.ownerId == record.ownerId;
  final leaseExpired = existing.leaseExpiresAtMillis <= nowMillis;
  final parkedForRecovery =
      existing.status == ZfaTaskStatus.compensationFailed;
  if (existing.status == ZfaTaskStatus.waiting &&
      (existing.nextAttemptAtMillis ?? 0) > nowMillis &&
      !leaseExpired &&
      !parkedForRecovery) {
    return false;
  }
  // A parked/aborting record is never downgraded by a stale candidate that
  // loaded before cancellation: aborting/compensationFailed never become
  // running through this stale candidate.
  final freshParked =
      existing.status == ZfaTaskStatus.aborting ||
      existing.status == ZfaTaskStatus.compensationFailed;
  if (freshParked && record.status == ZfaTaskStatus.running) return false;
  if (!sameOwner && !leaseExpired && !parkedForRecovery) return false;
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
  if (existing.status == ZfaTaskStatus.completed) return false;
  // A non-due waiting task that is still actively leased (not reclaimable by
  // an expired lease or a recovery park) is not acquireable: stealing it early
  // would run the task before its retry schedule allows and defeat the
  // backoff. A reclaimable parked task (expired lease) IS acquirable, so the
  // non-due check is gated on it not being reclaimable (issue #680; the
  // parked-due conformance case).
  final sameOwner = existing.ownerId == record.ownerId;
  final leaseExpired = existing.leaseExpiresAtMillis <= nowMillis;
  final parkedForRecovery =
      existing.status == ZfaTaskStatus.compensationFailed;
  if (existing.status == ZfaTaskStatus.waiting &&
      (existing.nextAttemptAtMillis ?? 0) > nowMillis &&
      !leaseExpired &&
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
  if (freshParked && record.status == ZfaTaskStatus.running) return false;
  if (!sameOwner && !leaseExpired && !parkedForRecovery) return false;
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
if (row.isEmpty) return null;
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
if (row.isEmpty) return false;
final existing = ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (existing.status != ZfaIdempotencyStatus.inFlight || existing.ownerId != ownerId) return false;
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
if (row.isEmpty) return;
final existing = ZfaIdempotencyRecord.fromWire(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (existing.status != ZfaIdempotencyStatus.inFlight || existing.ownerId != ownerId) return;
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
