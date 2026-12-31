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

// ---------------------------------------------------------------------------
// Issue #2126: the JSONL replay must stream instead of reading the whole file.
// The behavioral legs materialize the emitted JSONL split into a sandbox and
// run it, exactly like the release gate in durable_storage_factory_test.dart,
// so they exercise the real emitted class (not a string match).
// ---------------------------------------------------------------------------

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

/// Materializes the emitted JSONL split (root + parts) into a sandbox package
/// with path overrides to the resolved `zuraffa_core` / `zorphy_annotation`,
/// runs `pub get`, and returns the sandbox root.
Future<Directory> _materializeJsonlSandbox() async {
  final coreRoot = _resolvedPackageRoot('zuraffa_core');
  if (coreRoot == null) {
    throw StateError('zuraffa_core package root not resolvable');
  }
  final annotationRoot = _resolvedPackageRoot('zorphy_annotation');
  if (annotationRoot == null) {
    throw StateError('zorphy_annotation package root not resolvable');
  }
  final tempRoot = await Directory.systemTemp.createTemp('jsonl_streaming_');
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
  final pubGet = await Process.run(Platform.resolvedExecutable, <String>[
    'pub',
    'get',
  ], workingDirectory: tempRoot.path);
  if (pubGet.exitCode != 0) {
    throw StateError(
      'dart pub get failed in the streaming sandbox:\n${pubGet.stderr}',
    );
  }
  return tempRoot;
}

