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
          // Keep the terminal-transition order in a side column, mirroring the
          // core's `_noteTerminal` (max+1 re-appends a terminal task, 0 drops a
          // non-terminal one), so compactCompletedBefore orders by the terminal
          // transition instead of the stale `updatedAtMillis` the transition
          // paths leave un-bumped.
          r'''
await _append('task', 'upsert', record.taskId, record.toWire());
_db.execute(
  "UPDATE durable_tasks SET terminalSeq = CASE WHEN json_extract(wire, '\$.status') IN ('completed', 'failed', 'aborted') THEN (SELECT COALESCE(MAX(terminalSeq), 0) + 1 FROM durable_tasks) ELSE 0 END WHERE id = ?",
  <Object?>[record.taskId],
);''',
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
if (row.isEmpty) {
  return null;
}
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
if (row.isEmpty) {
  return false;
}
final existing = zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (isTerminal(existing.status) || existing.ownerId != ownerId) {
  return false;
}
final updated = existing.copyWith(status: status, updatedAtMillis: isTerminal(status) ? DateTime.now().millisecondsSinceEpoch : existing.updatedAtMillis);
await _append('task', 'upsert', taskId, updated.toWire());
_db.execute(
  "UPDATE durable_tasks SET terminalSeq = CASE WHEN json_extract(wire, '\$.status') IN ('completed', 'failed', 'aborted') THEN (SELECT COALESCE(MAX(terminalSeq), 0) + 1 FROM durable_tasks) ELSE 0 END WHERE id = ?",
  <Object?>[taskId],
);
return true;''',
          '''
final existing = _tasks[taskId];
if (existing == null ||
    isTerminal(existing.status) ||
    existing.ownerId != ownerId) {
  return false;
}
final updated = existing.copyWith(status: status, updatedAtMillis: isTerminal(status) ? DateTime.now().millisecondsSinceEpoch : existing.updatedAtMillis);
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
if (row.isEmpty) {
  return false;
}
final existing = zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (isTerminal(existing.status) || existing.ownerId != ownerId) {
  return false;
}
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
      if (t.status != ZfaTaskStatus.waiting) {
        return false;
      }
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
if (row.isEmpty) {
  return false;
}
final existing = zfaDecodeTaskRecord(_decodeWire(row.first['wire']! as String)).getOrThrow();
if (isTerminal(existing.status) || existing.ownerId != ownerId) {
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
if (task.isEmpty) {
  return false;
}
final existing = zfaDecodeTaskRecord(_decodeWire(task.first['wire']! as String)).getOrThrow();
if (existing.ownerId != ownerId) {
  return false;
}
final key = checkpointKey(checkpoint.taskId, checkpoint.phaseIndex);
await _append('cp', 'upsert', key, checkpoint.toWire());
return true;''',
          '''
final task = _tasks[checkpoint.taskId];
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
          // SQLite: evict the oldest terminal tasks by terminalSeq — the
          // side column bumped to max+1 on every terminal write, mirroring the
          // core's `_noteTerminal` re-append, so the order is the terminal
          // transition and not the last-write `updatedAtMillis` (which the
          // transition paths leave un-bumped). Each evict also removes that
          // task's checkpoint rows. The in-memory terminalOrder list is JSONL-only;
          // the database side column is the order for SQLite.
          r'''
final total = _db.select(
  "SELECT COUNT(*) AS c FROM durable_tasks "
  "WHERE json_extract(wire, '\$.status') IN ('completed', 'failed', 'aborted')",
).first['c'] as int;
final keepCount = maxRetainedCompleted < 0 ? 0 : maxRetainedCompleted;
if (total <= keepCount) {
  return;
}
final evictCount = total - keepCount;
final doomed = _db
    .select(
      'SELECT id FROM durable_tasks '
      "WHERE json_extract(wire, '\$.status') IN ('completed', 'failed', 'aborted') "
      "ORDER BY terminalSeq ASC, id ASC "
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
if (terminalOrder.length <= keepCount) {
    return;
  }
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
}
