import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory sqlite split emitters', () {
    test(
      'emitSqliteDurableStorageFiles emits the root and three part files',
      () {
        final files = const DurableStorageFactory()
            .emitSqliteDurableStorageFiles();
        expect(files.containsKey('sqlite_durable_storage.dart'), isTrue);
        expect(
          files.containsKey('sqlite_durable_storage/task_records.dart'),
          isTrue,
        );
        expect(
          files.containsKey('sqlite_durable_storage/wal_and_idempotency.dart'),
          isTrue,
        );
        expect(
          files.containsKey('sqlite_durable_storage/sync_outbox.dart'),
          isTrue,
        );
        final root = files['sqlite_durable_storage.dart']!;
        expect(
          root,
          contains("part 'sqlite_durable_storage/task_records.dart'"),
        );
        expect(
          root,
          contains("part 'sqlite_durable_storage/wal_and_idempotency.dart'"),
        );
        expect(
          root,
          contains("part 'sqlite_durable_storage/sync_outbox.dart'"),
        );
        for (final path in const [
          'sqlite_durable_storage/task_records.dart',
          'sqlite_durable_storage/wal_and_idempotency.dart',
          'sqlite_durable_storage/sync_outbox.dart',
        ]) {
          expect(files[path], contains('part of'));
        }
      },
    );

    test('the shared projection + arbiter core is emitted once and not '
        'duplicated per facade (#2282)', () {
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      // The shared core library exists and holds the mixin + checkpoint key.
      expect(files.containsKey('durable_shared.dart'), isTrue);
      final shared = files['durable_shared.dart']!;
      expect(shared, contains('mixin DurableProjectionCore'));
      expect(shared, contains('checkpointKey'));
      // The per-backend task_records no longer DEFINES the shared projection
      // primitives or the arbiter statics (they live in durable_shared.dart;
      // the per-backend parts only call them through the base/mixin).
      final taskRecords = files['sqlite_durable_storage/task_records.dart']!;
      for (final sharedDef in const [
        'Future<T> serialized<T>',
        'void indexOutboxEntry',
        'void dropOutboxKey',
        'bool isTerminal',
        'void noteTerminal',
        'String checkpointKey',
      ]) {
        expect(
          taskRecords,
          isNot(contains(sharedDef)),
          reason:
              'definition $sharedDef must be shared, not duplicated '
              'per facade',
        );
      }
      // ...and the shared library defines each of them exactly once.
      for (final sharedDef in const [
        'mixin DurableProjectionCore',
        'Future<T> serialized<T>',
        'String checkpointKey',
      ]) {
        expect(shared, contains(sharedDef));
      }
      // The arbiter is backend-specific (#2097): SQLite uses an owner database,
      // JSONL uses a loopback socket, so acquireOwner is NOT shared.
      expect(shared, isNot(contains('acquireOwner')));
      // The root mixes the shared core into the state base and imports it.
      final root = files['sqlite_durable_storage.dart']!;
      expect(root, contains("import 'durable_shared.dart'"));
      expect(root, contains('DurableProjectionCore'));
      // No SQLite file carries the dead close-guard _requireOpen (#2119/
      // #2282): the guard is JSONL-only and every SQLite mutation is already
      // refused by serialized's closed check.
      for (final path in files.keys) {
        if (path.startsWith('sqlite_')) {
          expect(
            files[path],
            isNot(contains('_requireOpen')),
            reason: '$path must not carry the dead SQLite _requireOpen',
          );
        }
      }
      // #2098: the SQLite backend is SQL-backed and emits no `_apply`; the
      // JSONL-only op surface (evict/status/previousEntry) never appears here.
      expect(taskRecords, isNot(contains('void _apply(')));
      expect(taskRecords, isNot(contains("op == 'evict'")));
      expect(taskRecords, isNot(contains("op == 'status'")));
      expect(taskRecords, isNot(contains('previousEntry')));
    });
  });
}
