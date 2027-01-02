import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

// Regression test for #2125: `JsonlDurableStorage._rewrite` must write through a
// UNIQUE temp file (isolate tag + sequence) and clean it up in a `finally` that
// never masks the original error. Before the fix it used a fixed `<file>.tmp`,
// so concurrent rewrites of the same store collided on the temp name and a failed
// rename left `.tmp` debris behind.
//
// These are content assertions on the GENERATED source — the generator is what
// changed, so pinning the emitted text is what guards the fix. The runtime
// behaviour (a torn tail driving `_rewrite` and leaving no debris / intact store)
// is exercised end-to-end by the sandbox tests in `durable_storage_factory_test.dart`.
void main() {
  group('DurableStorageFactory jsonl _rewrite temp-file fix (#2125)', () {
    late String single;
    late String splitAll;

    setUpAll(() {
      single = const DurableStorageFactory().emitJsonlDurableStorage();
      final files = const DurableStorageFactory()
          .emitJsonlDurableStorageFiles();
      splitAll = files.values.join('\n');
    });

    test('uses a UNIQUE temp name (isolate tag + sequence), not a fixed .tmp', () {
      // The buggy form: a fixed temp name that concurrent rewrites collide on.
      expect(single, isNot(contains(r"File('${_file.path}.tmp')")));

      // The fixed form: unique per rewrite via the library-private statics.
      expect(
        single,
        contains(r'${_file.path}.$_rewriteIsolateTag.${_rewriteSeq++}.tmp'),
      );
      expect(single, contains(r'$_rewriteIsolateTag'));
      expect(single, contains(r'${_rewriteSeq++}'));
    });

    test(
      'cleans up the temp file in a finally and never masks the original error',
      () {
        // Structural ordering inside the emitted `_rewrite`:
        //   unique tmp -> write+rename in try -> delete in finally -> swallow FS error
        final tmpIdx = single.indexOf(r'${_file.path}.$_rewriteIsolateTag');
        final renameIdx = single.indexOf(r'await tmp.rename(_file.path);');
        final deleteIdx = single.indexOf(
          'if (await tmp.exists()) {\n'
          '            await tmp.delete();\n'
          '          }',
        );
        final commentIdx = single.indexOf(
          'never mask the rewrite/rename failure',
        );

        expect(tmpIdx, greaterThan(0), reason: 'unique temp name missing');
        expect(
          renameIdx,
          greaterThan(tmpIdx),
          reason: 'rename not in the rewrite unit',
        );
        expect(
          deleteIdx,
          greaterThan(renameIdx),
          reason: 'temp cleanup missing after the rename',
        );
        expect(
          commentIdx,
          greaterThan(deleteIdx),
          reason: 'no-mask suppression comment not adjacent to the cleanup',
        );
        expect(single, contains(r'on FileSystemException'));
      },
    );

    test('declares the rewrite statics in the emitted single-file library', () {
      expect(
        single,
        contains(r'final int _rewriteIsolateTag = identityHashCode(Object());'),
      );
      expect(single, contains(r'int _rewriteSeq = 0;'));
    });

    test(
      'the split emission carries the same temp-file fix (behavior parity)',
      () {
        // The shared `_jsonlRewriteBody` feeds both the flat single-file class and
        // the split mixin; both must get the fix or the paths drift.
        expect(splitAll, isNot(contains(r"File('${_file.path}.tmp')")));
        expect(
          splitAll,
          contains(r'${_file.path}.$_rewriteIsolateTag.${_rewriteSeq++}.tmp'),
        );
        expect(
          splitAll,
          contains(
            'if (await tmp.exists()) {\n'
            '            await tmp.delete();\n'
            '          }',
          ),
        );
        expect(splitAll, contains('never mask the rewrite/rename failure'));
      },
    );
  });

  // Issue #2168: the SQLite savepoint must wrap ROLLBACK TO/RELEASE in its own
  // nested try/on Object so a savepoint SQLite already auto-rolled-back on
  // SQLITE_FULL/SQLITE_IOERR cannot throw `no such savepoint` and mask the
  // original storage failure. The live SQLite savepoint is `durable_compact`
  // (`_deleteRowsById`, #2283); SQLite no longer emits the six-table rewrite.
  group('DurableStorageFactory sqlite savepoint guard (#2168)', () {
    test('ROLLBACK TO/RELEASE are guarded by a nested try/on Object', () {
      final sqlite = const DurableStorageFactory().emitSqliteDurableStorage();
      final start = sqlite.indexOf('SAVEPOINT durable_compact');
      expect(
        start,
        greaterThan(0),
        reason: 'emitted sqlite lacks the compaction savepoint',
      );
      final rethrowIdx = sqlite.indexOf('rethrow;', start);
      expect(
        rethrowIdx,
        greaterThan(start),
        reason: 'emitted sqlite savepoint lacks its rethrow',
      );
      final region = sqlite.substring(start, rethrowIdx);
      // The outer `on Object` plus the inner guard that swallows an
      // already-auto-rolled-back savepoint. Pre-fix there was only ONE `on Object`.
      expect(
        RegExp(r'\bon Object\s*\{').allMatches(region).length,
        2,
        reason: 'the rollback/release must be wrapped in a nested try/on Object guard',
      );
      expect(region, contains("_db.execute('ROLLBACK TO durable_compact');"));
      expect(region, contains("_db.execute('RELEASE durable_compact');"));
      // The nested guard must actually wrap the rollback: a `try {` opens
      // inside the outer on Object before the ROLLBACK TO executes.
      final outerOn = region.indexOf('} on Object {');
      final nestedTry = region.indexOf('try {', outerOn);
      final rollback = region.indexOf(
        "_db.execute('ROLLBACK TO durable_compact');",
      );
      expect(
        nestedTry,
        greaterThan(outerOn),
        reason: 'no nested guard opens after the outer on Object',
      );
      expect(
        rollback,
        greaterThan(nestedTry),
        reason: 'ROLLBACK TO must run inside the nested guard',
      );
    });
  });

  // Issue #2281 regression: a crash-truncated trailing line that happens to
  // parse as valid JSON (e.g. `123`) must be discarded as a torn tail on
  // reopen, while a non-Map line before the last content line must still fail
  // closed with storage.corrupt_record. The driver runs the EMITTED jsonl
  // backend for real (materialized in a throwaway package), not a copy.
  group('issue #2281 replay torn-tail (runtime, emitted code)', () {
    late Directory sandbox;

    setUpAll(() async => sandbox = await _materializeJsonlSandbox());

    tearDownAll(() async {
      if (await sandbox.exists()) await sandbox.delete(recursive: true);
    });

    test('trailing 123 discarded as torn tail; mid-file 123 still corrupt_record', () async {
      final driver = File(
        p.join(sandbox.path, 'test', 'issue_2281_replay_test.dart'),
      );
      await driver.create(recursive: true);
      await driver.writeAsString(_issue2281DriverSource);
      final result = await Process.run(Platform.resolvedExecutable, <String>[
        'test',
        '--reporter=expanded',
        'test/issue_2281_replay_test.dart',
      ], workingDirectory: sandbox.path);
      expect(
        result.exitCode,
        0,
        reason:
            'issue #2281 driver failed — the unfixed emitter should fail here '
            '(a trailing 123 must not throw storage.corrupt_record):\n'
            'STDOUT:\n${result.stdout}\nSTDERR:\n${result.stderr}',
      );
    });
  });

  group('issue #2740 commitMetadata retention (runtime, emitted code)', () {
    late Directory sandbox;

    setUpAll(() async => sandbox = await _materializeJsonlSandbox());

    tearDownAll(() async {
      if (await sandbox.exists()) await sandbox.delete(recursive: true);
    });

    test('a caller map mutated after markCommitted does not corrupt the '
        're-emitted commit envelope (issue #2740)', () async {
      final driver = File(
        p.join(sandbox.path, 'test', 'issue_2740_retention_test.dart'),
      );
      await driver.create(recursive: true);
      await driver.writeAsString(_issue2740DriverSource);
      final result = await Process.run(Platform.resolvedExecutable, <String>[
        'test',
        '--reporter=expanded',
        'test/issue_2740_retention_test.dart',
      ], workingDirectory: sandbox.path);
      expect(
        result.exitCode,
        0,
        reason:
            'issue #2740 driver failed — the unfixed emitter retains the '
            'caller map by reference, so the re-emitted commit envelope '
            'carries the mutated metadata:\n'
            'STDOUT:\n${result.stdout}\nSTDERR:\n${result.stderr}',
      );
    });
  });
}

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
  final root = await Directory.systemTemp.createTemp('zfa_2281_');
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
    'name: zfa_2281_gate\n'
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

