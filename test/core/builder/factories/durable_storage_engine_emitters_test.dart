import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

/// Returns the body of the method whose declaration starts with [signature],
/// balanced on braces so nested switch cases and map literals stay intact.
String _extractMethodBody(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, isNot(-1));
  final openBrace = source.indexOf('{', start + signature.length);
  expect(openBrace, isNot(-1));
  var depth = 0;
  for (var index = openBrace; index < source.length; index++) {
    final character = source[index];
    if (character == '{') depth++;
    if (character == '}') {
      depth--;
      if (depth == 0) return source.substring(openBrace + 1, index);
    }
  }
  fail('unbalanced braces while extracting: $signature');
}

void main() {
  group('DurableStorageFactory engine emitters', () {
    test('emit the sqlite schema, migration and apply path', () {
      final source = const DurableStorageFactory().emitSqliteDurableStorage();

      expect(source, contains('CREATE TABLE'));
      expect(source, contains('_migrate'));
      expect(source, contains('_apply'));
    });
  });

  group('DurableStorageFactory durable _apply op split (#2010)', () {
    // The ops _sqliteReplayBody can pass: task/cp/idem/wal upsert, out
    // upsert/deliver, cursor save. A cleared cursor is a DELETED row (never a
    // 'clear' op), and evict/status/idem-delete/outbox-previousEntry are
    // JSONL-replay-only, so they must not appear in the SQLite _apply.
    test('SQLite _apply carries only the ops SQLite replay can emit', () {
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      final taskRecords = files['sqlite_durable_storage/task_records.dart']!;
      final apply = _extractMethodBody(taskRecords, 'void _apply(String kind');

      // Dead on the SQLite path — must be gone from the SQLite _apply.
      expect(apply, isNot(contains("op == 'evict'")));
      expect(apply, isNot(contains("op == 'status'")));
      expect(apply, isNot(contains("op == 'delete'")));
      expect(apply, isNot(contains('previousEntry')));
      expect(apply, isNot(contains("op == 'clear'")));

      // Live on the SQLite path — must be present.
      expect(apply, contains("op == 'deliver'"));
      expect(apply, contains('zfaDecodeTaskRecord(wire)'));
      expect(apply, contains('ZfaTaskCheckpoint.fromWire(wire)'));
      expect(apply, contains('ZfaIdempotencyRecord.fromWire(wire)'));
      expect(apply, contains('ZfaWalRecord.fromWire(wire)'));
      expect(apply, contains('ZfaOutboxEntry.fromWire(wire)'));
      expect(apply, contains("wire['cursor']! as String"));
    });

    test(
      'JSONL _apply keeps the full op set (regression guard on the split)',
      () {
        final files = const DurableStorageFactory()
            .emitJsonlDurableStorageFiles();
        final taskRecords = files['jsonl_durable_storage/task_records.dart']!;
        final apply = _extractMethodBody(
          taskRecords,
          'void _apply(String kind',
        );

        // JSONL replay parses kind/op from the envelope, so every op is live.
        expect(apply, contains("op == 'evict'"));
        expect(apply, contains("op == 'status'"));
        expect(apply, contains("op == 'delete'"));
        expect(apply, contains('previousEntry'));
        expect(apply, contains("op == 'clear'"));
        expect(apply, contains("op == 'deliver'"));
      },
    );

    test('the SQLite close-guard _requireOpen is JSONL-only (dead on SQLite, #2119/#2282)', () {
      final sqliteFiles = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      for (final path in sqliteFiles.keys) {
        expect(
          sqliteFiles[path],
          isNot(contains('_requireOpen')),
          reason: '$path must not carry the dead SQLite _requireOpen',
        );
      }

      final jsonlFiles = const DurableStorageFactory()
          .emitJsonlDurableStorageFiles();
      // JSONL keeps the guard (definition plus the append/rewrite call sites).
      expect(jsonlFiles.values.join(), contains('_requireOpen'));
    });
  });
}
