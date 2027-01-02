import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// Release acceptance gate for [DurableStorageFactory] (ZFC-024 durable
/// runtime axis, #79 rulings Q8 / Q23).
///
/// The gate has two halves, and both must hold for the emitters to ship:
///
/// 1. **Static** — the emitted `jsonl_durable_storage.dart` and
///    `sqlite_durable_storage.dart` parse, carry no `Impl` suffix, pass the
///    [BoundaryHygieneAuditor], and analyze clean under `--fatal-infos`
///    against this package's resolution.
/// 2. **Dynamic** — the emitted backends are *real*: a self-contained Dart
///    test harness is materialized beside them and run through `dart test`,
///    executing the shared `package:zuraffa_core/testing.dart` conformance
///    suites on both backends plus temp-dir crash-reopen recovery proofs
///    (task resume, idempotency crash-fence, WAL supervisor recovery, outbox
///    persistence). A scaffold that merely compiles cannot pass this half.
void main() {
  group('DurableStorageFactory release acceptance gate', () {
    late Directory tempRoot;
    late String jsonlSource;
    late String sqliteSource;

    setUpAll(() async {
      tempRoot = await Directory.systemTemp.createTemp(
        'zuraffa_durable_storage_gate_',
      );
      final factory = DurableStorageFactory();
      jsonlSource = factory.emitJsonlDurableStorage();
      sqliteSource = factory.emitSqliteDurableStorage();

      await File('${tempRoot.path}/jsonl_durable_storage.dart')
          .writeAsString(jsonlSource);
      await File('${tempRoot.path}/sqlite_durable_storage.dart')
          .writeAsString(sqliteSource);
      await _materializeSandbox(tempRoot);
    });

    tearDownAll(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('emitted backends pass AST parse, BoundaryHygieneAuditor, and dart analyze --fatal-infos', () async {
      final jsonlUnit = parseString(content: jsonlSource);
      expect(jsonlUnit.errors, isEmpty);
      final jsonlClass = jsonlUnit.unit.declarations
          .whereType<ClassDeclaration>()
          .single;
      expect(jsonlClass.namePart.typeName.lexeme, 'JsonlDurableStorage');

      final sqliteUnit = parseString(content: sqliteSource);
      expect(sqliteUnit.errors, isEmpty);
      final sqliteClass = sqliteUnit.unit.declarations
          .whereType<ClassDeclaration>()
          .single;
      expect(sqliteClass.namePart.typeName.lexeme, 'SqliteDurableStorage');

      // Never an `Impl` suffix in emitted sources (AGENTS.md, issue #2196).
      expect(jsonlSource, isNot(contains('Impl')));
      expect(sqliteSource, isNot(contains('Impl')));

      final auditor = BoundaryHygieneAuditor();
      expect(
        auditor.auditSource(
          source: jsonlSource,
          filePath: 'lib/infrastructure/durable/jsonl_durable_storage.dart',
        ),
        isEmpty,
      );
      expect(
        auditor.auditSource(
          source: sqliteSource,
          filePath: 'lib/infrastructure/durable/sqlite_durable_storage.dart',
        ),
        isEmpty,
      );

      final analyzeResult = await Process.run(
        Platform.resolvedExecutable,
        <String>['analyze', '--fatal-infos', 'lib'],
        workingDirectory: tempRoot.path,
      );
      expect(
        analyzeResult.exitCode,
        0,
        reason:
            'dart analyze --fatal-infos failed:\n'
            'STDOUT:\n${analyzeResult.stdout}\n'
            'STDERR:\n${analyzeResult.stderr}',
      );
    });

    test('encodes the terminal-status set once per backend (shared '
        '`isTerminal` helper for the jsonl maps, SQL literals with the map '
        'members gone for sqlite)', () {
      // JSONL keeps its record maps (out of scope for #2098), so its terminal
      // set is the single Dart `isTerminal` helper reused by renewLease,
      // listIncompleteTasks and noteTerminal. A second copy of the set is how
      // a future terminal status silently renews a dead task's lease.
      expect(
        RegExp(r'bool isTerminal\(').allMatches(jsonlSource).length,
        1,
        reason: 'the terminal-status set must be defined exactly once (jsonl)',
      );
      expect(jsonlSource, contains('isTerminal(existing.status)'));
      expect(jsonlSource, contains('!isTerminal(t.status)'));
      expect(jsonlSource, contains('isTerminal(record.status)'));
      expect(
        jsonlSource,
        isNot(contains('t.status != ZfaTaskStatus.completed')),
      );
      expect(
        jsonlSource,
        isNot(contains('record.status == ZfaTaskStatus.completed')),
      );
      expect(
        jsonlSource,
        isNot(contains('existing.status == ZfaTaskStatus.failed')),
      );
      expect(
        jsonlSource,
        isNot(contains('existing.status == ZfaTaskStatus.aborted')),
      );

      // SQLite is SQL-backed (#2098): the terminal set is expressed in the
      // indexed queries, the Dart guards still route through the single
      // `isTerminal` helper, and the map-only terminal machinery
      // (terminalOrder / noteTerminal) is gone — the point of the issue.
      expect(
        RegExp(r'bool isTerminal\(').allMatches(sqliteSource).length,
        1,
        reason: 'the terminal-status set must be defined exactly once (sqlite)',
      );
      expect(sqliteSource, contains('isTerminal(existing.status)'));
      expect(
        sqliteSource,
        isNot(contains('t.status != ZfaTaskStatus.completed')),
      );
      expect(
        sqliteSource,
        isNot(contains('record.status == ZfaTaskStatus.completed')),
      );
      expect(
        sqliteSource,
        isNot(contains('existing.status == ZfaTaskStatus.failed')),
      );
      expect(
        sqliteSource,
        isNot(contains('existing.status == ZfaTaskStatus.aborted')),
      );
      // The map-only terminal members #2098 removes must be absent from the
      // sqlite emission: no process-lifetime terminalOrder list and no
      // noteTerminal map append.
      expect(sqliteSource, isNot(contains('terminalOrder')));
      expect(sqliteSource, isNot(contains('noteTerminal')));
    });

    test('the legacy copy stays gated on the first open', () {
      // The copy is one-time by the `current == 0` gate, not by the version
      // check alone: when a store stamped by an older build is brought
      // forward, the legacy rows must not be re-imported over durable rows
      // the user has since deleted (#817). Reaching that gate behaviorally
      // needs a second schema version to exist, so the emitted shape is what
      // pins it here.
      expect(
        RegExp(r'if \(current == 0\) \{\s*_migrateLegacyTables\(\);')
            .hasMatch(sqliteSource),
        isTrue,
        reason: 'legacy rows are copied only on a first open',
      );
    });

    // The regression gate for issue #419: the class was named `Sqlite` while
    // being a text-section file rewriter over `dart:io`, with the swap TODO
    // still in the emitted code.
    test('the sqlite backend is a real package:sqlite3 store, not a '
        'text-section rewriter (issue #419)', () {
      expect(sqliteSource, contains("import 'package:sqlite3/sqlite3.dart';"));
      expect(sqliteSource, contains('sqlite3.open(file.path)'));
      expect(sqliteSource, contains('_db.execute('));
      expect(sqliteSource, isNot(contains('TODO(#104)')));
      expect(sqliteSource, isNot(contains('#section:')));
      for (final table in <String>[
        'durable_tasks',
        'durable_checkpoints',
        'durable_idempotency',
        'durable_journal',
        'durable_outbox',
        // The sync cursor's committed base (kernel `ZfaOutboxStorage.
        // loadCursor`), persisted as an engine row instead of a field.
        'durable_cursor',
      ]) {
        expect(
          sqliteSource,
          contains('CREATE TABLE IF NOT EXISTS $table'),
          reason: 'one real table per durability interface: $table',
        );
      }
      // The schema stamp is the store's own table: `PRAGMA user_version` is
      // database-global and belongs to the host when the connection is shared.
      expect(sqliteSource, contains('CREATE TABLE IF NOT EXISTS durable_meta'));
      // The JSONL backend stays the append-only file log it is named for.
      expect(jsonlSource, isNot(contains('package:sqlite3')));
    });

    // sqlite3 3.x deprecates `CommonDatabase.dispose()` in favor of `close()`
    // (arrrrny/zuraffa_codegen#594): the emitted adapter must call the
    // non-deprecated method, or the emitted tree fails `dart analyze
    // --fatal-infos` on a deprecation warning.
    test('the sqlite backend closes the database with close(), not the '
        'deprecated dispose()', () {
      expect(sqliteSource, contains('_db.close()'));
      expect(sqliteSource, contains('db?.close()'));
      expect(sqliteSource, isNot(contains('_db.dispose()')));
      expect(sqliteSource, isNot(contains('db?.dispose()')));
    });

    test('both backends persist the sync cursor instead of holding it in '
        'memory', () {
      for (final source in <String>[jsonlSource, sqliteSource]) {
        // The three members the kernel added to `ZfaOutboxStorage` after this
        // backend shipped: without them the emitted class does not implement
        // the interface at all.
        expect(source, contains('Future<String?> loadCursor()'));
        expect(source, contains('Future<void> saveCursor(String cursor)'));
        expect(source, contains('Future<void> clearCursor()'));
        // Written ahead through the engine's own append, replayed by `_apply`,
        // and re-emitted by compaction — a cursor kept in the field alone
        // reports a base a crash already lost.
        expect(
          RegExp(r"_append\(\s*'cursor',\s*'save'").hasMatch(source),
          isTrue,
          reason: 'saveCursor must write the base ahead of returning',
        );
        expect(
          RegExp(r"_append\(\s*'cursor',\s*'clear'").hasMatch(source),
          isTrue,
          reason: 'clearCursor must delete the persisted base',
        );
        final expectedCursorLine = source == sqliteSource
            ? "_cursor = wire['cursor']! as String;"
            : "_cursor = op == 'clear' ? null : wire['cursor']! as String;";
        expect(
          source,
          contains(expectedCursorLine),
          reason:
              'the ${source == sqliteSource ? 'sqlite' : 'jsonl'} '
              '_apply persists the committed base',
        );
      }
      expect(
        sqliteSource,
        contains('CREATE TABLE IF NOT EXISTS durable_cursor'),
        reason: 'the SQLite backend needs a table for the committed base',
      );
      for (final source in <String>[jsonlSource, sqliteSource]) {
        expect(
          RegExp(r'String\? _cursor;').allMatches(source).length,
          1,
          reason: 'one cursor field: the interface carries exactly one base',
        );
      }
    });

    test('the emitted sqlite storage declares none of the record maps; '
        'jsonl keeps them', () {
      const forbidden = <String>{
        '_tasks',
        '_checkpoints',
        '_idempotency',
        '_journal',
        '_outbox',
      };

      /// Names in [forbidden] that [source] declares as fields (on classes or
      /// mixins, via the AST so comments/SQL text are not mistaken for
      /// declarations). #2098: the SQLite emission is table-backed and must
      /// not declare a record map; JSONL keeps its maps.
      Set<String> declaredRecordMaps(String source) {
        final unit = parseString(content: source, path: 'lib.dart').unit;
        final names = <String>{};
        void visit(List<ClassMember> members) {
          for (final m in members) {
            if (m is FieldDeclaration) {
              for (final v in m.fields.variables) {
                if (forbidden.contains(v.name.lexeme)) names.add(v.name.lexeme);
              }
            }
          }
        }

        for (final decl in unit.declarations) {
          if (decl is ClassDeclaration) visit(decl.body.members);
          if (decl is MixinDeclaration) visit(decl.body.members);
        }
        return names;
      }

      expect(
        declaredRecordMaps(sqliteSource),
        isEmpty,
        reason:
            'the emitted sqlite storage must not declare a record map '
            '(it reads through indexed SQL, issue #2098)',
      );
      for (final entry
          in const DurableStorageFactory()
              .emitSqliteDurableStorageFiles()
              .entries) {
        expect(
          declaredRecordMaps(entry.value),
          isEmpty,
          reason: 'split part ${entry.key} declares a record map',
        );
      }
      // JSONL keeps its record maps (out of scope for #2098): the contrast
      // that makes the assertion meaningful.
      expect(
        declaredRecordMaps(jsonlSource),
        containsAll(forbidden),
        reason: 'jsonl should still declare its record maps',
      );
    });

    test('importUrisFor derives from importUris, so a new shared import '
        'reaches every backend', () {
      final jsonl = DurableStorageFactory.importUrisFor(
        DurableStorageBackend.jsonl,
      );
      final sqlite = DurableStorageFactory.importUrisFor(
        DurableStorageBackend.sqlite,
      );
      expect(
        jsonl,
        contains('dart:async'),
        reason: 'the JSONL drain wakes close() through a Completer',
      );
      expect(
        jsonl.toSet().containsAll(DurableStorageFactory.importUris),
        isTrue,
        reason: 'no shared import may be dropped by a backend',
      );
      expect(
        sqlite.toSet().difference(DurableStorageFactory.importUris.toSet()),
        <String>{'package:sqlite3/sqlite3.dart'},
        reason: 'the SQLite backend adds exactly the native driver',
      );
      expect(
        sqlite.toSet().containsAll(DurableStorageFactory.importUris),
        isTrue,
        reason: 'no shared import may be dropped by a backend',
      );
      expect(sqlite, hasLength(DurableStorageFactory.importUris.length + 1));
      expect(jsonl, hasLength(DurableStorageFactory.importUris.length));
      // Order matters: the driver is inserted directly after dart:io. A
      // toSet()/length assertion cannot see a reordered insert, so the
      // index is pinned: a `+1` → `-1` insertion would move the driver
      // before dart:io and fail here.
      expect(
        sqlite.indexOf('package:sqlite3/sqlite3.dart'),
        sqlite.indexOf('dart:io') + 1,
        reason: 'the native driver is imported directly after dart:io',
      );
    });

    // This acceptance half materializes a sandbox (`pub get`) and runs a
    // nested `dart test`; the 30s default is a load race on a shared host,
    // not a verdict about the emitted backends.
    test(
      'emitted backends pass the shared conformance suites and temp-dir crash-reopen recovery proofs',
      timeout: const Timeout(Duration(minutes: 5)),
      () async {
        final runnerTestFile = File(
          p.join(
            tempRoot.path,
            'test',
            'emitted_storage_runtime_gate_test.dart',
          ),
        );
        await runnerTestFile.create(recursive: true);
        await runnerTestFile.writeAsString(_buildRuntimeGateHarnessSource());

        final testResult = await Process.run(
          Platform.resolvedExecutable,
          <String>[
            'test',
            '--reporter=expanded',
            'test/emitted_storage_runtime_gate_test.dart',
          ],
          workingDirectory: tempRoot.path,
        );
        expect(
          testResult.exitCode,
          0,
          reason:
              'Emitted durable storage runtime conformance & crash-recovery suite failed:\n'
              'STDOUT:\n${testResult.stdout}\n'
              'STDERR:\n${testResult.stderr}',
        );
      },
    );
  });
  group('#739 single-owner lock, SQLite pragmas and write ordering', () {
    test('the process-wide owner arbiter is claimed before the OS lock, and '
        'the pid write is gone', () {
      final jsonl = const DurableStorageFactory().emitJsonlDurableStorage();
      final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();

      // JSONL keeps the process-wide socket arbiter: a JSON-lines file has no
      // database to hold an exclusive lock, so the bound loopback socket and
      // its `<lock>.owner.<port>` token is its fence (unchanged, out of
      // scope). A static Set is per-ISOLATE and the fcntl lock is per-PROCESS,
      // so neither is a single-owner fence on its own: the second isolate of
      // one process passed both.
      expect(jsonl, isNot(contains('_lockedPaths')));
      // The arbiter is a bound loopback socket: exclusive even inside one
      // process, and released by the OS when the process dies.
      expect(
        jsonl,
        contains('ServerSocket.bind(InternetAddress.loopbackIPv4, 0)'),
      );
      // The token prefix derives from the NORMALIZED lock path: File.absolute
      // does not normalize, so './store.db' and 'store.db' would mint two
      // different prefixes and each claimant would see no rival.
      expect(
        jsonl,
        contains(
          'final lockPath = lockFile.absolute.uri.normalizePath().toFilePath();',
        ),
      );
      expect(jsonl, contains("final tokenPrefix = '\$lockPath.owner.';"));
      expect(jsonl, contains('await token.create(exclusive: true);'));
      // A token is reclaimed only when its port cannot prove it is the
      // claimant, and a live rival is resolved by claim age (oldest wins);
      // an equal timestamp is retried with jitter, never decided in one
      // pass, so a returned owner and a mid-scan rival cannot both win.
      expect(jsonl, contains('await _ownerAnswers(port, lockPath)'));
      expect(jsonl, contains('rivalStat = await entity.stat();'));
      expect(jsonl, contains('claimStat = await token.stat();'));
      expect(
        jsonl,
        contains(
          'if (rivalStat.type == FileSystemEntityType.notFound) {\n'
          '            continue;\n'
          '          }',
        ),
      );
      expect(
        jsonl,
        contains('if (claimStat.type == FileSystemEntityType.notFound) {'),
      );
      expect(
        jsonl,
        contains('final age = rivalCreated.compareTo(claimCreated);'),
      );
      expect(jsonl, contains('if (age < 0) {'));
      // #2690: the tie branch routes through the emitted _ownerClaimRetryAfter
      // seam; the jitter lives there (its parameter is `port`, not
      // `socket.port`), so the old inline form is gone by design.
      expect(jsonl, contains('_ownerClaimRetryAfter('));
      expect(jsonl, contains('retryAfter = tieRetry;'));
      expect(jsonl, contains('milliseconds: (3 + port % 17) * (attempt + 1)'));
      expect(jsonl, contains('await Future<void>.delayed(retryAfter);'));
      expect(jsonl, contains('if (retryAfter != null) {'));
      // A rival that vanishes between list() and stat() is skipped, never
      // an abort, and every scan exit releases the claim.
      expect(
        jsonl,
        contains(
          '// The rival token vanished between list() and stat(): it was',
        ),
      );
      expect(jsonl, contains('var acquired = false;'));
      expect(jsonl, contains('if (!acquired) {'));
      // A probe that destroys its socket early must not surface an
      // unhandled async error in the owner's zone.
      expect(jsonl, contains('onError: (Object _) {'));
      expect(jsonl, contains('client.close().ignore();'));
      // A stalled listener cannot hang open() forever.
      expect(jsonl, contains('timeout: const Duration(seconds: 2),'));
      // The arbiter is the ONLY thing that opens a lock handle: a second
      // handle in this process could close and drop the owner's fcntl lock.
      expect(jsonl, contains('final ownerSocket = await _acquireOwner(file);'));
      expect(jsonl, contains('await lockHandle.lock();'));
      // No pid probe: liveness is the socket, never `kill -0`.
      expect(jsonl, isNot(contains('_pidAlive')));
      expect(jsonl, isNot(contains("Process.runSync('kill'")));
      // Nothing is written through the lock handle: the pid write was the
      // post-acquisition step outside the cleanup that leaked the lock.
      expect(jsonl, isNot(contains('lockHandle.writeString')));
      expect(jsonl, isNot(contains('lockHandle.flush')));
      expect(jsonl, isNot(contains('lockHandle.setPosition')));
      expect(jsonl, isNot(contains('lockHandle.truncate')));
      // Every refusal and close path releases the arbiter.
      expect(jsonl, contains('await _releaseOwner(lockFile, ownerSocket);'));
      expect(jsonl, contains('await _releaseOwner(_lockFile, _ownerSocket);'));

      // #2097: the SQLite emitter claims its fence with a SQLite exclusive
      // lock on a separate owner database (`<file>.lock.owner`) held under
      // `PRAGMA locking_mode = EXCLUSIVE` + `BEGIN EXCLUSIVE` — no socket,
      // no probe, no token file — so it opens inside a macOS App Sandbox
      // without the network-server entitlement and never triggers the
      // firewall prompt, while keeping the cross-isolate/cross-process
      // single-owner guarantee the socket provided.
      expect(sqlite, isNot(contains('_lockedPaths')));
      expect(sqlite, isNot(contains('ServerSocket')));
      expect(sqlite, isNot(contains('Socket.connect')));
      expect(sqlite, isNot(contains('.owner.')));
      expect(sqlite, isNot(contains('_ownerAnswers')));
      expect(sqlite, isNot(contains('_pidAlive')));
      expect(sqlite, isNot(contains("Process.runSync('kill'")));
      expect(sqlite, isNot(contains('lockHandle.writeString')));
      expect(sqlite, isNot(contains('lockHandle.flush')));
      expect(sqlite, isNot(contains('lockHandle.setPosition')));
      expect(sqlite, isNot(contains('lockHandle.truncate')));
      expect(sqlite, contains('final ownerPath = \'\$lockPath.owner\';'));
      expect(sqlite, contains('Database owner;'));
      expect(sqlite, contains('owner = sqlite3.open(ownerPath);'));
      expect(
        sqlite,
        isNot(contains('final owner = sqlite3.open(ownerPath);')),
        reason: 'the old open-outside-the-try line must be gone (#2619)',
      );
      // The owner-DB open sits inside the typed conversion boundary: an
      // unwritable store directory converts to storage.lock_held, not a raw
      // SqliteException(14) (#2619). Whitespace-normalized so this does not
      // depend on the emitter's indentation.
      expect(
        sqlite.replaceAll(RegExp(r'\s+'), ' '),
        contains(
          'try { owner = sqlite3.open(ownerPath); } on Object { '
          'throw AppFailure.storage(',
        ),
      );
      expect(sqlite, contains('PRAGMA locking_mode = EXCLUSIVE'));
      expect(sqlite, contains('BEGIN EXCLUSIVE'));
      // The owner database is rolled back and disposed on release, and the
      // OS reclaims the lock when the holder crashes — no token sweep.
      expect(sqlite, contains("owner.execute('ROLLBACK')"));
      expect(sqlite, contains('owner.close();'));
      expect(
        sqlite,
        contains('final ownerDatabase = await _acquireOwner(file);'),
      );
      expect(sqlite, contains('storage._ownerDatabase = ownerDatabase;'));
      expect(sqlite, contains('await _releaseOwner(lockFile, ownerDatabase);'));
      expect(
        sqlite,
        contains('await _releaseOwner(_lockFile, _ownerDatabase);'),
      );
      expect(sqlite, isNot(contains('_ownerSocket')));
      expect(sqlite, contains('await lockHandle.lock();'));

      // The OS handle is closed before the arbiter is released: closing any
      // handle drops this process's record lock, so a new owner must not be
      // able to claim while a stale handle of ours could still be closed.
      final jsonlCloseHandle = jsonl.indexOf('await _lockHandle.close();');
      final jsonlReleaseOwner = jsonl.indexOf(
        'await _releaseOwner(_lockFile, _ownerSocket);',
      );
      expect(jsonlCloseHandle, isNonNegative);
      expect(jsonlReleaseOwner, greaterThan(jsonlCloseHandle));
      final sqliteCloseHandle = sqlite.indexOf('await _lockHandle.close();');
      final sqliteReleaseOwner = sqlite.indexOf(
        'await _releaseOwner(_lockFile, _ownerDatabase);',
      );
      expect(sqliteCloseHandle, isNonNegative);
      expect(sqliteReleaseOwner, greaterThan(sqliteCloseHandle));
    });

    test('SQLite waits for a busy database, enforces FKs and migrates '
        'forward only on its own schema stamp', () {
      final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();

      expect(sqlite, contains('PRAGMA busy_timeout = 5000;'));
      expect(sqlite, contains('PRAGMA foreign_keys = ON;'));
      expect(sqlite, contains('void _migrate()'));
      expect(sqlite, contains("WHERE key = 'schema_version'"));
      // Never the database-global `user_version`: on a shared connection it
      // is the host's stamp, and reading or writing it refuses, skips or
      // clobbers the host's own migration state.
      expect(sqlite, isNot(contains('PRAGMA user_version')));
      expect(sqlite, contains('storage.schema_newer'));
    });

    test('a mutation under a host transaction is refused instead of '
        'desyncing the in-memory model', () {
      final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();

      expect(sqlite, contains('void _requireAutocommit()'));
      expect(sqlite, contains('if (!_db.autocommit) {'));
      expect(sqlite, contains('storage.host_transaction'));
      // The compaction delete is a SAVEPOINT, which nests in a caller
      // transaction, not a BEGIN that throws `cannot start a transaction
      // within a transaction`. Since #2283 the sqlite compaction is a
      // targeted per-table delete (`durable_compact`), not the six-table
      // rewrite, and the savepoint/rollback pair is fail-safe when SQLite
      // auto-rolls it back.
      expect(sqlite, contains('SAVEPOINT durable_compact'));
      expect(sqlite, contains('ROLLBACK TO durable_compact'));
      expect(
        sqlite,
        contains(
          'Preserve original failure if SQLite already auto-rolled back',
        ),
      );
      expect(sqlite, isNot(contains('durable_rewrite')));
      expect(sqlite, isNot(contains('BEGIN IMMEDIATE')));
    });

    test('an injected connection must back the opened file', () {
      final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();

      expect(sqlite, contains('PRAGMA database_list;'));
      expect(sqlite, contains('storage.database_path_mismatch'));
    });

    test('SQLite accepts a caller-owned connection and exposes the one it '
        'uses (#782)', () {
      final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();

      // The host opens ONE Database for its rows store and its durable runtime;
      // the storage accepts it instead of opening a second handle over the
      // same file, and a write on either side can then never answer
      // SQLITE_BUSY to the other.
      expect(sqlite, contains('Database? database'));
      expect(sqlite, contains('Database get database'));
      expect(sqlite, contains('return _db;'));
      expect(sqlite, contains('db = database ?? sqlite3.open(file.path);'));
      expect(sqlite, contains('storage._ownsDatabase = ownsDatabase;'));
      // The busy timeout is set on the connection whichever way it arrived.
      final busyTimeout = sqlite.indexOf('PRAGMA busy_timeout = 5000;');
      final injected = sqlite.indexOf('db = database ?? sqlite3.open');
      expect(injected, isNonNegative);
      expect(busyTimeout, greaterThan(injected));
      // Ownership is explicit: only a connection this storage opened is
      // closed by it, on the failure path and on close().
      expect(sqlite, contains('if (ownsDatabase) {'));
      expect(sqlite, contains('if (_ownsDatabase) {'));
    });

    test('a mutation updates RAM only after its durable record is written', () {
      final jsonl = const DurableStorageFactory().emitJsonlDurableStorage();

      final append = jsonl.indexOf(
        "await _append('task', 'upsert', record.taskId, record.toWire());",
      );
      final ram = jsonl.indexOf('_tasks[record.taskId] = record;');
      expect(append, isNonNegative);
      expect(ram, greaterThan(append));
      // The same ordering for the idempotency commit.
      final idemAppend = jsonl.indexOf(
        "await _append('idem', 'upsert', record.requestId, record.toWire());",
      );
      final idemRam = jsonl.indexOf('_idempotency[record.requestId] = record;');
      expect(idemAppend, isNonNegative);
      expect(idemRam, greaterThan(idemAppend));
    });
  });
  group('#825 a closed wrapper refuses writes', () {
    // The invariant is "the guard is the first thing each write path does",
    // not "the guard appears exactly twice in the text": a future third
    // guarded entry point is strictly safer, and indexOf cannot prove the
    // guard precedes the first side effect. Assert on the parsed AST.
    void expectGuardFirst(String source, List<String> writePaths) {
      final unit = parseString(content: source).unit;
      final storage = unit.declarations.whereType<ClassDeclaration>().single;
      for (final name in writePaths) {
        final method = storage.body.members
            .whereType<MethodDeclaration>()
            .singleWhere((member) => member.name.lexeme == name);
        final body = method.body;
        expect(
          body,
          isA<BlockFunctionBody>(),
          reason: '$name has a block body',
        );
        final first = (body as BlockFunctionBody).block.statements.first;
        expect(
          first,
          isA<ExpressionStatement>(),
          reason: '$name must start with the guard statement',
        );
        final expression = (first as ExpressionStatement).expression;
        expect(
          expression,
          isA<MethodInvocation>(),
          reason: '$name must start with a call',
        );
        final invocation = expression as MethodInvocation;
        expect(
          invocation.methodName.name,
          '_requireOpen',
          reason: '$name must guard on close before any side effect',
        );
        expect(invocation.argumentList.arguments, isEmpty);
      }
    }

    test('both backends refuse a write after close before any side effect (#825)', () {
      const factory = DurableStorageFactory();
      final jsonlSource = factory.emitJsonlDurableStorage();
      final sqliteSource = factory.emitSqliteDurableStorage();

      // JSONL: the explicit _requireOpen close-guard is the first statement
      // of both write paths, before any side effect.
      expect(jsonlSource, contains('void _requireOpen()'));
      expect(jsonlSource, contains('storage.closed'));
      expectGuardFirst(jsonlSource, [
        '_append',
        '_rewrite',
      ]); // jsonl _append/_rewrite lead with _requireOpen

      // SQLite (#2119): no _requireOpen — the close-guard is serialized's
      // closed refusal, and the public write methods enter through it, so a
      // write after close is refused before it reaches _append/_deleteRowsById.
      expect(sqliteSource, isNot(contains('_requireOpen')));
      expect(sqliteSource, contains('if (closed)'));
      expect(sqliteSource, contains('storage.closed'));
      // The public mutation methods route through serialized (the guard is
      // the first thing each public write does), and serialized refuses
      // closed before running its action.
      expect(sqliteSource, contains('serialized(() async'));
      final serialized = sqliteSource.indexOf('Future<T> serialized');
      expect(sqliteSource.indexOf('if (closed)', serialized), isNonNegative);
      // The sqlite write paths themselves carry no close-guard call; the
      // _serialized wrapper supplies it (zuraffa_codegen#2119).
      final sqliteAppend = sqliteSource.indexOf('Future<void> _append(');
      final sqliteDelete = sqliteSource.indexOf('void _deleteRowsById(');
      expect(sqliteSource.indexOf('_requireOpen', sqliteAppend), equals(-1));
      expect(sqliteSource.indexOf('_requireOpen', sqliteDelete), equals(-1));
    });

    test('sqlite compaction deletes only the compacted rows via '
        '_deleteRowsById and never the six-table _rewrite (#2283)', () {
      const factory = DurableStorageFactory();
      String method(String source, String name) {
        final unit = parseString(content: source).unit;
        final storage = unit.declarations.whereType<ClassDeclaration>().single;
        return storage.body.members
            .whereType<MethodDeclaration>()
            .singleWhere((m) => m.name.lexeme == name)
            .toSource();
      }

      final sqlite = factory.emitSqliteDurableStorage();
      final wal = method(sqlite, 'compactThrough');
      final outbox = method(sqlite, 'compactDelivered');

      // compactThrough touches only durable_journal, by id, never the
      // six-table rewrite and never the four unaffected tables.
      expect(wal, contains("_deleteRowsById('durable_journal', doomed)"));
      expect(wal, isNot(contains('await _rewrite()')));
      for (final table in [
        'durable_tasks',
        'durable_checkpoints',
        'durable_idempotency',
        'durable_cursor',
      ]) {
        expect(wal, isNot(contains('DELETE FROM $table')));
      }

      // compactDelivered touches only durable_outbox, by id.
      expect(
        outbox,
        contains("_deleteRowsById('durable_outbox', deliveredIds)"),
      );
      expect(outbox, isNot(contains('await _rewrite()')));
      for (final table in [
        'durable_tasks',
        'durable_checkpoints',
        'durable_idempotency',
        'durable_cursor',
        'durable_journal',
      ]) {
        expect(outbox, isNot(contains('DELETE FROM $table')));
      }

      // The helper is emitted once, fail-safe, in a savepoint, and is the
      // sqlite-only compaction primitive. Asserted on the raw emitted source:
      // an AST round-trip would re-print the body on one line and drop the
      // comment.
      expect(
        sqlite,
        contains('void _deleteRowsById(String table, Iterable<String> ids)'),
      );
      expect(sqlite, contains('SAVEPOINT durable_compact'));
      expect(sqlite, contains('ROLLBACK TO durable_compact'));
      // No prepared statement: Statement.dispose() is deprecated in current
      // sqlite3 and would fail the emitted --fatal-infos gate.
      expect(sqlite, isNot(contains('stmt.dispose()')));
      expect(sqlite, isNot(contains('_db.prepare(')));
      expect(
        sqlite,
        contains(
          'Preserve original failure if SQLite already auto-rolled back',
        ),
      );

      // The regenerated split parts carry the same targeted deletes.
      final files = factory.emitSqliteDurableStorageFiles();
      final splitWal =
          files['sqlite_durable_storage/wal_and_idempotency.dart']!;
      final splitOutbox = files['sqlite_durable_storage/sync_outbox.dart']!;
      expect(splitWal, contains("_deleteRowsById('durable_journal'"));
      expect(splitWal, isNot(contains('await _rewrite()')));
      expect(splitOutbox, contains("_deleteRowsById('durable_outbox'"));
      expect(splitOutbox, isNot(contains('await _rewrite()')));

      // JSONL is out of scope and unchanged: it still rewrites the file.
      final jsonlWal = factory.emitJsonlDurableStorage();
      expect(method(jsonlWal, 'compactThrough'), contains('await _rewrite()'));
      expect(jsonlWal, isNot(contains('_deleteRowsById')));
    });

    test('an in-flight JSONL mutation drains before close() releases the '
        'lock', () {
      final jsonl = const DurableStorageFactory().emitJsonlDurableStorage();
      final unit = parseString(content: jsonl).unit;
      final storage = unit.declarations.whereType<ClassDeclaration>().single;

      // Every JSONL write path counts itself in after the guard and out in a
      // finally after its awaits, so close() can wait for it.
      for (final name in <String>['_append', '_rewrite']) {
        final method = storage.body.members
            .whereType<MethodDeclaration>()
            .singleWhere((member) => member.name.lexeme == name);
        final methodSource = method.toSource();
        final begin = methodSource.indexOf('_inFlight++');
        final end = methodSource.indexOf('_leaveInFlight();');
        expect(begin, isNonNegative, reason: '$name must count itself in');
        expect(end, greaterThan(begin), reason: '$name must count itself out');
        expect(
          begin,
          lessThan(methodSource.indexOf('await ')),
          reason: '$name must count in before its first await',
        );
        expect(
          end,
          greaterThan(methodSource.lastIndexOf('await ')),
          reason: '$name must count out after its last await',
        );
      }

      // close() drains through a Completer the last decrement completes, not
      // a zero-duration delay that spins the event loop.
      final close = jsonl.indexOf('Future<void> close(');
      final drain = jsonl.indexOf('await _drained!.future;', close);
      final unlock = jsonl.indexOf('_lockHandle.unlock()', close);
      expect(drain, greaterThan(close));
      expect(unlock, greaterThan(drain));
      expect(jsonl, isNot(contains('while (_inFlight > 0)')));
      expect(
        jsonl,
        isNot(contains('await Future<void>.delayed(Duration.zero);')),
      );
      expect(jsonl, contains('Completer<void>? _drained;'));
      expect(jsonl, contains('_drained ??= Completer<void>();'));
      final leave = jsonl.indexOf('void _leaveInFlight()');
      expect(leave, isNonNegative);
      expect(
        jsonl.substring(leave),
        contains(
          'if (drained != null && !drained.isCompleted) {\n'
          '      drained.complete();\n'
          '    }',
        ),
      );

      // The SQLite engine has no awaits between guard and commit, so it
      // carries no drain.
      final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();
      expect(sqlite, isNot(contains('_inFlight')));
    });
  });

  // ---------------------------------------------------------------------------
  // Issue #1871: the jsonl emission as a root + <=600-LOC part files.
  // ---------------------------------------------------------------------------
  group('jsonl split emission (#1871)', () {
    late Map<String, String> split;
    late Directory tempRoot;

    setUpAll(() async {
      split = const DurableStorageFactory().emitJsonlDurableStorageFiles();
      tempRoot = await Directory.systemTemp.createTemp(
        'zuraffa_jsonl_split_gate_',
      );
    });

    tearDownAll(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('emits a root + 3 part files + durable_shared.dart, each <=600 LOC, '
        'with the split structure (root parts/base/facade, parts mixins on '
        'the base, no statics in a part, correct part-of)', () {
      expect(
        split.keys,
        orderedEquals(<String>[
          'durable_shared.dart',
          'jsonl_durable_storage.dart',
          'jsonl_durable_storage/task_records.dart',
          'jsonl_durable_storage/wal_and_idempotency.dart',
          'jsonl_durable_storage/sync_outbox.dart',
        ]),
      );
      for (final entry in split.entries) {
        // The hard gate: every emitted jsonl file <=600 LOC (#1871).
        expect(
          entry.value.split('\n').length,
          lessThanOrEqualTo(600),
          reason: '${entry.key} exceeds 600 LOC',
        );
      }
      final root = split['jsonl_durable_storage.dart']!;
      expect(root, contains("part 'jsonl_durable_storage/task_records.dart';"));
      expect(
        root,
        contains("part 'jsonl_durable_storage/wal_and_idempotency.dart';"),
      );
      expect(root, contains("part 'jsonl_durable_storage/sync_outbox.dart';"));
      expect(root, contains('class _JsonlDurableStorageBase'));
      expect(root, contains('class JsonlDurableStorage'));
      expect(
        root,
        contains(
          'with _JsonlHelpers, _JsonlJournalWalPart, _JsonlTaskPart, '
          '_JsonlOutboxPart',
        ),
      );
      expect(root, contains('static Future<JsonlDurableStorage> open'));
      expect(root, contains('Future<void> close'));
      // The root is a thin facade: it CALLS the engine primitives (open
      // drives the replay) but does not DEFINE them — those live in the mixins.
      expect(root, contains('await storage._replay();'));
      // The former static `_cursorRecordId` is an instance final on the base,
      // not a static const.
      expect(root, contains("final String _cursorRecordId = 'pull';"));
      expect(root, isNot(contains('static const String _cursorRecordId')));
      // The jsonl-only fields hoisted onto the base.
      expect(root, contains('late final File _file;'));
      expect(root, contains('int _inFlight = 0;'));

      for (final path in <String>[
        'jsonl_durable_storage/task_records.dart',
        'jsonl_durable_storage/wal_and_idempotency.dart',
        'jsonl_durable_storage/sync_outbox.dart',
      ]) {
        final part = split[path]!;
        expect(
          part,
          contains("part of '../jsonl_durable_storage.dart'"),
          reason: path,
        );
        expect(part, contains('mixin _'), reason: path);
        // A part never holds `static` (the arbiter statics became top-level
        // functions in sync_outbox, which are not `static`).
        expect(part, isNot(contains('static ')), reason: path);
      }
      // Mixin chaining: `_JsonlHelpers` anchors on the state base; the task
      // mixin chains onto the WAL part, the WAL part chains onto `_JsonlHelpers`,
      // and the outbox part chains onto the WAL part.
      expect(
        split['jsonl_durable_storage/task_records.dart'],
        contains('mixin _JsonlHelpers on _JsonlDurableStorageBase'),
      );
      expect(
        split['jsonl_durable_storage/task_records.dart'],
        contains('mixin _JsonlTaskPart on _JsonlJournalWalPart'),
      );
      expect(
        split['jsonl_durable_storage/wal_and_idempotency.dart'],
        contains('mixin _JsonlJournalWalPart on _JsonlHelpers'),
      );
      expect(
        split['jsonl_durable_storage/sync_outbox.dart'],
        contains('mixin _JsonlOutboxPart on _JsonlJournalWalPart'),
      );
      // Bucket placement: the WAL path lives in the journal part, the task
      // CRUD/claims in the task part, the outbox + cursor in the outbox part.
      expect(
        split['jsonl_durable_storage/wal_and_idempotency.dart'],
        contains('Future<void> _replay()'),
      );
      expect(
        split['jsonl_durable_storage/wal_and_idempotency.dart'],
        contains('Future<void> _append('),
      );
      expect(
        split['jsonl_durable_storage/task_records.dart'],
        contains('Future<bool> tryAcquire('),
      );
      expect(
        split['jsonl_durable_storage/task_records.dart'],
        contains('void _leaveInFlight()'),
      );
      expect(
        split['jsonl_durable_storage/sync_outbox.dart'],
        contains('Future<String?> loadCursor()'),
      );
      // The arbiter/envelope statics are top-level functions in sync_outbox,
      // not static methods and not in a part.
      expect(
        split['jsonl_durable_storage/sync_outbox.dart'],
        contains('Future<ServerSocket> _acquireOwner('),
      );
      expect(
        split['jsonl_durable_storage/sync_outbox.dart'],
        contains('String _encodeEnvelope('),
      );
      expect(
        split['jsonl_durable_storage/sync_outbox.dart'],
        isNot(contains('static Future<ServerSocket> _acquireOwner')),
      );
    });

    test('the split root exposes the same public API as the single-file '
        'emission (zero public API / import-path change)', () {
      final single = const DurableStorageFactory().emitJsonlDurableStorage();
      final splitApi = _splitPublicMemberNames(
        split,
        baseClassName: '_JsonlDurableStorageBase',
      );
      final singleApi = _classPublicMemberNames(single, 'JsonlDurableStorage');
      expect(
        splitApi.toList()..sort(),
        equals(singleApi.toList()..sort()),
        reason:
            'the split changed the public API of JsonlDurableStorage\n'
            'only-in-split: ${splitApi.difference(singleApi)}\n'
            'only-in-single: ${singleApi.difference(splitApi)}',
      );
      // No import-path change beyond the one new shared import: the split root
      // imports the same URIs as the single file plus durable_shared.dart
      // (the shared projection core, #2282), in the same relative order.
      const sharedImport = 'durable_shared.dart';
      final splitImports = _importUris(split['jsonl_durable_storage.dart']!);
      expect(splitImports, contains(sharedImport));
      expect(
        splitImports.where((uri) => uri != sharedImport).toList(),
        orderedEquals(_importUris(single)),
      );
    });

    test(
      'the split materializes, analyzes --fatal-infos clean, and passes the '
      'runtime conformance + crash-recovery suite',
      timeout: const Timeout(Duration(minutes: 5)),
      () async {
        await _materializeJsonlSplitSandbox(tempRoot);
        // Static: the split root + parts analyze clean under --fatal-infos.
        final analyzeResult = await Process.run(Platform.resolvedExecutable, [
          'analyze',
          '--fatal-infos',
          'lib/',
        ], workingDirectory: tempRoot.path);
        expect(
          analyzeResult.exitCode,
          0,
          reason:
              'split analyze --fatal-infos failed:\n'
              'STDOUT:\n${analyzeResult.stdout}\n'
              'STDERR:\n${analyzeResult.stderr}',
        );
        // Dynamic: the same conformance harness against the split root.
        final runnerTestFile = File(
          p.join(tempRoot.path, 'test', 'emitted_split_runtime_gate_test.dart'),
        );
        await runnerTestFile.create(recursive: true);
        await runnerTestFile.writeAsString(
          _buildJsonlSplitRuntimeHarnessSource(),
        );
        final testResult = await Process.run(
          Platform.resolvedExecutable,
          <String>[
            'test',
            '--reporter=expanded',
            'test/emitted_split_runtime_gate_test.dart',
          ],
          workingDirectory: tempRoot.path,
        );
        expect(
          testResult.exitCode,
          0,
          reason:
              'split runtime conformance failed:\n'
              'STDOUT:\n${testResult.stdout}\n'
              'STDERR:\n${testResult.stderr}',
        );
      },
    );
  });
  group('sqlite split emission (#1864/#1868)', () {
    late Map<String, String> split;
    late Directory tempRoot;

    setUpAll(() async {
      split = const DurableStorageFactory().emitSqliteDurableStorageFiles();
      tempRoot = await Directory.systemTemp.createTemp(
        'zuraffa_durable_split_gate_',
      );
    });

    tearDownAll(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('emits a root + 3 part files + durable_shared.dart, each <=600 LOC, '
        'with the split structure (root parts/base/facade, parts mixins on '
        'the base, no statics in a part, correct part-of)', () {
      expect(
        split.keys,
        orderedEquals(<String>[
          'durable_shared.dart',
          'sqlite_durable_storage.dart',
          'sqlite_durable_storage/task_records.dart',
          'sqlite_durable_storage/wal_and_idempotency.dart',
          'sqlite_durable_storage/sync_outbox.dart',
        ]),
      );
      for (final entry in split.entries) {
        // The hard gate: every emitted sqlite file <=600 LOC (#1864).
        expect(
          entry.value.split('\n').length,
          lessThanOrEqualTo(600),
          reason: '${entry.key} exceeds 600 LOC',
        );
      }
      final root = split['sqlite_durable_storage.dart']!;
      expect(
        root,
        contains("part 'sqlite_durable_storage/task_records.dart';"),
      );
      expect(
        root,
        contains("part 'sqlite_durable_storage/wal_and_idempotency.dart';"),
      );
      expect(root, contains("part 'sqlite_durable_storage/sync_outbox.dart';"));
      expect(root, contains('class _SqliteDurableStorageBase'));
      expect(root, contains('class SqliteDurableStorage'));
      expect(
        root,
        contains('with _Helpers, _JournalWalPart, _TaskPart, _OutboxPart'),
      );
      expect(root, contains('static Future<SqliteDurableStorage> open'));
      expect(root, contains('Future<void> close'));
      expect(root, contains('Database get database'));
      // The root is a thin facade: it CALLS the engine primitives (open
      // drives migration) but does not DEFINE them — those live in the
      // `_Helpers` mixin (task_records.dart).
      expect(root, contains('storage._migrate();'));
      expect(
        split['sqlite_durable_storage/task_records.dart'],
        contains('void _migrate() {'),
      );
      expect(
        split['sqlite_durable_storage/task_records.dart'],
        contains('serialized('),
      );
      // The shared projection primitive is DEFINED in durable_shared.dart,
      // not per-backend (zuraffa_codegen#2282).
      expect(split['durable_shared.dart'], contains('Future<T> serialized<T>'));

      for (final path in <String>[
        'sqlite_durable_storage/task_records.dart',
        'sqlite_durable_storage/wal_and_idempotency.dart',
        'sqlite_durable_storage/sync_outbox.dart',
      ]) {
        final part = split[path]!;
        expect(
          part,
          contains("part of '../sqlite_durable_storage.dart'"),
          reason: path,
        );
        expect(part, contains('mixin _'), reason: path);
        // A part never holds `static` (the arbiter statics became top-level
        // functions in sync_outbox, which are not `static`).
        expect(part, isNot(contains('static ')), reason: path);
      }
      // Mixin chaining: `_Helpers` anchors on the state base; the task/outbox
      // mixins chain onto the WAL part so they reach the append path, and the
      // WAL part chains onto `_Helpers` (the primitives it calls).
      expect(
        split['sqlite_durable_storage/task_records.dart'],
        contains('mixin _Helpers on _SqliteDurableStorageBase'),
      );
      expect(
        split['sqlite_durable_storage/task_records.dart'],
        contains('mixin _TaskPart on _JournalWalPart'),
      );
      expect(
        split['sqlite_durable_storage/wal_and_idempotency.dart'],
        contains('mixin _JournalWalPart on _Helpers'),
      );
      expect(
        split['sqlite_durable_storage/sync_outbox.dart'],
        contains('mixin _OutboxPart on _JournalWalPart'),
      );
      // The arbiter statics are top-level functions (not static methods) in
      // sync_outbox.dart. #2097: the SQLite arbiter claims the fence with a
      // SQLite exclusive lock, so the top-level `_acquireOwner` returns a
      // `Database` owner (no socket, no probe, no token file).
      expect(
        split['sqlite_durable_storage/sync_outbox.dart'],
        contains('Future<Database> _acquireOwner('),
      );
      // The constants are instance finals on the base (in the root), not
      // top-level consts and not statics. #2712 bumps the emitted schema to 2
      // (adds the terminalSeq column; the runtime migrates 1 -> 2 on open), so
      // the root pins 2 -- the value, not just the placement.
      expect(root, contains('final int _schemaVersion = 2;'));
      expect(root, isNot(contains('static const int _schemaVersion')));
    });

    test('the split root exposes the same public API as the single-file '
        'emission (zero public API / import-path change)', () {
      final single = const DurableStorageFactory().emitSqliteDurableStorage();
      final splitApi = _splitPublicMemberNames(
        split,
        root: 'sqlite_durable_storage.dart',
        className: 'SqliteDurableStorage',
        mixinDir: 'sqlite_durable_storage/',
        baseClassName: '_SqliteDurableStorageBase',
      );
      final singleApi = _classPublicMemberNames(single, 'SqliteDurableStorage');
      expect(
        splitApi.toList()..sort(),
        equals(singleApi.toList()..sort()),
        reason:
            'the split changed the public API of SqliteDurableStorage\n'
            'only-in-split: ${splitApi.difference(singleApi)}\n'
            'only-in-single: ${singleApi.difference(splitApi)}',
      );
      // No import-path change beyond the one new shared import: the split root
      // imports the same URIs as the single file plus durable_shared.dart
      // (the shared projection core, #2282), in the same relative order.
      const sharedImport = 'durable_shared.dart';
      final singleImports = _importUris(single);
      final splitImports = _importUris(split['sqlite_durable_storage.dart']!);
      expect(splitImports, contains(sharedImport));
      expect(
        splitImports.where((uri) => uri != sharedImport).toList(),
        orderedEquals(singleImports),
      );
    });

    test(
      'the split materializes, analyzes --fatal-infos clean, and passes the '
      'runtime conformance + crash-recovery suites',
      timeout: const Timeout(Duration(minutes: 5)),
      () async {
        await _materializeSplitSandbox(tempRoot);
        // Static: the split root + parts analyze clean under --fatal-infos.
        final analyzeResult = await Process.run(Platform.resolvedExecutable, [
          'analyze',
          '--fatal-infos',
          'lib/',
        ], workingDirectory: tempRoot.path);
        expect(
          analyzeResult.exitCode,
          0,
          reason:
              'split analyze --fatal-infos failed:\n'
              'STDOUT:\n${analyzeResult.stdout}\nSTDERR:\n${analyzeResult.stderr}',
        );
        // Dynamic: the same conformance harness against the split root.
        final runnerTestFile = File(
          p.join(tempRoot.path, 'test', 'emitted_split_runtime_gate_test.dart'),
        );
        await runnerTestFile.create(recursive: true);
        await runnerTestFile.writeAsString(_buildRuntimeGateHarnessSource());
        final testResult = await Process.run(
          Platform.resolvedExecutable,
          <String>[
            'test',
            '--reporter=expanded',
            'test/emitted_split_runtime_gate_test.dart',
          ],
          workingDirectory: tempRoot.path,
        );
        expect(
          testResult.exitCode,
          0,
          reason:
              'split runtime conformance failed:\n'
              'STDOUT:\n${testResult.stdout}\nSTDERR:\n${testResult.stderr}',
        );
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Issue #2097: a SIGKILLed holder releases the SQLite owner database fence
  // with no token reclamation — the OS drops the exclusive lock when the
  // process dies, so the next open succeeds. This is the crash-release proof
  // for the new fence (the socket arbiter had a token to sweep; the database
  // fence has none).
  // ---------------------------------------------------------------------------
  group('#2097 SIGKILL child releases the SQLite owner database', () {
    test('subprocess: SIGKILLed holder -> reopen succeeds, no token cleanup', () async {
      final sandbox = await Directory.systemTemp.createTemp(
        'zfa_2097_sigkill_',
      );
      addTearDown(() async {
        if (await sandbox.exists()) await sandbox.delete(recursive: true);
      });
      await File(
        p.join(sandbox.path, 'jsonl_durable_storage.dart'),
      ).writeAsString(const DurableStorageFactory().emitJsonlDurableStorage());
      await File(
        p.join(sandbox.path, 'sqlite_durable_storage.dart'),
      ).writeAsString(const DurableStorageFactory().emitSqliteDurableStorage());
      await _materializeSandbox(sandbox);

      // The holder opens the SQLite store (claiming the database fence) and
      // drops a ready file, then holds until the parent SIGKILLs it — it never
      // closes voluntarily, so the only way the fence can go is the OS.
      await File(p.join(sandbox.path, 'holder.dart')).writeAsString('''
import 'dart:io';
import 'package:zfa_durable_storage_gate/sqlite_durable_storage.dart';

Future<void> main(List<String> args) async {
  final storage = await SqliteDurableStorage.open(File(args[0]));
  File(args[1]).writeAsString('ready');
  // Hold the fence until the parent kills us; never close voluntarily.
  await Future<void>.delayed(const Duration(minutes: 5));
}
''');
      // The reopen tries to take the same fence and reports the outcome.
      await File(p.join(sandbox.path, 'reopen.dart')).writeAsString('''
import 'dart:io';
import 'package:zfa_durable_storage_gate/sqlite_durable_storage.dart';
import 'package:zuraffa_core/runtime.dart';

Future<void> main(List<String> args) async {
  try {
    final storage = await SqliteDurableStorage.open(File(args[0]));
    await storage.close();
    stdout.writeln('REOPEN_OPENED');
  } on StorageFailure catch (e) {
    stdout.writeln('REOPEN_REFUSED:\${e.code}');
    exit(1);
  }
}
''');

      final backing = p.join(sandbox.path, 'durable.db');
      final readyFile = p.join(sandbox.path, 'holder.ready');
      final holder = await Process.start(Platform.resolvedExecutable, [
        'run',
        'holder.dart',
        backing,
        readyFile,
      ], workingDirectory: sandbox.path);
      unawaited(holder.stderr.transform(utf8.decoder).join());

      // Wait until the holder has actually acquired the fence (open returned).
      var waited = Duration.zero;
      while (!File(readyFile).existsSync()) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        waited += const Duration(milliseconds: 100);
        expect(
          waited,
          lessThan(const Duration(seconds: 30)),
          reason: 'the holder never opened the SQLite store to claim the fence',
        );
      }
      expect(
        holder.exitCode,
        isNot(0),
        reason: 'the holder must still be running',
      );

      // SIGKILL the holder: the OS must drop the SQLite exclusive lock with no
      // token reclamation, then a reopen must take the fence.
      holder.kill(ProcessSignal.sigkill);
      await holder.exitCode;
      await Future<void>.delayed(const Duration(milliseconds: 200));

      final reopen = await Process.start(Platform.resolvedExecutable, [
        'run',
        'reopen.dart',
        backing,
      ], workingDirectory: sandbox.path);
      final out = await reopen.stdout.transform(utf8.decoder).join();
      final err = await reopen.stderr.transform(utf8.decoder).join();
      final code = await reopen.exitCode.timeout(const Duration(seconds: 60));
      expect(
        code,
        0,
        reason:
            'after the holder was SIGKILLed the fence must be released by the OS '
            'and a reopen must succeed with no token reclamation. '
            'STDOUT:\n$out\nSTDERR:\n$err',
      );
      expect(out, contains('REOPEN_OPENED'));
    });
  });

  group('#1964 subprocess exit regression (undrained accepted socket)', () {
    test(
      'subprocess: open → refused concurrent open → close exits 0 (not hung) '
      'for both JSONL and SQLite',
      // Shared-host headroom: the sandbox `pub get` plus two 90s-capped
      // warmups and two 30s-budget timed probes exceed the 120s suite default
      // under `dart test -j 2` load; the inner timeouts still bound a hang.
      timeout: const Timeout(Duration(minutes: 5)),
      () async {
        // Materialize a sandbox around the EMITTED backends, so the probe runs
        // the exact code the emitter produces: the bug lives in the emitted
        // `_acquireOwner` socket handler, not in these test helpers.
        final sandbox = await Directory.systemTemp.createTemp('zfa_1964_');
        addTearDown(() async {
          if (await sandbox.exists()) await sandbox.delete(recursive: true);
        });
        await File(p.join(sandbox.path, 'jsonl_durable_storage.dart'))
            .writeAsString(
              const DurableStorageFactory().emitJsonlDurableStorage(),
            );
        await File(p.join(sandbox.path, 'sqlite_durable_storage.dart'))
            .writeAsString(
              const DurableStorageFactory().emitSqliteDurableStorage(),
            );
        await _materializeSandbox(
          sandbox,
        ); // moves lib/ in, writes pubspec, pub get

        // The probe is a plain script: open -> (refused concurrent open — the
        // leak trigger, which probes the owner's accepted socket) -> close, then
        // let the VM exit. An undrained accepted socket keeps the VM alive at
        // exit, so a process that does not exit in time is the failure signal.
        // The warmup mode skips the refused open (no leak) so the warmup cannot
        // hang even when the bug is live; it builds the sqlite3 native hook (the
        // `dart run` package context loads it, a bare `dart file.dart` or an AOT
        // exe cannot) and proves the sandbox is functional.
        Future<void> writeProbe(
          String scriptName,
          String libraryUri,
          String className,
        ) async {
          await File(p.join(sandbox.path, scriptName)).writeAsString('''
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_core/runtime.dart';
import '$libraryUri';

Future<void> main(List<String> args) async {
  final file = File(args[0]);
  final storage = await $className.open(file);
  if (Platform.environment['PROBE_WARMUP'] != '1') {
    try {
      await $className.open(file);
      stderr.writeln('FAIL: concurrent open was not refused');
      exit(2);
    } on StorageFailure catch (e) {
      if (e.code != 'storage.lock_held') {
        stderr.writeln('FAIL: unexpected refusal code');
        stderr.writeln(e.code);
        exit(3);
      }
    }
  }
  await storage.close();
  stdout.writeln('PROBE_OK');
}
''');
        }

        Future<(int, String, String)> runChild(
          List<String> args, {
          required Duration timeout,
          bool warmup = false,
        }) async {
          final process = await Process.start(
            Platform.resolvedExecutable,
            args,
            workingDirectory: sandbox.path,
            environment: warmup
                ? {...Platform.environment, 'PROBE_WARMUP': '1'}
                : null,
          );
          final outF = process.stdout.transform(utf8.decoder).join();
          final errF = process.stderr.transform(utf8.decoder).join();
          int code;
          try {
            code = await process.exitCode.timeout(timeout);
          } on TimeoutException {
            process.kill();
            code = -1;
          }
          final out = await outF.timeout(
            const Duration(seconds: 2),
            onTimeout: () => '<no stdout>',
          );
          final err = await errF.timeout(
            const Duration(seconds: 2),
            onTimeout: () => '<no stderr>',
          );
          return (code, out, err);
        }

        for (final backend in <(String, String, String)>[
          (
            'package:zfa_durable_storage_gate/jsonl_durable_storage.dart',
            'JsonlDurableStorage',
            'probe_jsonl.dart',
          ),
          (
            'package:zfa_durable_storage_gate/sqlite_durable_storage.dart',
            'SqliteDurableStorage',
            'probe_sqlite.dart',
          ),
        ]) {
          final (library, className, script) = backend;
          await writeProbe(script, library, className);
          final base = p.withoutExtension(script);
          final warmStore = p.join(sandbox.path, 'warm_$base');
          final timedStore = p.join(sandbox.path, 'timed_$base');

          // Warmup: same file, leak trigger skipped — builds the sqlite3 native
          // hook and compiles the runner WITHOUT being able to hang, so the
          // timed run starts warm. The timed run re-enables the leak trigger on
          // a fresh store and is bounded by [budget]: the emitted storage
          // cold-JITs (~6–8s) and an AOT exe is unavailable for SQLite's native
          // dependency here, so the budget is 30s — far below the indefinite
          // hang the bug causes, high enough that a correct build is not
          // false-failed by cold start or a loaded shared host (zuraffa_codegen#805).
          final (wCode, wOut, wErr) = await runChild(
            ['run', script, warmStore],
            timeout: const Duration(seconds: 90),
            warmup: true,
          );
          expect(
            wCode,
            0,
            reason:
                '$script warmup failed (infra, no leak expected):\n$wOut\n$wErr',
          );

          final budget = const Duration(seconds: 30);
          final (code, out, err) = await runChild([
            'run',
            script,
            timedStore,
          ], timeout: budget);
          expect(
            code,
            0,
            reason:
                '$className: open → refused concurrent open → close must exit 0 '
                'within ${budget.inSeconds}s without hanging; an undrained '
                'accepted probe socket keeps the VM alive. '
                'STDOUT:\n$out\nSTDERR:\n$err',
          );
        }
      },
    );
  });
}

/// Resolves [packageName]'s root directory from this package's resolved
/// `.dart_tool/package_config.json`, or `null` when it is not resolvable.
///
/// `dart test` has no `--packages` flag: a child resolves packages through its
/// own `package_config.json`, so the sandbox needs a real `pubspec.yaml` with
/// `path:` overrides pointing at the roots read here.
Directory? _resolvedPackageRoot(String packageName) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is! Map || entry['name'] != packageName) continue;
    final rootUri = entry['rootUri'];
    if (rootUri is! String) return null;
    final dir = Directory.fromUri(Uri.parse(rootUri));
    return dir.existsSync() ? dir : null;
  }
  return null;
}

/// Builds a throwaway Dart package at [tempRoot] around the emitted storage
/// sources: a `pubspec.yaml` with `path:` overrides to the `zuraffa_core` and
/// `zorphy_annotation` this package resolved (so the sandbox tests the exact
/// kernel the emitters target, PR #92), a `lib/` holding the emitted backends,
/// and a resolved `.dart_tool/package_config.json` via `dart pub get`.
///
/// Throws, never skips: the gate must hold, and a sandbox that cannot resolve
/// is a failed gate.
Future<void> _materializeSandbox(Directory tempRoot) async {
  final coreRoot = _resolvedPackageRoot('zuraffa_core');
  if (coreRoot == null) {
    throw StateError(
      'zuraffa_core package root not resolvable from package_config.json — '
      'the release gate needs the resolved zuraffa_core dependency',
    );
  }
  final annotationRoot = _resolvedPackageRoot('zorphy_annotation');
  if (annotationRoot == null) {
    throw StateError(
      'zorphy_annotation package root not resolvable from package_config.json '
      '— the release gate needs the resolved zorphy_annotation dependency',
    );
  }

  final libDir = Directory(p.join(tempRoot.path, 'lib'));
  await libDir.create(recursive: true);
  for (final name in const <String>[
    'jsonl_durable_storage.dart',
    'sqlite_durable_storage.dart',
  ]) {
    final emitted = File(p.join(tempRoot.path, name));
    await emitted.rename(p.join(libDir.path, name));
  }

  await File(p.join(tempRoot.path, 'pubspec.yaml')).writeAsString(
    'name: zfa_durable_storage_gate\n'
    'publish_to: none\n'
    'environment:\n'
    "  sdk: '>=3.9.0 <4.0.0'\n"
    'dependencies:\n'
    '  meta: any\n'
    '  sqlite3: ^3.0.0\n'
    '  test: any\n'
    '  zorphy: any\n'
    '  zorphy_annotation: any\n'
    '  zuraffa_core: any\n'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n'
    '  zorphy_annotation:\n'
    '    path: ${annotationRoot.path}\n',
  );

  final pubGet = await Process.run(
    Platform.resolvedExecutable,
    <String>['pub', 'get'],
    workingDirectory: tempRoot.path,
    environment: {
      if (Platform.environment['PUB_CACHE'] case final pubCache?
          when pubCache.isNotEmpty)
        'PUB_CACHE': pubCache,
    },
  );
  if (pubGet.exitCode != 0) {
    throw StateError('dart pub get failed in the sandbox:\n${pubGet.stderr}');
  }
}

/// Self-contained Dart test harness materialized beside the emitted
/// `jsonl_durable_storage.dart` and `sqlite_durable_storage.dart` files and
/// executed via `dart test` against the workspace `package_config.json`.
///
/// Every kernel API here is the *shipped* `zuraffa_core` shape (PR #92):
/// `runOrResume`, `ZfaIdempotencyStore(storage:, ownerId:)`,
/// `executeOnce<T>({requestId, context, encode, decode, action})`,
/// `ZfaSupervisor.dispatch(intentName, wirePayload, context)`,
/// `ZorphyBoundaryResult.getOrThrow()`, `BoundaryErr` + `FieldViolation`.
String _buildRuntimeGateHarnessSource() => r'''
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:sqlite3/sqlite3.dart' as native_sqlite;
import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zfa_durable_storage_gate/sqlite_durable_storage.dart';
import 'package:zfa_durable_storage_gate/jsonl_durable_storage.dart';

const ZfaConformanceHarness harness = ZfaConformanceHarness(
  group: group,
  test: test,
  expectEqual: expect,
  fail: fail,
  addTearDown: addTearDown,
);

final class _BackendHarness {
  final String name;
  final Future<File> Function(Directory dir) createBackingFile;
  final Future<Object> Function(File file) openStorage;
  final Future<void> Function(Object handle) closeStorage;

  const _BackendHarness({
    required this.name,
    required this.createBackingFile,
    required this.openStorage,
    required this.closeStorage,
  });
}

final class _CheckoutIntent
    implements ZfaReplayDeclaringIntent, ZorphyIntentDigestible {
  final String tenantId;
  final String orderId;
  final int amountCents;

  /// The intent's own replay decision (ZFC-D1). The supervisor reads it
  /// NOMINALLY since zuraffa_core 8.0.0-dev.41 — `replaySafeOf` is an `is`
  /// check, not a structural probe — so the fixture has to implement the
  /// interface: a bare `replaySafe` getter is no contract the kernel can read,
  /// and recovery would fence every journaled record as unsafe.
  @override
  bool get replaySafe => true;

  const _CheckoutIntent({
    required this.tenantId,
    required this.orderId,
    required this.amountCents,
  });

  // `zorphy_annotation` 3.7.0 declares the wire encoder on the archetype base
  // with the recursion policy a generic hop forwards, and gives every intent a
  // canonical digest over its own name and payload.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{
        'tenantId': tenantId,
        'orderId': orderId,
        'amountCents': amountCents,
      };

  String intentDigest() =>
      ZorphyIntentDigest.compute('CheckoutIntent', toWire());

  static ZorphyBoundaryResult<_CheckoutIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    final tenantId = raw['tenantId'];
    final orderId = raw['orderId'];
    final amountCents = raw['amountCents'];
    if (tenantId is! String || orderId is! String || amountCents is! int) {
      return BoundaryErr<_CheckoutIntent>(
        targetType: '_CheckoutIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: r'$',
            expected: '_CheckoutIntent wire map',
            actual: '$raw',
          ),
        ],
      );
    }
    return BoundaryOk<_CheckoutIntent>(
      _CheckoutIntent(
        tenantId: tenantId,
        orderId: orderId,
        amountCents: amountCents,
      ),
    );
  }

  @override
  String toString() => '_CheckoutIntent($orderId)';
}

final class _OrderEntity implements ZorphyEntityBase<String> {
  @override
  final String id;

  const _OrderEntity(this.id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _OrderPatch implements ZorphyPatch<_OrderEntity> {
  final Map<String, Object?> fields;

  const _OrderPatch(this.fields);

  @override
  ZorphyPatch<_OrderEntity> compose(ZorphyPatch<_OrderEntity> other) {
    final next = other as _OrderPatch;
    return _OrderPatch(<String, Object?>{...fields, ...next.fields});
  }

  @override
  bool get isEmpty => fields.isEmpty;

  @override
  bool get isNotEmpty => fields.isNotEmpty;

  @override
  _OrderEntity apply(_OrderEntity target) => target;

  @override
  ZorphyPatch<_OrderEntity> invert(_OrderEntity before) =>
      const _OrderPatch(<String, Object?>{});

  @override
  Set<String> conflictingPaths(ZorphyPatch<_OrderEntity> other) {
    final next = other as _OrderPatch;
    return fields.keys.toSet().intersection(next.fields.keys.toSet());
  }

  @override
  Map<String, Object?> toWire() => fields;

  // zorphy_annotation 3.5.0 added the touched-path set to `ZorphyPatch`: a
  // probe double that omits it does not compile against the resolved
  // annotation at all, which would fail this gate before the backends ran.
  @override
  Set<String> get changedPaths =>
      fields.keys.map((field) => '/$field').toSet();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! _OrderPatch || other.fields.length != fields.length) {
      return false;
    }
    for (final entry in fields.entries) {
      if (!other.fields.containsKey(entry.key) ||
          other.fields[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAllUnordered(
    fields.entries.map((e) => Object.hash(e.key, e.value)),
  );
}

final class _OrderCodec implements ZfaOutboxCodec<_OrderEntity, String> {
  const _OrderCodec();

  @override
  Map<String, Object?> encodeKey(String key) => <String, Object?>{'id': key};

  @override
  Map<String, Object?> encodePatch(ZorphyPatch<_OrderEntity> patch) =>
      patch.toWire();

  @override
  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> wire) {
    final id = wire['id'];
    if (id is! String) {
      return BoundaryErr<String>(
        targetType: 'String',
        violations: <FieldViolation>[
          FieldViolation(path: '/id', expected: 'String', actual: '$id'),
        ],
      );
    }
    return BoundaryOk<String>(id);
  }

  @override
  ZorphyBoundaryResult<ZorphyPatch<_OrderEntity>> decodePatch(
    Map<String, Object?> wire,
  ) => BoundaryOk<ZorphyPatch<_OrderEntity>>(
    _OrderPatch(Map<String, Object?>.from(wire)),
  );
}

final class _SupervisedCheckoutUseCase
    extends ZfaUseCase<_CheckoutIntent, String> {
  final List<_CheckoutIntent> executed = <_CheckoutIntent>[];
  final AppFailure? failWith;

  _SupervisedCheckoutUseCase({this.failWith});

  // The shipped kernel contract (PR #92): `execute` returns the bare value
  // and raises a typed AppFailure to signal failure; `call` owns the Result.
  @override
  Future<String> execute(_CheckoutIntent intent, ZfaContext ctx) async {
    executed.add(intent);
    if (failWith != null) throw failWith!;
    return 'receipt:${intent.orderId}';
  }
}

Future<Directory> _freshDir(String prefix) async {
  final dir = await Directory.systemTemp.createTemp(prefix);
  addTearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });
  return dir;
}

/// Opens [backingPath] in a fresh isolate of THIS same process, answering
/// `opened` or the refusal code.
///
/// Top-level so the sent closure captures only sendable strings and bools:
/// a closure written inside the test body captures the test's context, and a
/// live storage handle in that context is unsendable.
Future<String> _openInFreshIsolate(String backingPath, bool isJsonl) =>
    Isolate.run(() async {
      try {
        if (isJsonl) {
          await (await JsonlDurableStorage.open(File(backingPath))).close();
        } else {
          await (await SqliteDurableStorage.open(File(backingPath))).close();
        }
        return 'opened';
      } on StorageFailure catch (failure) {
        return 'refused:${failure.code}';
      }
    });

void main() {
  final backends = <_BackendHarness>[
    _BackendHarness(
      name: 'JsonlDurableStorage',
      createBackingFile: (dir) async => File('${dir.path}/durable.jsonl'),
      openStorage: (file) => JsonlDurableStorage.open(file),
      closeStorage: (handle) => (handle as JsonlDurableStorage).close(),
    ),
    _BackendHarness(
      name: 'SqliteDurableStorage',
      createBackingFile: (dir) async => File('${dir.path}/durable.db'),
      openStorage: (file) => SqliteDurableStorage.open(file),
      closeStorage: (handle) => (handle as SqliteDurableStorage).close(),
    ),
  ];

  for (final backend in backends) {
    group('${backend.name} shared conformance & temp-dir crash recovery', () {
      // 1. Shared zuraffa_core storage conformance suites (isolated backing
      //    store per test; the reopen cases run because closeHandle is given).
      runTaskStorageConformanceSuite<File>(
        harness: harness,
        createBackingStore: () async => backend.createBackingFile(
          await _freshDir('zfa_task_conf_${backend.name}_'),
        ),
        openHandle: (file) async {
          final handle = await backend.openStorage(file);
          addTearDown(() => backend.closeStorage(handle));
          return handle as ZfaTaskStorage;
        },
        closeHandle: (handle) => backend.closeStorage(handle),
      );

      // Issue #680's refusal case, pinned here against the EMITTED backends:
      // the kernel gained the unconditional waiting refusal in
      // 8.0.0-dev.73+ — a non-due waiting record is not acquireable even
      // when its lease has expired, because the fresh record decides, not
      // the caller's stale due read.
      test(
        'tryAcquire refuses a non-due parked waiting record (issue #680)',
        () async {
          final dir = await _freshDir('zfa_680_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final storage =
              await backend.openStorage(backingFile) as ZfaTaskStorage;
          addTearDown(() => backend.closeStorage(storage));
          await storage.upsertTask(
            ZfaTaskRecord.fromTrusted(
              attemptCount: 2,
              createdAtMillis: 1,
              updatedAtMillis: 1,
              taskId: 'AttemptTask:nonDue',
              taskName: 'AttemptTask',
              taskVersion: 1,
              status: ZfaTaskStatus.waiting,
              initialWireInput: const <String, Object?>{'id': '1'},
              ownerId: 'oldowner',
              leaseExpiresAtMillis: 0,
              nextAttemptAtMillis: 5000,
            ),
          );
          final stolen = await storage.tryAcquire(
            ZfaTaskRecord.fromTrusted(
              attemptCount: 0,
              createdAtMillis: 2,
              updatedAtMillis: 2,
              taskId: 'AttemptTask:nonDue',
              taskName: 'AttemptTask',
              taskVersion: 1,
              status: ZfaTaskStatus.running,
              initialWireInput: const <String, Object?>{'id': '1'},
              ownerId: 'new-owner',
              leaseExpiresAtMillis: 1000,
            ),
            nowMillis: 0,
          );
          expect(
            stolen,
            isFalse,
            reason: 'a non-due waiting record is not acquireable',
          );
          final untouched = (await storage.loadTask('AttemptTask:nonDue'))!;
          expect(untouched.status, ZfaTaskStatus.waiting);
          expect(untouched.ownerId, 'oldowner');
          expect(
            untouched.nextAttemptAtMillis,
            5000,
            reason: 'a refused acquisition writes nothing',
          );
        },
      );

      runIdempotencyStorageConformanceSuite<File>(
        harness: harness,
        createBackingStore: () async => backend.createBackingFile(
          await _freshDir('zfa_idem_conf_${backend.name}_'),
        ),
        openHandle: (file) async {
          final handle = await backend.openStorage(file);
          addTearDown(() => backend.closeStorage(handle));
          return handle as ZfaIdempotencyStorage;
        },
        closeHandle: (handle) => backend.closeStorage(handle),
      );

      runJournalStorageConformanceSuite<File>(
        harness: harness,
        createBackingStore: () async => backend.createBackingFile(
          await _freshDir('zfa_wal_conf_${backend.name}_'),
        ),
        openHandle: (file) async {
          final handle = await backend.openStorage(file);
          addTearDown(() => backend.closeStorage(handle));
          return handle as ZfaJournalStorage;
        },
        closeHandle: (handle) => backend.closeStorage(handle),
      );

      runOutboxStorageConformanceSuite<File>(
        harness: harness,
        createBackingStore: () async => backend.createBackingFile(
          await _freshDir('zfa_outbox_conf_${backend.name}_'),
        ),
        openHandle: (file) async {
          final handle = await backend.openStorage(file);
          addTearDown(() => backend.closeStorage(handle));
          return handle as ZfaOutboxStorage;
        },
        closeHandle: (handle) => backend.closeStorage(handle),
      );

      // 1b. The sync cursor is an ENGINE record, not a field: the worker
      //     writes it in the same step as the retire of the batch it covers, so
      //     a compaction (which rewrites the whole backing store) must carry it
      //     over. A cursor that lived only in memory would report a base the
      //     last compaction had already dropped, and the next pull would skip
      //     every delta that base hides.
      test(
        'keeps the sync cursor across a compaction and clears it durably',
        () async {
          final dir = await _freshDir('zfa_cursor_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final storage = await backend.openStorage(backingFile);
          var closed = false;
          addTearDown(() async {
            if (!closed) await backend.closeStorage(storage);
          });

          // `dynamic`: the cursor members are the kernel's (ZfaOutboxStorage
          // on a line that declares them) AND the backend's own (it emits
          // them unconditionally). Casting to the interface breaks on a
          // kernel line that predates them; the concrete backend has them
          // either way, so the durability proof still runs.
          final outbox = storage as dynamic;
          expect(await outbox.loadCursor(), isNull);

          await outbox.saveCursor('base-1');
          expect(await outbox.loadCursor(), 'base-1');

          await outbox.compactDelivered();
          expect(
            await outbox.loadCursor(),
            'base-1',
            reason: 'a compaction must carry the committed cursor over',
          );

          await outbox.clearCursor();
          expect(await outbox.loadCursor(), isNull);
          await backend.closeStorage(storage);
          closed = true;

          final reopened = await backend.openStorage(backingFile);
          addTearDown(() => backend.closeStorage(reopened));
          expect(
            await (reopened as dynamic).loadCursor(),
            isNull,
            reason: 'a cleared cursor must stay cleared across a reopen',
          );
        },
      );

      // 2. Single-owner exclusive lock enforcement across concurrent handles
      test(
        'rejects concurrent second owner on open() and allows clean reopen after close()',
        () async {
          final dir = await _freshDir('zfa_owner_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);

          final firstHandle = await backend.openStorage(backingFile);
          var closedFirst = false;
          addTearDown(() async {
            if (!closedFirst) await backend.closeStorage(firstHandle);
          });

          await expectLater(
            () => backend.openStorage(backingFile),
            throwsA(
              isA<StorageFailure>()
                  .having((e) => e.code, 'code', 'storage.lock_held')
                  .having(
                    (e) => e.message,
                    'message',
                    contains('single-owner lock is already held'),
                  ),
            ),
          );

          await backend.closeStorage(firstHandle);
          closedFirst = true;

          final secondHandle = await backend.openStorage(backingFile);
          await backend.closeStorage(secondHandle);
        },
      );

      // 2a. The single-owner guard is PROCESS-wide, not isolate-wide: the OS
      //     record lock is per-process on POSIX, so a second isolate of this
      //     same process must still be refused (its own static set would be
      //     empty and the OS lock would admit it, letting two in-memory
      //     models diverge over one file). After close() it must be admitted.
      test(
        'refuses a second owner in ANOTHER isolate of the same process, then '
        'admits it after close()',
        () async {
          final dir = await _freshDir('zfa_isolate_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final backingPath = backingFile.path;
          final isJsonl = backend.name == 'JsonlDurableStorage';

          final firstHandle = await backend.openStorage(backingFile);
          var closedFirst = false;
          addTearDown(() async {
            if (!closedFirst) await backend.closeStorage(firstHandle);
          });

          expect(
            await _openInFreshIsolate(backingPath, isJsonl),
            'refused:storage.lock_held',
            reason:
                'a second isolate in this process must be refused: the OS '
                'lock alone does not exclude it',
          );

          await backend.closeStorage(firstHandle);
          closedFirst = true;
          expect(await _openInFreshIsolate(backingPath, isJsonl), 'opened');
        },
      );

      // 2b. A retained reference to a CLOSED wrapper refuses every mutation:
      //     close() released the single-owner lock, so a late append or
      //     rewrite would land a record the NEXT owner's replay never saw (a
      //     stale cursor written through an injected connection was the
      //     reported shape, zuraffa_codegen#825).
      test(
        'a closed wrapper refuses appends and rewrites instead of writing '
        'behind the next owner',
        () async {
          final dir = await _freshDir('zfa_closed_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final storage = await backend.openStorage(backingFile);
          await backend.closeStorage(storage);

          final closed = throwsA(
            isA<AppFailure>().having(
              (failure) => failure.code,
              'code',
              'storage.closed',
            ),
          );
          // `dynamic`: the cursor members are the backend's own and the
          // rewrite is reached through compaction, exactly as the worker
          // calls them.
          final outbox = storage as dynamic;
          await expectLater(outbox.saveCursor('after-close'), closed);
          await expectLater(outbox.compactDelivered(), closed);

          // close() released the lock: the next owner opens cleanly and
          // replays nothing the closed wrapper wrote.
          final reopened = await backend.openStorage(backingFile);
          addTearDown(() => backend.closeStorage(reopened));
          expect(await (reopened as dynamic).loadCursor(), isNull);
        },
      );

      // 2c. The stale-lock half of single ownership: a lock left behind by a
      //     CRASHED holder must be reclaimed, and leftover bytes in the lock
      //     file must mean nothing. This is what makes crash recovery
      //     possible at all — a store whose dead owner blocks every reopen
      //     could never resume.
      // JSONL-only: stale-pid reclaim is the socket arbiter's token
      // mechanism; SQLite reclaims via the OS releasing its database lock
      // (#2097 test d).
      if (backend.name == 'JsonlDurableStorage') test(
        'reclaims a lock file left by a crashed holder and ignores its stale '
        'pid content',
        () async {
          final dir = await _freshDir('zfa_stale_lock_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);

          // A pid that is guaranteed dead: spawn a child that exits at once
          // and wait for it, so its pid is a real, already-reaped process.
          final exited = await Process.run(Platform.resolvedExecutable, <
            String
          >['--version']);
          expect(exited.exitCode, 0);
          // The lock a crashed process would have left: never deleted.
          final lockFile = File('${backingFile.path}.lock');
          await lockFile.writeAsString('${exited.pid}');
          expect(await lockFile.exists(), isTrue);

          final reclaimed = await backend.openStorage(backingFile);
          // The leftover bytes are inert: the handle is held, so a second
          // owner is still refused by the real arbiter, not by the stale pid.
          await expectLater(
            () => backend.openStorage(backingFile),
            throwsA(
              isA<StorageFailure>().having(
                (e) => e.code,
                'code',
                'storage.lock_held',
              ),
            ),
          );
          await backend.closeStorage(reclaimed);
        },
      );

      // 2b2. The process-wide arbiter's token is named for the port of the
      //      socket its owner bound, so a token whose port no longer answers
      //      belongs to a crashed holder: the next open reclaims it instead
      //      of refusing the store forever.
      // JSONL-only: token reclamation is the socket arbiter's mechanism;
      // SQLite holds the fence in a database and needs no token file.
      if (backend.name == 'JsonlDurableStorage') test(
        'reclaims a stale owner token whose port no longer answers',
        () async {
          final dir = await _freshDir('zfa_stale_owner_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final lockFile = File('${backingFile.path}.lock');
          final dead = await ServerSocket.bind(
            InternetAddress.loopbackIPv4,
            0,
          );
          final deadPort = dead.port;
          await dead.close();
          final staleToken = File('${lockFile.absolute.path}.owner.$deadPort');
          await staleToken.create();

          final handle = await backend.openStorage(backingFile);
          expect(
            await staleToken.exists(),
            isFalse,
            reason: 'a dead holder\'s token is reclaimed on open',
          );
          await backend.closeStorage(handle);
        },
      );

      // 2b3. The arbiter's identity is the FILE, not the spelling of its path:
      //      'x' and './x' are one store, so a second isolate reaching it
      //      through another spelling must contend with the first owner.
      test(
        'refuses a second owner that spells the same path differently',
        () async {
          final dir = await _freshDir('zfa_spelling_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final isJsonl = backend.name == 'JsonlDurableStorage';
          final altPath = '${dir.path}/./${backingFile.uri.pathSegments.last}';

          // The FIRST owner holds the './'-spelled path: its token is minted
          // from an un-normalized prefix, which is exactly the spelling a
          // second isolate reaching the store plainly must still recognize.
          final firstHandle = await backend.openStorage(File(altPath));
          var closedFirst = false;
          addTearDown(() async {
            if (!closedFirst) await backend.closeStorage(firstHandle);
          });

          expect(
            await _openInFreshIsolate(backingFile.path, isJsonl),
            'refused:storage.lock_held',
            reason:
                'the token prefix is keyed by the normalized lock path: the '
                'same store spelled with a ./ segment is the same owner',
          );

          await backend.closeStorage(firstHandle);
          closedFirst = true;
          expect(await _openInFreshIsolate(backingFile.path, isJsonl), 'opened');
        },
      );

      // 2b4. A token is stale when its port answers as a NON-claimant: after a
      //      crash any unrelated listener can reuse the port, and a bare
      //      connect would read it as the oldest live claim and refuse every
      //      later open forever. The probe proves identity, not a listener.
      // JSONL-only: the stranger-port token reclaim is the socket arbiter's
      // probe-identity mechanism; SQLite has no token file to reclaim.
      if (backend.name == 'JsonlDurableStorage') test(
        'reclaims a stale owner token whose port was reused by a stranger',
        () async {
          final dir = await _freshDir('zfa_port_reuse_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final lockFile = File('${backingFile.path}.lock');
          final stranger = await ServerSocket.bind(
            InternetAddress.loopbackIPv4,
            0,
          );
          addTearDown(() => stranger.close());
          // Answers nothing, like most servers on a bare connect.
          stranger.listen((client) => client.destroy());
          final staleToken = File(
            '${lockFile.absolute.path}.owner.${stranger.port}',
          );
          await staleToken.create();

          final handle = await backend.openStorage(backingFile);
          expect(
            await staleToken.exists(),
            isFalse,
            reason:
                'a listening port that does not answer with the lock path is '
                'not a claimant: its token must be reclaimed, not trusted',
          );
          await backend.closeStorage(handle);
        },
      );

      // 2d. A torn tail must leave the FILE, not only memory. `_append` only
      //     ever appends, so a partial last line that stays on disk stops being
      //     last the moment the next record lands after it — and every later
      //     open reads it as `storage.corrupt_record` forever. One crash
      //     mid-write plus one write would brick the store. JSONL is the
      //     journal file itself, so this is the strict-replay backend.
      if (backend.name == 'JsonlDurableStorage') {
        test(
          'discards a torn tail from the file, so the next record is not '
          'appended into it',
          () async {
            final dir = await _freshDir('zfa_torn_tail_${backend.name}_');
            final backingFile = await backend.createBackingFile(dir);

            final first = await backend.openStorage(backingFile);
            await (first as ZfaJournalStorage).append(
              ZfaWalRecord(
                sequence: 1,
                intentName: 'CheckoutOrder',
                intentDigest: 'digest-1',
                status: ZfaWalStatus.committed,
              ),
            );
            await backend.closeStorage(first);

            // A crash mid-write leaves a PARTIAL last line and no trailing
            // newline. A prefix of the committed record is exactly that: not
            // JSON, and not a whole record.
            final committed = await backingFile.readAsString();
            await backingFile.writeAsString(
              committed.substring(0, committed.length ~/ 2),
              mode: FileMode.writeOnlyAppend,
            );

            // The reopen replays the committed prefix and REMOVES the tear.
            final second = await backend.openStorage(backingFile);
            await (second as ZfaJournalStorage).append(
              ZfaWalRecord(
                sequence: 2,
                intentName: 'CheckoutOrder',
                intentDigest: 'digest-2',
                status: ZfaWalStatus.committed,
              ),
            );
            await backend.closeStorage(second);

            // Third open: the tear is no longer last. Without the truncation
            // this throws `storage.corrupt_record` on every open from here on.
            final third = await backend.openStorage(backingFile);
            final records = await (third as ZfaJournalStorage).readAll();
            await backend.closeStorage(third);

            expect(
              records.map((r) => r.sequence).toList(),
              <int>[1, 2],
              reason:
                  'both committed records must survive; the torn tail must '
                  'not poison the journal',
            );
          },
        );
      }

      // 2e. Compaction evicts a task AND every checkpoint row keyed to it.
      //     The checkpoint rows of an evicted task must not survive in the
      //     store: replay would resurrect them on every reopen and the table
      //     would grow without bound.
      test(
        'compaction evicts the task\'s checkpoint rows from the store, so a '
        'reopen cannot resurrect them',
        () async {
          final dir = await _freshDir('zfa_evict_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          const taskId = 'task-evict-1';
          const owner = 'owner-1';

          final first = await backend.openStorage(backingFile);
          final tasks = first as ZfaTaskStorage;
          // Checkpoint while the task is owned and non-terminal: a completed
          // task rejects saveCheckpoint (the shared contract), so the
          // completion lands after the checkpoint.
          await tasks.upsertTask(
            const ZfaTaskRecord(
              taskId: taskId,
              taskName: 'CheckoutOrder',
              taskVersion: 1,
              status: ZfaTaskStatus.running,
              initialWireInput: <String, Object?>{},
              ownerId: owner,
              leaseExpiresAtMillis: 0,
            ),
          );
          expect(
            await tasks.saveCheckpoint(
              const ZfaTaskCheckpoint(
                taskId: taskId,
                taskName: 'CheckoutOrder',
                taskVersion: 1,
                phaseName: 'reserve_inventory',
                phaseIndex: 0,
                status: ZfaCheckpointStatus.committed,
                wireInput: <String, Object?>{},
              ),
              ownerId: owner,
            ),
            isTrue,
          );
          expect(
            await tasks.updateTaskStatus(
              taskId,
              ZfaTaskStatus.completed,
              ownerId: owner,
            ),
            isTrue,
          );
          await tasks.compactCompletedBefore(0);
          expect(
            await tasks.loadCheckpoints(taskId),
            isEmpty,
            reason: 'compaction drops them in memory',
          );
          await backend.closeStorage(first);

          final second = await backend.openStorage(backingFile);
          expect(
            await (second as ZfaTaskStorage).loadCheckpoints(taskId),
            isEmpty,
            reason:
                'an evicted task is gone: its checkpoint rows must not '
                'resurrect from the store on reopen',
          );
          await backend.closeStorage(second);
        },
      );

      // 2e2. The eviction match is the exact task id, not a `$taskId|` key
      //     prefix: a task id legitimately embeds `|` (the canonical JSON
      //     embeds it), so evicting 'a' must not wipe the checkpoints of
      //     'a|b'. The checkpoint key is `$taskId|$phaseIndex`, so a prefix
      //     match on the key collides: 'a|b|0' starts with 'a|'.
      test(
        "compactCompletedBefore evicts only the exact task id, leaving a "
        "'-prefixed sibling task's checkpoints intact in memory and after a "
        'reopen',
        () async {
          final dir = await _freshDir('zfa_evict_prefix_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final first = await backend.openStorage(backingFile);
          final tasks = first as ZfaTaskStorage;
          const owner = 'owner-1';

          Future<void> completeWithCheckpoints(String taskId) async {
            // Checkpoint while the task is owned and non-terminal; a completed
            // task rejects saveCheckpoint (the shared contract). The completion
            // lands after the checkpoints so the task is terminal when compacted.
            await tasks.upsertTask(
              ZfaTaskRecord(
                taskId: taskId,
                taskName: 'CheckoutOrder',
                taskVersion: 1,
                status: ZfaTaskStatus.running,
                initialWireInput: <String, Object?>{},
                ownerId: owner,
                leaseExpiresAtMillis: 0,
              ),
            );
            for (final phaseIndex in <int>[0, 1]) {
              expect(
                await tasks.saveCheckpoint(
                  ZfaTaskCheckpoint(
                    taskId: taskId,
                    taskName: 'CheckoutOrder',
                    taskVersion: 1,
                    phaseName: 'phase_$phaseIndex',
                    phaseIndex: phaseIndex,
                    status: ZfaCheckpointStatus.committed,
                    wireInput: <String, Object?>{},
                  ),
                  ownerId: owner,
                ),
                isTrue,
              );
            }
            expect(
              await tasks.updateTaskStatus(
                taskId,
                ZfaTaskStatus.completed,
                ownerId: owner,
              ),
              isTrue,
            );
          }

          // 'a' is the compacted-away task; 'a|b' is the sibling whose
          // checkpoints a key-prefix eviction would silently drop.
          await completeWithCheckpoints('a');
          await completeWithCheckpoints('a|b');

          await tasks.compactCompletedBefore(1);

          expect(await tasks.loadTask('a'), isNull);
          expect(await tasks.loadCheckpoints('a'), isEmpty);
          expect(await tasks.loadTask('a|b'), isNotNull);
          expect(
            (await tasks.loadCheckpoints('a|b'))
                .map((checkpoint) => checkpoint.phaseIndex)
                .toList(),
            <int>[0, 1],
            reason:
                "evicting 'a' must leave 'a|b' checkpoints intact in memory",
          );

          await backend.closeStorage(first);

          final second = await backend.openStorage(backingFile);
          expect(await (second as ZfaTaskStorage).loadTask('a'), isNull);
          expect(
            await (second as ZfaTaskStorage).loadCheckpoints('a'),
            isEmpty,
          );
          expect(await (second as ZfaTaskStorage).loadTask('a|b'), isNotNull);
          expect(
            (await (second as ZfaTaskStorage).loadCheckpoints('a|b'))
                .map((checkpoint) => checkpoint.phaseIndex)
                .toList(),
            <int>[0, 1],
            reason:
                "after a reopen, evicting 'a' must still leave 'a|b' "
                'checkpoints intact',
          );
          await backend.closeStorage(second);
        },
      );

      // 2f. A committed row that cannot decode is corruption or wire-schema
      //     drift, never a normal state: skipping it silently loses a record.
      //     Only the SQLite backend can hold such a row (the JSONL path
      //     already refuses undecodable lines).
      if (backend.name == 'SqliteDurableStorage') {
        test(
          'refuses to open when a committed row cannot be decoded, instead '
          'of silently dropping it',
          () async {
            final dir = await _freshDir('zfa_corrupt_${backend.name}_');
            final backingFile = await backend.createBackingFile(dir);

            final first = await backend.openStorage(backingFile);
            await backend.closeStorage(first);

            final db = native_sqlite.sqlite3.open(backingFile.path);
            db.execute(
              "INSERT INTO durable_journal (id, wire) "
              "VALUES ('corrupt-1', 'not-json')",
            );
            db.close();

            await expectLater(
              () => backend.openStorage(backingFile),
              throwsA(
                isA<StorageFailure>().having(
                  (e) => e.code,
                  'code',
                  'storage.corrupt_record',
                ),
              ),
            );

            // A refused open must not leak the single-owner lock: once the
            // corrupt row is gone, the SAME isolate opens again instead of
            // answering storage.lock_held forever.
            final repair = native_sqlite.sqlite3.open(backingFile.path);
            repair.execute(
              "DELETE FROM durable_journal WHERE id = 'corrupt-1'",
            );
            repair.close();
            final reopened = await backend.openStorage(backingFile);
            await backend.closeStorage(reopened);
          },
        );
      }

      // 3. Multi-phase ZfaTaskRunner crash mid-phase -> reopen -> resumeAll
      test(
        'recovers mid-phase crashed task from persisted checkpoint on reopen',
        () async {
          final dir = await _freshDir('zfa_task_crash_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);

          final log = <String>[];
          ZfaTask<_CheckoutIntent, String> buildCheckoutTask() =>
              ZfaTask<_CheckoutIntent, String>(
            name: 'CheckoutOrder',
            version: 1,
            input: const _CheckoutIntent(
              tenantId: 'ten-1',
              orderId: 'ord-77',
              amountCents: 4900,
            ),
            extractIdentity: (input) => <String, Object?>{
              'tenantId': input.tenantId,
              'orderId': input.orderId,
            },
            encodeInitialInput: (input) => input.toWire(),
            decodeFinalOutput: (wire) => wire['receiptId']! as String,
            phases: <ZfaTaskPhase<Map<String, Object?>, Map<String, Object?>>>[
              ZfaTaskPhase<Map<String, Object?>, Map<String, Object?>>(
                name: 'reserve_inventory',
                decodeInput: (w) => w,
                encodeInput: (i) => i,
                decodeOutput: (w) => w,
                encodeOutput: (o) => o,
                execute: (input, runtime) async {
                  log.add('exec:reserve_inventory');
                  return Result<Map<String, Object?>, AppFailure>.ok(
                    <String, Object?>{
                      'reservationId': 'res-${input['orderId']}',
                      'orderId': input['orderId'],
                    },
                  );
                },
                compensate: (output, runtime) async {
                  log.add('comp:reserve_inventory:${output['reservationId']}');
                  return const Result<void, AppFailure>.ok(null);
                },
              ),
              ZfaTaskPhase<Map<String, Object?>, Map<String, Object?>>(
                name: 'capture_payment',
                decodeInput: (w) => w,
                encodeInput: (i) => i,
                decodeOutput: (w) => w,
                encodeOutput: (o) => o,
                execute: (input, runtime) async {
                  log.add('exec:capture_payment');
                  return Result<Map<String, Object?>, AppFailure>.ok(
                    <String, Object?>{
                      'receiptId': 'rcpt-${input['orderId']}',
                    },
                  );
                },
                compensatePending: (pendingInput, runtime) async {
                  log.add(
                    'compPending:capture_payment:${pendingInput['orderId']}',
                  );
                  return const Result<void, AppFailure>.ok(null);
                },
              ),
            ],
          );

          // Process 1: phase 1 runs through the real runner and commits its
          // checkpoint; phase 2 then begins and the process "dies" mid-phase.
          //
          // A phase that THROWS is not a crash: the runner converts it to an
          // Err, runs reverse compensation and marks the task `failed`, which
          // `resumeAll` rightly never picks up. A real crash is the process
          // vanishing while the task is still `running` — leaving phase 1
          // committed and phase 2 with a pending (not committed) checkpoint.
          // That is the persisted state modelled here, byte-for-byte what the
          // runner itself writes before invoking a phase body.
          final storage1 = await backend.openStorage(backingFile);
          final taskStorage1 = storage1 as ZfaTaskStorage;
          final task = buildCheckoutTask();
          final intent = task.input;
          await taskStorage1.upsertTask(
            ZfaTaskRecord.fromTrusted(
              taskId: task.taskId,
              taskName: task.name,
              taskVersion: task.version,
              status: ZfaTaskStatus.running,
              initialWireInput: task.encodeInitialInput(intent),
              ownerId: 'crashed-run',
              leaseExpiresAtMillis: 0,
              attemptCount: 0,
              createdAtMillis: 0,
              updatedAtMillis: 0,
            ),
          );
          log.add('exec:reserve_inventory');
          final phase1Output = <String, Object?>{
            'reservationId': 'res-${intent.orderId}',
            'orderId': intent.orderId,
          };
          await taskStorage1.saveCheckpoint(
            ZfaTaskCheckpoint.fromTrusted(
              taskId: task.taskId,
              taskName: task.name,
              taskVersion: task.version,
              phaseName: 'reserve_inventory',
              phaseIndex: 0,
              status: ZfaCheckpointStatus.committed,
              wireInput: task.encodeInitialInput(intent),
              wireOutput: phase1Output,
              traceId: 'crashed-run',
            ),
            ownerId: 'crashed-run',
          );
          await taskStorage1.saveCheckpoint(
            ZfaTaskCheckpoint.fromTrusted(
              taskId: task.taskId,
              taskName: task.name,
              taskVersion: task.version,
              phaseName: 'capture_payment',
              phaseIndex: 1,
              status: ZfaCheckpointStatus.pending,
              wireInput: phase1Output,
              traceId: 'crashed-run',
            ),
            ownerId: 'crashed-run',
          );
          await backend.closeStorage(storage1);
          expect(log, <String>['exec:reserve_inventory']);
          log.clear();

          // Reopen BEFORE any hydrator exists: the crashed task is still
          // incomplete, and without a hydrator the sweep reports
          // `unregistered_durable_task` rather than running anything.
          final storageProbe = await backend.openStorage(backingFile);
          // `resumeAll` THROWS when the runner has no registry at all; the
          // typed `unregistered_durable_task` verdict needs a registry that
          // exists but holds no hydrator for this task — so register a
          // decoy task the crashed record does not name.
          final unregistered = await ZfaTaskRunner(
            storage: storageProbe as ZfaTaskStorage,
            ownerId: 'probe-owner',
            registry: ZfaTaskRegistry()
              ..register<_CheckoutIntent, String>(
                taskName: 'UnrelatedTask',
                decodeInitialInput: (w) => _CheckoutIntent.fromWire(w).getOrThrow(),
                buildTask: (_) => buildCheckoutTask(),
              ),
          ).resumeAll(ZfaContext.root());
          expect(unregistered.length, 1);
          expect(unregistered.single.result.errorOrNull!.code,
              'unregistered_durable_task');
          expect(log, isEmpty);
          await backend.closeStorage(storageProbe);

          // Process 2: reopen, register the hydrator, resumeAll(). Phase 1 must
          // NOT re-execute; phase 2 completes from the persisted checkpoint.
          final storage2 = await backend.openStorage(backingFile);
          final registry2 = ZfaTaskRegistry()
            ..register<_CheckoutIntent, String>(
              taskName: 'CheckoutOrder',
              decodeInitialInput: (w) => _CheckoutIntent.fromWire(w).getOrThrow(),
              buildTask: (_) => buildCheckoutTask(),
            );
          final runner2 = ZfaTaskRunner(
            storage: storage2 as ZfaTaskStorage,
            registry: registry2,
            ownerId: 'recovery-run',
          );
          final resumed = await runner2.resumeAll(ZfaContext.root());
          expect(resumed.length, 1);
          final resumeOutcome = resumed.single;
          expect(
            resumeOutcome.result.isOk,
            isTrue,
            reason: 'resume returned Err: ${resumeOutcome.result.errorOrNull}',
          );
          expect(resumeOutcome.result.valueOrNull, 'rcpt-ord-77');
          expect(log, <String>['exec:capture_payment']);
          await backend.closeStorage(storage2);
        },
      );

      // 3b. A failing phase rolls the task back through the REAL runner:
      //     reverse compensation over the generated backend's persisted
      //     checkpoints, then a terminal record resumeAll never picks up.
      test(
        'rolls back a failed task via compensatePending then reverse compensate, persists the terminal record, and never resumes it',
        () async {
          final dir = await _freshDir('zfa_task_rollback_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);

          final log = <String>[];
          ZfaTask<_CheckoutIntent, String> buildCheckoutTask({
            required bool failInPhase3,
          }) => ZfaTask<_CheckoutIntent, String>(
            name: 'CheckoutOrder',
            version: 1,
            input: const _CheckoutIntent(
              tenantId: 'ten-1',
              orderId: 'ord-88',
              amountCents: 6100,
            ),
            extractIdentity: (input) => <String, Object?>{
              'tenantId': input.tenantId,
              'orderId': input.orderId,
            },
            encodeInitialInput: (input) => input.toWire(),
            decodeFinalOutput: (wire) => wire['receiptId']! as String,
            phases: <ZfaTaskPhase<Map<String, Object?>, Map<String, Object?>>>[
              ZfaTaskPhase<Map<String, Object?>, Map<String, Object?>>(
                name: 'reserve_inventory',
                decodeInput: (w) => w,
                encodeInput: (i) => i,
                decodeOutput: (w) => w,
                encodeOutput: (o) => o,
                execute: (input, runtime) async {
                  log.add('exec:reserve_inventory');
                  return Result<Map<String, Object?>, AppFailure>.ok(
                    <String, Object?>{
                      'reservationId': 'res-${input['orderId']}',
                      'orderId': input['orderId'],
                    },
                  );
                },
                compensate: (output, runtime) async {
                  log.add('comp:reserve_inventory:${output['reservationId']}');
                  return const Result<void, AppFailure>.ok(null);
                },
              ),
              ZfaTaskPhase<Map<String, Object?>, Map<String, Object?>>(
                name: 'capture_payment',
                decodeInput: (w) => w,
                encodeInput: (i) => i,
                decodeOutput: (w) => w,
                encodeOutput: (o) => o,
                execute: (input, runtime) async {
                  log.add('exec:capture_payment');
                  // Each phase's input is the previous phase's OUTPUT, so the
                  // chain forwards `orderId` explicitly.
                  return Result<Map<String, Object?>, AppFailure>.ok(
                    <String, Object?>{
                      'paymentId': 'pay-${input['orderId']}',
                      'orderId': input['orderId'],
                    },
                  );
                },
                compensate: (output, runtime) async {
                  log.add('comp:capture_payment:${output['paymentId']}');
                  return const Result<void, AppFailure>.ok(null);
                },
              ),
              ZfaTaskPhase<Map<String, Object?>, Map<String, Object?>>(
                name: 'issue_refund',
                decodeInput: (w) => w,
                encodeInput: (i) => i,
                decodeOutput: (w) => w,
                encodeOutput: (o) => o,
                execute: (input, runtime) async {
                  log.add('exec:issue_refund');
                  if (failInPhase3) {
                    return Result<Map<String, Object?>, AppFailure>.err(
                      PolicyDeniedFailure.fromTrusted(
                        message: 'refund blocked',
                        isRetryable: false,
                        code: 'refund_blocked',
                      ),
                    );
                  }
                  return Result<Map<String, Object?>, AppFailure>.ok(
                    <String, Object?>{
                      'receiptId': 'rcpt-${input['orderId']}',
                    },
                  );
                },
                // The failing phase's own checkpoint is PENDING, so this is
                // the first compensation to run — ahead of the committed
                // phases' reverse `compensate` sweep.
                compensatePending: (pendingInput, runtime) async {
                  log.add('compPending:issue_refund:${pendingInput['orderId']}');
                  return const Result<void, AppFailure>.ok(null);
                },
              ),
            ],
          );

          // Process 1: phases 1 and 2 commit, phase 3 fails -> rollback.
          final storage1 = await backend.openStorage(backingFile);
          final runner1 = ZfaTaskRunner(
            storage: storage1 as ZfaTaskStorage,
            ownerId: 'rollback-owner',
          );
          final failedTask = buildCheckoutTask(failInPhase3: true);
          final outcome = await runner1.runOrResume(failedTask, ZfaContext.root());
          expect(outcome.isErr, isTrue);
          expect(outcome.errorOrNull!.code, 'refund_blocked');

          // Reverse order, failing phase first, through the persisted
          // checkpoints: nothing re-executes, every step is compensated.
          expect(log, <String>[
            'exec:reserve_inventory',
            'exec:capture_payment',
            'exec:issue_refund',
            'compPending:issue_refund:ord-88',
            'comp:capture_payment:pay-ord-88',
            'comp:reserve_inventory:res-ord-88',
          ]);

          // The terminal record is on disk in the generated backend, not just
          // in the runner's memory.
          final persisted = await (storage1 as ZfaTaskStorage).loadTask(
            failedTask.taskId,
          );
          expect(persisted, isNotNull);
          expect(persisted!.status, ZfaTaskStatus.failed);
          await backend.closeStorage(storage1);
          log.clear();

          // Process 2: reopen. A compensated task is terminal: the sweep
          // must answer nothing and fire no callback.
          final storage2 = await backend.openStorage(backingFile);
          final runner2 = ZfaTaskRunner(
            storage: storage2 as ZfaTaskStorage,
            ownerId: 'rollback-owner',
            registry: ZfaTaskRegistry()
              ..register<_CheckoutIntent, String>(
                taskName: 'CheckoutOrder',
                decodeInitialInput: (w) =>
                    _CheckoutIntent.fromWire(w).getOrThrow(),
                buildTask: (_) => buildCheckoutTask(failInPhase3: false),
              ),
          );
          final resumed = await runner2.resumeAll(ZfaContext.root());
          expect(resumed, isEmpty);
          expect(log, isEmpty);

          // Re-invoking the same identity is a RETRY, not a replay: the
          // kernel treats `failed` as re-runnable. The rollback compensated
          // every phase that had run, so all three phases execute again
          // (a compensated checkpoint is not a committed one), and the task
          // now completes.
          final replay = await runner2.runOrResume(
            buildCheckoutTask(failInPhase3: false),
            ZfaContext.root(),
          );
          expect(replay.isOk, isTrue);
          expect(replay.valueOrNull, 'rcpt-ord-88');
          expect(log, <String>[
            'exec:reserve_inventory',
            'exec:capture_payment',
            'exec:issue_refund',
          ]);
          final retried = await (storage2 as ZfaTaskStorage).loadTask(
            buildCheckoutTask(failInPhase3: false).taskId,
          );
          expect(retried!.status, ZfaTaskStatus.completed);
          await backend.closeStorage(storage2);
        },
      );

      // 4. ZfaIdempotencyStore crash-fencing & terminal error caching across
      //    reopen
      test(
        'persists unsafe in-flight crash fence and non-retryable failure cache across reopen',
        () async {
          final dir = await _freshDir('zfa_idem_crash_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);

          // Process 1: acquire an unsafe lease, then crash before commit.
          final storage1 = await backend.openStorage(backingFile);
          await (storage1 as ZfaIdempotencyStorage).tryAcquire(
            ZfaIdempotencyRecord.fromTrusted(
              requestId: 'ChargeCard:ord-unsafe-1',
              ownerId: 'worker-crashed',
              leaseExpiresAtMillis: 2000,
              status: ZfaIdempotencyStatus.inFlight,
              replayPolicy: ZfaReplayPolicy.unsafe,
            ),
            nowMillis: 1000,
          );
          await backend.closeStorage(storage1);

          // Process 2: long after lease expiry the unsafe record still fences.
          final clock = ZfaVirtualClock.atEpoch(
            DateTime.fromMillisecondsSinceEpoch(500000, isUtc: true),
          );
          final storage2 = await backend.openStorage(backingFile);
          final store2 = ZfaIdempotencyStore(
            storage: storage2 as ZfaIdempotencyStorage,
            ownerId: 'worker-recovery',
          );
          var reexecuted = false;
          final retryResult = await store2.executeOnce<Map<String, Object?>>(
            requestId: 'ChargeCard:ord-unsafe-1',
            context: ZfaContext.root(clock: clock),
            replayPolicy: ZfaReplayPolicy.unsafe,
            encode: (o) => o,
            decode: (w) => w,
            action: (_) async {
              reexecuted = true;
              return Result<Map<String, Object?>, AppFailure>.ok(
                <String, Object?>{'charged': true},
              );
            },
          );
          expect(reexecuted, isFalse);
          expect(retryResult.isErr, isTrue);
          expect(retryResult.errorOrNull, isA<InterruptedFailure>());

          // Non-retryable terminal failure is cached across reopen.
          var terminalCalls = 0;
          final firstDecline = await store2.executeOnce<Map<String, Object?>>(
            requestId: 'ChargeCard:ord-declined-1',
            context: ZfaContext.root(clock: clock),
            replayPolicy: ZfaReplayPolicy.safe,
            encode: (o) => o,
            decode: (w) => w,
            action: (_) async {
              terminalCalls++;
              return Result<Map<String, Object?>, AppFailure>.err(
                PolicyDeniedFailure.fromTrusted(
                  message: 'insufficient funds',
                  isRetryable: false,
                  code: 'insufficient_funds',
                ),
              );
            },
          );
          expect(firstDecline.isErr, isTrue);
          expect(terminalCalls, 1);
          await backend.closeStorage(storage2);

          final storage3 = await backend.openStorage(backingFile);
          final store3 = ZfaIdempotencyStore(
            storage: storage3 as ZfaIdempotencyStorage,
            ownerId: 'worker-3',
          );
          final cachedDecline = await store3.executeOnce<Map<String, Object?>>(
            requestId: 'ChargeCard:ord-declined-1',
            context: ZfaContext.root(clock: clock),
            replayPolicy: ZfaReplayPolicy.safe,
            encode: (o) => o,
            decode: (w) => w,
            action: (_) async {
              terminalCalls++;
              return Result<Map<String, Object?>, AppFailure>.ok(
                <String, Object?>{'charged': true},
              );
            },
          );
          expect(terminalCalls, 1);
          expect(cachedDecline.isErr, isTrue);
          expect(cachedDecline.errorOrNull!.code, 'insufficient_funds');
          await backend.closeStorage(storage3);
        },
      );

      // 5. ZfaWalJournal + ZfaIntentRegistry + ZfaSupervisor recovery across
      //    reopen
      test(
        'rehydrates persisted WAL wirePayload via the intent registry on reopen and preserves monotonic sequence numbers',
        () async {
          final dir = await _freshDir('zfa_wal_crash_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);

          // Process 1: dispatch fails transiently, leaving an uncommitted record.
          final storage1 = await backend.openStorage(backingFile);
          final failingUseCase = _SupervisedCheckoutUseCase(
            failWith: NetworkFailure.fromTrusted(
              message: 'upstream timeout',
              isRetryable: true,
            ),
          );
          final supervisor1 = ZfaSupervisor(
            storage: storage1 as ZfaJournalStorage,
          )..registerUseCase<_CheckoutIntent, String>(
            intentName: 'CheckoutIntent',
            decodeIntent: (w) => _CheckoutIntent.fromWire(w).getOrThrow(),
            useCase: failingUseCase,
          );
          final dispatch1 = await supervisor1.dispatch(
            'CheckoutIntent',
            const _CheckoutIntent(
              tenantId: 'ten-1',
              orderId: 'ord-wal-1',
              amountCents: 1200,
            ).toWire(),
            ZfaContext.root(),
          );
          expect(dispatch1.isErr, isTrue);
          await backend.closeStorage(storage1);

          // Process 2: reopen, recover the uncommitted record, dispatch seq=2.
          final storage2 = await backend.openStorage(backingFile);
          final healthyUseCase = _SupervisedCheckoutUseCase();
          final supervisor2 = ZfaSupervisor(
            storage: storage2 as ZfaJournalStorage,
          )..registerUseCase<_CheckoutIntent, String>(
            intentName: 'CheckoutIntent',
            decodeIntent: (w) => _CheckoutIntent.fromWire(w).getOrThrow(),
            useCase: healthyUseCase,
          );

          final recovery = await supervisor2.recover(ZfaContext.root());
          expect(recovery.isOk, isTrue);
          expect(recovery.valueOrNull, 1);
          expect(healthyUseCase.executed.single.orderId, 'ord-wal-1');

          final dispatch2 = await supervisor2.dispatch(
            'CheckoutIntent',
            const _CheckoutIntent(
              tenantId: 'ten-1',
              orderId: 'ord-wal-2',
              amountCents: 2400,
            ).toWire(),
            ZfaContext.root(),
          );
          expect(dispatch2.valueOrNull, 'receipt:ord-wal-2');

          final allRecords = await supervisor2.journal.readAll();
          expect(allRecords.map((r) => r.sequence), <int>[1, 2]);
          expect(
            allRecords.every((r) => r.status == ZfaWalStatus.committed),
            isTrue,
          );
          await backend.closeStorage(storage2);
        },
      );

      // 6. ZfaSyncOutbox<T, K> pending patch + delivered tombstone across reopen
      test(
        'persists pending outbox patches and delivered tombstones across reopen',
        () async {
          final dir = await _freshDir('zfa_outbox_crash_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          const codec = _OrderCodec();

          // Process 1: enqueue a local patch, close before flush.
          final storage1 = await backend.openStorage(backingFile);
          final outbox1 = ZfaSyncOutbox<_OrderEntity, String>(
            codec: codec,
            storage: storage1 as ZfaOutboxStorage,
          );
          await outbox1.enqueue(
            'ord-sync-1',
            const _OrderPatch(<String, Object?>{'status': 'paid'}),
            requestId: 'PayOrder:ord-sync-1',
            context: ZfaContext.root(),
          );
          await backend.closeStorage(storage1);

          // Process 2: reopen, flush with a disjoint remote patch, close.
          final storage2 = await backend.openStorage(backingFile);
          final outbox2 = ZfaSyncOutbox<_OrderEntity, String>(
            codec: codec,
            storage: storage2 as ZfaOutboxStorage,
          );
          final merged = await outbox2.flush(
            const <String, ZorphyPatch<_OrderEntity>>{
              'ord-sync-1': _OrderPatch(<String, Object?>{'carrier': 'UPS'}),
            },
          );
          expect(merged.isOk, isTrue);
          expect(
            merged.valueOrNull!.pushed['ord-sync-1'],
            const _OrderPatch(<String, Object?>{
              'carrier': 'UPS',
              'status': 'paid',
            }),
          );
          await backend.closeStorage(storage2);

          // Process 3: reopen — the delivered tombstone survived; nothing
          // pending.
          final storage3 = await backend.openStorage(backingFile);
          final outbox3 = ZfaSyncOutbox<_OrderEntity, String>(
            codec: codec,
            storage: storage3 as ZfaOutboxStorage,
          );
          expect(await outbox3.pendingKeys, isEmpty);
          await backend.closeStorage(storage3);
        },
      );

      // 7. Mutation atomicity (#824): an eligibility check, its durable write
      //    and the cache update recording it are ONE serialized unit, so two
      //    callers can never both win the same lease, and a compaction can
      //    never rewrite away a record an append already acknowledged.
      group('mutation atomicity (#824)', () {
        test('concurrent tryAcquire never double-wins a lease', () async {
          final dir = await _freshDir('zfa_acquire_race_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final storage = await backend.openStorage(backingFile);

          final tasks = storage as ZfaTaskStorage;
          ZfaTaskRecord task(String ownerId) => ZfaTaskRecord.fromTrusted(
            taskId: 'race-task',
            taskName: 'CheckoutOrder',
            taskVersion: 1,
            status: ZfaTaskStatus.running,
            initialWireInput: const <String, Object?>{},
            ownerId: ownerId,
            leaseExpiresAtMillis: 1000,
          );
          final taskWins = await Future.wait(<Future<bool>>[
            tasks.tryAcquire(task('owner-a'), nowMillis: 0),
            tasks.tryAcquire(task('owner-b'), nowMillis: 0),
          ]);
          expect(
            taskWins.where((won) => won).length,
            1,
            reason:
                'both callers observed the same absent task lease and won it',
          );

          final idempotency = storage as ZfaIdempotencyStorage;
          ZfaIdempotencyRecord request(String ownerId) =>
              ZfaIdempotencyRecord.fromTrusted(
                requestId: 'race-request',
                ownerId: ownerId,
                leaseExpiresAtMillis: 1000,
                status: ZfaIdempotencyStatus.inFlight,
                replayPolicy: ZfaReplayPolicy.safe,
              );
          final requestWins = await Future.wait(<Future<bool>>[
            idempotency.tryAcquire(request('owner-a'), nowMillis: 0),
            idempotency.tryAcquire(request('owner-b'), nowMillis: 0),
          ]);
          expect(
            requestWins.where((won) => won).length,
            1,
            reason:
                'both callers observed the same absent idempotency lease '
                'and won it',
          );
          await backend.closeStorage(storage);
        });

        test('compaction never replaces an acknowledged append', () async {
          final dir = await _freshDir('zfa_compact_race_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final first = await backend.openStorage(backingFile);
          final journal = first as ZfaJournalStorage;
          final blob = 'x' * 1024;
          for (var sequence = 1; sequence <= 200; sequence++) {
            await journal.append(
              ZfaWalRecord.fromTrusted(
                sequence: sequence,
                intentName: 'Seed',
                intentDigest: 'seed-$sequence',
                wirePayload: <String, Object?>{'blob': blob},
                status: ZfaWalStatus.committed,
              ),
            );
          }

          // Start the append, then compact while its write is still in
          // flight: the rewrite snapshots the maps before the append's cache
          // update lands.
          final acknowledged = journal.append(
            ZfaWalRecord.fromTrusted(
              sequence: 500,
              intentName: 'Late',
              intentDigest: 'late-500',
              wirePayload: <String, Object?>{'blob': blob},
              status: ZfaWalStatus.committed,
            ),
          );
          final compacted = journal.compactThrough(0);
          await Future.wait(<Future<void>>[acknowledged, compacted]);
          await backend.closeStorage(first);

          final second = await backend.openStorage(backingFile);
          final sequences = (await (second as ZfaJournalStorage).readAll())
              .map((record) => record.sequence)
              .toList();
          await backend.closeStorage(second);
          expect(
            sequences,
            unorderedEquals(<int>[
              for (var sequence = 1; sequence <= 200; sequence++) sequence,
              500,
            ]),
            reason:
                'the acknowledged append was replaced by the compaction '
                'snapshot, or the rewrite dropped seeded records',
          );
        });

        test(
          'a stamped attempt never resurrects a delivered outbox entry',
          () async {
            final dir = await _freshDir('zfa_outbox_race_${backend.name}_');
            final backingFile = await backend.createBackingFile(dir);
            final first = await backend.openStorage(backingFile);
            final outbox = first as ZfaOutboxStorage;
            await outbox.upsert(
              ZfaOutboxEntry.fromTrusted(
                entryId: 'race-entry',
                entityType: 'Order',
                entityKeyWire: const <String, Object?>{'id': '1'},
                requestId: 'PayOrder:race-entry',
                patchWire: const <String, Object?>{'status': 'paid'},
                createdAtMillis: 0,
              ),
            );

            // Delivery and the attempt stamp race: the stamp reads
            // `_delivered` before the delivery's cache update lands and then
            // rewrites the row as undelivered.
            final delivered = outbox.markDelivered('race-entry');
            final stamped = outbox.stampAttempt(
              <String>['race-entry'],
              attemptDelta: 1,
              nextRetryAtMillis: 10,
              lastError: 'boom',
            );
            await Future.wait(<Future<void>>[delivered, stamped]);
            await backend.closeStorage(first);

            final second = await backend.openStorage(backingFile);
            final pending = await (second as ZfaOutboxStorage).readPending();
            await backend.closeStorage(second);
            expect(
              pending,
              isEmpty,
              reason: 'the acknowledged delivery was rewritten as pending',
            );
          },
        );

        test('close drains a queued mutation, then refuses new work', () async {
          final dir = await _freshDir('zfa_close_drain_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final storage = await backend.openStorage(backingFile);
          final journal = storage as ZfaJournalStorage;

          // A mutation queued just before close still owns the lock: close
          // must drain it before releasing the lock. SQLite closes its
          // connection in close, so an undrained append dies on a closed
          // database here.
          final queued = journal.append(
            ZfaWalRecord.fromTrusted(
              sequence: 1,
              intentName: 'Drain',
              intentDigest: 'drain-1',
              wirePayload: const <String, Object?>{},
              status: ZfaWalStatus.committed,
            ),
          );
          final closing = backend.closeStorage(storage);
          await Future.wait(<Future<void>>[queued, closing]);

          // Once closed, a new mutation is refused instead of writing after
          // the lock is gone. The refusal is the typed #825 contract, which
          // the queue now raises too, so a closed wrapper answers one shape
          // however the caller reaches it.
          await expectLater(
            journal.append(
              ZfaWalRecord.fromTrusted(
                sequence: 2,
                intentName: 'Late',
                intentDigest: 'late-2',
                wirePayload: const <String, Object?>{},
                status: ZfaWalStatus.committed,
              ),
            ),
            throwsA(
              isA<AppFailure>().having(
                (failure) => failure.code,
                'code',
                'storage.closed',
              ),
            ),
          );
        });
      });
    });
  }

  group('shared SQLite connection (#782)', () {
    ZfaTaskRecord taskRecord(String taskId) => ZfaTaskRecord.fromTrusted(
      taskId: taskId,
      taskName: 'SharedConn',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: const <String, Object?>{},
      ownerId: 'owner',
      leaseExpiresAtMillis: 1 << 40,
      attemptCount: 0,
      createdAtMillis: 0,
      updatedAtMillis: 0,
    );

    test('an injected connection is the one used and carries the busy '
        'policy', () async {
      final dir = await _freshDir('zfa_shared_conn_');
      final file = File('${dir.path}/shared.db');
      final db = native_sqlite.sqlite3.open(file.path);
      var dbClosed = false;
      addTearDown(() {
        if (!dbClosed) db.close();
      });
      db.execute(
        'CREATE TABLE host_rows (id TEXT PRIMARY KEY, payload TEXT);',
      );

      final storage = await SqliteDurableStorage.open(file, database: db);
      var storageClosed = false;
      addTearDown(() async {
        if (!storageClosed) await storage.close();
      });

      // ONE connection is shared, never a second handle over the same file.
      expect(identical(storage.database, db), isTrue);
      // The busy policy belongs to the store: set on the injected connection
      // too, not only on one the storage opened itself.
      expect(db.select('PRAGMA busy_timeout;').first.values.first, 5000);

      // Interleaved host and storage writes on that one connection complete
      // at once: neither side waits on a lock the other holds.
      expect(
        await storage.tryAcquire(taskRecord('SharedConn#1'), nowMillis: 0),
        isTrue,
      );
      db.execute("INSERT INTO host_rows (id, payload) VALUES ('r1', 'host');");
      expect(await storage.loadTask('SharedConn#1'), isNotNull);
      expect(db.select('SELECT COUNT(*) AS n FROM host_rows;').first['n'], 1);

      // The storage closes only the connection IT opened: the caller's
      // handle is still live after close().
      await storage.close();
      storageClosed = true;
      expect(db.select('SELECT 1 AS ok;').first['ok'], 1);

      // A retained reference to the closed wrapper can no longer write
      // through the host's connection: close() released the lock, and the
      // next wrapper over the same database must not replay a record this
      // one wrote after close (zuraffa_codegen#825).
      await expectLater(
        storage.saveCursor('stale-after-close'),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.code,
            'code',
            'storage.closed',
          ),
        ),
      );
      final reopened = await SqliteDurableStorage.open(file, database: db);
      addTearDown(reopened.close);
      expect(await reopened.loadCursor(), isNull);

      db.close();
      dbClosed = true;
    });

    test('a host transaction held across a storage call is refused, and a '
        'host rollback leaves the storage matching the file', () async {
      final dir = await _freshDir('zfa_shared_txn_');
      final file = File('${dir.path}/shared.db');
      final db = native_sqlite.sqlite3.open(file.path);
      var dbClosed = false;
      addTearDown(() {
        if (!dbClosed) db.close();
      });
      final storage = await SqliteDurableStorage.open(file, database: db);
      var storageClosed = false;
      addTearDown(() async {
        if (!storageClosed) await storage.close();
      });

      db.execute(
        'CREATE TABLE host_rows (id TEXT PRIMARY KEY, payload TEXT);',
      );
      db.execute('BEGIN IMMEDIATE;');
      db.execute("INSERT INTO host_rows (id, payload) VALUES ('r1', 'host');");
      // The storage keeps its model in memory and cannot observe a host
      // rollback, so a write inside the host's transaction is refused
      // instead of being applied to RAM and later discarded from the file.
      final hostTransaction = throwsA(
        isA<AppFailure>().having(
          (failure) => failure.code,
          'code',
          'storage.host_transaction',
        ),
      );
      await expectLater(
        storage.tryAcquire(taskRecord('SharedConn#2'), nowMillis: 0),
        hostTransaction,
      );
      // Compaction (the rewrite path) is refused under the same transaction
      // and restores its in-memory entries.
      await expectLater(storage.compactDelivered(), hostTransaction);
      db.execute('ROLLBACK;');

      // Nothing from the refused calls survives: RAM and the file agree.
      expect(await storage.loadTask('SharedConn#2'), isNull);
      expect(
        db.select('SELECT COUNT(*) AS n FROM durable_tasks;').first['n'],
        0,
      );
      // The storage is usable again once the host's transaction is gone.
      expect(
        await storage.tryAcquire(taskRecord('SharedConn#2'), nowMillis: 0),
        isTrue,
      );
      expect(await storage.loadTask('SharedConn#2'), isNotNull);

      await storage.close();
      storageClosed = true;
      db.close();
      dbClosed = true;
    });

    test('an injected connection backing another file is refused', () async {
      final dir = await _freshDir('zfa_shared_path_');
      final declared = File('${dir.path}/declared.db');
      final actual = File('${dir.path}/actual.db');
      final db = native_sqlite.sqlite3.open(actual.path);
      addTearDown(db.close);

      await expectLater(
        SqliteDurableStorage.open(declared, database: db),
        throwsA(
          isA<AppFailure>().having(
            (failure) => failure.code,
            'code',
            'storage.database_path_mismatch',
          ),
        ),
      );
    });

    test('an injected in-memory connection skips the path identity check',
        () async {
      final dir = await _freshDir('zfa_shared_memory_');
      final file = File('${dir.path}/declared.db');
      final db = native_sqlite.sqlite3.openInMemory();
      var dbClosed = false;
      addTearDown(() {
        if (!dbClosed) db.close();
      });

      // `PRAGMA database_list` answers an empty file for an in-memory
      // connection: resolving '' would throw an untyped FileSystemException
      // out of open() instead of skipping the identity comparison.
      final storage = await SqliteDurableStorage.open(file, database: db);
      var storageClosed = false;
      addTearDown(() async {
        if (!storageClosed) await storage.close();
      });
      expect(identical(storage.database, db), isTrue);

      await storage.close();
      storageClosed = true;
      db.close();
      dbClosed = true;
    });
  });

  group('legacy durable schema migration', () {
    ZfaTaskRecord legacyTaskRecord(String taskId) => ZfaTaskRecord.fromTrusted(
      taskId: taskId,
      taskName: 'LegacyCheckout',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: const <String, Object?>{},
      ownerId: 'legacy-owner',
      leaseExpiresAtMillis: 1 << 40,
      attemptCount: 0,
      createdAtMillis: 0,
      updatedAtMillis: 0,
    );

    test(
      'a pre-namespace durable database is carried forward, never stamped '
      'away and replayed empty',
      () async {
        final dir = await _freshDir('zfa_legacy_migrate_');
        final file = File('${dir.path}/durable.db');
        final inFlight = legacyTaskRecord('LegacyTask#1');

        // The database the PREVIOUS build left behind: unprefixed tables with
        // committed rows, the stamp in `PRAGMA user_version`, and no
        // `durable_meta` at all.
        final legacy = native_sqlite.sqlite3.open(file.path);
        legacy.execute(
          'CREATE TABLE tasks ('
          'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
        );
        legacy.execute(
          'CREATE TABLE checkpoints ('
          'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
        );
        legacy.execute(
          'CREATE TABLE idempotency ('
          'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
        );
        legacy.execute(
          'CREATE TABLE journal ('
          'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
        );
        legacy.execute(
          'CREATE TABLE outbox (id TEXT PRIMARY KEY NOT NULL, '
          'wire TEXT NOT NULL, delivered INTEGER NOT NULL DEFAULT 0)',
        );
        legacy.execute(
          'CREATE TABLE cursor ('
          'id TEXT PRIMARY KEY NOT NULL, wire TEXT NOT NULL)',
        );
        legacy.execute('INSERT INTO tasks (id, wire) VALUES (?, ?)', <
          Object?
        >[inFlight.taskId, jsonEncode(inFlight.toWire())]);
        legacy.execute('INSERT INTO cursor (id, wire) VALUES (?, ?)', <
          Object?
        >[
          'pull',
          jsonEncode(<String, Object?>{'cursor': 'legacy-base'}),
        ]);
        legacy.execute('PRAGMA user_version = 1;');
        legacy.close();

        final storage = await SqliteDurableStorage.open(file);
        var closed = false;
        addTearDown(() async {
          if (!closed) await storage.close();
        });

        final recovered = await storage.loadTask(inFlight.taskId);
        expect(
          recovered,
          isNotNull,
          reason:
              'an existing durable database must not replay empty: the '
              'schema stamp advanced without the rows (#814)',
        );
        expect(recovered!.status, ZfaTaskStatus.running);
        expect(
          (await storage.listIncompleteTasks()).map((t) => t.taskId),
          contains(inFlight.taskId),
        );
        expect(await storage.loadCursor(), 'legacy-base');

        // The copy is one-time: a later open must not re-import the legacy
        // row over the durable row the user has since deleted.
        await storage.clearCursor();
        await storage.close();
        closed = true;

        final reopened = await SqliteDurableStorage.open(file);
        addTearDown(reopened.close);
        expect(
          await reopened.loadCursor(),
          isNull,
          reason: 'the legacy rows are copied only on the first open (#817)',
        );
      },
    );

    test('a same-named host table is never adopted as the legacy store', () async {
      final dir = await _freshDir('zfa_legacy_host_');
      final file = File('${dir.path}/host.db');
      final host = native_sqlite.sqlite3.open(file.path);
      host.execute('CREATE TABLE tasks (id TEXT PRIMARY KEY, payload TEXT)');
      host.execute(
        "INSERT INTO tasks (id, payload) VALUES ('host-1', 'not ours')",
      );
      host.close();

      final storage = await SqliteDurableStorage.open(file);
      var closed = false;
      addTearDown(() async {
        if (!closed) await storage.close();
      });
      expect(
        await storage.loadTask('host-1'),
        isNull,
        reason: 'a host tasks table is not the durable store',
      );
      await storage.close();
      closed = true;

      final check = native_sqlite.sqlite3.open(file.path);
      addTearDown(check.close);
      expect(
        check
            .select('SELECT payload FROM tasks WHERE id = ?', <Object?>[
              'host-1',
            ])
            .first['payload'],
        'not ours',
      );
      expect(
        check.select('SELECT COUNT(*) AS n FROM durable_tasks').first['n'],
        0,
      );
    });
  });

  for (final backend in backends) {
    if (backend.name == 'JsonlDurableStorage')
    group('${backend.name} single-owner arbiter', () {
      String lockPathOf(File file) =>
          File('${file.path}.lock').absolute.uri.normalizePath().toFilePath();

      List<File> tokensFor(String lockPath) {
        final prefix = '$lockPath.owner.';
        final parent = File(lockPath).parent;
        if (!parent.existsSync()) return <File>[];
        return parent
            .listSync()
            .whereType<File>()
            .where((entry) => entry.path.startsWith(prefix))
            .toList();
      }

      test(
        'a rival token deleted between list() and stat() neither aborts the '
        'claim nor leaks it',
        () async {
          final dir = await _freshDir('zfa_owner_vanish_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final lockPath = lockPathOf(backingFile);
          final tokenPrefix = '$lockPath.owner.';
          // A rival that answers the probe with the lock path and removes its
          // own token before the claimant's stat() can see it. The delete is
          // synchronous in the handler, so it happens before the answer is
          // ever readable: the ordering is deterministic, not a race.
          final rival = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
          final rivalToken = File('$tokenPrefix${rival.port}');
          await rivalToken.create();
          addTearDown(() async {
            await rival.close();
            try {
              await rivalToken.delete();
            } on FileSystemException {
              // Already gone.
            }
          });
          rival.listen((client) {
            try {
              client.write(lockPath);
            } on Object {
              // The probe is already gone.
            }
            client.close().ignore();
            try {
              rivalToken.deleteSync();
            } on FileSystemException {
              // Another claimant reclaimed it first.
            }
          });

          final storage = await backend.openStorage(backingFile);
          // The vanished rival is not an abort: exactly the claimant's token
          // is left, and the store is usable and closable.
          expect(tokensFor(lockPath), hasLength(1));
          await backend.closeStorage(storage);
        },
      );

      test(
        'an abruptly closed probe never surfaces an unhandled socket error',
        () async {
          final dir = await _freshDir('zfa_owner_probe_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final storage = await backend.openStorage(backingFile);
          addTearDown(() => backend.closeStorage(storage));
          final lockPath = lockPathOf(backingFile);
          final tokens = tokensFor(lockPath);
          expect(tokens, hasLength(1));
          final port = int.parse(
            tokens.single.path.substring('$lockPath.owner.'.length),
          );
          // Connect and destroy before reading the answer: the owner's write
          // or close then fails. An unhandled async error fails this test;
          // an owner that guards the accepted client survives.
          for (var i = 0; i < 25; i++) {
            final probe = await Socket.connect(
              InternetAddress.loopbackIPv4,
              port,
            );
            probe.destroy();
            await Future<void>.delayed(const Duration(milliseconds: 2));
          }
          // Give the owner's background close failures time to surface.
          await Future<void>.delayed(const Duration(milliseconds: 20));
        },
      );

      // The highest bindable port, so the claimant's OS-assigned port is
      // always LOWER: that is the direction a port tie-break resolves in the
      // claimant's favour, the window where two owners used to exist.
      Future<ServerSocket> bindHighestPort() async {
        for (var candidate = 65535; candidate > 65525; candidate--) {
          try {
            return await ServerSocket.bind(
              InternetAddress.loopbackIPv4,
              candidate,
            );
          } on SocketException {
            // Taken on this host: try the next one down.
          }
        }
        throw StateError('no high port could be bound for the rival');
      }

      test(
        'a rival that already owns the lock is never displaced by an '
        'equal-timestamp claimant, whatever the port order',
        () async {
          final dir = await _freshDir('zfa_owner_owned_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final lockPath = lockPathOf(backingFile);
          final tokenPrefix = '$lockPath.owner.';
          // The rival is ALREADY the returned owner: its token exists and it
          // answers probes. It never scans again, so it is not a claimant
          // mid-scan that could still back off.
          final rival = await bindHighestPort();
          final rivalToken = File('$tokenPrefix${rival.port}');
          await rivalToken.create();
          addTearDown(() async {
            await rival.close();
            try {
              await rivalToken.delete();
            } on FileSystemException {
              // Already gone.
            }
          });
          var pinned = false;
          rival.listen((client) {
            try {
              if (!pinned) {
                final others = Directory(File(lockPath).parent.path)
                    .listSync()
                    .whereType<File>()
                    .where(
                      (entry) =>
                          entry.path.startsWith(tokenPrefix) &&
                          entry.path != rivalToken.path,
                    )
                    .toList();
                if (others.length == 1) {
                  // The claimant's token exists by now and the scan stats the
                  // rival AFTER this probe answers: pin the timestamps equal
                  // to enter the undecidable window exactly once. A retry
                  // creates a later token, so the pin must not repeat.
                  rivalToken.setLastModifiedSync(
                    others.single.lastModifiedSync(),
                  );
                  pinned = true;
                }
              }
              client.write(lockPath);
            } on Object {
              // The probe is already gone.
            }
            client.close().ignore();
          });

          Object? opened;
          Object? refused;
          try {
            opened = await backend.openStorage(backingFile);
          } on StorageFailure catch (failure) {
            refused = failure;
          }
          expect(pinned, isTrue, reason: 'the rival answered a probe');
          // The pre-acquired rival keeps the lock: the claimant backs off
          // instead of joining it as a second owner.
          expect(
            refused,
            isA<StorageFailure>().having(
              (failure) => failure.code,
              'code',
              'storage.lock_held',
            ),
            reason: 'an established owner wins an equal-timestamp tie',
          );
          expect(opened, isNull);
          if (opened != null) {
            await backend.closeStorage(opened);
          }
          await rival.close();
          try {
            await rivalToken.delete();
          } on FileSystemException {
            // Already gone.
          }
        },
      );

      test(
        'a tied rival that backs off on the retry lets the claimant acquire',
        () async {
          final dir = await _freshDir('zfa_owner_retry_${backend.name}_');
          final backingFile = await backend.createBackingFile(dir);
          final lockPath = lockPathOf(backingFile);
          final tokenPrefix = '$lockPath.owner.';
          // The rival answers, but on its FIRST probe it pins its timestamp to
          // the claimant's token (the undecidable window) and on the SECOND it
          // drops its token and exits. The claimant's retry must then ACQUIRE:
          // a tie that turned into a permanent refusal, or a retry that
          // exhausted its attempts, would fail here instead of passing.
          final rival = await bindHighestPort();
          final rivalToken = File('$tokenPrefix${rival.port}');
          await rivalToken.create();
          addTearDown(() async {
            await rival.close();
            try {
              await rivalToken.delete();
            } on FileSystemException {
              // Already gone.
            }
          });
          var probes = 0;
          var pinned = false;
          rival.listen((client) {
            try {
              if (probes++ == 0) {
                final others = Directory(File(lockPath).parent.path)
                    .listSync()
                    .whereType<File>()
                    .where(
                      (entry) =>
                          entry.path.startsWith(tokenPrefix) &&
                          entry.path != rivalToken.path,
                    )
                    .toList();
                if (others.length == 1) {
                  rivalToken.setLastModifiedSync(
                    others.single.lastModifiedSync(),
                  );
                  pinned = true;
                }
                client.write(lockPath);
              } else {
                try {
                  rivalToken.deleteSync();
                } on FileSystemException {
                  // Already gone.
                }
                rival.close().ignore();
              }
            } on Object {
              // The probe is already gone.
            }
            client.close().ignore();
          });

          final storage = await backend.openStorage(backingFile);
          expect(pinned, isTrue, reason: 'the rival tied with the claimant');
          expect(
            probes,
            greaterThanOrEqualTo(2),
            reason: 'the claimant retried the tie instead of refusing it',
          );
          await backend.closeStorage(storage);
        },
      );
    });
  }
}
''';
// ---------------------------------------------------------------------------
// Issue #1871: jsonl split emission test helpers.
// ---------------------------------------------------------------------------

/// Materializes a sandbox with the jsonl SPLIT (root + 3 parts) into `lib/`,
/// writes the gate pubspec and runs `pub get`.
Future<void> _materializeJsonlSplitSandbox(Directory tempRoot) async {
  final coreRoot = _resolvedPackageRoot('zuraffa_core');
  if (coreRoot == null) {
    throw StateError(
      'zuraffa_core package root not resolvable from the sandbox',
    );
  }
  final annotationRoot = _resolvedPackageRoot('zorphy_annotation');
  if (annotationRoot == null) {
    throw StateError('zorphy_annotation package root not resolvable');
  }
  final split = const DurableStorageFactory().emitJsonlDurableStorageFiles();
  for (final entry in split.entries) {
    final f = File(p.join(tempRoot.path, 'lib', entry.key));
    await f.parent.create(recursive: true);
    await f.writeAsString(entry.value);
  }
  await File(p.join(tempRoot.path, 'pubspec.yaml')).writeAsString(
    'name: zfa_jsonl_split_gate\n'
    'publish_to: none\n'
    'environment:\n'
    "  sdk: '>=3.9.0 <4.0.0'\n"
    'dependencies:\n'
    '  meta: any\n'
    '  test: any\n'
    '  zorphy: any\n'
    '  zorphy_annotation: any\n'
    '  zuraffa_core: any\n'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n'
    '  zorphy_annotation:\n'
    '    path: ${annotationRoot.path}\n',
  );
  final pubGet = await Process.run(
    Platform.resolvedExecutable,
    <String>['pub', 'get'],
    workingDirectory: tempRoot.path,
    environment: {
      if (Platform.environment['PUB_CACHE'] case final pubCache?
          when pubCache.isNotEmpty)
        'PUB_CACHE': pubCache,
    },
  );
  if (pubGet.exitCode != 0) {
    throw StateError(
      'dart pub get failed in the jsonl split sandbox:\n${pubGet.stderr}',
    );
  }
}

/// Self-contained Dart test harness materialized beside the emitted jsonl SPLIT
/// (root + parts) and executed via `dart test` against the sandbox package
/// config. Exercises the split class through its PUBLIC API (the root) end to
/// end: task claim/lease + CRUD, journal append/commit/read + ordering, outbox
/// enqueue/deliver/keyed-read, cursor save/clear, compaction through the rewrite
/// path, close/reopen persistence, and the torn-tail replay rule.
String _buildJsonlSplitRuntimeHarnessSource() => r'''
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zfa_jsonl_split_gate/jsonl_durable_storage.dart';

void main() {
  group('jsonl split runtime gate', () {
    late Directory dir;
    late File storeFile;
    late JsonlDurableStorage store;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('jsonl_split_runtime_');
      storeFile = File('${dir.path}/store.jsonl');
      store = await JsonlDurableStorage.open(storeFile);
    });

    tearDown(() async {
      await store.close();
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('task CRUD, claim/lease, and the terminal transition survive the '
        'split', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final task = ZfaTaskRecord(
        taskId: 't1',
        taskName: 'smoke',
        taskVersion: 1,
        status: ZfaTaskStatus.running,
        initialWireInput: const {},
        ownerId: 'o1',
        leaseExpiresAtMillis: now + 60000,
      );
      expect(await store.tryAcquire(task, nowMillis: now), isTrue);
      expect((await store.loadTask('t1'))?.taskId, 't1');
      final completed = (await store.loadTask('t1'))!
          .copyWith(status: ZfaTaskStatus.completed);
      await store.tryAcquire(completed, nowMillis: now);
      expect((await store.loadTask('t1'))?.status, ZfaTaskStatus.completed);
    });

    test('journal append/commit/read and the ordered replay survive the '
        'split', () async {
      await store.append(ZfaWalRecord(
        sequence: 1,
        intentName: 'checkout',
        intentDigest: 'd1',
        status: ZfaWalStatus.pending,
        wirePayload: const {'a': 1},
      ));
      expect((await store.readAll()).length, 1);
      expect((await store.readUncommitted()).length, 1);
      final committed = (await store.readAll()).single;
      await store.markCommitted(committed.recordId);
      expect(await store.readUncommitted(), isEmpty);
      expect((await store.readAll()).single.status, ZfaWalStatus.committed);
      expect(await store.maxSequence(), 1);
    });

    test('outbox enqueue/deliver/keyed-read and the cursor survive the split',
        () async {
      final entry = ZfaOutboxEntry(
        entryId: 'e1',
        entityType: 'task',
        entityKeyWire: const {'k': 'v'},
        requestId: 'r1',
        patchWire: const {},
        createdAtMillis: DateTime.now().millisecondsSinceEpoch,
      );
      await store.enqueue(entry);
      expect((await store.readPending()).length, 1);
      expect(await store.findByKey('task', const {'k': 'v'}), isNotNull);
      await store.markDelivered('e1');
      expect(await store.readPending(), isEmpty);
      await store.saveCursor('base-1');
      expect(await store.loadCursor(), 'base-1');
      await store.clearCursor();
      expect(await store.loadCursor(), isNull);
    });

    test('compaction rewrites through the part and persists on reopen',
        () async {
      await store.append(ZfaWalRecord(
        sequence: 1,
        intentName: 'checkout',
        intentDigest: 'd1',
        status: ZfaWalStatus.committed,
        wirePayload: const {},
      ));
      await store.compactThrough(1);
      await store.compactDelivered();
      await store.close();
      final reopened = await JsonlDurableStorage.open(storeFile);
      expect(await reopened.readAll(), isEmpty); // the journal was compacted away
      await reopened.close();
    });

    test('a torn tail is discarded on replay (crash-interrupted write)',
        () async {
      // A real write produces a well-formed committed line; a crash-interrupted
      // write leaves a torn line (invalid JSON, no newline) after it.
      final now = DateTime.now().millisecondsSinceEpoch;
      await store.tryAcquire(ZfaTaskRecord(
        taskId: 't2',
        taskName: 'smoke',
        taskVersion: 1,
        status: ZfaTaskStatus.running,
        initialWireInput: const {},
        ownerId: 'o1',
        leaseExpiresAtMillis: now + 60000,
      ), nowMillis: now);
      await store.close();
      final handle = await storeFile.open(mode: FileMode.append);
      await handle.writeString('{"kind":"task","op":"upsert","id":"t3","wi');
      await handle.close();
      final reopened = await JsonlDurableStorage.open(storeFile);
      expect(await reopened.loadTask('t2'), isNotNull);
      expect(await reopened.loadTask('t3'), isNull); // torn tail discarded
      await reopened.close();
    });
  });
}
''';

/// The public member names of [className] in [source] (single-file emission).
Set<String> _classPublicMemberNames(String source, String className) {
  final unit = parseString(content: source, path: 'lib.dart').unit;
  final cls = _findClass(unit, className);
  return _memberPublicNames(cls.body.members);
}

/// The public member names of [className] across a split emission: the root
/// class's own members plus the public members of its mixins (which carry the
/// moved API). Defaults are the JSONL split; the SQLITE split passes its own
/// root/class/dir (see the sqlite twin of this test).
Set<String> _splitPublicMemberNames(
  Map<String, String> files, {
  String root = 'jsonl_durable_storage.dart',
  String className = 'JsonlDurableStorage',
  String mixinDir = 'jsonl_durable_storage/',
  String? baseClassName,
}) {
  final names = <String>{..._classPublicMemberNames(files[root]!, className)};
  // Both splits hoist the instance fields onto a private state base
  // (`_SqliteDurableStorageBase` / `_JsonlDurableStorageBase`) that the facade
  // extends; those public members are part of the facade's API and must count
  // (issue #2098 adds `rowsMaterialisedOnOpen` on the sqlite one, and moves
  // the JSONL-only `terminalOrder` back there now that the sqlite projection
  // core no longer carries it).
  if (baseClassName != null) {
    final unit = parseString(content: files[root]!, path: root).unit;
    final base = unit.declarations.whereType<ClassDeclaration>().firstWhere(
      (c) => c.namePart.typeName.lexeme == baseClassName,
    );
    names.addAll(_memberPublicNames(base.body.members));
  }
  for (final name in const [
    'task_records.dart',
    'wal_and_idempotency.dart',
    'sync_outbox.dart',
  ]) {
    final path = '$mixinDir$name';
    final unit = parseString(content: files[path]!, path: path).unit;
    for (final decl in unit.declarations.whereType<MixinDeclaration>()) {
      names.addAll(_memberPublicNames(decl.body.members));
    }
  }
  // The shared projection core + checkpoint key live in durable_shared.dart
  // and are mixed/imported by the facades, so they are part of the facade's
  // public surface too (zuraffa_codegen#2282): include their public members
  // so the split API matches the single-file emission.
  final shared = files['durable_shared.dart'];
  if (shared != null) {
    final sharedUnit = parseString(
      content: shared,
      path: 'durable_shared.dart',
    ).unit;
    for (final decl in sharedUnit.declarations) {
      if (decl is MixinDeclaration) {
        names.addAll(_memberPublicNames(decl.body.members));
      } else if (decl is FunctionDeclaration &&
          !decl.name.lexeme.startsWith('_')) {
        names.add(decl.name.lexeme);
      }
    }
  }
  return names;
}

/// The class declaration named [className] in [unit], or throws.
ClassDeclaration _findClass(CompilationUnit unit, String className) => unit
    .declarations
    .whereType<ClassDeclaration>()
    .firstWhere((c) => c.namePart.typeName.lexeme == className);

/// The public (non-underscore) member names of a class/mixin member list.
Set<String> _memberPublicNames(List<ClassMember> members) {
  final names = <String>{};
  for (final m in members) {
    if (m is MethodDeclaration) {
      if (!m.name.lexeme.startsWith('_')) names.add(m.name.lexeme);
    } else if (m is FieldDeclaration) {
      for (final v in m.fields.variables) {
        if (!v.name.lexeme.startsWith('_')) names.add(v.name.lexeme);
      }
    }
  }
  return names;
}

/// The import URIs in [source], in order (regex over the formatted emission).
List<String> _importUris(String source) {
  return <String>[
    for (final m in RegExp(
      r"^import '([^']+)';",
      multiLine: true,
    ).allMatches(source))
      m.group(1)!,
  ];
}

Future<void> _materializeSplitSandbox(Directory tempRoot) async {
  final coreRoot = _resolvedPackageRoot('zuraffa_core');
  if (coreRoot == null) {
    throw StateError(
      'zuraffa_core package root not resolvable from the sandbox',
    );
  }
  final annotationRoot = _resolvedPackageRoot('zorphy_annotation');
  if (annotationRoot == null) {
    throw StateError('zorphy_annotation package root not resolvable');
  }
  final libDir = Directory(p.join(tempRoot.path, 'lib'));
  await libDir.create(recursive: true);
  await File(p.join(libDir.path, 'jsonl_durable_storage.dart'))
      .writeAsString(const DurableStorageFactory().emitJsonlDurableStorage());
  for (final entry
      in const DurableStorageFactory()
          .emitSqliteDurableStorageFiles()
          .entries) {
    final f = File(p.join(libDir.path, entry.key));
    await f.parent.create(recursive: true);
    await f.writeAsString(entry.value);
  }
  await File(p.join(tempRoot.path, 'pubspec.yaml')).writeAsString(
    'name: zfa_durable_storage_gate\n'
    'publish_to: none\n'
    'environment:\n'
    "  sdk: '>=3.9.0 <4.0.0'\n"
    'dependencies:\n'
    '  meta: any\n'
    '  sqlite3: ^3.0.0\n'
    '  test: any\n'
    '  zorphy: any\n'
    '  zorphy_annotation: any\n'
    '  zuraffa_core: any\n'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n'
    '  zorphy_annotation:\n'
    '    path: ${annotationRoot.path}\n',
  );
  final pubGet = await Process.run(
    Platform.resolvedExecutable,
    <String>['pub', 'get'],
    workingDirectory: tempRoot.path,
    environment: {
      if (Platform.environment['PUB_CACHE'] case final pubCache?
          when pubCache.isNotEmpty)
        'PUB_CACHE': pubCache,
    },
  );
  if (pubGet.exitCode != 0) {
    throw StateError(
      'dart pub get failed in the split sandbox:\n${pubGet.stderr}',
    );
  }
}
