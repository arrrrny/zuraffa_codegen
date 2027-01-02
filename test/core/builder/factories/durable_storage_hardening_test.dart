import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

import '../../../support/zuraffa_core_gate.dart';

/// Behavioral regression tests for issue #2226.
///
/// The emitters are pinned by shape elsewhere; this gate emits the REAL
/// `SqliteDurableStorage` / `JsonlDurableStorage` output into a throwaway
/// package, resolves the kernel, and RUNS the six hardening scenarios against
/// the emitted code:
///
///  1. `open` refuses an injected connection that is in a host transaction
///     (`storage.host_transaction`) and leaves a mismatched connection's
///     PRAGMAs untouched (it must refuse before it reconfigures the host DB).
///  2. a non-integer `durable_meta.schema_version` is refused with
///     `storage.corrupt_record` (not a raw `FormatException`).
///  3. `compactExpired` PRESERVES a committed idempotency row whose
///     `completedAtMillis` is null (the committed facade contract — #2699/#2610)
///     while still evicting a committed row with an old `completedAtMillis`
///     (on both backends).
///  4. both facades implement `ZfaJournalStorageDurability` and answer
///     `fsync`/`close`.
///  5. the sqlite facade converts a failing owner-DB open (unwritable store
///     directory) into typed `AppFailure.storage('storage.lock_held')` and
///     does not leak a raw `SqliteException(14)` (#2619).
///  6. the emitted task `tryAcquire` gate: a NON-DUE waiting task is
///     refused whether its lease is ACTIVE or EXPIRED (the lease does not make
///     a non-due task stealable), while a DUE task with an EXPIRED lease and
///     a foreign owner is reclaimed (issue #680; mirrors the zuraffa_core
///     conformance)
///
/// Each scenario fails on the unfixed emitter for the reported reason and
/// passes once the emitter hardens. The driver exits non-zero naming the
/// first failing scenario, so the red/green signal is the emitted behavior.
void main() {
  final coreRoot = zuraffaCorePackageRoot();
  final zorphyRoot = resolvedPackageRoot('zorphy_annotation');
  if (coreRoot == null || zorphyRoot == null) {
    markTestSkipped(
      'zuraffa_core / zorphy_annotation package roots not resolvable from '
      'package_config.json — the behavioral hardening gate needs the resolved '
      'dependencies',
    );
    return;
  }

  const package = 'zcg_durable_hardening';
  late Directory temp;

  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('zcg_durable_hardening_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    // Emit the REAL split output for both backends.
    final sqlite = const DurableStorageFactory()
        .emitSqliteDurableStorageFiles();
    final jsonl = const DurableStorageFactory().emitJsonlDurableStorageFiles();
    final files = <String, String>{...sqlite, ...jsonl};

    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: $package\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  sqlite3: ^3.0.0\n'
      '  zorphy_annotation: ^3.0.3\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dependency_overrides:\n'
      '  zorphy_annotation:\n'
      '    path: ${zorphyRoot.path}\n',
    );
    for (final entry in files.entries) {
      final file = File(p.join(temp.path, 'lib', entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }

    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    // The emitted storage must analyze clean before any scenario runs.
    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
      'lib/',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted durable storage does not analyze clean:\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );

    File(p.join(temp.path, 'bin', 'main.dart'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(_driverSource);
  });

  test(
    'emitted durable storage implements the #2226/#680 hardening gates',
    () async {
      final proc = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        p.join('bin', 'main.dart'),
      ], workingDirectory: temp.path);
      stdout.writeln(proc.stdout);
      expect(
        proc.exitCode,
        0,
        reason:
            'hardening scenarios failed (unfixed emitter red, fixed green):\n'
            'stdout:\n${proc.stdout}\nstderr:\n${proc.stderr}',
      );
      for (final scenario in const [
        'SCENARIO 1 PASS',
        'SCENARIO 2 PASS',
        'SCENARIO 3 PASS',
        'SCENARIO 4 PASS',
        'SCENARIO 5 PASS',
        'SCENARIO 6 PASS',
      ]) {
        expect(proc.stdout, contains(scenario), reason: 'missing: $scenario');
      }
    },
  );
}

