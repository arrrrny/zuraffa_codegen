import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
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

// ---------------------------------------------------------------------------
// Behavioral regression for #2168: the emitted JSONL backend must replay an
// outbox row written before `attemptCount` existed (a legacy row) instead of
// bricking open() with a BoundaryErr. The driver runs the EMITTED backend for
// real in a throwaway package (never a copy), downgrades a real row to the
// legacy shape by dropping attemptCount, and asserts open() succeeds and the
// entry is still pending. On the unfixed emitter (strict fromWire) open throws.
// ---------------------------------------------------------------------------

/// Resolves [packageName]'s root from this package's resolved
/// `.dart_tool/package_config.json`, or null when it is not resolvable.
String? _resolvedPackageRoot(String packageName) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is! Map || entry['name'] != packageName) continue;
    final rootUri = entry['rootUri'];
    if (rootUri is! String) continue;
    final dir = Directory.fromUri(Uri.parse(rootUri));
    return dir.existsSync() ? dir.path : null;
  }
  return null;
}

/// Materializes the emitted JSONL backend into a throwaway package that
/// resolves zuraffa_core/zorphy_annotation through path overrides, so the
/// driver executes the exact emitted code (never a copy or a stub).
Future<Directory> _materializeJsonlSandbox() async {
  final root = await Directory.systemTemp.createTemp('zfa_2168_');
  final lib = Directory(p.join(root.path, 'lib'))..createSync(recursive: true);
  await File(p.join(lib.path, 'jsonl_durable_storage.dart'))
      .writeAsString(const DurableStorageFactory().emitJsonlDurableStorage());

  final coreRoot = _resolvedPackageRoot('zuraffa_core');
  final annotationRoot = _resolvedPackageRoot('zorphy_annotation');
  if (coreRoot == null) {
    throw StateError('zuraffa_core not resolvable from package_config.json');
  }
  if (annotationRoot == null) {
    throw StateError(
      'zorphy_annotation not resolvable from package_config.json',
    );
  }

  await File(p.join(root.path, 'pubspec.yaml')).writeAsString(
    'name: zfa_2168_gate\n'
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
    '    path: $coreRoot\n'
    '  zorphy_annotation:\n'
    '    path: $annotationRoot\n',
  );

  final pubGet = await Process.run(Platform.resolvedExecutable, [
    'pub',
    'get',
  ], workingDirectory: root.path);
  if (pubGet.exitCode != 0) {
    throw StateError('dart pub get failed in the sandbox:\n${pubGet.stderr}');
  }
  return root;
}

/// The driver, run inside the sandbox against the EMITTED jsonl backend.
const String _outboxLegacyDriverSource = r'''
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zfa_2168_gate/jsonl_durable_storage.dart';

void main() {
  late Directory dir;
  late File store;
  setUp(() async => dir = await Directory.systemTemp.createTemp('zfa_2168_'));
  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('a legacy outbox row lacking attemptCount replays; open() does not brick (#2168)',
      () async {
    store = File('${dir.path}/store.jsonl');
    final entry = ZfaOutboxEntry(
      entryId: 'legacy-1',
      entityType: 'task',
      entityKeyWire: const {'k': 'v'},
      requestId: 'r1',
      patchWire: const {},
      createdAtMillis: DateTime.now().millisecondsSinceEpoch,
    );

    // 1. write a well-formed outbox row through the public API (the post-fix
    //    shape, which carries attemptCount).
    final s1 = await JsonlDurableStorage.open(store);
    await (s1 as ZfaOutboxStorage).enqueue(entry);
    await s1.close();

    // 2. downgrade that row to the legacy shape: drop attemptCount from every
    //    envelope mentioning it, exactly as a row written before the field
    //    existed would look.
    final files = <File>[
      ...dir.listSync().whereType<File>().where((e) => e.path.endsWith('.jsonl')),
    ];
    var stripped = false;
    for (final file in files) {
      final lines = file.readAsLinesSync().where((l) => l.trim().isNotEmpty).toList();
      bool remove(Map<String, dynamic> m) {
        var removed = false;
        if (m.containsKey('attemptCount')) {
          m.remove('attemptCount');
          removed = true;
        }
        final wire = m['wire'];
        if (wire is Map<String, dynamic> && wire.containsKey('attemptCount')) {
          wire.remove('attemptCount');
          removed = true;
        }
        return removed;
      }

      final rewritten = <String>[];
      for (final line in lines) {
        if (line.contains('legacy-1')) {
          final parsed = jsonDecode(line);
          if (parsed is Map<String, dynamic> && remove(parsed)) stripped = true;
          rewritten.add(jsonEncode(parsed));
        } else {
          rewritten.add(line);
        }
      }
      await file.writeAsString(rewritten.join('\n') + '\n');
    }
    expect(stripped, isTrue,
        reason: 'no outbox envelope mentioning legacy-1 found to downgrade');

    // 3. reopen: the FIXED emitter must not brick on the legacy row and must
    //    still surface the entry as pending. The unfixed strict-fromWire
    //    emitter throws here (storage.corrupt_record / BoundaryErr).
    final s2 = await JsonlDurableStorage.open(store);
    final pending = await (s2 as ZfaOutboxStorage).readPending();
    expect(pending.map((e) => e.entryId), contains('legacy-1'),
        reason: 'the legacy outbox entry must survive the replay');
    await s2.close();
  });
}
''';

