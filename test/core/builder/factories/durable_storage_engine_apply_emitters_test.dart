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

/// Concatenates every file a facade split emits, so a guard/marker can be
/// asserted absence/presence across the whole emitted facade rather than one
/// part.
String _joinFacade(Map<String, String> files) => files.values.join('\n');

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

    // #2119: the `_lockReleased` `_requireOpen` is unreachable on SQLite — close()
    // sets `_closed` before `_lockReleased` and every mutation already runs
    // inside `_serialized`, which refuses when `_closed` (the #825 guarantee).
    // So the SQLite facade must not emit the `_requireOpen` method or its
    // calls; JSONL keeps it (its replay path needs it).
    test('the SQLite facade carries no _requireOpen; the close-guard is _serialized refusing _closed (#2119)', () {
      final sqlite = _joinFacade(
        const DurableStorageFactory().emitSqliteDurableStorageFiles(),
      );
      expect(sqlite, isNot(contains('_requireOpen')));
      // The #825 close-guard survives as _serialized's _closed refusal.
      expect(sqlite, contains('_serialized'));
      expect(sqlite, contains('if (_closed)'));

      final jsonl = _joinFacade(
        const DurableStorageFactory().emitJsonlDurableStorageFiles(),
      );
      expect(jsonl, contains('_requireOpen'));
    });

    test(
      'SQLite _replay carries the _sqliteReplayBody marker and replays with replay ops only (#2119 AC2/AC4)',
      () {
        final wal = const DurableStorageFactory().emitSqliteDurableStorageFiles();
        // AC2: the fixed emitter's replay body is emitted under its marker.
        expect(wal['sqlite_durable_storage/wal_and_idempotency.dart']!,
            contains('_sqliteReplayBody'));
        final replay = _extractMethodBody(
          wal['sqlite_durable_storage/wal_and_idempotency.dart']!,
          'Future<void> _replay()',
        );
        // The replay body re-applies committed rows with replay ops only —
        // no dead branches and no close-guard.
        expect(replay, isNot(contains("op == 'evict'")));
        expect(replay, isNot(contains("op == 'status'")));
        expect(replay, isNot(contains('previousEntry')));
        expect(replay, isNot(contains('_requireOpen')));
        expect(replay, contains("_apply("));
        expect(replay, contains("'upsert'"));
      },
    );
  });
}