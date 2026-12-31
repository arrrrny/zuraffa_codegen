part of 'durable_storage_factory.dart';

extension _DurableStorageTaskEmitters on DurableStorageFactory {
  List<Method> _taskMethods() => [
    Method(
      (m) => m
        ..name = 'upsertTask'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaTaskRecord'))
        ..body = _serializedBody('''
await _append('task', 'upsert', record.taskId, record.toWire());
_tasks[record.taskId] = record;
_noteTerminal(record);
'''),
    ),
    Method(
      (m) => m
        ..name = 'loadTask'
        ..returns = refer('Future<ZfaTaskRecord?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('taskId', 'String'))
        ..body = Code('return _tasks[taskId];'),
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
        ..body = _serializedBody('''
final existing = _tasks[taskId];
if (existing == null ||
    _isTerminal(existing.status) ||
    existing.ownerId != ownerId) {
  return false;
}
final updated = existing.copyWith(status: status);
await _append('task', 'upsert', taskId, updated.toWire());
_tasks[taskId] = updated;
_noteTerminal(updated);
return true;
'''),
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
        ..body = _serializedBody('''
final existing = _tasks[taskId];
if (existing == null ||
    _isTerminal(existing.status) ||
    existing.ownerId != ownerId) {
  return false;
}
final renewed =
    existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('task', 'upsert', taskId, renewed.toWire());
_tasks[taskId] = renewed;
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'loadCheckpoints'
        ..returns = refer('Future<List<ZfaTaskCheckpoint>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('taskId', 'String'))
        ..body = Code('''
final hits = _checkpoints.values.where((c) => c.taskId == taskId).toList()
  ..sort((a, b) => a.phaseIndex.compareTo(b.phaseIndex));
return List<ZfaTaskCheckpoint>.unmodifiable(hits);
'''),
    ),
    Method(
      (m) => m
        ..name = 'listIncompleteTasks'
        ..returns = refer('Future<List<ZfaTaskRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..body = Code('''
final pending = _tasks.values
    .where((t) => !_isTerminal(t.status))
    .toList()
  ..sort((a, b) => a.taskId.compareTo(b.taskId));
return List<ZfaTaskRecord>.unmodifiable(pending);
'''),
    ),
    Method(
      (m) => m
        ..name = 'listDueTasks'
        ..returns = refer('Future<List<ZfaTaskRecord>>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('nowMillis', 'int'))
        ..body = Code('''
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
return List<ZfaTaskRecord>.unmodifiable(due);
'''),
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
        ..body = _serializedBody('''
final existing = _tasks[taskId];
if (existing == null ||
    _isTerminal(existing.status) ||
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
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'saveCheckpoint'
        ..returns = refer('Future<bool>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('checkpoint', 'ZfaTaskCheckpoint'))
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedBody('''
final task = _tasks[checkpoint.taskId];
if (task == null || _isTerminal(task.status) || task.ownerId != ownerId) {
  return false;
}
final key = _checkpointKey(checkpoint.taskId, checkpoint.phaseIndex);
await _append('cp', 'upsert', key, checkpoint.toWire());
_checkpoints[key] = checkpoint;
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'compactCompletedBefore'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('maxRetainedCompleted', 'int'))
        ..body = _serializedBody('''
final keepCount = maxRetainedCompleted < 0 ? 0 : maxRetainedCompleted;
if (_terminalOrder.length <= keepCount) return;
final evictCount = _terminalOrder.length - keepCount;
final toEvict = _terminalOrder.sublist(0, evictCount);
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
  // leave ghost IDs in `_terminalOrder` (#2168).
  _terminalOrder.removeRange(0, evicted);
}
'''),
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
  Method _tryAcquireMethod() => Method(
    (m) => m
      ..name = 'tryAcquire'
      ..returns = refer('Future<bool>')
      ..annotations.add(refer('override'))
      ..requiredParameters.add(_param('record', 'Object'))
      ..optionalParameters.add(_requiredNamed('nowMillis', 'int'))
      ..body = _serializedBody('''
if (record is ZfaTaskRecord) {
  final existing = _tasks[record.taskId];
  if (existing == null) {
    await _append('task', 'upsert', record.taskId, record.toWire());
    _tasks[record.taskId] = record;
    _noteTerminal(record);
    return true;
  }
  if (existing.status == ZfaTaskStatus.completed) return false;
  final sameOwner = existing.ownerId == record.ownerId;
  final leaseExpired = existing.leaseExpiresAtMillis <= nowMillis;
  final parkedForRecovery =
      existing.status == ZfaTaskStatus.compensationFailed;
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
  _noteTerminal(acquired);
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
return false;
'''),
  );

  // ---------------------------------------------------------------------------
  // ZfaIdempotencyStorage
  // ---------------------------------------------------------------------------

  List<Method> _idempotencyMethods() => [
    Method(
      (m) => m
        ..name = 'load'
        ..returns = refer('Future<ZfaIdempotencyRecord?>')
        ..modifier = MethodModifier.async
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('requestId', 'String'))
        ..body = Code('return _idempotency[requestId];'),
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
        ..body = _serializedBody('''
final existing = _idempotency[requestId];
if (existing == null ||
    existing.status != ZfaIdempotencyStatus.inFlight ||
    existing.ownerId != ownerId) {
  return false;
}
final renewed = existing.copyWith(leaseExpiresAtMillis: newLeaseExpiresAtMillis);
await _append('idem', 'upsert', requestId, renewed.toWire());
_idempotency[requestId] = renewed;
return true;
'''),
    ),
    Method(
      (m) => m
        ..name = 'commit'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('record', 'ZfaIdempotencyRecord'))
        ..body = _serializedBody('''
final committed = record.copyWith(status: ZfaIdempotencyStatus.committed);
await _append('idem', 'upsert', record.requestId, committed.toWire());
_idempotency[record.requestId] = committed;
'''),
    ),
    Method(
      (m) => m
        ..name = 'release'
        ..returns = refer('Future<void>')
        ..annotations.add(refer('override'))
        ..requiredParameters.add(_param('requestId', 'String'))
        ..optionalParameters.add(_requiredNamed('ownerId', 'String'))
        ..body = _serializedBody('''
final existing = _idempotency[requestId];
if (existing == null ||
    existing.status != ZfaIdempotencyStatus.inFlight ||
    existing.ownerId != ownerId) {
  return;
}
await _append('idem', 'delete', requestId, const <String, Object?>{});
_idempotency.remove(requestId);
'''),
    ),
    Method(
      (m) => m
        ..name = 'compactExpired'
        ..returns = refer('Future<int>')
        ..annotations.add(refer('override'))
        ..optionalParameters.add(_requiredNamed('beforeMillis', 'int'))
        ..body = _serializedBody('''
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
return doomed.length;
'''),
    ),
  ];

  // ---------------------------------------------------------------------------
  // ZfaJournalStorage
  // ---------------------------------------------------------------------------
}

extension _DeleteRows on DurableStorageFactory {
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