void main() {
  group('DurableStorageFactory apply emitters (#2010)', () {
    // The apply emitters part holds the `_apply` body. After #2098 the SQLite
    // backend is SQL-backed and emits no `_apply`, so the part is JSONL-only;
    // these pin that contract, so the part is paired with this suite.

    test('SQLite emits no _apply; the apply emitter is JSONL-only (#2098)', () {
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      for (final entry in files.entries) {
        expect(
          entry.value,
          isNot(contains('void _apply(')),
          reason: '${entry.key} must not declare the JSONL-only _apply',
        );
      }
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

    test(
      'JSONL _apply decodes the outbox via zfaDecodeOutboxEntry (#2168)',
      () {
        // #2168: the JSONL replay used the strict ZfaOutboxEntry.fromWire, so a
        // legacy row lacking `attemptCount` threw BoundaryErr and bricked
        // open(). The tolerant decoder must be used and the strict raw fromWire
        // must be gone. (#2098: SQLite is SQL-backed and emits no `_apply`, so
        // only the JSONL arm remains.)
        final files = const DurableStorageFactory()
            .emitJsonlDurableStorageFiles();
        final apply = _extractMethodBody(
          files['jsonl_durable_storage/task_records.dart']!,
          'void _apply(String kind',
        );
        expect(apply, contains('zfaDecodeOutboxEntry(wire)'));
        expect(apply, isNot(contains('ZfaOutboxEntry.fromWire(wire)')));
      },
    );

    test('JSONL _apply clears commitMetadata on a replacement wal upsert (#2704 item 5)', () {
      // #2704 item 5: replaying a replacement wal upsert must clear the stale
      // commit metadata so a retained rewrite does not replay the old commit
      // envelope as committed. The clearing sits after the upsert is applied.
      final files = const DurableStorageFactory()
          .emitJsonlDurableStorageFiles();
      final apply = _extractMethodBody(
        files['jsonl_durable_storage/task_records.dart']!,
        'void _apply(String kind',
      );
      expect(
        apply,
        contains('replay the old commit envelope as committed'),
        reason:
            'the replacement-upsert metadata clearing is missing from the '
            'JSONL replay path (#2704 item 5)',
      );
      expect(apply, contains('_commitMetadata.remove(id)'));
    });

    // #2119: the `_lockReleased` `_requireOpen` is unreachable on SQLite — close()
    // sets `closed` before `_lockReleased` and every mutation already runs
    // inside `serialized`, which refuses when `closed` (the #825 guarantee).
    // So the SQLite facade must not emit the `_requireOpen` method or its
    // calls; JSONL keeps it (its replay path needs it).
    test('the SQLite facade carries no _requireOpen; the close-guard is serialized refusing closed (#2119)', () {
      final sqlite = _joinFacade(
        const DurableStorageFactory().emitSqliteDurableStorageFiles(),
      );
      expect(sqlite, isNot(contains('_requireOpen')));
      // The #825 close-guard survives as serialized's closed refusal.
      expect(sqlite, contains('serialized'));
      expect(sqlite, contains('if (closed)'));

      final jsonl = _joinFacade(
        const DurableStorageFactory().emitJsonlDurableStorageFiles(),
      );
      expect(jsonl, contains('_requireOpen'));
    });

    test('SQLite _replay is SQL-backed and validates rows instead of _apply (#2098)', () {
      final wal = const DurableStorageFactory().emitSqliteDurableStorageFiles();
      final replay = _extractMethodBody(
        wal['sqlite_durable_storage/wal_and_idempotency.dart']!,
        'Future<void> _replay()',
      );
      // #2098: the replay reads the tables through SQL and validates every
      // row; it rebuilds the outbox key index and the cursor scalar, never
      // calls `_apply`, and carries no JSONL-only op branches or close-guard.
      expect(
        replay,
        contains("_db.select('SELECT id, wire FROM durable_tasks')"),
      );
      expect(
        replay,
        contains('SELECT id, wire, delivered FROM durable_outbox'),
      );
      expect(replay, contains('indexOutboxEntry(entry)'));
      expect(replay, contains("_cursor = wire['cursor']! as String;"));
      expect(replay, isNot(contains('_apply(')));
      expect(replay, isNot(contains("op == 'evict'")));
      expect(replay, isNot(contains('_requireOpen')));
    });
  });

  // #2168 behavioral: the emitted JSONL backend replays a legacy outbox row
  // (no attemptCount) instead of bricking open(). Fails on the unfixed emitter.
  group('DurableStorageFactory jsonl legacy outbox row (#2168, runtime)', () {
    late Directory sandbox;

    setUpAll(() async => sandbox = await _materializeJsonlSandbox());

    tearDownAll(() async {
      if (await sandbox.exists()) await sandbox.delete(recursive: true);
    });

    test('a legacy outbox row lacking attemptCount replays instead of bricking open()', () async {
      final driver = File(
        p.join(sandbox.path, 'test', 'issue_2168_outbox_legacy_test.dart'),
      );
      await driver.create(recursive: true);
      await driver.writeAsString(_outboxLegacyDriverSource);
      final result = await Process.run(Platform.resolvedExecutable, [
        'test',
        '--reporter=expanded',
        'test/issue_2168_outbox_legacy_test.dart',
      ], workingDirectory: sandbox.path);
      expect(
        result.exitCode,
        0,
        reason:
            'the emitted JSONL backend bricked on a legacy outbox row (or the '
            'driver failed) — the unfixed emitter should fail here:\n'
            'STDOUT:\n${result.stdout}\nSTDERR:\n${result.stderr}',
      );
    });
  });
}
