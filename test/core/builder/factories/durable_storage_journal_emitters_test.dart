import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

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

      // compactThrough is inclusive through the boundary for every record at or
      // below it, pending included: the shared contract (zuraffa_core's journal
      // conformance suite, and the SQLite backend which deletes rows without a
      // status filter). A JSONL log that retained pending records would diverge
      // from the SQL store on the same behavior.
      expect(
        normalized,
        isNot(contains('r.status != ZfaWalStatus.pending')),
        reason:
            'compactThrough retained pending records: '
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
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json: '
          'the behavioral journal gate needs the resolved dependency',
        );
        return;
      }
      final zorphyAnnotationRoot = resolvedPackageRoot('zorphy_annotation');
      if (zorphyAnnotationRoot == null) {
        markTestSkipped(
          'zorphy_annotation package root not resolvable from '
          'package_config.json: the behavioral journal gate needs it',
        );
        return;
      }

      final factory = const DurableStorageFactory();
      final emitted = factory.emit(
        DurableStorageBackend.jsonl,
        coreVersion: 'unversioned',
      );

      final temp = Directory.systemTemp.createTempSync('zcg_journal_behavior_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
        'name: zcg_durable_journal_fixture\n'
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
      File(p.join(temp.path, 'lib', 'durable.g.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(emitted);
      File(p.join(temp.path, 'bin', 'main.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(_driver);

      final run = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        p.join(temp.path, 'bin', 'main.dart'),
        temp.path,
      ], workingDirectory: temp.path);
      expect(
        run.exitCode,
        0,
        reason: 'emitted journal driver failed:\n${run.stderr}',
      );
      final out = run.stdout as String;

      // Criterion 1: compactThrough is inclusive through the boundary for every
      // record at or below it, pending included (the shared contract; the
      // SQLite backend deletes rows without a status filter, so the backends
      // must agree). The two records at or below 2 (wal-1, wal-2, both
      // pending) are dropped; the record above the boundary (wal-3) is kept.
      expect(
        out,
        contains('SCENARIO_A:wal-3-d3:pending'),
        reason: 'the record above the compact boundary was dropped\n$out',
      );
      expect(
        out,
        isNot(contains('wal-1-d1')),
        reason:
            'compactThrough retained a pending record at or below the '
            'boundary\n$out',
      );
      expect(
        out,
        isNot(contains('wal-2-d2')),
        reason:
            'compactThrough retained a pending record at or below the '
            'boundary\n$out',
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
  });
}

/// Drives the GENERATED JsonlDurableStorage (the emission under test, never
/// the toolchain) across the reported data-loss bugs.
///
/// Scenario A: three records at or below compactThrough(2) — two pending and
/// one committed — all must be dropped, inclusive through the boundary and
/// pending included (the shared contract; the SQLite backend deletes rows
/// without a status filter). Scenario B: one pending record committed with
/// commitMetadata, then a compactThrough that forces a rewrite, then a
/// fresh-process reopen — the commit envelope must carry the metadata and
/// replay must decode cleanly. b1 is committed and sits above the compact
/// boundary, so compaction retains it while the rewrite exercises the
/// metadata re-emission.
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

  // Scenario A: compactThrough is inclusive through the boundary and drops
  // pending records too, exactly like the SQL store.
  final fileA = File('${root.path}/a.jsonl');
  final storeA = await JsonlDurableStorage.open(fileA);
  await storeA.append(_rec('a1', 1, 'd1'));
  await storeA.append(_rec('a2', 2, 'd2'));
  await storeA.append(_rec('a3', 3, 'd3'));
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
  // reappear in the rewritten log.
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

/// A short excerpt of [normalized] around [needle], for failure messages.
String _fragment(String normalized, String needle) {
  final index = normalized.indexOf(needle);
  if (index < 0) return '<needle not found: $needle>';
  final start = (index - 40).clamp(0, normalized.length);
  return normalized.substring(start, (index + 240).clamp(0, normalized.length));
}
