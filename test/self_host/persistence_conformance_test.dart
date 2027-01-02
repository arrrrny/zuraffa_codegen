import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

import '../support/zuraffa_core_gate.dart';

/// The store-adapter conformance gate (issue #401).
///
/// The kernel ships `runStoreAdapterConformanceSuite` for any
/// `ZfaStoreAdapter` implementation, deriving every expectation from
/// `ZfaStoreAdapter.descriptor`. The durable *storage* backends were already
/// certified by it; the store adapters this generator emits were not. This
/// gate materializes each emitted adapter for a fixture entity into a sandbox
/// package and runs the kernel suite against it, so a mechanism cannot ship an
/// adapter that has never honoured `read`, `readAll`, `decode`, `upsert`,
/// `patch`, `delete`, `query` or `watch`.
///
/// The deliberately broken adapter case is the gate's own proof: a stub that
/// answers `Ok` without writing must fail the same suite, so a green run is
/// evidence the suite is actually being executed against the adapters.
///
/// The `hive` mechanism is absent on purpose: the Hive backend is permanently
/// out of scope (`ZFA013`, #79 ruling Q27).
const Map<String, String> conformanceGatedAdapters = <String, String>{
  'in_memory': 'InMemoryStoreDataSource',
  'sqlite': 'SqliteStoreDataSource',
  'file_wal': 'FileWalStoreDataSource',
};

