/// The durable-runtime storage factory (ZFC-023 / #79 rulings Q8, Q23).
///
/// [DurableStorageFactory] emits the single-owner durable storage backends a
/// generated `ZuraffaBootstrap` wires its durable runtime onto. They are the
/// DURABLE RUNTIME axis and are deliberately distinct artifacts from the
/// entity-CRUD axis (`PersistenceFactory`'s `*_store_datasource.dart`,
/// Q8): these implement the four runtime durability interfaces —
/// `ZfaTaskStorage`, `ZfaIdempotencyStorage`, `ZfaJournalStorage`,
/// `ZfaOutboxStorage` — under one single-owner fence, never
/// `ZfaStoreAdapter<T>`:
///
/// - `jsonl_durable_storage.dart` — `JsonlDurableStorage`, an append-only
///   JSON-lines log (one record envelope per line, write-ahead + flush before
///   every mutation returns, compaction rewrites atomically via temp + rename).
/// - `sqlite_durable_storage.dart` — `SqliteDurableStorage`, the same
///   single-owner, crash-safe engine behind the same contract, backed by the
///   native `package:sqlite3` driver in a table-per-interface layout under a
///   `durable_` namespace (`durable_tasks`, `durable_checkpoints`,
///   `durable_idempotency`, `durable_journal`, `durable_outbox`,
///   `durable_cursor`) plus `durable_meta` for the schema stamp. Every write
///   is a committed SQL statement, so durability is the database's, not a
///   text codec's (issue #104 / #419).
///
/// Every persisted payload round-trips through the record's own Zorphy wire
/// codec (`toWire()` / `fromWire(...).getOrThrow()`), so a schema change is
/// the archetype's, never this backend's. Emission is 100%
/// `package:code_builder` (zero `StringBuffer`), byte-deterministic, and the
/// emitted sources carry no `Impl` suffix.
library;

import 'package:code_builder/code_builder.dart';
import 'package:meta/meta.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
part 'durable_storage_class_emitters.dart';
part 'durable_storage_shared_emitters.dart';
part 'durable_storage_class_tails.dart';
part 'durable_storage_class_consts.dart';
part 'durable_storage_class_emitters_jsonl.dart';
part 'durable_storage_class_emitters_sqlite.dart';
part 'durable_storage_task_emitters.dart';
part 'durable_storage_task_emitters_idem.dart';
part 'durable_storage_journal_emitters.dart';
part 'durable_storage_outbox_emitters.dart';
part 'durable_storage_engine_emitters.dart';
part 'durable_storage_engine_apply_emitters.dart';
part 'durable_storage_rewrite_emitters.dart';
part 'durable_storage_rewrite_tails.dart';
part 'durable_storage_container_emitters.dart';

/// Whether the kernel at [coreVersion] refuses a non-due `waiting` record in
/// `tryAcquire` (issue #680). Zuraffa_core dev.76 added the gate and refuses
/// the non-due waiting record unconditionally; dev.72 and earlier have no such
/// gate at all, and an unversioned / unparsable target is treated as pre-.76
/// — the degradation that cannot invent a refusal the kernel does not make.
bool _kernelHasNonDueWaitingGate(String coreVersion) {
  if (coreVersion.trim() == 'unversioned' || coreVersion.trim().isEmpty) {
    return false;
  }
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed >= Version(8, 0, 0, pre: 'dev.76');
}

/// The two durable-runtime storage backends the factory emits.
enum DurableStorageBackend {
  /// Append-only JSON-lines log.
  jsonl,

  /// Table-partitioned store on the native `package:sqlite3` driver.
  sqlite;

  /// Every backend, as the shared default of the selection sets that gate
  /// emission (zuraffa_codegen#620).
  static const Set<DurableStorageBackend> all = {jsonl, sqlite};
}

/// The deterministic durable-runtime storage factory (ZFC-023, #79 Q8/Q23).
@immutable
final class DurableStorageFactory {
  /// Creates a durable storage factory.
  const DurableStorageFactory();

  /// The module stem for [backend] (Q8: distinct from `*_store_datasource`).
  String moduleStem(DurableStorageBackend backend) => switch (backend) {
    DurableStorageBackend.jsonl => 'jsonl_durable_storage',
    DurableStorageBackend.sqlite => 'sqlite_durable_storage',
  };

  /// The emitted class name for [backend].
  String className(DurableStorageBackend backend) => switch (backend) {
    DurableStorageBackend.jsonl => 'JsonlDurableStorage',
    DurableStorageBackend.sqlite => 'SqliteDurableStorage',
  };

  /// Emits `jsonl_durable_storage.dart` — the JSON-lines backend.
  String emitJsonlDurableStorage({String coreVersion = 'unversioned'}) =>
      emit(DurableStorageBackend.jsonl, coreVersion: coreVersion);

