import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';

import '../../../support/zuraffa_core_gate.dart';

void main() {
  group('DurableStorageFactory journal emitters', () {
    test('emit the journal, outbox and cursor seams', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('readAll'));
      expect(source, contains('enqueue'));
      expect(source, contains('loadCursor'));
      expect(source, contains('saveCursor'));
    });

    test('emitted compactThrough retains pending records and markCommitted '
        'persists commitMetadata through a commit envelope', () {
      final factory = const DurableStorageFactory();
      final source = factory.emit(
        DurableStorageBackend.jsonl,
        coreVersion: 'unversioned',
      );
      // Generated code is dart-formatted, so whitespace is not stable: collapse
      // it before asserting on a predicate or an envelope string.
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      // compactThrough retains PENDING records at or below the boundary (the
      // #2335/#2093 crash-recovery fix) while still compacting COMMITTED ones
      // there. 07fe6fb0 dropped pending to force a drop-all contract; the
      // pending predicate is re-retained, so the emitted source must carry it.
      expect(
        normalized,
        contains('r.status != ZfaWalStatus.pending'),
        reason:
            'compactThrough does not retain pending records: '
            '${_fragment(normalized, 'final doomed')}',
      );
      expect(
        normalized,
        contains('r.sequence <= sequenceNumber'),
        reason: 'compactThrough is not inclusive through sequenceNumber',
      );
      // markCommitted must persist commitMetadata on a dedicated commit
      // envelope rather than dropping it into an upsert of the record wire.
      expect(
        normalized,
        contains("'commit'"),
        reason: 'markCommitted emits no dedicated commit envelope',
      );
      expect(
        normalized,
        contains('commitMetadata'),
        reason: 'markCommitted does not thread commitMetadata into the log',
      );
    });

    test('generated JsonlDurableStorage retains pending records across '
        'compactThrough and persists commitMetadata through a rewrite + '
        'reopen', () async {
      final emitted = const DurableStorageFactory().emit(
        DurableStorageBackend.jsonl,
        coreVersion: 'unversioned',
      );
      final out = await _runEmittedLibrary(emitted, _driver);

      // Criterion 1: compaction retains pending records at or below the boundary
      // and still drops committed ones there (zuraffa_codegen#2335/#2093).
      // wal-1 (pending, seq1) is retained; wal-2 (committed, seq2) is compacted
      // away; wal-3 (seq3, above the boundary) is kept.
      expect(
        out,
        contains('SCENARIO_A:wal-1-d1:pending'),
        reason: 'pending record below the boundary was dropped\n$out',
      );
      expect(
        out,
        isNot(contains('wal-2-d2')),
        reason:
            'committed record below the boundary was retained (should be '
            'compacted)\n$out',
      );
      expect(
        out,
        contains('wal-3-d3:pending'),
        reason: 'the record above the compact boundary was dropped\n$out',
      );
      // Criterion 2: the commit envelope carrying commitMetadata survives the
      // rewrite compactThrough performs, and replay still decodes cleanly.
      expect(
        out,
        contains('SCENARIO_B_FILE_META:yes'),
        reason: 'commitMetadata was not persisted through the rewrite\n$out',
      );
      expect(
        out,
        contains('SCENARIO_B_FILE_META2:yes'),
        reason:
            'replay did not restore commitMetadata into the model '
            '(a second rewrite drops it)\n$out',
      );
      expect(
        out,
        contains('SCENARIO_B:wal-500-d1:committed'),
        reason: 'replayed record is not committed\n$out',
      );
      // Criterion 3 (review finding): a null re-commit must clear commitMetadata,
      // and the clear must survive replay (reopen) and a rewrite — the stale
      // marker must be gone from the rewritten log (a stale model would
      // re-emit it).
      expect(
        out,
        contains('SCENARIO_C_FILE_META:no'),
        reason:
            'stale commitMetadata survived a null re-commit + reopen + '
            'rewrite (marker re-emitted)\n$out',
      );
    });

    test(
      'behavioral (SQLite sibling, #2335): compaction retains pending rows at '
      'or below the boundary and still drops committed ones there',
      () async {
        final sqliteLibrary = const DurableStorageFactory().emit(
          DurableStorageBackend.sqlite,
          coreVersion: 'unversioned',
        );
        final out =
            await _runEmittedLibrary(sqliteLibrary, _sqliteDriver,
                libFileName: 'sqlite.g.dart');
        // Pending below the boundary is retained; a committed row below it is
        // compacted away; the row above the boundary is kept. The SQLite backend
        // must agree with the JSONL backend on the re-retained contract.
        expect(
          out,
          contains('SCENARIO_A:wal-1-d1:pending'),
          reason: 'pending sqlite row below the boundary was dropped\n$out',
        );
        expect(
          out,
          isNot(contains('wal-2-d2')),
          reason: 'committed sqlite row below the boundary was retained\n$out',
        );
        expect(
          out,
          contains('wal-3-d3:pending'),
          reason: 'sqlite row above the boundary was dropped\n$out',
        );
      },
    );

    test('fault injection (#2704 items 3/4/5): a failed append/rewrite keeps '
        'commit metadata and a replacement upsert is not replayed as committed', () async {
      // Item 3 (append fails -> metadata survives): the null re-commit's
      // metadata removal sits AFTER the successful append, so a failing append
      // leaves it. Item 4 (rewrite fails -> metadata survives): the prune sits
      // AFTER the rename, so a failed rewrite leaves it for a later rewrite to
      // re-emit. Item 5 (replacement upsert -> no stale commit envelope): the
      // replacement upsert clears the metadata after its successful append, so
      // the rewrite emits only the pending upsert and reopen stays pending.
      final jsonlLibrary = const DurableStorageFactory().emit(
        DurableStorageBackend.jsonl,
        coreVersion: 'unversioned',
      );
      final out = await _runEmittedLibrary(jsonlLibrary, _faultInjectionDriver);
      expect(
        out,
        contains('SCENARIO_D_THREW:yes'),
        reason: 'the injected append failure did not fire (vacuous test)\n$out',
      );
      expect(
        out,
        contains('SCENARIO_E_THREW:yes'),
        reason:
            'the injected rewrite failure did not fire (vacuous test)\n$out',
      );
      expect(
        out,
        contains('SCENARIO_D_M1:yes'),
        reason:
            'an unrelated commit envelope was lost across a failed append\n$out',
      );
      expect(
        out,
        contains('SCENARIO_D_M2:yes'),
        reason:
            'a null re-commit with a failing append dropped its commit '
            'metadata (item 3 regression)\n$out',
      );
      expect(
        out,
        contains('SCENARIO_E_ME:yes'),
        reason:
            'a failed rewrite pruned commit metadata that a later rewrite '
            'needed (item 4 regression)\n$out',
      );
      expect(
        out,
        contains('SCENARIO_F_STATUS:pending'),
        reason:
            'a replacement upsert was replayed as committed by a retained '
            'rewrite/reopen (item 5 regression)\n$out',
      );
      expect(
        out,
        contains('SCENARIO_F_META:no'),
        reason:
            'the rewritten log still carries the stale commit envelope of a '
            'replaced record (item 5 regression)\n$out',
      );
    });

    test(
      'behavioral (#2704 item 1): evicting the LRU watcher freezes its signal '
      'instead of disposing it',
      () async {
        final ops = const CapabilityFactory().emit(coreVersion: '8.0.0-dev.5');
        final kv = ops.firstWhere(
          (o) =>
              o.path ==
              'lib/src/data/providers/file_key_value_store_provider.dart',
        );
        final out = await _runEmittedLibrary(
          kv.content!,
          _kvBehavioralDriver,
          packageName: 'zcg_kv_fixture',
          libFileName: 'kv.dart',
        );
        expect(
          out,
          contains('SCENARIO_KV_SEEDED:yes'),
          reason: 'the seed did not publish the value into the signal\n$out',
        );
        expect(
          out,
          contains('SCENARIO_KV_FROZEN:yes'),
          reason:
              'the evicted LRU watcher was disposed/fenced instead of freezing its '
              'last published value (item 1 regression)\n$out',
        );
      },
    );
  });
}