void main() {
  test(
    'every emitted store adapter passes the kernel store-adapter '
    'conformance suite (issue #401)',
    timeout: const Timeout(Duration(minutes: 10)),
    () async {
      final coreRoot = resolvedPackageRoot('zuraffa_core');
      if (coreRoot == null) {
        throw StateError(
          'zuraffa_core package root not resolvable from package_config.json '
          '— the conformance gate needs the resolved zuraffa_core dependency',
        );
      }
      final annotationRoot = resolvedPackageRoot('zorphy_annotation');
      if (annotationRoot == null) {
        throw StateError(
          'zorphy_annotation package root not resolvable from '
          'package_config.json — the conformance gate needs the resolved '
          'zorphy_annotation dependency',
        );
      }
      final coreVersion = zuraffaCoreVersion();
      if (coreVersion == null) {
        throw StateError(
          'zuraffa_core version not resolvable from its pubspec.yaml — the '
          'conformance gate must certify the version it actually resolved',
        );
      }

      final temp = await Directory.systemTemp.createTemp('zcg_l3_conformance_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      for (final op in const PersistenceFactory().emit(
        coreVersion: coreVersion,
        mechanisms: <PersistenceMechanism>[
          PersistenceMechanism.inMemory,
          PersistenceMechanism.sqlite,
          PersistenceMechanism.fileWal,
        ],
      )) {
        final file = File(p.join(temp.path, op.path));
        await file.parent.create(recursive: true);
        await file.writeAsString(op.content!);
      }

      await File(
        p.join(temp.path, 'lib', 'src', 'persistence', 'probe_support.dart'),
      ).writeAsString(_probeSupportSource);
      await File(
        p.join(temp.path, 'test', 'store_adapter_conformance_test.dart'),
      ).create(recursive: true);
      await File(
        p.join(temp.path, 'test', 'store_adapter_conformance_test.dart'),
      ).writeAsString(_conformanceTestSource);

      await File(p.join(temp.path, 'pubspec.yaml')).writeAsString(
        'name: zfa_store_adapter_conformance\n'
        'publish_to: none\n'
        'environment:\n'
        "  sdk: '>=3.9.0 <4.0.0'\n"
        'dependencies:\n'
        '  sqlite3: ^3.0.0\n'
        '  test: any\n'
        '  zorphy_annotation: any\n'
        '  zuraffa_core: any\n'
        'dependency_overrides:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        '  zorphy_annotation:\n'
        '    path: ${annotationRoot.path}\n',
      );

      final pubCache = Platform.environment['PUB_CACHE'];
      final get = await Process.run(
        Platform.resolvedExecutable,
        <String>['pub', 'get'],
        workingDirectory: temp.path,
        environment: {
          if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
        },
      );
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

      final run = await Process.run(Platform.resolvedExecutable, <String>[
        'test',
        '--reporter=expanded',
        'test/store_adapter_conformance_test.dart',
      ], workingDirectory: temp.path);
      expect(
        run.exitCode,
        0,
        reason:
            'The emitted store adapters do not pass the kernel store-adapter '
            'conformance suite:\n'
            'STDOUT:\n${run.stdout}\n'
            'STDERR:\n${run.stderr}',
      );
    },
  );

  test(
    'emitted sqlite durable storage materialises 0 rows on open after a '
    '100k-row reopen (issue #2098)',
    timeout: const Timeout(Duration(minutes: 10)),
    () async {
      final coreRoot = resolvedPackageRoot('zuraffa_core');
      final annotationRoot = resolvedPackageRoot('zorphy_annotation');
      if (coreRoot == null || annotationRoot == null) {
        fail(
          'zuraffa_core / zorphy_annotation not resolvable from '
          'package_config.json',
        );
      }
      final temp = await Directory.systemTemp.createTemp('zcg_budget_durable_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      // Emit the REAL split sqlite durable storage into a sandbox package and
      // run a driver against it with a real sqlite3 file: seed 50k tasks and
      // 50k outbox entries through the public API, close, reopen, and assert
      // the open-time replay materialised no record rows (the counter) while
      // the reads still round-trip. Red before the SQL rewrite (the counter
      // reads 100000), green after.
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      for (final entry in files.entries) {
        final f = File(p.join(temp.path, 'lib', entry.key));
        f.parent.createSync(recursive: true);
        f.writeAsStringSync(entry.value);
      }
      await File(p.join(temp.path, 'pubspec.yaml')).writeAsString(
        'name: zcg_budget_durable\n'
        'publish_to: none\n'
        'environment:\n'
        "  sdk: '>=3.9.0 <4.0.0'\n"
        'dependencies:\n'
        '  sqlite3: ^3.0.0\n'
        '  zorphy_annotation: any\n'
        '  zuraffa_core: any\n'
        'dependency_overrides:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        '  zorphy_annotation:\n'
        '    path: ${annotationRoot.path}\n',
      );
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      File(p.join(temp.path, 'bin', 'main.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          File('test/self_host/budget_driver.dart.txt').readAsStringSync(),
        );
      final run = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        'bin/main.dart',
      ], workingDirectory: temp.path);
      stdout.writeln(run.stdout);
      expect(
        run.exitCode,
        0,
        reason:
            'budget driver failed:\nSTDOUT:\n${run.stdout}\n'
            'STDERR:\n${run.stderr}',
      );
      expect(run.stdout, contains('BUDGET PASS'));
    },
  );

  test(
    'emitted sqlite retention orders by terminal transition, not updatedAtMillis (#2712)',
    timeout: const Timeout(Duration(minutes: 10)),
    () async {
      final coreRoot = resolvedPackageRoot('zuraffa_core');
      final annotationRoot = resolvedPackageRoot('zorphy_annotation');
      if (coreRoot == null || annotationRoot == null) {
        fail(
          'zuraffa_core / zorphy_annotation not resolvable from package_config.json',
        );
      }
      final temp = await Directory.systemTemp.createTemp('zcg_retention_2712_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      for (final entry in files.entries) {
        final f = File(p.join(temp.path, 'lib', entry.key));
        f.parent.createSync(recursive: true);
        f.writeAsStringSync(entry.value);
      }
      await File(p.join(temp.path, 'pubspec.yaml')).writeAsString(
        'name: zcg_retention_2712\n'
        'publish_to: none\n'
        'environment:\n'
        "  sdk: '>=3.9.0 <4.0.0'\n"
        'dependencies:\n'
        '  sqlite3: ^3.0.0\n'
        '  zorphy_annotation: any\n'
        '  zuraffa_core: any\n'
        'dependency_overrides:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        '  zorphy_annotation:\n'
        '    path: ${annotationRoot.path}\n',
      );
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      File(p.join(temp.path, 'bin', 'main.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(r'''
import 'dart:io';

import 'package:zcg_retention_2712/sqlite_durable_storage.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

ZfaTaskRecord _rec(String id, int updatedAt, ZfaTaskStatus status) =>
    ZfaTaskRecord.fromTrusted(
      taskId: id,
      taskName: id,
      taskVersion: 1,
      status: status,
      initialWireInput: const {},
      ownerId: 'owner',
      leaseExpiresAtMillis: 0,
      nextAttemptAtMillis: null,
      createdAtMillis: updatedAt,
      updatedAtMillis: updatedAt,
    );

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('zcg_retention_run_');
  final file = File('${dir.path}/store.db');
  // B became terminal earlier (updatedAtMillis 200); A was in-flight with a
  // stale updatedAtMillis (100) and transitioned to terminal LATER via
  // updateTaskStatus, which leaves updatedAtMillis un-bumped. Correct
  // terminal-transition order retains A (newest terminal write) and evicts B.
  // The old updatedAtMillis query evicts A instead (100 < 200).
  final store = await SqliteDurableStorage.open(file);
  await store.upsertTask(_rec('B', 200, ZfaTaskStatus.completed));
  await store.upsertTask(_rec('A', 100, ZfaTaskStatus.waiting));
  final ok = await store.updateTaskStatus('A', ZfaTaskStatus.completed, ownerId: 'owner');
  if (!ok) {
    stderr.writeln('UPDATE_TASK_STATUS_FAILED');
    exit(1);
  }
  await store.close();

  // Reopen: terminalSeq must persist so the order survives a reopen.
  final reopened = await SqliteDurableStorage.open(file);
  await reopened.compactCompletedBefore(1);
  final aLive = await reopened.loadTask('A') != null;
  final bLive = await reopened.loadTask('B') != null;
  stdout.writeln('A_LIVE=$aLive');
  stdout.writeln('B_LIVE=$bLive');
  await reopened.close();
  dir.deleteSync(recursive: true);
}
''');
      final run = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        'bin/main.dart',
      ], workingDirectory: temp.path);
      expect(
        run.exitCode,
        0,
        reason:
            'retention driver failed:\nSTDOUT:\n${run.stdout}\n'
            'STDERR:\n${run.stderr}',
      );
      expect(
        run.stdout,
        contains('A_LIVE=true'),
        reason:
            'the task transitioned terminal last must be retained (terminalSeq order), '
            'not evicted for its stale updatedAtMillis',
      );
      expect(
        run.stdout,
        contains('B_LIVE=false'),
        reason: 'the older terminal write must be evicted first',
      );
    },
  );

  test(
    'emitted sqlite migrates a schema-1 store and keeps terminal-order retention (#2712)',
    timeout: const Timeout(Duration(minutes: 10)),
    () async {
      final coreRoot = resolvedPackageRoot('zuraffa_core');
      final annotationRoot = resolvedPackageRoot('zorphy_annotation');
      if (coreRoot == null || annotationRoot == null) {
        fail(
          'zuraffa_core / zorphy_annotation not resolvable from package_config.json',
        );
      }
      final temp = await Directory.systemTemp.createTemp('zcg_migrate_2712_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      final files = const DurableStorageFactory()
          .emitSqliteDurableStorageFiles();
      for (final entry in files.entries) {
        final f = File(p.join(temp.path, 'lib', entry.key));
        f.parent.createSync(recursive: true);
        f.writeAsStringSync(entry.value);
      }
      await File(p.join(temp.path, 'pubspec.yaml')).writeAsString(
        'name: zcg_migrate_2712\n'
        'publish_to: none\n'
        'environment:\n'
        "  sdk: '>=3.9.0 <4.0.0'\n"
        'dependencies:\n'
        '  sqlite3: ^3.0.0\n'
        '  zorphy_annotation: any\n'
        '  zuraffa_core: any\n'
        'dependency_overrides:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        '  zorphy_annotation:\n'
        '    path: ${annotationRoot.path}\n',
      );
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      File(p.join(temp.path, 'bin', 'main.dart'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(r'''
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:zcg_migrate_2712/sqlite_durable_storage.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

ZfaTaskRecord _rec(String id, int updatedAt, ZfaTaskStatus status) =>
    ZfaTaskRecord.fromTrusted(
      taskId: id,
      taskName: id,
      taskVersion: 1,
      status: status,
      initialWireInput: const {},
      ownerId: 'owner',
      leaseExpiresAtMillis: 0,
      nextAttemptAtMillis: null,
      createdAtMillis: updatedAt,
      updatedAtMillis: updatedAt,
    );

List<String> _columns(Database db) => db
    .select("PRAGMA table_info('durable_tasks')")
    // table_info columns: cid(0), name(1), type(2), notnull(3), dflt_value(4),
    // pk(5) -- the NAME is column 1, not 0.
    .map((r) => r.columnAt(1) as String)
    .toList();

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('zcg_migrate_run_');
  final file = File('${dir.path}/store.db');

  // Build with the CURRENT emitter (schema 2, terminalSeq present).
  final seed = await SqliteDurableStorage.open(file);
  await seed.upsertTask(_rec('B', 200, ZfaTaskStatus.completed));
  await seed.upsertTask(_rec('A', 100, ZfaTaskStatus.waiting));
  await seed.close();

  // Downgrade to the pre-#2712 schema-1 shape: drop terminalSeq, stamp 1.
  var raw = sqlite3.open(file.path);
  if (_columns(raw).contains('terminalSeq')) {
    raw.execute('ALTER TABLE durable_tasks DROP COLUMN terminalSeq');
  }
  raw.execute("UPDATE durable_meta SET value = '1' WHERE key = 'schema_version'");
  raw.dispose();

  // Reopen: open must migrate schema 1 -> 2 (add terminalSeq, backfill
  // terminals from updatedAtMillis, re-stamp).
  final migrated = await SqliteDurableStorage.open(file);
  await migrated.close();
  raw = sqlite3.open(file.path);
  if (!_columns(raw).contains('terminalSeq')) {
    stderr.writeln('MIGRATION_MISSING_COLUMN');
    exit(2);
  }
  final stamp = raw
      .select("SELECT value FROM durable_meta WHERE key = 'schema_version'")
      .first
      .columnAt(0) as String;
  if (stamp != '2') {
    stderr.writeln('MIGRATION_STAMP=$stamp');
    exit(3);
  }
  final bSeq = raw
      .select("SELECT terminalSeq FROM durable_tasks WHERE id = 'B'")
      .first
      .columnAt(0) as int;
  stdout.writeln('MIGRATED_COL=yes STAMP=$stamp B_SEQ=$bSeq');
  raw.dispose();

  // New terminal write AFTER migration: A transitions terminal later with a
  // stale updatedAtMillis, like the retention bug; it must get a fresh
  // terminalSeq and win compaction over the backfilled B.
  final store = await SqliteDurableStorage.open(file);
  final ok = await store.updateTaskStatus('A', ZfaTaskStatus.completed, ownerId: 'owner');
  if (!ok) {
    stderr.writeln('UPDATE_TASK_STATUS_FAILED');
    exit(1);
  }
  await store.close();

  final reopened = await SqliteDurableStorage.open(file);
  await reopened.compactCompletedBefore(1);
  final aLive = await reopened.loadTask('A') != null;
  final bLive = await reopened.loadTask('B') != null;
  stdout.writeln('A_LIVE=$aLive');
  stdout.writeln('B_LIVE=$bLive');
  await reopened.close();
  dir.deleteSync(recursive: true);
}
''');
      final run = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        'bin/main.dart',
      ], workingDirectory: temp.path);
      expect(
        run.exitCode,
        0,
        reason:
            'migration driver failed:\nSTDOUT:\n${run.stdout}\n'
            'STDERR:\n${run.stderr}',
      );
      expect(
        run.stdout,
        contains('MIGRATED_COL=yes STAMP=2 B_SEQ=200'),
        reason:
            'reopening a schema-1 store must migrate it to 2, add '
            'terminalSeq, and backfill terminals from updatedAtMillis',
      );
      expect(
        run.stdout,
        contains('A_LIVE=true'),
        reason:
            'a terminal write after migration must outrank the '
            'backfilled terminal (terminalSeq order, not updatedAtMillis)',
      );
      expect(
        run.stdout,
        contains('B_LIVE=false'),
        reason: 'the older backfilled terminal must be evicted first',
      );
    },
  );
}

/// The fixture entity, its descriptor and the rows drivers the sandbox test
/// wires into the emitted adapters.
///
/// The descriptor is the minimal real `ZorphyEntityDescriptor` seam the
/// generated `<Entity>descriptor` provides; `SqliteRows` is a real
/// `package:sqlite3`-backed [PersistentStoreRows], so the `sqlite` mechanism is
/// certified against a temp database rather than a renamed in-memory driver.
const String _probeSupportSource = r'''
import 'dart:convert';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'persistent_rows.dart';

/// A minimal entity carrying just the identity and one payload field.
final class Widget implements ZorphyEntityBase<String> {
  const Widget({required this.id, required this.name});

  final String id;

  final String name;

  @override
  bool operator ==(Object other) =>
      other is Widget && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  // `zorphy_annotation` 3.7.0 declares the wire encoder abstract on the
  // archetype base, with the recursion policy a generic hop forwards. `Widget`
  // is a leaf, so it accepts the policy and writes its own payload — the same
  // map `WidgetDescriptor.toWire` writes, which the sandbox test asserts.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id, 'name': name};
}

Object? _idOf(Widget widget) => widget.id;

Object? _nameOf(Widget widget) => widget.name;

Widget _setId(Widget widget, Object? value) =>
    Widget(id: value! as String, name: widget.name);

/// The descriptor the emitted adapters receive — the generated
/// `<Entity>descriptor` seam, minimal but real.
class WidgetDescriptor implements ZorphyEntityDescriptor<Widget> {
  const WidgetDescriptor({this.schemaVersion = 1, this.migrateWire});

  @override
  String get typeName => 'Widget';

  @override
  final int schemaVersion;

  @override
  final Map<String, Object?> Function(Map<String, Object?>, int)? migrateWire;

  @override
  ZorphyDescriptorField<Widget, Object?> get principalKeyField =>
      const ZorphyDescriptorField<Widget, Object?>('id', _idOf);

  @override
  List<ZorphyDescriptorField<Widget, Object?>> get fields => const <ZorphyDescriptorField<Widget, Object?>>[
    ZorphyDescriptorField<Widget, Object?>('id', _idOf),
    ZorphyDescriptorField<Widget, Object?>('name', _nameOf),
  ];

  @override
  ZorphyPatch<Widget> diff(Widget previous, Widget next) =>
      WidgetRenamePatch(next.name);

  @override
  Widget applyPatch(Widget entity, ZorphyPatch<Widget> patch) =>
      patch.apply(entity);

  @override
  Map<String, Object?> toWire(Widget entity) =>
      <String, Object?>{'id': entity.id, 'name': entity.name};

  @override
  ZorphyBoundaryResult<Widget> fromWire(
      Map<String, Object?> raw, {
        ZorphyWireMode mode = ZorphyWireMode.tolerant,
      }) {
    final violations = <FieldViolation>[];
    if (mode == ZorphyWireMode.strict) {
      for (final key in raw.keys) {
        if (!const <String>{'id', 'name', 'schemaVersion'}.contains(key)) {
          violations.add(FieldViolation(
            path: '/$key',
            expected: 'a declared field',
            actual: 'unknown key',
            code: 'unknown_field',
          ));
        }
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Widget>(
        targetType: 'Widget',
        violations: violations,
      );
    }
    return BoundaryOk<Widget>(
      Widget(
        id: raw['id']! as String,
        name: raw['name'] as String? ?? '<unmigrated>',
      ),
    );
  }

  @override
  Object principalKeyOf(Widget entity) => entity.id;

  @override
  List<ZorphyDescriptorField<Widget, Object?>> get principalKeyFields =>
      <ZorphyDescriptorField<Widget, Object?>>[principalKeyField];

  @override
  Map<String, Object?> encodeKey(Widget entity) => <String, Object?>{
    principalKeyField.name: entity.id,
  };

  @override
  ZorphyBoundaryResult<void> validateKey(Widget entity) =>
      const BoundaryOk<void>(null);

  @override
  String keyDigest(Widget entity) {
    final String text = '${entity.id}';
    final String name = principalKeyField.name;
    return '${name.length}:$name^@=${text.length}:$text|';
  }

  @override
  Object? keyComponent(Widget entity, String field) =>
      field == principalKeyField.name ? entity.id : null;

  // zorphy_annotation 3.5.0 added the declared-index seam and the encoded-key
  // decoder to `ZorphyEntityDescriptor`; a probe double that answers neither is
  // the same drift the adapters are gated against.
  @override
  List<ZorphyIndex<Widget>> get indexes => const <ZorphyIndex<Widget>>[];

  @override
  ZorphyBoundaryResult<Object?> decodeKey(Map<String, Object?> key) {
    final id = key[principalKeyField.name];
    if (id is String) return BoundaryOk<Object?>(id);
    return const BoundaryErr<Object?>(
      targetType: 'Widget',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/id',
          expected: 'a String',
          actual: 'missing or ill-typed',
        ),
      ],
    );
  }

  @override
  ZorphyDescriptorField<Widget, Object?>? fieldByPath(String jsonPointer) => null;

  @override
  Set<String> conflictingPaths(
    ZorphyPatch<Widget> a,
    ZorphyPatch<Widget> b,
  ) => const <String>{};

  @override
  ZorphyPatch<Widget> composePatches(
    ZorphyPatch<Widget> a,
    ZorphyPatch<Widget> b,
  ) => a.compose(b);
}

/// A descriptor whose principal key is raw bytes.
///
/// `zfaCanonicalKeyText` has no canonical form for a `Uint8List`, so the store
/// refuses every write keyed by it. The adapters must refuse it BEFORE the row
/// reaches the backing driver.
final class BytesKeyDescriptor extends WidgetDescriptor {
  const BytesKeyDescriptor();

  @override
  Map<String, Object?> encodeKey(Widget entity) => <String, Object?>{
    principalKeyField.name: Uint8List.fromList(entity.id.codeUnits),
  };
}

/// The `id` field descriptor the conformance suite's filter is built from.
const ZorphyField<Widget, Object?> widgetIdField = ZorphyField<Widget, Object?>(
  name: 'id',
  jsonKey: 'id',
  pointer: '/id',
  get: _idOf,
  set: _setId,
);

/// A distinct entity per seed (distinct principal keys).
Widget widgetEntity(int seed) => Widget(id: 'w$seed', name: 'name-$seed');

/// A non-empty patch over [entity].
ZorphyPatch<Widget> widgetPatch(Widget entity) =>
    WidgetRenamePatch('${entity.name}-patched');

/// A filter matching exactly [entity].
ZorphyFilter<Widget> widgetFilter(Widget entity) =>
    ZorphyEquals<Widget, Object?>(widgetIdField, entity.id);

/// A rename patch: it carries one real change, so the suite's patch case is
/// not a no-op.
final class WidgetRenamePatch implements ZorphyPatch<Widget> {
  const WidgetRenamePatch(this.name);

  final String name;

  @override
  bool get isEmpty => false;

  @override
  bool get isNotEmpty => true;

  @override
  Widget apply(Widget target) => Widget(id: target.id, name: name);

  @override
  ZorphyPatch<Widget> compose(ZorphyPatch<Widget> next) => next;

  @override
  ZorphyPatch<Widget> invert(Widget before) => WidgetRenamePatch(before.name);

  @override
  Map<String, Object?> toWire() => <String, Object?>{'name': name};

  @override
  Set<String> get changedPaths => const <String>{'/name'};
}

/// A real `package:sqlite3`-backed [PersistentStoreRows]: one table keyed by
/// `(collection, key)`, the row stored as its JSON wire form.
final class SqliteRows implements PersistentStoreRows {
  SqliteRows._(this._db);

  factory SqliteRows.open(String path) {
    final db = sqlite3.open(path);
    db.execute(
      'CREATE TABLE IF NOT EXISTS store_rows ('
      'collection TEXT NOT NULL, '
      'key TEXT NOT NULL, '
      'row TEXT NOT NULL, '
      'PRIMARY KEY (collection, key))',
    );
    return SqliteRows._(db);
  }

  final Database _db;

  @override
  Future<List<Map<String, Object?>>> rows(String collection) async {
    final result = _db.select(
      'SELECT row FROM store_rows WHERE collection = ? ORDER BY rowid',
      <Object?>[collection],
    );
    return List<Map<String, Object?>>.unmodifiable(<Map<String, Object?>>[
      for (final row in result)
        (jsonDecode(row['row']! as String) as Map).cast<String, Object?>(),
    ]);
  }

  @override
  Future<void> put(
    String collection,
    Object key,
    Map<String, Object?> row,
  ) async {
    _db.execute(
      'INSERT INTO store_rows (collection, key, row) VALUES (?, ?, ?) '
      'ON CONFLICT (collection, key) DO UPDATE SET row = excluded.row',
      <Object?>[collection, jsonEncode(key), jsonEncode(row)],
    );
  }

  @override
  Future<bool> erase(String collection, Object key) async {
    _db.execute(
      'DELETE FROM store_rows WHERE collection = ? AND key = ?',
      <Object?>[collection, jsonEncode(key)],
    );
    return _db.updatedRows > 0;
  }

  void dispose() => _db.dispose();
}

/// A descriptor whose principal key is a [DateTime] derived from the id, so
/// the adapter is exercised with a key kind `jsonEncode` cannot represent at
/// the rows boundary (issue #2186).
class DateTimeKeyDescriptor extends WidgetDescriptor {
  Object keyFor(Widget entity) =>
      DateTime.utc(2026, 1, 1).add(Duration(microseconds: entity.id.hashCode));

  @override
  Map<String, Object?> encodeKey(Widget entity) => {'id': keyFor(entity)};
}

/// The enum the [EnumKeyDescriptor] uses as a principal key.
enum StatusKind { active, archived }

/// A descriptor whose principal key is an [Enum] derived from the id.
class EnumKeyDescriptor extends WidgetDescriptor {
  Object keyFor(Widget entity) =>
      entity.id.codeUnitAt(0).isEven ? StatusKind.active : StatusKind.archived;

  @override
  Map<String, Object?> encodeKey(Widget entity) => {'id': keyFor(entity)};
}

/// A descriptor whose principal key is a composite [Map] derived from the id;
/// erasing with the same entries in a different insertion order must still
/// erase the row (issue #2186).
class MapKeyDescriptor extends WidgetDescriptor {
  Object keyFor(Widget entity) => {'a': entity.id.length, 'b': entity.id};

  @override
  Map<String, Object?> encodeKey(Widget entity) => {'id': keyFor(entity)};
}

/// A second entity type, so a batch can span buckets: the #2279 regression
/// needs a batch whose flush fails on a type the adapter is NOT parameterized
/// by, which is what the single-type reconcile could never revert.
final class Gadget implements ZorphyEntityBase<String> {
  const Gadget({required this.id, required this.label});

  final String id;

  final String label;

  @override
  bool operator ==(Object other) =>
      other is Gadget && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id, 'label': label};
}

