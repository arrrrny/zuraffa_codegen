part of 'durable_storage_factory.dart';

/// The SQLite/fsync close bodies and the `_fsyncMethod` emitter of
/// [DurableStorageFactory], split out so the module stays under the
/// 500-line ceiling. The JSONL-open/class members stay in the parent.
extension _DurableStorageClassEmittersTail on DurableStorageFactory {
  /// The SQLite close, under the same ordering: database, handle, arbiter.
  ///
  /// Unlike the JSONL close it does not set `_lockReleased`: that field is
  /// JSONL-only (zuraffa_codegen#2119) and the SQLite close-guard is
  /// `_serialized`'s `_closed` refusal, not a `_requireOpen` call.
  String _sqliteCloseBody() => '''
// A mutation queued just before close still writes under this owner's lock:
// setting `_closed` first stops new work joining the tail, and the queue then
// drains to completion (#824).
await _writeTail;
try {
  // A connection the host injected outlives this storage: the host
  // opened it for its rows store too (zuraffa_codegen#782).
  if (_ownsDatabase) {
    _db.close();
  }
} finally {
  // The lock handle is released even when closing the database throws, so
  // a failed close can never orphan the single-owner lock.
  try {
    await _lockHandle.unlock();
  } on FileSystemException {
    // Closing the handle releases the lock even when unlock fails.
  } finally {
    try {
      await _lockHandle.close();
    } finally {
      await _releaseOwner(_lockFile, _ownerDatabase);
    }
  }
}
''';

  // ---------------------------------------------------------------------------
  // ZfaJournalStorageDurability (issue #2226)
  // ---------------------------------------------------------------------------

  /// The facade's `ZfaJournalStorageDurability.fsync`, serialized on the write
  /// queue so a checkpoint/flush never lands mid-mutation. After [close] the
  /// queue refuses new work with `storage.closed`, so a journal must be
  /// flushed before it is closed — the same ordering `ZfaWalJournal.close`
  /// documents.
  Method _fsyncMethod(DurableStorageBackend backend) => Method(
    (m) => m
      ..name = 'fsync'
      ..returns = refer('Future<void>')
      ..annotations.add(refer('override'))
      ..docs.addAll([
        '/// Flushes every written byte to durable storage.',
        '///',
        '/// SQLite checkpoints and truncates the WAL; JSONL re-opens and',
        '/// flushes the log handle. Serialized on the write queue so the',
        '/// flush never lands mid-mutation.',
      ])
      ..body = _serializedBody(
        backend == DurableStorageBackend.sqlite
            ? _sqliteFsyncBody()
            : _jsonlFsyncBody(),
      ),
  );

  /// The SQLite fsync: a `TRUNCATE` checkpoint moves every WAL frame the
  /// connection can see into the main database and truncates the WAL, so a
  /// coordinated shutdown leaves nothing committed only in the WAL. A reader
  /// the host still holds makes the checkpoint report busy instead of
  /// blocking; the WAL it leaves behind is still durable (`synchronous =
  /// FULL`), and the PRAGMA reports busy rather than throwing, so a flush
  /// cannot fail a shutdown over a host reader. (PASSIVE is the
  /// non-blocking variant; TRUNCATE is the strongest checkpoint.)
  String _sqliteFsyncBody() => r'''
_db.execute('PRAGMA wal_checkpoint(TRUNCATE);');
''';

  /// The JSONL fsync: every append already passes `flush: true`, so no Dart
  /// buffer holds a pending byte; re-opening the log and flushing it pushes
  /// any buffered tail (for example the renamed compaction output) out to the
  /// OS before a shutdown returns. `dart:io` exposes `flush`, not `fsync(2)`,
  /// on a handle, so the flush is the durable-media step the platform allows.
  String _jsonlFsyncBody() => r'''
final handle = await _file.open(mode: FileMode.read);
try {
  await handle.flush();
} finally {
  await handle.close();
}
''';

  // ---------------------------------------------------------------------------
  // ZfaTaskStorage
  // ---------------------------------------------------------------------------
}