/// Materializes [library] into a throwaway package and runs [driverSource]
/// against it, returning stdout. The driver executes the EMITTED code for
/// real (never a copy); faults are injected on its own data files. Skips
/// when the core package root is not resolvable, like the behavioral gates.
Future<String> _runEmittedLibrary(
  String library,
  String driverSource, {
  String packageName = 'zcg_durable_journal_fixture',
  String libFileName = 'durable.g.dart',
}) async {
  final coreRoot = zuraffaCorePackageRoot();
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json: '
      'the behavioral journal gate needs the resolved dependency',
    );
    return '';
  }
  final zorphyAnnotationRoot = resolvedPackageRoot('zorphy_annotation');
  if (zorphyAnnotationRoot == null) {
    markTestSkipped(
      'zorphy_annotation package root not resolvable from '
      'package_config.json: the behavioral journal gate needs it',
    );
    return '';
  }

  final temp = Directory.systemTemp.createTempSync('zcg_emitted_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });
  File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
    'name: $packageName\n'
    'publish_to: none\n'
    'environment:\n  sdk: ^3.9.0\n'
    'dependencies:\n'
    '  sqlite3: ^3.0.0\n'
    '  zorphy_annotation: ^3.0.3\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n'
    'dependency_overrides:\n'
    '  zorphy_annotation:\n'
    '    path: ${zorphyAnnotationRoot.path}\n',
  );
  File(p.join(temp.path, 'lib', libFileName))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(library);
  File(p.join(temp.path, 'bin', 'main.dart'))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(driverSource);

  final run = await Process.run(Platform.resolvedExecutable, <String>[
    'run',
    p.join(temp.path, 'bin', 'main.dart'),
    temp.path,
  ], workingDirectory: temp.path);
  expect(run.exitCode, 0, reason: 'emitted driver failed:\n${run.stderr}');
  return run.stdout as String;
}

