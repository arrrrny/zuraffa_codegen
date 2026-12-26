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
  });
}
