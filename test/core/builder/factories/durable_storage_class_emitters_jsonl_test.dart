import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory jsonl split emitters', () {
    test(
      'emitJsonlDurableStorageFiles emits the root and three part files',
      () {
        final files = const DurableStorageFactory()
            .emitJsonlDurableStorageFiles();
        expect(files.containsKey('jsonl_durable_storage.dart'), isTrue);
        expect(
          files.containsKey('jsonl_durable_storage/task_records.dart'),
          isTrue,
        );
        expect(
          files.containsKey('jsonl_durable_storage/wal_and_idempotency.dart'),
          isTrue,
        );
        expect(
          files.containsKey('jsonl_durable_storage/sync_outbox.dart'),
          isTrue,
        );
        // The root parts the three mixins; each part is a part of the root.
        final root = files['jsonl_durable_storage.dart']!;
        expect(
          root,
          contains("part 'jsonl_durable_storage/task_records.dart'"),
        );
        expect(
          root,
          contains("part 'jsonl_durable_storage/wal_and_idempotency.dart'"),
        );
        expect(root, contains("part 'jsonl_durable_storage/sync_outbox.dart'"));
        for (final path in const [
          'jsonl_durable_storage/task_records.dart',
          'jsonl_durable_storage/wal_and_idempotency.dart',
          'jsonl_durable_storage/sync_outbox.dart',
        ]) {
          expect(files[path], contains('part of'));
        }
      },
    );
  });
}