/// Drives the GENERATED JsonlDurableStorage across the reported data-loss
/// bugs.
///
/// Scenario A: three records at or below compactThrough(2) — two pending and
/// one committed — the pending ones are RETAINED and the committed one is
/// dropped, inclusive through the boundary (the shared contract; both backends
/// apply the status filter, so neither drops pending rows). Scenario B: one
/// pending record committed with
/// commitMetadata, then a compactThrough that forces a rewrite, then a
/// fresh-process reopen — the commit envelope must carry the metadata and
/// replay must decode cleanly. b1 is committed and sits above the compact
/// boundary, so compaction retains it while the rewrite exercises the
/// metadata re-emission. Scenario C: a null re-commit must clear
/// commitMetadata, and the clear must survive replay (reopen) and a rewrite.
const String _driver = r'''
import 'dart:io';

import 'package:zcg_durable_journal_fixture/durable.g.dart';
import 'package:zuraffa_core/durable.dart';

ZfaWalRecord _rec(String id, int sequence, String digest) => ZfaWalRecord(
      sequence: sequence,
      intentName: 'intent-$id',
      intentDigest: digest,
      wirePayload: {'id': id},
      replaySafe: false,
      status: ZfaWalStatus.pending,
    );

String _snap(List<ZfaWalRecord> records) => records
    .map((r) => '${r.recordId}:${r.status.name}')
    .join(' ');

Future<void> main(List<String> args) async {
  final root = Directory(args[0]);

  // Scenario A: compaction RETAINS pending records at or below the boundary
  // and still DROPS committed ones there (zuraffa_codegen#2335 / #2093).
  // a1 = pending seq1 (retained), a2 = committed seq2 (dropped), a3 = pending
  // seq3 above the boundary (kept).
  final fileA = File('${root.path}/a.jsonl');
  final storeA = await JsonlDurableStorage.open(fileA);
  final a1 = _rec('a1', 1, 'd1');
  final a2 = _rec('a2', 2, 'd2');
  final a3 = _rec('a3', 3, 'd3');
  await storeA.append(a1);
  await storeA.append(a2);
  await storeA.append(a3);
  await storeA.markCommitted(a2.recordId); // committed, seq2 <= boundary
  await storeA.compactThrough(2);
  final aSnap = _snap(await storeA.readAll());
  stdout.writeln('SCENARIO_A:$aSnap');
  stdout.writeln(
    'SCENARIO_A_COUNT:${aSnap.isEmpty ? 0 : aSnap.split(' ').length}',
  );
  await storeA.close();

  // Scenario B: markCommitted must persist commitMetadata, and a rewrite
  // (compactThrough past the low records, retaining b1's high sequence) must
  // re-emit it; a fresh reopen replays the log cleanly with the record
  // committed. b1 is committed, so compaction must retain it: it sits above
  // the compactThrough boundary, and only the rewrite (not the doom) exercises
  // the metadata re-emission.
  final fileB = File('${root.path}/b.jsonl');
  final storeB = await JsonlDurableStorage.open(fileB);
  final b1 = _rec('b1', 500, 'd1');
  await storeB.append(b1);
  await storeB.markCommitted(
    b1.recordId,
    commitMetadata: {'marker': 'meta-xyz-2093'},
  );
  await storeB.compactThrough(2); // forces _rewrite, retains b1 (seq 500 > 2)
  await storeB.close();
  final fileContents = fileB.readAsStringSync();
  stdout.writeln(
    'SCENARIO_B_FILE_META:${fileContents.contains('meta-xyz-2093') ? 'yes' : 'no'}',
  );
  final storeB2 = await JsonlDurableStorage.open(fileB);
  stdout.writeln('SCENARIO_B:${_snap(await storeB2.readAll())}');
  // Second rewrite after the fresh reopen: the commit envelope must have been
  // restored into the model by replay, or this rewrite drops the metadata
  // again — proving replay restored it, not just that the first rewrite
  // re-emitted it.
  await storeB2.compactThrough(2);
  await storeB2.close();
  final secondContents = fileB.readAsStringSync();
  stdout.writeln(
    'SCENARIO_B_FILE_META2:'
    '${secondContents.contains('meta-xyz-2093') ? 'yes' : 'no'}',
  );

  // Scenario C: a null re-commit must clear commitMetadata, and the clear
  // must survive replay (reopen) and a rewrite — the stale marker must not
  // re-emit.
  final fileC = File('${root.path}/c.jsonl');
  final storeC = await JsonlDurableStorage.open(fileC);
  final c1 = _rec('c1', 900, 'd1');
  await storeC.append(c1);
  await storeC.markCommitted(
    c1.recordId,
    commitMetadata: {'marker': 'meta-stale-2093'},
  );
  await storeC.markCommitted(c1.recordId, commitMetadata: null); // null re-commit
  await storeC.close();
  final storeC2 = await JsonlDurableStorage.open(fileC); // reopen: replay must clear
  await storeC2.compactThrough(2); // forces rewrite; stale metadata would re-emit
  await storeC2.close();
  final fileContentsC = fileC.readAsStringSync();
  stdout.writeln(
    'SCENARIO_C_FILE_META:'
    '${fileContentsC.contains('meta-stale-2093') ? 'yes' : 'no'}',
  );
}
''';

