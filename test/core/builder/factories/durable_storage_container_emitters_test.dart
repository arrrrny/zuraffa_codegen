import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory container emitters', () {
    test('emit the ordered journal view and checkpoint key helper', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('_journalOrdered'));
      expect(source, contains('checkpointKey'));
      expect(source, contains('client.close().ignore();'));
      // #1964: the emitted `_acquireOwner` must drain an accepted probe
      // socket before closing it, or the VM never exits after a refused
      // concurrent open. Order matters — close() before drain() still hangs.
      expect(source, contains('client.drain<void>().ignore();'));
      final drainIndex = source.indexOf('client.drain<void>().ignore();');
      final closeIndex = source.indexOf('client.close().ignore();');
      expect(drainIndex, greaterThan(0));
      expect(closeIndex, greaterThan(drainIndex));
    });

    // JSONL keeps the process-wide socket arbiter (a JSON-lines file has no
    // database to hold an exclusive lock): the token/probe/tie-break mechanism
    // stays, byte-identical. This pins that the out-of-scope JSONL emitter is
    // not touched by the SQLite arbiter change.
    test('the JSONL emitter keeps its process-wide socket arbiter', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(
        source,
        contains('ServerSocket.bind(InternetAddress.loopbackIPv4, 0)'),
      );
      expect(source, contains("final tokenPrefix = '\$lockPath.owner.';"));
      expect(source, contains('await _ownerAnswers(port, lockPath)'));
      expect(source, contains('await _releaseOwner(_lockFile, _ownerSocket);'));
    });

    // #2097: the SQLite emission must claim its single-owner fence with a
    // SQLite exclusive lock, not a listening socket — no ServerSocket, no
    // probe and no `<lock>.owner.<port>` token file, so it opens inside a
    // macOS App Sandbox without the network-server entitlement and never
    // triggers the firewall prompt. The owner is a separate SQLite database
    // (`<file>.lock.owner`) held under `PRAGMA locking_mode = EXCLUSIVE` +
    // `BEGIN EXCLUSIVE`, released by ROLLBACK + dispose on every path.
    test('the SQLite emitter claims the fence with a database exclusive lock, '
        'not a socket', () {
      final source = const DurableStorageFactory().emitSqliteDurableStorage();

      // No socket arbiter, no probe, no token file in the SQLite emission.
      expect(source, isNot(contains('ServerSocket')));
      expect(source, isNot(contains('Socket.connect')));
      expect(source, isNot(contains('.owner.')));
      expect(source, isNot(contains('_ownerAnswers')));

      // The fence is the SQLite owner database, acquired and released by
      // exclusive lock. The owner-DB open is INSIDE the boundary (#2619): an
      // unwritable store directory must not leak a raw SqliteException(14)
      // past the facade — it converts to the same typed storage.lock_held.
      expect(source, contains('final ownerPath = \'\$lockPath.owner\';'));
      expect(source, contains('Database owner;'));
      expect(source, contains('owner = sqlite3.open(ownerPath);'));
      expect(
        source,
        isNot(contains('final owner = sqlite3.open(ownerPath);')),
        reason: 'the old open-outside-the-try line must be gone (#2619)',
      );
      // The open sits inside a try whose catch throws the typed failure — an
      // unwritable store directory cannot leak a raw SqliteException(14)
      // past the facade (#2619). Whitespace-normalized so the assertion does
      // not depend on the emitter's indentation.
      final flat = source.replaceAll(RegExp(r'\s+'), ' ');
      expect(
        flat,
        contains(
          'try { owner = sqlite3.open(ownerPath); } on Object { '
          'throw AppFailure.storage(',
        ),
        reason:
            'the owner-DB open must be inside the typed conversion '
            'boundary (#2619)',
      );
      expect(source, contains('PRAGMA locking_mode = EXCLUSIVE'));
      expect(source, contains('BEGIN EXCLUSIVE'));
      expect(source, contains('storage._ownerDatabase = ownerDatabase;'));
      expect(
        source,
        contains('await _releaseOwner(_lockFile, _ownerDatabase);'),
      );
      expect(source, contains('the single-owner lock is already held for '));
      expect(source, contains("code: 'storage.lock_held',"));
      // The owner database is rolled back and disposed on release, and the
      // OS reclaims the lock when the holder crashes (no token sweep).
      expect(source, contains("owner.execute('ROLLBACK')"));
      expect(source, contains('owner.close();'));
      expect(source, isNot(contains('_ownerSocket')));
    });
  });
}