/// The driver, run inside the sandbox against the EMITTED backend.
const String _issue2281DriverSource = r'''
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zfa_2281_gate/jsonl_durable_storage.dart';

/// Appends [rec] to a fresh store in [dir] and returns the single envelope
/// line the store wrote, so a test can embed a known-good line mid-file.
Future<String> _appendOneLine(
  Directory dir,
  String name,
  ZfaWalRecord rec,
) async {
  final file = File('${dir.path}/$name');
  final storage = await JsonlDurableStorage.open(file);
  await (storage as ZfaJournalStorage).append(rec);
  await storage.close();
  return (await file.readAsString()).trim();
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('zfa_2281_'));
  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('trailing valid-JSON non-Map line (123) is discarded as torn tail',
      () async {
    final store = File('${dir.path}/trailing.jsonl');
    final first = await JsonlDurableStorage.open(store);
    await (first as ZfaJournalStorage).append(
      ZfaWalRecord(
        sequence: 1,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-1',
        status: ZfaWalStatus.committed,
      ),
    );
    await first.close();

    // A crash-truncated tail that IS valid JSON but not an envelope object.
    await store.writeAsString('123\n', mode: FileMode.append);

    // Must reopen cleanly and replay the committed record (not corrupt).
    final reopened = await JsonlDurableStorage.open(store);
    final records = await (reopened as ZfaJournalStorage).readAll();
    expect(records.map((r) => r.sequence).toList(), <int>[1]);
    await reopened.close();

    // The tear must leave the file, so a later append does not land in it and
    // a subsequent reopen stays clean.
    final second = await JsonlDurableStorage.open(store);
    await (second as ZfaJournalStorage).append(
      ZfaWalRecord(
        sequence: 2,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-2',
        status: ZfaWalStatus.committed,
      ),
    );
    await second.close();
    final third = await JsonlDurableStorage.open(store);
    expect(
      (await (third as ZfaJournalStorage).readAll()).map((r) => r.sequence).toList(),
      <int>[1, 2],
    );
    await third.close();
  });

  test('mid-file valid-JSON non-Map line (123) still throws storage.corrupt_record',
      () async {
    final line1 = await _appendOneLine(
      dir,
      'a.jsonl',
      ZfaWalRecord(
        sequence: 1,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-1',
        status: ZfaWalStatus.committed,
      ),
    );
    final line2 = await _appendOneLine(
      dir,
      'b.jsonl',
      ZfaWalRecord(
        sequence: 2,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-2',
        status: ZfaWalStatus.committed,
      ),
    );
    final store = File('${dir.path}/mid.jsonl');
    await store.writeAsString('$line1\n123\n$line2\n');

    Object? caught;
    try {
      await JsonlDurableStorage.open(store);
    } catch (e) {
      caught = e;
    }
    expect(caught, isNotNull, reason: 'a mid-file non-Map line must throw');
    expect(
      (caught as dynamic).code,
      'storage.corrupt_record',
      reason: 'a mid-file non-Map line must still fail closed',
    );
  });
}
''';