/// The generated sandbox test: proves the emitted JSONL replay streams — an
/// invalid-UTF-8 record surfaces `AppFailure.storage` with
/// `storage.corrupt_record` (not a raw `FormatException`), and a torn tail is
/// still discarded on replay and rewritten away so the next append does not
/// brick the store.
String _buildStreamingReplayHarnessSource() => r'''
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zfa_jsonl_split_gate/jsonl_durable_storage.dart';

void main() {
  group('jsonl streaming replay (issue #2126)', () {
    late Directory dir;
    late File storeFile;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('jsonl_streaming_');
      storeFile = File('${dir.path}/store.jsonl');
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    Future<void> writeTask(String id) async {
      final store = await JsonlDurableStorage.open(storeFile);
      final now = DateTime.now().millisecondsSinceEpoch;
      await store.tryAcquire(ZfaTaskRecord(
        taskId: id,
        taskName: id,
        taskVersion: 1,
        status: ZfaTaskStatus.running,
        initialWireInput: const {},
        ownerId: 'o1',
        leaseExpiresAtMillis: now + 60000,
      ), nowMillis: now);
      await store.close();
    }

    test('invalid UTF-8 surfaces AppFailure.storage storage.corrupt_record',
        () async {
      await writeTask('keep');
      // One valid write, then bytes that are not valid UTF-8 (raw, via an
      // IOSink: RandomAccessFile has no bulk byte write).
      final sink = storeFile.openWrite(mode: FileMode.append);
      sink.add(<int>[0xFF, 0xFE, 0x00, 0xFF]);
      await sink.flush();
      await sink.close();

      await expectLater(
        JsonlDurableStorage.open(storeFile),
        throwsA(isA<AppFailure>().having(
          (e) => e.code,
          'code',
          'storage.corrupt_record',
        )),
      );
    });

    test('a torn tail is discarded on replay and rewritten away', () async {
      await writeTask('committed');
      final handle = await storeFile.open(mode: FileMode.append);
      await handle.writeString('{"kind":"task","op":"upsert","id":"torn","wi');
      await handle.close();

      final reopened = await JsonlDurableStorage.open(storeFile);
      expect(await reopened.loadTask('committed'), isNotNull);
      expect(await reopened.loadTask('torn'), isNull); // torn tail discarded
      await reopened.close();

      // The torn line left the file: a fresh open + append must not brick it.
      final raw = await storeFile.readAsString();
      expect(raw, contains('"id":"committed"'));
      expect(raw, isNot(contains('torn')));

      final after = await JsonlDurableStorage.open(storeFile);
      final now = DateTime.now().millisecondsSinceEpoch;
      await after.tryAcquire(ZfaTaskRecord(
        taskId: 'after',
        taskName: 'after',
        taskVersion: 1,
        status: ZfaTaskStatus.running,
        initialWireInput: const {},
        ownerId: 'o1',
        leaseExpiresAtMillis: now + 60000,
      ), nowMillis: now);
      await after.close();
      final final2 = await JsonlDurableStorage.open(storeFile);
      expect(await final2.loadTask('after'), isNotNull);
      await final2.close();
    });
  });
}
''';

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
      // #2168: outbox rows decode via the tolerant decoder on the SQLite arm
      // too, so a legacy row lacking attemptCount replays instead of bricking
      // open(); the strict raw fromWire must be gone (sibling: both-arms test
      // in durable_storage_engine_apply_emitters_test.dart).
      expect(apply, contains('zfaDecodeOutboxEntry(wire)'));
      expect(apply, isNot(contains('ZfaOutboxEntry.fromWire(wire)')));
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

    test('the SQLite facade carries no _requireOpen; its close-guard is serialized refusing closed (#2119)', () {
      final sqliteFiles = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      final sqliteTaskRecords =
          sqliteFiles['sqlite_durable_storage/task_records.dart']!;
      // #2119: the _lockReleased _requireOpen is unreachable on SQLite — the
      // close-guard is serialized's closed refusal (the #825 guarantee), so
      // the method, the _lockReleased field and the sqlite close setter are
      // all JSONL-only. The #2010 _apply op-split (SQLite _apply carries only
      // replayable ops) is enforced by the dedicated lean-ops test above.
      expect(sqliteTaskRecords, isNot(contains('_requireOpen')));
      // The _lockReleased field is JSONL-only too (#2119) — leaving it in the
      // SQLite facade would be an unused field (--fatal-infos gate).
      expect(sqliteTaskRecords, isNot(contains('_lockReleased')));
      // The #825 close-guard survives as serialized's closed refusal, emitted
      // once in the shared projection core (zuraffa_codegen#2282).
      expect(sqliteTaskRecords, contains('serialized('));
      expect(sqliteFiles['durable_shared.dart']!, contains('if (closed)'));

      final jsonlFiles = const DurableStorageFactory()
          .emitJsonlDurableStorageFiles();
      final jsonlTaskRecords =
          jsonlFiles['jsonl_durable_storage/task_records.dart']!;
      // JSONL keeps the guard and the _lockReleased field.
      expect(jsonlTaskRecords, contains('_requireOpen'));
      expect(jsonlTaskRecords, contains('_lockReleased'));
    });
  });

  group('JSONL replay streaming (issue #2126)', () {
    late Map<String, String> jsonlFiles;
    late String jsonlSource;

    setUpAll(() {
      jsonlFiles = const DurableStorageFactory().emitJsonlDurableStorageFiles();
      jsonlSource = jsonlFiles.values.join('\n');
    });

    test('AC1: the emitted JSONL never calls _file.readAsString() or '
        "content.split('\\n')", () {
      expect(jsonlSource, isNot(contains('readAsString')));
      expect(jsonlSource, isNot(contains("content.split('\\n')")));
    });

    test('AC2: the replay streams via openRead + Utf8Decoder() + LineSplitter '
        'and consumes it with an await for (1-line lookahead)', () {
      expect(jsonlSource, contains('openRead()'));
      // The decoder keeps the strict default: allowMalformed defaults to
      // false, so passing it would be `avoid_redundant_argument_values`
      // under the emitted app's `--fatal-infos` gate (zuraffa_codegen#2548).
      expect(jsonlSource, contains('const Utf8Decoder()'));
      expect(jsonlSource, isNot(contains('allowMalformed')));
      expect(jsonlSource, contains('LineSplitter()'));
      expect(jsonlSource, contains('await for (final line in'));
    });

    test('AC3 (emitted): the replay maps the stream FormatException to '
        'AppFailure.storage storage.corrupt_record with an invalid-UTF-8 '
        'message', () {
      expect(jsonlSource, contains('invalid UTF-8'));
      expect(jsonlSource, contains("code: 'storage.corrupt_record'"));
    });

    test(
      'AC3/AC4 (behavioral): invalid UTF-8 throws AppFailure.storage '
      'storage.corrupt_record; a torn tail is discarded and rewritten',
      () async {
        final sandbox = await _materializeJsonlSandbox();
        addTearDown(() async {
          if (await sandbox.exists()) await sandbox.delete(recursive: true);
        });
        final runnerTestFile = File(
          p.join(sandbox.path, 'test', 'streaming_replay_gate_test.dart'),
        );
        await runnerTestFile.create(recursive: true);
        await runnerTestFile.writeAsString(
          _buildStreamingReplayHarnessSource(),
        );
        final testResult = await Process.run(
          Platform.resolvedExecutable,
          <String>[
            'test',
            '--reporter=expanded',
            'test/streaming_replay_gate_test.dart',
          ],
          workingDirectory: sandbox.path,
        );
        expect(
          testResult.exitCode,
          0,
          reason:
              'emitted JSONL streaming replay failed:\n'
              'STDOUT:\n${testResult.stdout}\n'
              'STDERR:\n${testResult.stderr}',
        );
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}
