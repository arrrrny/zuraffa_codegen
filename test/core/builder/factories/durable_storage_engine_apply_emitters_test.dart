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
  group('DurableStorageFactory apply emitters (#2010)', () {
    // The apply emitters part holds the two `_apply` bodies split by backend:
    // the JSONL full op surface and the SQLite replay-only op surface. These
    // pin the split the part emits, so the part is paired with this suite.

    test('SQLite _apply carries only the ops SQLite replay can emit', () {
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      final apply = _extractMethodBody(
        files['sqlite_durable_storage/task_records.dart']!,
        'void _apply(String kind',
      );

      // Dead on the SQLite path — absent.
      expect(apply, isNot(contains("op == 'evict'")));
      expect(apply, isNot(contains("op == 'status'")));
      expect(apply, isNot(contains("op == 'delete'")));
      expect(apply, isNot(contains('previousEntry')));
      expect(apply, isNot(contains("op == 'clear'")));

      // Live on the SQLite path — present.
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
        final apply = _extractMethodBody(
          files['jsonl_durable_storage/task_records.dart']!,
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

    test('the SQLite close-guard _requireOpen is JSONL-only, not emitted for '
        'SQLite (#2119/#2282)', () {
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
      expect(jsonlFiles.values.join(), contains('_requireOpen'));
    });
  });
}