  /// Emits the jsonl backend as a library root + part files (issue #1871).
  ///
  /// The root carries the proof.v2 header, the imports, the part directives,
  /// the private state base and the `JsonlDurableStorage` facade (`open`/
  /// `close`). Each part file carries one domain group as a private mixin over
  /// that base, and the single-owner arbiter statics become top-level
  /// functions. Every emitted file is `<= 600` LOC (target 200-500) and the
  /// public API is unchanged: `JsonlDurableStorage` stays the exported class
  /// with the same members, so this is a pure move. The relative keys are
  /// root-first, to be joined onto the emission directory by the caller. The
  /// single-file emission (`emitJsonlDurableStorage`) stays for the legacy
  /// path and for the bootstrap embedding.
  ///
  /// The split lives in the `_DurableStorageJsonlSplitEmitters` extension so
  /// the method groups stay reachable from one place; this entry point is the
  /// factory's public face of it.
  Map<String, String> emitJsonlDurableStorageFiles({
    String coreVersion = 'unversioned',
  }) => _buildJsonlSplitFiles(coreVersion);

  /// Emits `sqlite_durable_storage.dart` — the table-partitioned backend.
  String emitSqliteDurableStorage({String coreVersion = 'unversioned'}) =>
      emit(DurableStorageBackend.sqlite, coreVersion: coreVersion);

  /// Emits the sqlite backend as a library root + part files (issue #1864,
  /// tracked by #1868).
  ///
  /// The root carries the proof.v2 header, the imports, the part directives,
  /// the private state base and the `SqliteDurableStorage` facade (`open`/
  /// `close`/`database` plus the transaction helpers). Each part file carries
  /// one domain group as a private mixin over that base, and the single-owner
  /// arbiter statics become top-level functions. Every emitted file is
  /// `<= 600` LOC (target 200-500) and the public API is unchanged:
  /// `SqliteDurableStorage` stays the exported class with the same members, so
  /// this is a pure move. The relative keys are root-first, to be joined onto
  /// the emission directory by the caller. The jsonl backend keeps the
  /// single-file emission (`emitJsonlDurableStorage`); its split is #2596.
  ///
  /// The split lives in the `_DurableStorageSplitEmitters` extension so the
  /// method groups stay reachable from one place; this entry point is the
  /// factory's public face of it.
  Map<String, String> emitSqliteDurableStorageFiles({
    String coreVersion = 'unversioned',
  }) => _buildSqliteSplitFiles(coreVersion);

  /// Emits the backend library for [backend].
  String emit(DurableStorageBackend backend, {required String coreVersion}) {
    final spec = buildLibrary(backend, coreVersion: coreVersion);
    return '${_header(backend, coreVersion)}\n\n'
        '${CodeBuilderFactory.emit(spec)}';
  }

  /// The pure `code_builder` library of [backend], before formatting.
  ///
  /// Public so a composing emitter (the `AppBootstrap` emitter embedding its
  /// storage class) merges the directives and declarations into ONE library
  /// instead of concatenating two formatted ones, which would place the second
  /// library's imports after the first one's declarations.
  Library buildLibrary(
    DurableStorageBackend backend, {
    String coreVersion = 'unversioned',
  }) {
    final className = this.className(backend);
    return Library((lib) {
      lib.directives.addAll(_imports(backend));
      lib.body.add(_buildClass(className, backend, coreVersion));
      if (backend == DurableStorageBackend.jsonl) {
        // The shared `_rewrite` body stages its temp file through the two
        // library-private `_rewriteIsolateTag` / `_rewriteSeq` variables; the
        // flat single-file library needs them alongside the class (the split
        // path declares them in its root — see
        // `_DurableStorageJsonlSplitEmitters._jsonlRewriteStatics`).
        lib.body.addAll(_jsonlRewriteStatics());
      }
    });
  }

  List<Directive> _imports(DurableStorageBackend backend) =>
      importUrisFor(backend).map(Directive.import).toList(growable: false);

  /// The import URIs the emitted backend needs, in emission order.
  ///
  /// Public so a composing emitter (the `AppBootstrap` emitter embedding its
  /// storage class) can union these with its own URIs without emitting the
  /// same import twice.
  static const List<String> importUris = <String>[
    'dart:async',
    'dart:convert',
    'dart:io',
    'package:zuraffa_core/durable.dart',
    // The typed failure every refused open answers with (a held lock, a
    // corrupt persisted record): `AppFailure` lives in the runtime domain.
    'package:zuraffa_core/runtime.dart',
  ];

  /// The import URIs [backend]'s emitted library needs, derived from
  /// [importUris] plus the backend's own driver insertion.
  ///
  /// The SQLite backend adds the native driver after `dart:io`; the JSONL
  /// backend is pure `dart:io`. Deriving from the shared list keeps the two
  /// backends from drifting when a shared import is added. Public for the
  /// same reason as [importUris]: a composing emitter unions the backend's
  /// own directives into its library.
  static List<String> importUrisFor(DurableStorageBackend backend) {
    final uris = <String>[...importUris];
    if (backend == DurableStorageBackend.sqlite) {
      uris.insert(uris.indexOf('dart:io') + 1, 'package:sqlite3/sqlite3.dart');
    }
    return List<String>.unmodifiable(uris);
  }
}