/// The driver an application's composition root would write. It runs the five
/// hardening scenarios against the emitted classes and exits non-zero on the
/// first failure, printing one line per scenario.
final String _driverSource = r'''
import 'dart:io';

import 'package:zcg_durable_hardening/jsonl_durable_storage.dart';
import 'package:zcg_durable_hardening/sqlite_durable_storage.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

int _failures = 0;

void _ok(String scenario, String what) =>
    stdout.writeln('SCENARIO $scenario PASS: $what');

void _bad(String scenario, String what) {
  _failures++;
  stdout.writeln('SCENARIO $scenario FAIL: $what');
}

AppFailure? _storageFailure(Object error) =>
    error is AppFailure ? error : null;

/// True when [d] accepts a new file. Used to tell a real chmod-based
/// refusal (non-root) from a no-op (root bypasses permission bits).
bool _dirWritable(Directory d) {
  try {
    final probe = File('${d.path}/.probe_${DateTime.now().microsecondsSinceEpoch}');
    probe.writeAsStringSync('x');
    probe.deleteSync();
    return true;
  } catch (_) {
    return false;
  }
}

/// Makes [d] unwritable via chmod, returning whether the refusal is real
/// (false under root, which bypasses permission bits, or if chmod is missing).
bool _chmodUnwritable(Directory d) {
  final r = Process.runSync('chmod', ['0555', d.path]);
  if (r.exitCode != 0) return false;
  return !_dirWritable(d);
}

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('zcg_dh_');

  // -------------------------------------------------------------------------
  // Scenario 1 — #2226 fix 1: open refuses a host transaction and leaves a
  // mismatched connection's PRAGMAs untouched (it must refuse BEFORE it
  // reconfigures the host database).
  // -------------------------------------------------------------------------
  try {
    final storeA = File('${dir.path}/storeA.db');
    final foreign = File('${dir.path}/foreign.db');
    // The foreign connection deliberately carries a DIFFERENT database than
    // the one being opened, and its journal mode we capture before the open.
    final foreignConn = sqlite3.open(foreign.path);
    final before = (foreignConn
            .select('PRAGMA journal_mode;')
            .first['journal_mode']!)
        .toString();
    try {
      await SqliteDurableStorage.open(storeA, database: foreignConn);
      _bad('1', 'opened with a mismatched injected connection (no refusal)');
    } on AppFailure catch (f) {
      if (f.code == 'storage.database_path_mismatch') {
        final after = (foreignConn
                .select('PRAGMA journal_mode;')
                .first['journal_mode']!)
            .toString();
        if (after == before) {
          _ok('1', 'path mismatch refused, foreign pragmas untouched ($before)');
        } else {
          _bad('1',
              'path mismatch refused BUT reconfigured the foreign DB: '
              'journal_mode $before -> $after');
        }
      } else {
        _bad('1', 'mismatched connection refused with ${f.code}, '
            'expected storage.database_path_mismatch');
      }
    }
    foreignConn.close();

    // A host transaction across a storage call on the CORRECT connection is
    // refused with storage.host_transaction.
    final own = sqlite3.open(storeA.path);
    own.execute('BEGIN IMMEDIATE');
    try {
      await SqliteDurableStorage.open(storeA, database: own);
      _bad('1', 'opened with a host transaction open (no refusal)');
    } on AppFailure catch (f) {
      if (f.code == 'storage.host_transaction') {
        _ok('1', 'host transaction refused with storage.host_transaction');
      } else {
        _bad('1', 'host transaction refused with ${f.code}, '
            'expected storage.host_transaction');
      }
    } finally {
      own.execute('ROLLBACK');
      own.close();
    }
  } catch (e) {
    _bad('1', 'unexpected error: $e');
  }

  // -------------------------------------------------------------------------
  // Scenario 2 — #2226 fix 2: non-int schema_version -> storage.corrupt_record
  // (not a raw FormatException).
  // -------------------------------------------------------------------------
  try {
    final corrupt = File('${dir.path}/corrupt.db');
    final c = sqlite3.open(corrupt.path);
    c.execute(
      'CREATE TABLE durable_meta ('
      'key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',
    );
    c.execute(
      "INSERT INTO durable_meta (key, value) VALUES ('schema_version', "
      "'not-an-int')",
    );
    c.close();
    try {
      await SqliteDurableStorage.open(corrupt);
      _bad('2', 'opened a store with a non-integer schema_version');
    } on AppFailure catch (f) {
      if (f.code == 'storage.corrupt_record') {
        _ok('2', 'non-int schema_version refused with storage.corrupt_record');
      } else {
        _bad('2', 'non-int schema_version refused with ${f.code}, '
            'expected storage.corrupt_record');
      }
    } on FormatException {
      _bad('2', 'non-int schema_version threw a raw FormatException, '
          'not storage.corrupt_record');
    }
  } catch (e) {
    _bad('2', 'unexpected error: $e');
  }

  // -------------------------------------------------------------------------
  // Scenario 3 — #2699/#2610 (was #2226 fix 3): compactExpired PRESERVES a
  // committed idempotency row with completedAtMillis == null (the committed
  // facade keeps it) while still evicting a committed row with an old
  // completedAtMillis, on both backends.
  // -------------------------------------------------------------------------
  Future<void> compactSqlite() async {
    final file = File('${dir.path}/compact_sqlite');
    final storage = await SqliteDurableStorage.open(file);
    try {
      final nullRow = ZfaIdempotencyRecord.fromTrusted(
        requestId: 'req-null-sqlite',
        ownerId: 'owner-1',
        leaseExpiresAtMillis: 0,
        status: ZfaIdempotencyStatus.committed,
        replayPolicy: ZfaReplayPolicy.safe,
        // The leaked row: committed but with no completion timestamp — it must
        // SURVIVE compactExpired (the over-eject this PR fixes).
        completedAtMillis: null,
      );
      final oldRow = ZfaIdempotencyRecord.fromTrusted(
        requestId: 'req-old-sqlite',
        ownerId: 'owner-1',
        leaseExpiresAtMillis: 0,
        status: ZfaIdempotencyStatus.committed,
        replayPolicy: ZfaReplayPolicy.safe,
        completedAtMillis: DateTime.now().millisecondsSinceEpoch - 100000,
      );
      await storage.commit(nullRow);
      await storage.commit(oldRow);
      final evicted = await storage.compactExpired(
        beforeMillis: DateTime.now().millisecondsSinceEpoch + 100000,
      );
      final nullLoaded = await storage.load('req-null-sqlite');
      final oldLoaded = await storage.load('req-old-sqlite');
      if (oldLoaded == null && nullLoaded != null && evicted >= 1) {
        _ok('3', 'sqlite kept the committed null-completedAtMillis row and '
            'evicted the old one ($evicted evicted, null retained)');
      } else {
        _bad('3', 'sqlite preserve-null contract violated (evicted=$evicted, '
            'nullLoaded=${nullLoaded != null}, oldLoaded=${oldLoaded != null})');
      }
    } finally {
      await storage.close();
    }
  }

  Future<void> compactJsonl() async {
    final file = File('${dir.path}/compact_jsonl');
    final storage = await JsonlDurableStorage.open(file);
    try {
      final nullRow = ZfaIdempotencyRecord.fromTrusted(
        requestId: 'req-null-jsonl',
        ownerId: 'owner-1',
        leaseExpiresAtMillis: 0,
        status: ZfaIdempotencyStatus.committed,
        replayPolicy: ZfaReplayPolicy.safe,
        // The leaked row: committed but with no completion timestamp — it must
        // SURVIVE compactExpired (the over-eject this PR fixes).
        completedAtMillis: null,
      );
      final oldRow = ZfaIdempotencyRecord.fromTrusted(
        requestId: 'req-old-jsonl',
        ownerId: 'owner-1',
        leaseExpiresAtMillis: 0,
        status: ZfaIdempotencyStatus.committed,
        replayPolicy: ZfaReplayPolicy.safe,
        completedAtMillis: DateTime.now().millisecondsSinceEpoch - 100000,
      );
      await storage.commit(nullRow);
      await storage.commit(oldRow);
      final evicted = await storage.compactExpired(
        beforeMillis: DateTime.now().millisecondsSinceEpoch + 100000,
      );
      final nullLoaded = await storage.load('req-null-jsonl');
      final oldLoaded = await storage.load('req-old-jsonl');
      if (oldLoaded == null && nullLoaded != null && evicted >= 1) {
        _ok('3', 'jsonl kept the committed null-completedAtMillis row and '
            'evicted the old one ($evicted evicted, null retained)');
      } else {
        _bad('3', 'jsonl preserve-null contract violated (evicted=$evicted, '
            'nullLoaded=${nullLoaded != null}, oldLoaded=${oldLoaded != null})');
      }
    } finally {
      await storage.close();
    }
  }

  await compactSqlite();
  await compactJsonl();

  // -------------------------------------------------------------------------
  // Scenario 4 — #2226 fix 4: both facades implement
  // ZfaJournalStorageDurability and answer fsync/close.
  // -------------------------------------------------------------------------
  try {
    final sqliteStorage = await SqliteDurableStorage.open(File('${dir.path}/d4.db'));
    try {
      final sqliteDurable = sqliteStorage as ZfaJournalStorageDurability;
      await sqliteDurable.fsync();
      await sqliteDurable.close();
      await sqliteDurable.close(); // idempotent
      _ok('4', 'SqliteDurableStorage implements ZfaJournalStorageDurability '
          '(fsync + idempotent close)');
    } on TypeError {
      _bad('4', 'SqliteDurableStorage does not implement ZfaJournalStorageDurability');
    }
  } catch (e) {
    _bad('4', 'sqlite open unexpected error: $e');
  }
  try {
    final jsonlStorage = await JsonlDurableStorage.open(File('${dir.path}/d4.jsonl'));
    try {
      final jsonlDurable = jsonlStorage as ZfaJournalStorageDurability;
      await jsonlDurable.fsync();
      await jsonlDurable.close();
      await jsonlDurable.close();
      _ok('4', 'JsonlDurableStorage implements ZfaJournalStorageDurability '
          '(fsync + idempotent close)');
    } on TypeError {
      _bad('4', 'JsonlDurableStorage does not implement ZfaJournalStorageDurability');
    }
  } catch (e) {
    _bad('4', 'jsonl open unexpected error: $e');
  }

  // -------------------------------------------------------------------------
  // Scenario 5 — #2619: the sqlite facade converts a failing owner-DB open
  // (unwritable store directory) into typed AppFailure.storage
  // ('storage.lock_held') and never leaks a raw SqliteException(14). The
  // facade acquires the owner fence before it opens the main database, so the
  // owner open is the first thing a broken store directory hits.
  // -------------------------------------------------------------------------
  try {
    final storeDir = Directory('${dir.path}/ro_store')..createSync();
    final store = File('${storeDir.path}/store.db');
    // Pre-create a valid store so the facade skips file.create and reaches the
    // owner fence; the failure must come from the owner-DB open itself.
    store.createSync();
    sqlite3.open(store.path).close();

    final unwritable = _chmodUnwritable(storeDir);
    if (!unwritable) {
      // Root (or no chmod binary) bypasses the directory bit; inject the same
      // raw failure by making the owner path a directory, which sqlite3.open
      // cannot open as a database.
      final owner = File('${store.path}.lock.owner');
      if (owner.existsSync()) owner.deleteSync();
      Directory('${store.path}.lock.owner').createSync();
    }

    try {
      final storage = await SqliteDurableStorage.open(store);
      await storage.close();
      _bad('5', 'facade opened despite the owner-DB open failing');
    } on AppFailure catch (f) {
      if (f.code == 'storage.lock_held') {
        _ok('5', 'owner-DB open refused with typed storage.lock_held '
            '(no raw leak)');
      } else {
        _bad('5', 'owner-DB open refused with ${f.code}, '
            'expected storage.lock_held');
      }
    } on SqliteException catch (e) {
      _bad('5', 'owner-DB open leaked a raw SqliteException('
          '${e.resultCode}, "${e.message}") — the unconverted raw '
          'type (#2619)');
    } catch (e) {
      _bad('5', 'owner-DB open threw $e — expected a typed '
          'AppFailure.storage lock_held');
    } finally {
      if (unwritable) {
        Process.runSync('chmod', ['0755', storeDir.path]);
      } else {
        final owner = Directory('${store.path}.lock.owner');
        if (owner.existsSync()) owner.deleteSync(recursive: true);
      }
    }
  } catch (e) {
    _bad('5', 'unexpected error: $e');
  }

  // -------------------------------------------------------------------------
  // Scenario 6 — #680 lease gate on the emitted task tryAcquire:
  // a non-due waiting task is refused whether its lease is ACTIVE or EXPIRED
  // (the lease does not make a non-due task stealable), while a DUE task with
  // an EXPIRED lease and a foreign owner is reclaimed. Both backends.
  // -------------------------------------------------------------------------
  Future<void> leaseGate(String backend, dynamic store, String idPrefix) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    // B1 — the strict #680 refusal kept: non-due waiting + ACTIVE lease is
    // refused even by the same owner, so only the non-due gate can refuse it.
    await store.tryAcquire(ZfaTaskRecord(
      taskId: '$idPrefix-busy',
      taskName: '$idPrefix-busy',
      taskVersion: 1,
      status: ZfaTaskStatus.waiting,
      initialWireInput: const {},
      ownerId: 'o1',
      leaseExpiresAtMillis: now + 60000,
      nextAttemptAtMillis: now + 60000,
    ), nowMillis: now);
    final busyRefused = await store.tryAcquire(ZfaTaskRecord(
      taskId: '$idPrefix-busy',
      taskName: '$idPrefix-busy',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: const {},
      ownerId: 'o1',
      leaseExpiresAtMillis: now + 60000,
    ), nowMillis: now);
    // B2 — strict #680: a NON-DUE waiting record is refused even with an
    // EXPIRED lease — the lease does not make a non-due task stealable
    // (mirrors the conformance "refuses a non-due parked waiting record").
    await store.tryAcquire(ZfaTaskRecord(
      taskId: '$idPrefix-stuck',
      taskName: '$idPrefix-stuck',
      taskVersion: 1,
      status: ZfaTaskStatus.waiting,
      initialWireInput: const {},
      ownerId: 'o1',
      leaseExpiresAtMillis: now - 1000,
      nextAttemptAtMillis: now + 60000,
    ), nowMillis: now);
    final stuckRefused = await store.tryAcquire(ZfaTaskRecord(
      taskId: '$idPrefix-stuck',
      taskName: '$idPrefix-stuck',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: const {},
      ownerId: 'o2',
      leaseExpiresAtMillis: now + 60000,
    ), nowMillis: now);
    // B3 — the legitimate lease reclaim: a DUE + EXPIRED lease record with a
    // foreign owner is reclaimed (the non-due gate does not fire, the expired
    // lease is reclaimable) — mirrors the conformance "clears a parked due
    // instant".
    await store.tryAcquire(ZfaTaskRecord(
      taskId: '$idPrefix-due',
      taskName: '$idPrefix-due',
      taskVersion: 1,
      status: ZfaTaskStatus.waiting,
      initialWireInput: const {},
      ownerId: 'o1',
      leaseExpiresAtMillis: now - 1000,
      nextAttemptAtMillis: now,
    ), nowMillis: now);
    final dueReclaimed = await store.tryAcquire(ZfaTaskRecord(
      taskId: '$idPrefix-due',
      taskName: '$idPrefix-due',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: const {},
      ownerId: 'o2',
      leaseExpiresAtMillis: now + 60000,
    ), nowMillis: now);
    if (busyRefused == false && stuckRefused == false && dueReclaimed == true) {
      _ok('6', '$backend: non-due+active and non-due+expired refused, '
          'due+expired reclaimed');
    } else {
      _bad('6', '$backend lease gate wrong (busyRefused=$busyRefused, '
          'stuckRefused=$stuckRefused, dueReclaimed=$dueReclaimed)');
    }
    await store.close();
  }

  try {
    final sqliteLease =
        await SqliteDurableStorage.open(File('${dir.path}/lease_sqlite'));
    await leaseGate('sqlite', sqliteLease, 'sl');
  } catch (e) {
    _bad('6', 'sqlite lease-gate unexpected error: $e');
  }
  try {
    final jsonlLease =
        await JsonlDurableStorage.open(File('${dir.path}/lease_jsonl'));
    await leaseGate('jsonl', jsonlLease, 'jl');
  } catch (e) {
    _bad('6', 'jsonl lease-gate unexpected error: $e');
  }

  if (_failures > 0) {
    stderr.writeln('$_failures hardening scenario(s) failed');
    exit(1);
  }
  stdout.writeln('ALL HARDENING SCENARIOS PASS');
}
''';