Object? _gadgetIdOf(Gadget gadget) => gadget.id;

Object? _gadgetLabelOf(Gadget gadget) => gadget.label;

Gadget _setGadgetId(Gadget gadget, Object? value) =>
    Gadget(id: value! as String, label: gadget.label);

/// The descriptor the emitted adapters receive for [Gadget] — the same real
/// `ZorphyEntityDescriptor` seam as [WidgetDescriptor], under its own type name.
class GadgetDescriptor implements ZorphyEntityDescriptor<Gadget> {
  const GadgetDescriptor({this.schemaVersion = 1, this.migrateWire});

  @override
  String get typeName => 'Gadget';

  @override
  final int schemaVersion;

  @override
  final Map<String, Object?> Function(Map<String, Object?>, int)? migrateWire;

  @override
  ZorphyDescriptorField<Gadget, Object?> get principalKeyField =>
      const ZorphyDescriptorField<Gadget, Object?>('id', _gadgetIdOf);

  @override
  List<ZorphyDescriptorField<Gadget, Object?>> get fields => const <ZorphyDescriptorField<Gadget, Object?>>[
    ZorphyDescriptorField<Gadget, Object?>('id', _gadgetIdOf),
    ZorphyDescriptorField<Gadget, Object?>('label', _gadgetLabelOf),
  ];