/// Drives the GENERATED SqliteDurableStorage through the same re-retained
/// compactThrough contract as the JSONL driver (#2335/#2093): pending rows at
/// or below the boundary survive, committed rows there are compacted away.
const String _sqliteDriver = r'''
import 'dart:io';

import 'package:zcg_durable_journal_fixture/sqlite.g.dart';
import 'package:zuraffa_core/durable.dart';

ZfaWalRecord _rec(String id, int sequence, String digest) => ZfaWalRecord(
      sequence: sequence,
      intentName: 'intent-$id',
      intentDigest: digest,
      wirePayload: {'id': id},
      replaySafe: false,
      status: ZfaWalStatus.pending,
    );

String _snap(List<ZfaWalRecord> records) => records
    .map((r) => '${r.recordId}:${r.status.name}')
    .join(' ');

Future<void> main(List<String> args) async {
  final root = Directory(args[0]);
  final file = File('${root.path}/a.sqlite');
  final store = await SqliteDurableStorage.open(file);
  final a1 = _rec('a1', 1, 'd1');
  final a2 = _rec('a2', 2, 'd2');
  final a3 = _rec('a3', 3, 'd3');
  await store.append(a1);
  await store.append(a2);
  await store.append(a3);
  await store.markCommitted(a2.recordId); // committed, seq2 <= boundary
  await store.compactThrough(2);
  stdout.writeln('SCENARIO_A:${_snap(await store.readAll())}');
  await store.close();
}
''';

