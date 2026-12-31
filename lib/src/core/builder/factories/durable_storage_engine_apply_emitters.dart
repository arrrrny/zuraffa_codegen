part of 'durable_storage_factory.dart';

/// The `_apply` emitters for the two durable backends, split by #2010: the
/// JSONL `_apply` keeps the full op surface (its replay parses `kind`/`op`
/// from the record envelope) while the SQLite `_apply` carries only the ops
/// `_sqliteReplayBody` can pass. The unreachable `_requireOpen` guard is
/// JSONL-only, per #2010. Own part so the engine emitter file stays under
/// the 500-line module ceiling (zuraffa_codegen#2010 / merge task follow-up).

extension _DurableStorageEngineApplyEmitters on DurableStorageFactory {
  Method _applyMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = '_apply'
      ..returns = refer('void')
      ..requiredParameters.addAll([
        _param('kind', 'String'),
        _param('op', 'String'),
        _param('id', 'String'),
        _param('wire', 'Map<String, Object?>'),
      ])
      ..body = Code(
        backend == DurableStorageBackend.sqlite
            ? _sqliteApplyBody()
            : _jsonlApplyBody(),
      ),
  );

  /// The full op surface, emitted for the JSONL engine: its replay parses
  /// `kind`/`op` from the record envelope, so every branch is live there.
  String _jsonlApplyBody() => '''
switch (kind) {
  case 'task':
    if (op == 'evict') {
      _tasks.remove(id);
      _terminalOrder.remove(id);
      // Exact task-id match: the checkpoint key is `\$id|\$phaseIndex`, so a
      // prefix match would drop a sibling id 'a|b' when evicting 'a'.
      _checkpoints.removeWhere((_, checkpoint) => checkpoint.taskId == id);
      return;
    }
    if (op == 'status') {
      final existing = _tasks[id];
      if (existing != null) {
        final status = ZfaTaskStatus.values.byName(wire['status']! as String);
        final updated = existing.copyWith(status: status);
        _tasks[id] = updated;
        _noteTerminal(updated);
      }
      return;
    }
    final task = zfaDecodeTaskRecord(wire).getOrThrow();
    _tasks[id] = task;
    _noteTerminal(task);
  case 'cp':
    _checkpoints[id] = ZfaTaskCheckpoint.fromWire(wire).getOrThrow();
  case 'idem':
    if (op == 'delete') {
      _idempotency.remove(id);
      return;
    }
    _idempotency[id] = ZfaIdempotencyRecord.fromWire(wire).getOrThrow();
  case 'wal':
    if (op == 'commit') {
      // A commit envelope (zuraffa_codegen#2093): restore the metadata and
      // the committed status without decoding the envelope as a record wire.
      // A commit envelope carrying explicit null metadata clears any stale
      // metadata for the id (null re-commit — the review finding on #2335).
      final metadata = wire['commitMetadata'];
      if (metadata is Map<String, Object?>) {
        _commitMetadata[id] = metadata;
      } else {
        _commitMetadata.remove(id);
      }
      final existing = _journal[id];
      if (existing != null) {
        _journal[id] = existing.copyWith(status: ZfaWalStatus.committed);
      }
      return;
    }
    _journal[id] = ZfaWalRecord.fromWire(wire).getOrThrow();
  case 'out':
    if (op == 'deliver') {
      _delivered.add(id);
      final deliveredEntry = _outbox[id];
      if (deliveredEntry != null) {
        _dropOutboxKey(deliveredEntry);
      }
      return;
    }
    final previousEntry = _outbox[id];
    if (previousEntry != null) {
      _dropOutboxKey(previousEntry);
    }
    final appliedEntry = ZfaOutboxEntry.fromWire(wire).getOrThrow();
    _outbox[id] = appliedEntry;
    _delivered.remove(id);
    _indexOutboxEntry(appliedEntry);
  case 'cursor':
    _cursor = op == 'clear' ? null : wire['cursor']! as String;
}
''';

  /// The SQLite op surface: only what [_sqliteReplayBody] passes —
  /// task/cp/idem/wal upserts, out upsert/deliver, cursor save. A cleared
  /// cursor is a deleted row (never a 'clear' op), and task evict/status,
  /// idempotency delete and the outbox previousEntry guard are
  /// JSONL-replay-only, so they are absent here (zuraffa_codegen#2010).
  String _sqliteApplyBody() => '''
switch (kind) {
  case 'task':
    final task = zfaDecodeTaskRecord(wire).getOrThrow();
    _tasks[id] = task;
    _noteTerminal(task);
  case 'cp':
    _checkpoints[id] = ZfaTaskCheckpoint.fromWire(wire).getOrThrow();
  case 'idem':
    _idempotency[id] = ZfaIdempotencyRecord.fromWire(wire).getOrThrow();
  case 'wal':
    _journal[id] = ZfaWalRecord.fromWire(wire).getOrThrow();
  case 'out':
    if (op == 'deliver') {
      _delivered.add(id);
      final deliveredEntry = _outbox[id];
      if (deliveredEntry != null) {
        _dropOutboxKey(deliveredEntry);
      }
      return;
    }
    final appliedEntry = ZfaOutboxEntry.fromWire(wire).getOrThrow();
    _outbox[id] = appliedEntry;
    _delivered.remove(id);
    _indexOutboxEntry(appliedEntry);
  case 'cursor':
    _cursor = wire['cursor']! as String;
}''';
}