  @override
  ZorphyPatch<Gadget> diff(Gadget previous, Gadget next) =>
      GadgetRenamePatch(next.label);

  @override
  Gadget applyPatch(Gadget entity, ZorphyPatch<Gadget> patch) =>
      patch.apply(entity);

  @override
  Map<String, Object?> toWire(Gadget entity) =>
      <String, Object?>{'id': entity.id, 'label': entity.label};

  @override
  ZorphyBoundaryResult<Gadget> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    final violations = <FieldViolation>[];
    if (mode == ZorphyWireMode.strict) {
      for (final key in raw.keys) {
        if (!const <String>{'id', 'label', 'schemaVersion'}.contains(key)) {
          violations.add(FieldViolation(
            path: '/$key',
            expected: 'a declared field',
            actual: 'unknown key',
            code: 'unknown_field',
          ));
        }
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Gadget>(
        targetType: 'Gadget',
        violations: violations,
      );
    }
    return BoundaryOk<Gadget>(
      Gadget(
        id: raw['id']! as String,
        label: raw['label'] as String? ?? '<unmigrated>',
      ),
    );
  }

  @override
  Object principalKeyOf(Gadget entity) => entity.id;

  @override
  List<ZorphyDescriptorField<Gadget, Object?>> get principalKeyFields =>
      <ZorphyDescriptorField<Gadget, Object?>>[principalKeyField];

  @override
  Map<String, Object?> encodeKey(Gadget entity) => <String, Object?>{
        principalKeyField.name: entity.id,
      };

  @override
  ZorphyBoundaryResult<void> validateKey(Gadget entity) =>
      const BoundaryOk<void>(null);

  @override
  String keyDigest(Gadget entity) {
    final String text = '${entity.id}';
    final String name = principalKeyField.name;
    return '${name.length}:$name^@=${text.length}:$text|';
  }

  @override
  Object? keyComponent(Gadget entity, String field) =>
      field == principalKeyField.name ? entity.id : null;

  @override
  List<ZorphyIndex<Gadget>> get indexes => const <ZorphyIndex<Gadget>>[];