/// Drives the GENERATED JsonlDurableStorage through the #2704 items 3/4/5
/// failure paths. Faults are injected with chmod: the store holds the log open
/// so a path swap would not fail its writes, but a read-only log file fails
/// the next append (the append re-opens the path) and a read-only parent
/// directory fails the rewrite temp creation. The item-5 replacement is a
/// same-id pending upsert (the store keys WAL records by sequence-derived id,
/// so the replacement reuses the id and must clear its commit metadata).
const String _faultInjectionDriver = r'''
import 'dart:io';

import 'package:zcg_durable_journal_fixture/durable.g.dart';
import 'package:zuraffa_core/durable.dart';

ZfaWalRecord _rec(String id, int sequence, String digest, {Object? payload}) =>
    ZfaWalRecord(
      sequence: sequence,
      intentName: 'intent-$id',
      intentDigest: digest,
      wirePayload: {'id': payload ?? id},
      replaySafe: false,
      status: ZfaWalStatus.pending,
    );

String _snap(List<ZfaWalRecord> records) => records
    .map((r) => '${r.recordId}:${r.status.name}')
    .join(' ');

void _chmod(String path, String mode) {
  final result = Process.runSync('chmod', [mode, path]);
  if (result.exitCode != 0) {
    throw StateError('chmod failed: ${result.stderr}');
  }
}

Future<void> main(List<String> args) async {
  final root = Directory(args[0]);

  // Item 3: a NULL re-commit whose append fails must not drop the record's
  // commit metadata (the removal sits after the successful append).
  final fileD = File('${root.path}/d.jsonl');
  final storeD = await JsonlDurableStorage.open(fileD);
  final d1 = _rec('d1', 10, 'd1');
  final d2 = _rec('d2', 20, 'd2');
  await storeD.append(d1);
  await storeD.markCommitted(d1.recordId, commitMetadata: {'marker': 'M1'});
  await storeD.append(d2);
  await storeD.markCommitted(d2.recordId, commitMetadata: {'marker': 'M2'});
  _chmod(fileD.path, '0444');
  var dThrew = false;
  try {
    await storeD.markCommitted(d2.recordId, commitMetadata: null);
  } catch (_) {
    dThrew = true;
  }
  _chmod(fileD.path, '0644');
  await storeD.compactThrough(0); // forced rewrite; post-fix re-emits M2
  final contentsD = fileD.readAsStringSync();
  stdout.writeln('SCENARIO_D_THREW:${dThrew ? 'yes' : 'no'}');
  stdout.writeln('SCENARIO_D_M1:${contentsD.contains('M1') ? 'yes' : 'no'}');
  stdout.writeln('SCENARIO_D_M2:${contentsD.contains('M2') ? 'yes' : 'no'}');
  await storeD.close();

  // Item 4: a rewrite that fails must not prune the metadata of the record
  // the compaction restores. The read-only parent directory fails the
  // rewrite temp creation; the compaction restores the record to memory but
  // must keep its metadata, and a following rewrite re-emits it.
  final fileE = File('${root.path}/e.jsonl');
  final storeE = await JsonlDurableStorage.open(fileE);
  final e1 = _rec('e1', 5, 'e1');
  await storeE.append(e1);
  await storeE.markCommitted(e1.recordId, commitMetadata: {'marker': 'ME'});
  _chmod(fileE.parent.path, '0555');
  var eThrew = false;
  try {
    await storeE.compactThrough(5); // e1 is doomed; the rewrite fails
  } catch (_) {
    eThrew = true;
  }
  _chmod(fileE.parent.path, '0755');
  await storeE.compactThrough(0); // forced rewrite; post-fix re-emits ME
  final contentsE = fileE.readAsStringSync();
  stdout.writeln('SCENARIO_E_THREW:${eThrew ? 'yes' : 'no'}');
  stdout.writeln('SCENARIO_E_ME:${contentsE.contains('ME') ? 'yes' : 'no'}');
  stdout.writeln('SCENARIO_E_E1:${_snap(await storeE.readAll())}');
  await storeE.close();

  // Item 5: a pending replacement upsert for a committed id must clear the
  // stale commit metadata, so a retained rewrite emits no old commit envelope
  // and reopen stays pending instead of replaying the replacement as committed.
  final fileF = File('${root.path}/f.jsonl');
  final storeF = await JsonlDurableStorage.open(fileF);
  final f1 = _rec('f1', 1, 'f1');
  await storeF.append(f1);
  await storeF.markCommitted(f1.recordId, commitMetadata: {'marker': 'MF'});
  // replacement upsert: same id, pending, new payload
  final f1Replaced = _rec('f1', 1, 'f1', payload: 'f1-replaced');
  await storeF.append(f1Replaced);
  await storeF.compactThrough(0); // rewrite; post-fix drops the stale envelope
  await storeF.close();
  final storeF2 = await JsonlDurableStorage.open(fileF); // reopen: replay
  final f1Replay = (await storeF2.readAll())
      .firstWhere((r) => r.recordId == f1.recordId);
  stdout.writeln('SCENARIO_F_STATUS:${f1Replay.status.name}');
  stdout.writeln(
    'SCENARIO_F_META:${fileF.readAsStringSync().contains('MF') ? 'yes' : 'no'}',
  );
  await storeF2.close();
}
''';

