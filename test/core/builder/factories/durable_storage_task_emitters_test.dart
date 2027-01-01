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

/// Returns the balanced-brace body of the method whose declaration starts
/// with [signature], so a guard asserted here belongs to exactly one method.
String _bodyOf(String emitted, String signature) {
  final start = emitted.indexOf(signature);
  expect(start, isNot(-1), reason: 'emitted source lacks $signature');
  final openBrace = emitted.indexOf('{', start + signature.length);
  expect(openBrace, isNot(-1));
  var depth = 0;
  for (var index = openBrace; index < emitted.length; index++) {
    final character = emitted[index];
    if (character == '{') depth++;
    if (character == '}') {
      depth--;
      if (depth == 0) return emitted.substring(openBrace + 1, index);
    }
  }
  fail('unbalanced braces while extracting: $signature');
}

/// Returns true if [source] contains any `if (...)` statement whose body does
/// not begin with `{` (either on the same line or the next non-empty line),
/// catching both single-line and `dart_style`-wrapped unbraced guards.
bool _hasUnbracedIf(String source) {
  final pattern = RegExp(r'(?<![A-Za-z0-9_$])if\s*\(');
  for (final match in pattern.allMatches(source)) {
    var depth = 0;
    var index = match.end - 1;
    while (index < source.length) {
      final ch = source[index];
      if (ch == '(') {
        depth++;
      } else if (ch == ')') {
        depth--;
        if (depth == 0) {
          break;
        }
      }
      index++;
    }
    if (index >= source.length) {
      continue;
    }
    var next = index + 1;
    while (next < source.length &&
        (source[next] == ' ' ||
            source[next] == '\t' ||
            source[next] == '\r' ||
            source[next] == '\n')) {
      next++;
    }
    if (next < source.length && source[next] != '{') {
      return true;
    }
  }
  return false;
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
      expect(body, contains('isTerminal(existing.status)'));
      expect(body, contains('existing.ownerId != ownerId'));
    });

    test('recordAttempt refuses terminal tasks, matching renewLease', () {
      final body = _methodSlice(
        emitted,
        'Future<bool> recordAttempt(',
        'Future<bool> saveCheckpoint(',
      );
      expect(body, contains('isTerminal(existing.status)'));
      expect(body, contains('existing.ownerId != ownerId'));
    });

    test('saveCheckpoint fences the owner only and does not refuse terminal tasks, matching the core contract', () {
      final body = _methodSlice(
        emitted,
        'Future<bool> saveCheckpoint(',
        'Future<void> compactCompletedBefore(',
      );
      // zuraffa_core's own SQLite/JSONL saveCheckpoint is owner-fence-only: it
      // does not refuse a terminal task (the conformance harness checkpoints a
      // completed task before compacting it). A terminal refusal here desyncs
      // the emitted backend from the core contract (#2604 / #2606).
      expect(body, contains('task.ownerId != ownerId'));
      expect(body, isNot(contains('isTerminal(task.status)')));
    });
  });

  // #2168: durable idempotency/task compaction guards — the commit seal, the
  // terminal-order trim on eviction failure, and the compactExpired null
  // completion contract that #2226 landed on master.
  group('durable storage #2168 compaction/commit guards', () {
    test(
      'commit() seals the record to committed before persisting (#2168)',
      () {
        final body = _bodyOf(emitted, 'Future<void> commit(');
        // A caller-passing inFlight record must be sealed to committed and the
        // SEALED copy persisted — writing `record` as-is left it unsealed on
        // disk (the unsafe-replay bug).
        expect(
          body,
          contains('copyWith(status: ZfaIdempotencyStatus.committed)'),
        );
        expect(body, contains('committed.toWire()'));
        expect(body, contains('_idempotency[record.requestId] = committed;'));
        expect(body, isNot(contains('record.toWire()')));
      },
    );

    test('compactCompletedBefore trims terminalOrder by the evicted count in a finally (#2168)', () {
      final body = _bodyOf(emitted, 'Future<void> compactCompletedBefore(');
      // Ghost-ID guard: trim only what was actually evicted, in a `finally`,
      // so a mid-loop _append failure cannot trim the full count against a
      // partial eviction and leave ghost terminal-order IDs.
      expect(body, contains('var evicted = 0;'));
      expect(body, contains('evicted++;'));
      expect(body, contains('finally'));
      expect(body, contains('terminalOrder.removeRange(0, evicted);'));
      expect(body, isNot(contains('removeRange(0, evictCount)')));
    });

    test('compactExpired() keeps committed rows with null completedAt and evicts only old ones (regression, #2694)', () {
      // #2610 regression: the emitter over-ejected committed rows with null
      // completedAtMillis (`completedAtMillis == null ||` on jsonl), dropping
      // records the committed facade keeps (`!= null &&`). The doomed filter must
      // be scoped to committed AND non-null AND old.
      final jsonlRegion = _methodSlice(
        emitted,
        'compactExpired(',
        'Future<void> append(',
      );
      expect(
        jsonlRegion,
        contains('record.status == ZfaIdempotencyStatus.committed'),
      );
      expect(jsonlRegion, contains('record.completedAtMillis != null'));
      expect(jsonlRegion, contains('record.completedAtMillis! < beforeMillis'));
      expect(jsonlRegion, isNot(contains('completedAtMillis == null')));
    });

    test('sqlite compactExpired() keeps committed rows with null completedAt (regression, #2694)', () {
      // The sqlite emitter's doomed query must not over-eject null-completedAt
      // rows (`IS NULL OR`); it must require a non-null completion before the age
      // bound (`IS NOT NULL AND ... < ?`).
      final sqliteFiles = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      final sqlite =
          sqliteFiles['sqlite_durable_storage/wal_and_idempotency.dart'];
      expect(
        sqlite,
        isNotNull,
        reason: 'sqlite wal_and_idempotency file missing',
      );
      final region = _methodSlice(
        sqlite!,
        'compactExpired(',
        'Future<void> append(',
      );
      expect(region, contains("= 'committed'"));
      expect(region, contains('IS NOT NULL'));
      expect(region, isNot(contains('IS NULL OR')));
    });
  });

  group('issue #2605 jsonl/sqlite splits brace single-statement ifs', () {
    test('every file of emitJsonlDurableStorageFiles() has no unbraced if', () {
      final files = const DurableStorageFactory()
          .emitJsonlDurableStorageFiles();
      expect(files, isNotEmpty);
      for (final entry in files.entries) {
        expect(
          _hasUnbracedIf(entry.value),
          isFalse,
          reason: 'JSONL split file ${entry.key} contains an unbraced if guard',
        );
      }
    });

    test(
      'every file of emitSqliteDurableStorageFiles() has no unbraced if',
      () {
        final files = const DurableStorageFactory()
            .emitSqliteDurableStorageFiles();
        expect(files, isNotEmpty);
        for (final entry in files.entries) {
          expect(
            _hasUnbracedIf(entry.value),
            isFalse,
            reason:
                'SQLite split file ${entry.key} contains an unbraced if guard',
          );
        }
      },
    );
  });
}