  @override
  ZorphyBoundaryResult<Object?> decodeKey(Map<String, Object?> key) {
    final id = key[principalKeyField.name];
    if (id is String) return BoundaryOk<Object?>(id);
    return const BoundaryErr<Object?>(
      targetType: 'Gadget',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/id',
          expected: 'a String',
          actual: 'missing or ill-typed',
        ),
      ],
    );
  }

  @override
  ZorphyDescriptorField<Gadget, Object?>? fieldByPath(String jsonPointer) => null;

  @override
  Set<String> conflictingPaths(
    ZorphyPatch<Gadget> a,
    ZorphyPatch<Gadget> b,
  ) =>
      const <String>{};

  @override
  ZorphyPatch<Gadget> composePatches(
    ZorphyPatch<Gadget> a,
    ZorphyPatch<Gadget> b,
  ) =>
      a.compose(b);
}

/// A rename patch for [Gadget]: it carries one real change.
final class GadgetRenamePatch implements ZorphyPatch<Gadget> {
  const GadgetRenamePatch(this.label);

  final String label;

  @override
  bool get isEmpty => false;

  @override
  bool get isNotEmpty => true;

  @override
  Gadget apply(Gadget target) => Gadget(id: target.id, label: label);

  @override
  ZorphyPatch<Gadget> compose(ZorphyPatch<Gadget> next) => next;

  @override
  ZorphyPatch<Gadget> invert(Gadget before) => GadgetRenamePatch(before.label);

  @override
  Map<String, Object?> toWire() => <String, Object?>{'label': label};

  @override
  Set<String> get changedPaths => const <String>{'/label'};
}

/// A distinct entity per seed (distinct principal keys).
Gadget gadgetEntity(int seed) => Gadget(id: 'g$seed', label: 'label-$seed');

const GadgetDescriptor gadgetDescriptor = GadgetDescriptor();
''';

/// The sandbox test that wires the kernel conformance suite to the emitted
/// adapters, one group per mechanism, plus the broken-adapter proof.
const String _conformanceTestSource = r'''
import 'dart:async';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/testing.dart';
// Core dev.72 exports its own file_wal persistence classes (zuraffa_core#604)
// while this emitted facade defines the same names locally; hide the kernel
// copies so the local declarations stay unambiguous.
import 'package:zuraffa_core/zuraffa_core.dart'
    hide FileWalStoreDataSource, FileWalRows, PersistentStoreDataSource, PersistentStoreRows, WalCorruption;

import 'package:zfa_store_adapter_conformance/src/persistence/file_wal_store_datasource.dart';
import 'package:zfa_store_adapter_conformance/src/persistence/in_memory_store_datasource.dart';
import 'package:zfa_store_adapter_conformance/src/persistence/persistent_rows.dart';
import 'package:zfa_store_adapter_conformance/src/persistence/probe_support.dart';
import 'package:zfa_store_adapter_conformance/src/persistence/sqlite_store_datasource.dart';

const ZfaConformanceHarness harness = ZfaConformanceHarness(
  group: group,
  test: test,
  expectEqual: expect,
  fail: fail,
  addTearDown: addTearDown,
);

const WidgetDescriptor descriptor = WidgetDescriptor();

ZfaStore freshStore() =>
    ZfaStore(registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[descriptor]));

