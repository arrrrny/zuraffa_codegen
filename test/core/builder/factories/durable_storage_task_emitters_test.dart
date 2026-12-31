import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

/// Returns the emitted source of [from] up to (not including) [to], so a guard
/// asserted here belongs to exactly one emitted method and cannot pass on a
/// sibling's body.
String _methodSlice(String emitted, String from, String to) {
  final start = emitted.indexOf(from);
  expect(start, greaterThanOrEqualTo(0), reason: 'emitted source lacks $from');
  final end = emitted.indexOf(to, start + from.length);
  expect(end, greaterThan(start), reason: 'emitted source lacks $to');
  return emitted.substring(start, end);
}

void main() {
  final emitted = const DurableStorageFactory().emitJsonlDurableStorage();

  group('DurableStorageFactory task emitters', () {
    test('emit the task storage methods and the lease acquire', () {
      expect(emitted, contains('upsertTask'));
      expect(emitted, contains('loadTask'));
      expect(emitted, contains('renewLease'));
    });

    test('updateTaskStatus refuses terminal tasks, matching renewLease', () {
      final body = _methodSlice(
        emitted,
        'Future<bool> updateTaskStatus(',
        'Future<bool> renewLease(',
      );
      expect(body, contains('_isTerminal(existing.status)'));
      expect(body, contains('existing.ownerId != ownerId'));
    });

    test('recordAttempt refuses terminal tasks, matching renewLease', () {
      final body = _methodSlice(
        emitted,
        'Future<bool> recordAttempt(',
        'Future<bool> saveCheckpoint(',
      );
      expect(body, contains('_isTerminal(existing.status)'));
      expect(body, contains('existing.ownerId != ownerId'));
    });

    test('saveCheckpoint refuses terminal tasks, matching renewLease', () {
      final body = _methodSlice(
        emitted,
        'Future<bool> saveCheckpoint(',
        'Future<void> compactCompletedBefore(',
      );
      expect(body, contains('_isTerminal(task.status)'));
      expect(body, contains('task.ownerId != ownerId'));
    });
  });
}
