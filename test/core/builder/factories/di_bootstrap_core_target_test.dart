import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

/// The zuraffa_core version the issue names (8.0.0-dev.68, master fc09b2a) and
/// the one the fixed emitter is verified against: the regenerated zuraffa_core
/// must bootstrap FileWal/Sqlite for real (zuraffa_codegen#1958).
const _coreVersion = '8.0.0-dev.68';

/// The DI set the fixed core target emits (root + part, the jsonl/sqlite
/// storage classes, the container, the owner provider).
Map<String, String> _emittedCoreSet() => {
  for (final op in const DiBootstrapFactory().emitCoreDi(
    coreVersion: _coreVersion,
  ))
    op.path: op.content!,
};

void main() {
  group('emitCoreDi emits the durable backend set (zuraffa_codegen#1958)', () {
    test('emits bootstrap root + lifecycle part + jsonl/sqlite storage + '
        'owner provider, not the old in-memory-only 3-file set', () {
      final files = _emittedCoreSet();
      // The bootstrap root AND the part it references: the old target emitted
      // the root alone, leaving `part 'zuraffa_bootstrap/lifecycle.dart'`
      // unwritten (zuraffa_codegen#1958).
      expect(files.keys, contains('lib/src/di/zuraffa_bootstrap.dart'));
      expect(
        files.keys,
        contains('lib/src/di/zuraffa_bootstrap/lifecycle.dart'),
      );
      // The jsonl/sqlite durable storage classes the arms open, each as a root
      // + three part files, under lib/src/infrastructure/durable/.
      for (final base in ['jsonl_durable_storage', 'sqlite_durable_storage']) {
        expect(
          files.keys,
          contains('lib/src/infrastructure/durable/$base.dart'),
        );
        for (final part in [
          'task_records.dart',
          'wal_and_idempotency.dart',
          'sync_outbox.dart',
        ]) {
          expect(
            files.keys,
            contains('lib/src/infrastructure/durable/$base/$part'),
          );
        }
      }
      expect(files.keys, contains('lib/src/di/zfa_container.dart'));
      expect(
        files.keys,
        contains('lib/src/di/process_idempotency_owner_provider.dart'),
      );
      // Not the old in-memory-only set: the storage files are the point.
      expect(files.keys.length, greaterThan(3));
    });

    test('the bootstrap wires the real FileWal/Sqlite arms and no throwing '
        'AppFailure.storage arm, InMemory control unchanged', () {
      final files = _emittedCoreSet();
      final part = files['lib/src/di/zuraffa_bootstrap/lifecycle.dart']!;
      // The real storage arms the issue asks to be wired.
      expect(part, contains('JsonlDurableStorage.open'));
      expect(part, contains('SqliteDurableStorage.open'));
      // The refusal the bug reported is gone from the core bootstrap.
      expect(part, isNot(contains('storage.unsupported_backend')));
      expect(
        part,
        isNot(contains('does not support single-owner durable storage')),
      );
      // The InMemory control arm is unchanged.
      expect(part, contains('InMemoryTaskStorage()'));
      expect(part, contains('InMemoryIdempotencyStorage()'));

      final root = files['lib/src/di/zuraffa_bootstrap.dart']!;
      // The root imports the storage classes by the umbrella-relative path and
      // dart:io (the storage wiring), and references the emitted part.
      expect(
        root,
        contains(
          "import '../infrastructure/durable/jsonl_durable_storage.dart';",
        ),
      );
      expect(
        root,
        contains(
          "import '../infrastructure/durable/sqlite_durable_storage.dart';",
        ),
      );
      expect(root, contains("import 'dart:io';"));
      expect(root, contains("part 'zuraffa_bootstrap/lifecycle.dart';"));
      expect(root, isNot(contains('storage.unsupported_backend')));
    });

    test('the emitted storage files are self-contained kernel code', () {
      final files = _emittedCoreSet();
      final jsonl =
          files['lib/src/infrastructure/durable/jsonl_durable_storage.dart']!;
      final sqlite =
          files['lib/src/infrastructure/durable/sqlite_durable_storage.dart']!;
      expect(jsonl, contains('class JsonlDurableStorage'));
      expect(jsonl, contains("import 'dart:io';"));
      expect(sqlite, contains('class SqliteDurableStorage'));
      expect(sqlite, contains("import 'package:sqlite3/sqlite3.dart';"));
      // Every emitted relative import resolves to a file in the set (the root
      // and the storage roots must not dangle — the old target did).
      for (final entry in files.entries) {
        if (!entry.key.endsWith('.dart')) continue;
        for (final match in RegExp(
          r"from '([^']+)';",
        ).allMatches(entry.value)) {
          final import = match.group(1)!;
          if (import.startsWith('dart:') || import.startsWith('package:')) {
            continue;
          }
          final resolved = p.normalize(p.join(p.dirname(entry.key), import));
          expect(
            files.containsKey(resolved),
            isTrue,
            reason:
                '${entry.key} imports $import, which is not in the emitted '
                'set (would dangle)',
          );
        }
      }
    });

    // The five invariants the old suite pinned and the replacement dropped,
    // re-added for the 12-file set (review of #1970). The old "no core file
    // enters dart:io" ban is correctly inverted: the durable tier may use
    // dart:io; only the owner provider stays platform-free.
    test(
      'sorted path order: the emitted operations come back sorted by path',
      () {
        final ops = const DiBootstrapFactory().emitCoreDi(
          coreVersion: _coreVersion,
        );
        final paths = ops.map((op) => op.path).toList();
        expect(paths, orderedEquals([...paths]..sort()));
      },
    );

    test('generated header + proof.v2 provenance on every emitted file '
        '(the owner provider is the documented exception)', () {
      const header = '// GENERATED BY zuraffa_codegen — DO NOT EDIT';
      const ownerPath = 'lib/src/di/process_idempotency_owner_provider.dart';
      final ops = const DiBootstrapFactory().emitCoreDi(
        coreVersion: _coreVersion,
      );
      for (final op in ops) {
        if (op.path == ownerPath) {
          // Documented pre-existing exception: the owner provider is the one
          // emitted file without the generated header — untouched by this PR.
          expect(op.content, isNot(contains(header)));
          continue;
        }
        expect(
          op.content,
          contains(header),
          reason: '${op.path} missing the generated header',
        );
        expect(
          op.content,
          contains('// proof.v2 | '),
          reason: '${op.path} missing the proof.v2 provenance line',
        );
        if (op.path.startsWith('lib/src/di/')) {
          expect(
            op.content,
            contains(
              '// proof.v2 | package:zuraffa_core | layer:1 | '
              'source:zuraffa_core@$_coreVersion',
            ),
            reason: '${op.path} wrong DI provenance',
          );
        } else {
          expect(
            op.content,
            contains('backend:'),
            reason: '${op.path} wrong storage provenance',
          );
          expect(
            op.content,
            contains('source:zuraffa_core@$_coreVersion'),
            reason: '${op.path} wrong kernel source',
          );
        }
      }
    });

    test('no umbrella package:zuraffa/zuraffa.dart import in the core set', () {
      final ops = const DiBootstrapFactory().emitCoreDi(
        coreVersion: _coreVersion,
      );
      for (final op in ops) {
        expect(
          op.content,
          isNot(contains("import 'package:zuraffa/zuraffa.dart';")),
          reason: op.path,
        );
      }
    });

    test('owner provider is platform-free: dart:math, no dart:io', () {
      final ops = const DiBootstrapFactory().emitCoreDi(
        coreVersion: _coreVersion,
      );
      final owner = ops.firstWhere(
        (o) => o.path == 'lib/src/di/process_idempotency_owner_provider.dart',
      );
      expect(owner.content, contains("import 'dart:math';"));
      expect(owner.content, isNot(contains('dart:io')));
    });

    test('byte determinism: re-emitting the core set is deep-equal', () {
      final first = const DiBootstrapFactory().emitCoreDi(
        coreVersion: _coreVersion,
      );
      final second = const DiBootstrapFactory().emitCoreDi(
        coreVersion: _coreVersion,
      );
      expect(second.length, first.length);
      for (var i = 0; i < first.length; i++) {
        expect(second[i].path, first[i].path);
        expect(second[i].content, first[i].content);
      }
    });
  });

  group('regenerated zuraffa_core bootstraps durable storage (runtime)', () {
    test('run(FileWal) and run(Sqlite) return Ok and open real storage', () async {
      final temp = await Directory.systemTemp.createTemp('zcg_core_regen_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      // The fixture IS the regenerated zuraffa_core DI: the emitted set under
      // lib/src/di + lib/src/infrastructure/durable, depending on the real
      // zuraffa_core dev.68 kernel and sqlite3 (the pubspec the zuraffa_core
      // regeneration must add for the sqlite tier).
      final pubspec = File(p.join(temp.path, 'pubspec.yaml'))
        ..writeAsStringSync(
          'name: core_regen_fixture\n'
          'publish_to: none\n'
          'environment:\n'
          '  sdk: ^3.9.0\n'
          'dependencies:\n'
          '  sqlite3: ^3.0.0\n'
          '  zorphy_annotation: ^3.11.6\n'
          '  zuraffa_core: $_coreVersion\n',
        );
      expect(pubspec.existsSync(), isTrue);
      // The emitted set, at its emitted paths, so the relative imports resolve.
      for (final entry in _emittedCoreSet().entries) {
        final file = File(p.join(temp.path, entry.key));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(entry.value);
      }
      // The driver an application/regeneration would write: open the bootstrap
      // with each durable descriptor and prove the storage bound to a real
      // file (the jsonl log / the sqlite db) rather than throwing.
      File(p.join(temp.path, 'bin', 'main.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(r'''
import 'dart:io';

import 'package:core_regen_fixture/src/di/zuraffa_bootstrap.dart';
// The descriptors come from the real zuraffa_core dev.68 kernel; its own
// (buggy, pre-fix) bootstrap is hidden so the regenerated one wins.
import 'package:zuraffa_core/zuraffa_core.dart' hide ZuraffaBootstrap;

Future<void> main() async {
  final work = Directory.systemTemp.createTempSync('core_durable_');

  // FileWal: the real jsonl storage must open and create the log.
  final wal = await ZuraffaBootstrap.run(
    descriptors: [],
    persistence: FileWalPersistenceDescriptor(directoryPath: work.path),
  );
  final walBootstrap = wal.valueOrNull;
  if (walBootstrap == null) {
    stderr.writeln('FILE_WAL_ERR: ${wal.errorOrNull?.message}');
    exitCode = 1;
    return;
  }
  if (!File('${work.path}/zuraffa_durable.jsonl').existsSync()) {
    stderr.writeln('FILE_WAL_NO_STORAGE_FILE');
    exitCode = 1;
    return;
  }
  await walBootstrap.dispose();

  // Sqlite: the real sqlite storage must open and create the database.
  final sqlitePath = '${work.path}/zuraffa_durable.db';
  final sq = await ZuraffaBootstrap.run(
    descriptors: [],
    persistence: const SqlitePersistenceDescriptor(),
    sqliteDatabasePath: sqlitePath,
  );
  final sqBootstrap = sq.valueOrNull;
  if (sqBootstrap == null) {
    stderr.writeln('SQLITE_ERR: ${sq.errorOrNull?.message}');
    exitCode = 1;
    return;
  }
  if (!File(sqlitePath).existsSync()) {
    stderr.writeln('SQLITE_NO_STORAGE_FILE');
    exitCode = 1;
    return;
  }
  await sqBootstrap.dispose();

  stdout.writeln('CORE_DURABLE_OK');
}
''');

      final get = await Process.run(Platform.resolvedExecutable, [
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(
        get.exitCode,
        0,
        reason: 'fixture pub get failed:\n${get.stdout}\n${get.stderr}',
      );

      final run = await Process.run(Platform.resolvedExecutable, [
        'run',
        'bin/main.dart',
      ], workingDirectory: temp.path);
      expect(
        run.exitCode,
        0,
        reason:
            'regenerated zuraffa_core bootstrap did not run durable: '
            '${run.stdout}\n${run.stderr}',
      );
      expect(run.stdout, contains('CORE_DURABLE_OK'));
    });
  });
}