void main() {
  final adapters = <String, ZfaStoreAdapter<Widget> Function()>{
    'in_memory': () => InMemoryStoreDataSource<Widget>(freshStore(), descriptor),
    'file_wal': () {
      final dir = Directory.systemTemp.createTempSync('zfa_conf_wal_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      return FileWalStoreDataSource<Widget>(
        freshStore(),
        descriptor,
        rows: FileWalRows(directoryPath: dir.path),
      );
    },
    'sqlite': () {
      final dir = Directory.systemTemp.createTempSync('zfa_conf_sqlite_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final rows = SqliteRows.open('${dir.path}/store.db');
      addTearDown(rows.dispose);
      return SqliteStoreDataSource<Widget>(
        freshStore(),
        descriptor,
        rows: rows,
      );
    },
  };

  for (final entry in adapters.entries) {
    group('${entry.key} store adapter', () {
      runStoreAdapterConformanceSuite<Widget>(
        harness: harness,
        createAdapter: entry.value,
        buildEntity: widgetEntity,
        buildPatch: widgetPatch,
        buildFilter: widgetFilter,
      );
    });
  }

  test('the entity wire form is the payload the descriptor writes', () {
    final entity = widgetEntity(7);
    expect(
      entity.toWire(),
      <String, Object?>{'id': 'w7', 'name': 'name-7'},
      reason: 'the entity encodes its own fields, not a throwaway map',
    );
    expect(
      entity.toWire(),
      descriptor.toWire(entity),
      reason: 'the generated entity and its descriptor must agree on the wire',
    );
    expect(
      entity.toWire(depth: 3, maxDepth: 8),
      entity.toWire(),
      reason: 'a leaf entity has no nested wire value for the bound to cut',
    );
  });

  test('batch applies every staged write as one change', () async {
    final adapter = InMemoryStoreDataSource<Widget>(freshStore(), descriptor);
    addTearDown(adapter.dispose);
    await adapter.upsert(widgetEntity(0));
    final mutation = (await adapter.batch((batch) {
      batch.upsert(descriptor, widgetEntity(1));
      batch.delete(descriptor, 'w0');
    })).fold((value) => value, (failure) => fail('batch must commit: $failure'));
    expect(mutation.applied, 2, reason: 'both staged writes must be applied');
    expect(
      (await adapter.readAll()).valueOrNull!.map((w) => w.id).toList(),
      <String>['w1'],
      reason: 'the batch must leave the store holding exactly what it applied',
    );
  });

  for (final mechanism in <String>['file_wal', 'sqlite']) {
    test(
      '$mechanism batch persists every write the commit reports',
      () async {
        final dir = Directory.systemTemp.createTempSync('zfa_batch_${mechanism}_');
        addTearDown(() {
          if (dir.existsSync()) dir.deleteSync(recursive: true);
        });
        final sqlite = mechanism == 'sqlite'
            ? SqliteRows.open('${dir.path}/store.db')
            : null;
        addTearDown(() => sqlite?.dispose());
        final PersistentStoreRows rows =
            sqlite ?? FileWalRows(directoryPath: dir.path);
        final adapter = mechanism == 'sqlite'
            ? SqliteStoreDataSource<Widget>(freshStore(), descriptor, rows: rows)
            : FileWalStoreDataSource<Widget>(freshStore(), descriptor, rows: rows);
        final kept = widgetEntity(0);
        await adapter.upsert(kept);
        final mutation = (await adapter.batch((batch) {
          batch.upsert(descriptor, widgetEntity(1));
          batch.patch(
            descriptor,
            descriptor.zfaPrincipalKeyOf(kept),
            widgetPatch(kept),
          );
          // An absent key: the kernel stages nothing for it.
          batch.delete(descriptor, 'w9');
        })).fold((value) => value, (failure) => fail('batch must commit: $failure'));
        expect(mutation.applied, 2);

        final cold = mechanism == 'sqlite'
            ? SqliteStoreDataSource<Widget>(freshStore(), descriptor, rows: rows)
            : FileWalStoreDataSource<Widget>(freshStore(), descriptor, rows: rows);
        final hydrated = (await cold.load()).valueOrNull ?? const <Widget>[];
        expect(
          hydrated.map((w) => w.id).toList()..sort(),
          <String>['w0', 'w1'],
          reason:
              'the batch must FLUSH the rows it applied — an adapter that '
              'answers Ok without writing loses them here',
        );
        expect(
          hydrated.firstWhere((w) => w.id == 'w0').name,
          'name-0-patched',
          reason: 'the patched entity must be the persisted one',
        );
      },
    );
  }

  test('watchQuery survives disposal mid-debounce', () async {
    final adapter = InMemoryStoreDataSource<Widget>(freshStore(), descriptor);
    final windows = <List<Widget>>[];
    final subscription = adapter
        .watchQuery(adapter.query(), debounce: const Duration(milliseconds: 50))
        .listen(windows.add);
    await Future<void>.delayed(Duration.zero);
    // A paused consumer keeps the done event (and the onCancel that would
    // cancel the pending debounce timer) withheld: the timer fires into the
    // closed controller on resume unless emit() refuses a closed controller.
    subscription.pause();
    await adapter.upsert(widgetEntity(1));
    await adapter.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    subscription.resume();
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();
    expect(
      windows,
      isNotEmpty,
      reason: 'the initial window is emitted on listen',
    );
  });

  test('an unlistened watchQuery on a disposed adapter completes at once', () async {
    final adapter = InMemoryStoreDataSource<Widget>(freshStore(), descriptor);
    final stream = adapter.watchQuery(adapter.query());
    await adapter.dispose();
    expect(
      await stream.toList(),
      isEmpty,
      reason: 'a disposed adapter serves an already-closed stream',
    );
  });

  test('dispose drains a slow _persist instead of truncating it at 1s', () async {
    final dir = Directory.systemTemp.createTempSync('zfa_slow_persist_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final rows = BlockingRows(FileWalRows(directoryPath: dir.path));
    final adapter = FileWalStoreDataSource<Widget>(
      freshStore(),
      descriptor,
      rows: rows,
    );
    final upserting = adapter.upsert(widgetEntity(0));
    await rows.putStarted.future;
    var disposeReturned = false;
    final disposing = adapter.dispose().whenComplete(() {
      disposeReturned = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(
      disposeReturned,
      isFalse,
      reason:
          'dispose returned while _persist() was still running: the 1s bound '
          'truncated the mutation chain and discarded its only reference',
    );
    rows.releasePut.complete();
    await disposing;
    await upserting;
    expect(rows.putCompleted, isTrue);
  });

  test('dispose reports an undrained chain instead of discarding it', () async {
    final dir = Directory.systemTemp.createTempSync('zfa_dispose_report_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final rows = BlockingRows(FileWalRows(directoryPath: dir.path));
    final adapter = FileWalStoreDataSource<Widget>(
      freshStore(),
      descriptor,
      rows: rows,
      disposeTimeout: const Duration(milliseconds: 100),
    );
    final upserting = adapter.upsert(widgetEntity(0));
    await rows.putStarted.future;
    await expectLater(adapter.dispose(), throwsA(isA<TimeoutException>()));
    rows.releasePut.complete();
    await upserting;
  });

  test('a flush failure reconciles the mirror to durable and notifies watchers '
      '(#1912)', () async {
    final dir = Directory.systemTemp.createTempSync('zfa_flush_fail_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    // Fails any durable write for 'w1', so the batch's flush throws after the
    // mirror already holds w1 — the desync the reconcile must pull back.
    final rows = KeyFailingRows(FileWalRows(directoryPath: dir.path), 'w1');
    final adapter = FileWalStoreDataSource<Widget>(
      freshStore(),
      descriptor,
      rows: rows,
    );
    addTearDown(adapter.dispose);

    // A durable baseline whose flush succeeds (key 'w0' is not the bad key).
    await adapter.upsert(widgetEntity(0));

    final snapshots = <List<Widget>>[];
    final sub = adapter.watch().listen(snapshots.add);
    addTearDown(sub.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(snapshots, isNotEmpty, reason: 'the initial snapshot must arrive');

    final result = await adapter.batch((batch) {
      batch.upsert(descriptor, widgetEntity(1));
    });
    final failure = result.fold<Object?>((value) => null, (f) => f);
    expect(
      failure,
      isNotNull,
      reason: 'a failed flush must answer a failure, not a silent success',
    );

    // The mirror reconciles to durable: w1 (the failed put) is gone, leaving
    // the durable baseline w0 — the desync the fix repairs.
    final after = await adapter.readAll();
    expect(
      after.valueOrNull!.map((w) => w.id).toList(),
      <String>['w0'],
      reason: 'the mirror must reconcile to durable, dropping the un-flushed w1',
    );

    // The reconcile notifies watchers AFTER completing, so the notified
    // snapshot is the reconciled mirror (w0 only), not the pre-reconcile one.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(
      snapshots.length,
      greaterThan(1),
      reason: 'the flush-failure reconcile must notify watchers',
    );
    expect(
      snapshots.last.map((w) => w.id).toList(),
      <String>['w0'],
      reason: 'the notified snapshot must be the reconciled mirror',
    );
  });

  test(
      'a failed multi-entity batch leaves mirror and durable at pre-batch state '
      '(#2279)',
      () async {
    final dir = Directory.systemTemp.createTempSync('zfa_batch_multi_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final inner = FileWalRows(directoryPath: dir.path);
    // Fails the Gadget write (the 2nd entity type in the batch) after the
    // Widget write already landed — the partial durable write #2279 is about.
    final rows = KeyFailingRows(inner, 'g1');
    final store = ZfaStore(registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
      descriptor,
      gadgetDescriptor,
    ]));
    final adapter = FileWalStoreDataSource<Widget>(
      store,
      descriptor,
      rows: rows,
    );
    addTearDown(adapter.dispose);

    // Pre-batch baseline: Widget w0 durable and mirrored.
    await adapter.upsert(widgetEntity(0));

    // The batch flushes the Widget row and then fails on the Gadget row.
    final result = await adapter.batch((batch) {
      batch.upsert(descriptor, widgetEntity(1));
      batch.upsert(gadgetDescriptor, gadgetEntity(1));
    });
    expect(
      result.isErr,
      isTrue,
      reason: 'the failed Gadget flush must answer Err, not a silent success',
    );

    // Mirror == pre-batch for BOTH buckets: the Widget w1 write reverted and
    // the Gadget g1 entry (committed by the batch, never flushed) gone.
    final widgets = (await adapter.readAll()).valueOrNull!;
    expect(
      widgets.map((w) => w.id).toList(),
      <String>['w0'],
      reason: 'the Widget mirror must revert the flushed w1',
    );
    final gadgetAdapter = FileWalStoreDataSource<Gadget>(
      store,
      gadgetDescriptor,
      rows: rows,
    );
    addTearDown(gadgetAdapter.dispose);
    final gadgets = (await gadgetAdapter.readAll()).valueOrNull!;
    expect(
      gadgets,
      isEmpty,
      reason: 'the Gadget mirror must drop the phantom g1 the batch committed '
          'but did not flush — the reconcile must cover every touched bucket, '
          'not only the adapter\'s own type',
    );

    // Durable == pre-batch for both buckets: the partial Widget w1 write is
    // undone, and the failed Gadget row never landed. Cold adapters (fresh
    // mirror) load from the rows driver, which is the durable store.
    final coldWidgets =
        FileWalStoreDataSource<Widget>(freshStore(), descriptor, rows: inner);
    addTearDown(coldWidgets.dispose);
    expect(
      (await coldWidgets.load()).valueOrNull!.map((w) => w.id).toList(),
      <String>['w0'],
      reason: 'durable Widget must not hold the partial w1 from the failed batch',
    );
    final coldGadgets = FileWalStoreDataSource<Gadget>(
      freshStore(),
      gadgetDescriptor,
      rows: inner,
    );
    addTearDown(coldGadgets.dispose);
    expect(
      (await coldGadgets.load()).valueOrNull,
      isEmpty,
      reason: 'durable Gadget must not hold g1 from the failed batch',
    );
  });

  test('a stub adapter that answers Ok without writing fails the suite', () async {
    final failures = <({String description, Object error})>[];
    final pending = <Future<void>>[];
    var passed = 0;
    final recording = ZfaConformanceHarness(
      group: (description, body) => body(),
      test: (description, body) {
        pending.add(Future<void>(() async {
          try {
            await body();
            passed++;
          } catch (error) {
            failures.add((description: description, error: error));
          }
        }));
      },
      expectEqual: expect,
      // The suite's own `fail` is a test failure, so the recording harness
      // raises one too: the assertion below proves every failing case is the
      // suite's verdict on the stub, not an infrastructure crash.
      fail: (message) => throw TestFailure(message),
    );

    runStoreAdapterConformanceSuite<Widget>(
      harness: recording,
      createAdapter: () => BrokenStoreAdapter(
        InMemoryStoreDataSource<Widget>(freshStore(), descriptor),
      ),
      buildEntity: widgetEntity,
      buildPatch: widgetPatch,
      buildFilter: widgetFilter,
    );
    for (final future in pending) {
      await future;
    }

    expect(passed, greaterThan(0), reason: 'the suite must run its cases');
    expect(
      failures,
      isNotEmpty,
      reason: 'a stub that answers Ok without writing must fail the suite',
    );
    expect(
      failures.any(
        (failure) => failure.description.toLowerCase().contains('upsert'),
      ),
      isTrue,
      reason: 'the upsert case must catch the unwritten entity',
    );
    // The kernel's suite has exactly ONE documented raw throw, and it is the
    // suite's own verdict: `store_adapter_suite.dart` answers `patched!` for a
    // re-read after a patch, with a comment naming it "the assertion" — a
    // backend that answers null there must throw. That is a `TypeError`, not a
    // `TestFailure`, so this control allows it for that one case and keeps
    // rejecting any other non-TestFailure as an infrastructure crash.
    const patchedReReadCase = 'query agrees with a scan after patch and delete';
    expect(
      failures.every(
        (failure) =>
            failure.error is TestFailure ||
            (failure.description == patchedReReadCase &&
                failure.error is TypeError),
      ),
      isTrue,
      reason:
          'every failing case must be a TestFailure from the suite itself '
          '(or the suite\'s documented null-answer throw on '
          '"$patchedReReadCase"), not an infrastructure crash. Saw: '
          '${failures.map((f) => '${f.description}: ${f.error.runtimeType}').toList()}',
    );
  });
  test(
    'a refused principal key never reaches the rows backend',
    () async {
      final dir = Directory.systemTemp.createTempSync('zfa_key_refusal_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final rows = FileWalRows(directoryPath: dir.path);
      const bytesDescriptor = BytesKeyDescriptor();
      final adapter = FileWalStoreDataSource<Widget>(
        ZfaStore(
          registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[bytesDescriptor]),
        ),
        bytesDescriptor,
        rows: rows,
      );
      addTearDown(adapter.dispose);
      final refused = await adapter.upsert(
        Widget(id: 'w0', name: 'bytes'),
      );
      expect(
        refused,
        isA<Err<Widget, AppFailure>>(),
        reason: 'a key with no canonical form must be refused',
      );
      expect(
        await rows.rows('Widget'),
        isEmpty,
        reason:
            'the store rejects the key during canonicalization, so a row '
            'persisted before that rejection can never be read back',
      );
    },
  );

  test('a failed patch never restores over a newer upsert', () async {
    final dir = Directory.systemTemp.createTempSync('zfa_patch_rollback_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final rows = FailingRows(FileWalRows(directoryPath: dir.path));
    final adapter = FileWalStoreDataSource<Widget>(
      freshStore(),
      descriptor,
      rows: rows,
    );
    addTearDown(adapter.dispose);
    addTearDown(() {
      if (!rows.releasePatchWrite.isCompleted) rows.releasePatchWrite.complete();
    });
    final original = widgetEntity(0);
    await adapter.upsert(original);
    rows.failOnPatchWrite = true;
    final patching = adapter.patch('w0', widgetPatch(original));
    await rows.patchWriteStarted.future;
    rows.signalLaterWrites = true;
    final newer = Widget(id: 'w0', name: 'newer');
    final upserting = adapter.upsert(newer);
    // Drain the event queue: the concurrent upsert reaches its own durable
    // write only if the patch does not hold the key. No clock is raced.
    await pumpEventQueue();
    final raced = rows.laterWriteStarted.isCompleted;
    rows.releasePatchWrite.complete();
    final patched = await patching;
    await upserting;
    expect(
      raced,
      isFalse,
      reason:
          'the upsert must wait for the in-flight patch of the same key '
          'instead of writing beside it',
    );
    expect(patched, isA<Err<Widget, AppFailure>>());
    final read = await adapter.read('w0');
    expect(
      read.valueOrNull?.name,
      'newer',
      reason:
          'the failed patch must leave the in-memory value untouched, never '
          'restore the pre-patch entity over a newer successful upsert',
    );
  });

  test('a mutation after dispose is refused, not written', () async {
    final dir = Directory.systemTemp.createTempSync('zfa_disposed_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final rows = FileWalRows(directoryPath: dir.path);
    final adapter = FileWalStoreDataSource<Widget>(
      freshStore(),
      descriptor,
      rows: rows,
    );
    await adapter.upsert(widgetEntity(0));
    await adapter.dispose();
    final refused = await adapter.upsert(Widget(id: 'w0', name: 'late'));
    expect(
      refused,
      isA<Err<Widget, AppFailure>>(),
      reason: 'a disposed adapter must refuse a mutation, not write it',
    );
    final cold = FileWalStoreDataSource<Widget>(
      freshStore(),
      descriptor,
      rows: rows,
    );
    addTearDown(cold.dispose);
    final hydrated = await cold.load();
    expect(
      hydrated.valueOrNull?.map((w) => w.name).toList(),
      <String>['name-0'],
      reason: 'the refused mutation must never reach the rows backend',
    );
  });

  test('a held patch orders compare-and-set and delete of its key', () async {
    final dir = Directory.systemTemp.createTempSync('zfa_patch_orders_');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final rows = FailingRows(FileWalRows(directoryPath: dir.path));
    final adapter = FileWalStoreDataSource<Widget>(
      freshStore(),
      descriptor,
      rows: rows,
    );
    addTearDown(adapter.dispose);
    addTearDown(() {
      if (!rows.releasePatchWrite.isCompleted) rows.releasePatchWrite.complete();
    });
    final original = widgetEntity(0);
    await adapter.upsert(original);
    rows.failOnPatchWrite = true;
    final patching = adapter.patch('w0', widgetPatch(original));
    await rows.patchWriteStarted.future;
    rows.signalLaterWrites = true;
    final swapping = adapter.compareAndSet(
      'w0',
      (current) => current != null,
      (current) => Widget(id: 'w0', name: 'cas'),
    );
    final deleting = adapter.delete('w0');
    await pumpEventQueue();
    final raced = rows.laterWriteStarted.isCompleted;
    rows.releasePatchWrite.complete();
    final patched = await patching;
    await swapping;
    await deleting;
    expect(
      raced,
      isFalse,
      reason:
          'compare-and-set and delete must wait for the in-flight patch of '
          'the same key instead of writing beside it',
    );
    expect(patched, isA<Err<Widget, AppFailure>>());
    final read = await adapter.read('w0');
    expect(
      read.valueOrNull,
      isNull,
      reason: 'the chained delete runs last, after the swap',
    );
  });

  group('typed principal keys survive a reload and erase cleanly (issue #2186)', () {
    Future<void> assertTypedKeyRoundTrips(
      ZorphyEntityDescriptor<Widget> descriptor,
      Object Function(Widget entity) keyFor, {
      bool reorderMap = false,
    }) async {
      final dir = Directory.systemTemp.createTempSync('zfa_typed_key_');
      addTearDown(() => dir.deleteSync(recursive: true));
      ZfaStore store() => ZfaStore(
            registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[descriptor]),
          );
      FileWalStoreDataSource<Widget> open() => FileWalStoreDataSource<Widget>(
            store(),
            descriptor,
            rows: FileWalRows(directoryPath: dir.path),
          );
      final entity = widgetEntity(7);
      final writer = open();
      addTearDown(writer.dispose);
      expect(
        await writer.upsert(entity),
        isNot(isA<Err<Widget, AppFailure>>()),
        reason: 'upsert under a ${descriptor.runtimeType} principal key '
            'must succeed',
      );
      final Object key = keyFor(entity);
      final Object eraseKey = reorderMap && key is Map<String, Object?>
          ? Map<String, Object?>.fromEntries(key.entries.toList().reversed)
          : key;
      final cold = open();
      addTearDown(cold.dispose);
      await cold.load();
      expect(
        (await cold.read(key)).valueOrNull?.name,
        entity.name,
        reason: 'the row must survive a reload before the erase',
      );
      await writer.delete(eraseKey);
      final cold2 = open();
      addTearDown(cold2.dispose);
      await cold2.load();
      expect(
        (await cold2.read(eraseKey)).valueOrNull,
        isNull,
        reason: 'the typed key must erase cleanly — the row is gone after a '
            'reload — including a reordered composite Map',
      );
    }

    test('a DateTime principal key persists, reloads, and erases', () async {
      final descriptor = DateTimeKeyDescriptor();
      await assertTypedKeyRoundTrips(
        descriptor,
        (entity) => descriptor.keyFor(entity),
      );
    });

    test('an Enum principal key persists, reloads, and erases', () async {
      final descriptor = EnumKeyDescriptor();
      await assertTypedKeyRoundTrips(
        descriptor,
        (entity) => descriptor.keyFor(entity),
      );
    });

    test('a reordered composite Map principal key erases the same row',
        () async {
      final descriptor = MapKeyDescriptor();
      await assertTypedKeyRoundTrips(
        descriptor,
        (entity) => descriptor.keyFor(entity),
        reorderMap: true,
      );
    });
  });
}

/// An adapter that answers `Ok` from `upsert` without writing anything: the
/// exact shape the conformance suite exists to reject.
final class BrokenStoreAdapter implements ZfaStoreAdapter<Widget> {
  BrokenStoreAdapter(this._inner);

  final ZfaStoreAdapter<Widget> _inner;

  @override
  ZorphyEntityDescriptor<Widget> get descriptor => _inner.descriptor;

  @override
  Future<Result<Widget?, AppFailure>> read(Object key) => _inner.read(key);

  @override
  Future<Result<List<Widget>, AppFailure>> readAll() => _inner.readAll();

  @override
  Future<Result<Widget, AppFailure>> decode(
    Map<String, Object?> raw, {
    ZfaComputePool? computePool,
  }) => _inner.decode(raw, computePool: computePool);

  @override
  Future<Result<Widget, AppFailure>> upsert(Widget entity) async =>
      Result<Widget, AppFailure>.ok(entity);

  @override
  Future<Result<Widget?, AppFailure>> compareAndSet(
    Object key,
    bool Function(Widget? current) predicate,
    Widget Function(Widget? current) next,
  ) => _inner.compareAndSet(key, predicate, next);

  @override
  Future<Result<Widget, AppFailure>> patch(
    Object key,
    ZorphyPatch<Widget> patch,
  ) => _inner.patch(key, patch);

  @override
  Future<Result<bool, AppFailure>> delete(Object key) => _inner.delete(key);

  @override
  Future<Result<ZfaStoreMutation, AppFailure>> batch(
    void Function(ZfaStoreBatch batch) mutations,
  ) => _inner.batch(mutations);

  @override
  ZfaQuery<Widget> query({ZorphyFilter<Widget>? where}) =>
      _inner.query(where: where);

  @override
  Stream<List<Widget>> watch({ZorphyFilter<Widget>? where}) =>
      _inner.watch(where: where);

  @override
  Stream<List<Widget>> watchQuery(
    ZfaQuery<Widget> query, {
    Duration debounce = Duration.zero,
  }) => _inner.watchQuery(query, debounce: debounce);

  @override
  Future<Result<List<Widget>, AppFailure>> load() => _inner.load();

  @override
  Future<void> dispose() => _inner.dispose();
}

/// A rows driver that holds one chosen write open, then fails it, and can
/// signal every later write.
///
/// The barrier lets a test start concurrent mutations exactly while a durable
/// write is suspended, the window the old patch rollback used to clobber; the
/// later-write signal makes the interleaving observable without racing a wall
/// clock.
final class FailingRows implements PersistentStoreRows {
  FailingRows(this._inner);

  final PersistentStoreRows _inner;
  final Completer<void> patchWriteStarted = Completer<void>();
  final Completer<void> releasePatchWrite = Completer<void>();
  final Completer<void> laterWriteStarted = Completer<void>();
  bool failOnPatchWrite = false;
  bool signalLaterWrites = false;

  @override
  Future<List<Map<String, Object?>>> rows(String collection) =>
      _inner.rows(collection);

  void _signalLater() {
    if (signalLaterWrites && !laterWriteStarted.isCompleted) {
      laterWriteStarted.complete();
    }
  }

  @override
  Future<void> put(
    String collection,
    Object key,
    Map<String, Object?> row,
  ) async {
    if (failOnPatchWrite) {
      failOnPatchWrite = false;
      patchWriteStarted.complete();
      await releasePatchWrite.future;
      throw StateError('disk full');
    }
    _signalLater();
    await _inner.put(collection, key, row);
  }

  @override
  Future<bool> erase(String collection, Object key) async {
    _signalLater();
    return _inner.erase(collection, key);
  }
}

/// A rows driver that holds every write until the test releases it, so a
/// disposal racing an in-flight durable write is observable without a clock.
final class BlockingRows implements PersistentStoreRows {
  BlockingRows(this._inner);

  final PersistentStoreRows _inner;
  final Completer<void> putStarted = Completer<void>();
  final Completer<void> releasePut = Completer<void>();
  bool putCompleted = false;

  @override
  Future<List<Map<String, Object?>>> rows(String collection) =>
      _inner.rows(collection);

  @override
  Future<void> put(
    String collection,
    Object key,
    Map<String, Object?> row,
  ) async {
    if (!putStarted.isCompleted) putStarted.complete();
    await releasePut.future;
    await _inner.put(collection, key, row);
    putCompleted = true;
  }

  @override
  Future<bool> erase(String collection, Object key) =>
      _inner.erase(collection, key);
}

/// A [PersistentStoreRows] that fails every write whose ROW is the entity
/// [badKey], to exercise the adapter's flush-failure path (#1912): the batch
/// dirties the mirror with the entity before [_flush] persists it, so a
/// failing put leaves the mirror ahead of the durable rows and the reconcile
/// must pull the un-flushed entity back out. Matched on the row (not the rows
/// key) because the adapter persists under the principal-key digest, not the
/// raw key.
final class KeyFailingRows implements PersistentStoreRows {
  KeyFailingRows(this._inner, this.badKey);

  final PersistentStoreRows _inner;
  final String badKey;
  int failedPuts = 0;

  @override
  Future<List<Map<String, Object?>>> rows(String collection) =>
      _inner.rows(collection);

  @override
  Future<void> put(
    String collection,
    Object key,
    Map<String, Object?> row,
  ) async {
    if (row['id'] == badKey) {
      failedPuts++;
      throw StateError('injected flush failure for $badKey');
    }
    await _inner.put(collection, key, row);
  }

  @override
  Future<bool> erase(String collection, Object key) =>
      _inner.erase(collection, key);
}
''';