/// The #2740 driver, run inside the sandbox against the EMITTED backend:
/// commits a metadata map, mutates the caller's map after the call returns,
/// forces a rewrite (compactThrough re-emits every journal entry from the
/// in-memory maps), and asserts the re-emitted commit envelope still carries
/// the ORIGINAL snapshot. Red on the unfixed emitter (it stores the caller's
/// map by reference), green after the copy fix.
const String _issue2740DriverSource = r'''
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zfa_2281_gate/jsonl_durable_storage.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('zfa_2740_'));
  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('commitMetadata is retained as a snapshot across a rewrite', () async {
    final store = File('${dir.path}/retention.jsonl');
    final storage = await JsonlDurableStorage.open(store);
    final journal = storage as ZfaJournalStorage;

    final meta = <String, Object?>{'a': 1};
    await journal.append(ZfaWalRecord(
      sequence: 1,
      intentName: 'CheckoutOrder',
      intentDigest: 'digest-1',
      status: ZfaWalStatus.pending,
    ));
    await journal.markCommitted('wal-1-digest-1', commitMetadata: meta);
    // The caller mutates the map AFTER the call returned — the retention
    // contract: the stored metadata must be a snapshot, not the caller's map.
    meta['a'] = 2;

    // compactThrough(0) rewrites the whole log, re-emitting the commit
    // envelope from the retained in-memory metadata entry.
    await journal.compactThrough(0);
    await storage.close();

    final lines = (await store.readAsString())
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    final reEmit = <String>[];
    for (final line in lines) {
      final env = jsonDecode(line) as Map<String, Object?>;
      if (env['kind'] == 'wal' &&
          env['op'] == 'commit' &&
          env['id'] == 'wal-1-digest-1') {
        final wire = env['wire'] as Map<String, Object?>;
        final cm = wire['commitMetadata'];
        if (cm != null) reEmit.add(jsonEncode(cm));
      }
    }
    stdout.writeln('REEMIT=${reEmit.join('|')}');
    expect(
      reEmit,
      isNotEmpty,
      reason: 'a re-emitted commit envelope is expected after the rewrite',
    );
    expect(
      reEmit,
      contains('{"a":1}'),
      reason: 'the re-emitted commit envelope must carry the ORIGINAL '
          'metadata snapshot, not the mutated caller map',
    );
    expect(
      reEmit,
      isNot(contains('{"a":2}')),
      reason: 'the mutated caller map must not reach the re-emitted envelope',
    );
  });
}
''';