/// Drives the GENERATED FileKeyValueStoreProvider (the emission behind
/// #2704 item 1) through its eviction: seed a key, fill past _maxWatchers so
/// the LRU watcher is evicted, and assert the evicted signal freezes at its
/// last published value instead of being disposed/fenced.
const String _kvBehavioralDriver = r'''
import 'dart:io';

import 'package:zcg_kv_fixture/kv.dart';

Future<void> main() async {
  final store = FileKeyValueStoreProvider(
    rows: (collection) async => <Map<String, Object?>>[],
    put: (collection, key, row) async {},
  );

  // Watch k1 first, then publish a value into it via write (the write
  // propagates to the key's watcher and the cache), so the signal holds
  // 'v1' before the eviction.
  final s1 = store.watch('k1');
  await store.write('k1', 'v1');
  stdout.writeln('SCENARIO_KV_SEEDED:${s1.value == 'v1' ? 'yes' : 'no'}');

  // Fill past _maxWatchers (64); k1, watched first, is the LRU victim.
  for (var i = 2; i <= 70; i++) {
    store.watch('k$i');
  }

  String frozen;
  try {
    final v = s1.value;
    frozen = v == 'v1' ? 'v1' : 'other:$v';
  } catch (e) {
    frozen = 'threw:$e';
  }
  stdout.writeln('SCENARIO_KV_FROZEN:${frozen == 'v1' ? 'yes' : 'no'}');
  stdout.writeln('SCENARIO_KV_VALUE:$frozen');
}
''';

/// A short excerpt of [normalized] around [needle], for failure messages.
String _fragment(String normalized, String needle) {
  final index = normalized.indexOf(needle);
  if (index < 0) return '<needle not found: $needle>';
  final start = (index - 40).clamp(0, normalized.length);
  return normalized.substring(start, (index + 240).clamp(0, normalized.length));
}
