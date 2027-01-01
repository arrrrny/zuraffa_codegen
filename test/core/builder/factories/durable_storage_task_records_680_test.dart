import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

// issue #680 — the emitted zuraffa_core task_records tryAcquire must carry the
// parked-refusal guards: a non-due waiting task is never stolen, and a
// parked/aborting record is never downgraded by a stale candidate. The
// regeneration that drops these is what broke the parked/aborting lease tests
// (task 22473844 measured 8 failures after regeneration, baseline 116 green,
// and no guard emission in the emitter history). The committed zuraffa_core
// sqlite/jsonl task_records.dart both carry this guard; the emitter did not.
void main() {
  group('issue #680: emitted task_records tryAcquire carries the parked-refusal guard', () {
    test('sqlite regeneration emits tryAcquire refusal for non-due waiting '
        'and never downgrades aborting/compensationFailed', () {
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      final src = files['sqlite_durable_storage/task_records.dart']!;
      // The non-due waiting refusal (issue #680).
      expect(src, contains('existing.status == ZfaTaskStatus.waiting'));
      expect(src, contains('(existing.nextAttemptAtMillis ?? 0) > nowMillis'));
      // The parked/aborting never-downgrade guard (issue #680).
      expect(src, contains('freshParked'));
      expect(src, contains('existing.status == ZfaTaskStatus.aborting'));
      expect(src, contains('record.status == ZfaTaskStatus.running'));
    });

    test('jsonl regeneration emits the same #680 guard in its task_records '
        'tryAcquire', () {
      final files = const DurableStorageFactory()
          .emitJsonlDurableStorageFiles();
      final src = files['jsonl_durable_storage/task_records.dart']!;
      expect(src, contains('existing.status == ZfaTaskStatus.waiting'));
      expect(src, contains('(existing.nextAttemptAtMillis ?? 0) > nowMillis'));
      expect(src, contains('freshParked'));
      expect(src, contains('existing.status == ZfaTaskStatus.aborting'));
      expect(src, contains('record.status == ZfaTaskStatus.running'));
    });
  });
}
