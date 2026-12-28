# Bug Assessment: Emit jsonl/sqlite durable storage into the zuraffa_core bootstrap target

- **Slug**: core-target-durable-storage
- **Created**: 2026-12-27T11:20:00Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1958
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

`zuraffa_core` 8.0.0-dev.68 (master fc09b2a) exports
`ZuraffaBootstrap.run`, but its generated bootstrap rejects
`FileWalPersistenceDescriptor` / `SqlitePersistenceDescriptor` with
`AppFailure.storage` code `storage.unsupported_backend`, leaving only
in-memory. Repro:

```
ZuraffaBootstrap.run(descriptors: [], persistence: FileWalPersistenceDescriptor(directoryPath: "/tmp/x"))
  -> Err(AppFailure, code: storage.unsupported_backend, ...)
ZuraffaBootstrap.run(descriptors: [], persistence: SqlitePersistenceDescriptor())
  -> Err(... storage.unsupported_backend ...)
control: InMemoryPersistenceDescriptor -> Ok
```

Blocks `arrrrny/zuraffa_core#591` and the `arrrrny/dart_web_scraper #843`
swap to zuraffa_core (a durable FileWal bootstrap cannot go green).

## Symptom

The zuraffa_core DI bootstrap emitted by the codegen core target wires only
the in-memory backend; the FileWal/Sqlite descriptor arms throw a typed
`AppFailure.storage`. Consumers of zuraffa_core cannot bootstrap durable
storage at all.

## Reproduction

1. `dart run tool/gen_core_di.dart <out> 8.0.0-dev.68` emits only
   `lib/src/di/{zfa_container,zuraffa_bootstrap,process_idempotency_owner_provider}.dart`
   (3 files, measured 2026-12-27) — no storage classes, and the emitted root
   carries a `part 'zuraffa_bootstrap/lifecycle.dart'` directive the tool does
   not write.
2. The bootstrap spec is built with `durableBackends: <DurableStorageBackend>{}`
   (`lib/src/core/builder/factories/di_bootstrap_core_target.dart:27`), so
   `di_bootstrap_run_emitters.dart` emits the throwing arms
   (`'storage.unsupported_backend'`, `--> fix: select the file_wal/sqlite
   persistence backend.`) instead of `JsonlDurableStorage.open` /
   `SqliteDurableStorage.open`.

## Suspected Code Paths

- `lib/src/core/builder/factories/di_bootstrap_core_target.dart:21-40`
  (`emitCoreDi`) — hardcodes `durableBackends: <DurableStorageBackend>{}` and
  emits only 3 files, never the part file the root references.
- `lib/src/core/builder/factories/di_bootstrap_run_emitters.dart:87,107` —
  the throwing arms gated on `spec.emitsJsonlStorage` / `emitsSqliteStorage`.
- `lib/src/core/builder/factories/di_bootstrap_core_emitters.dart:144-230`
  (`emit`) — the package emitter already emits the full backend set and the
  jsonl/sqlite storage classes under `lib/src/infrastructure/durable/`; the
  core target does not mirror it.

## Root Cause Hypothesis

High confidence: the core target hardcodes the in-memory-only backend set and
a 3-file emission, so the generated zuraffa_core bootstrap has no storage
classes and no real FileWal/Sqlite arms. The umbrella emitter
(`zuraffa_package_emitter.dart` -> `_durableBackendsFor`) already emits the
full set and bootstraps FileWal/Sqlite fine; the core target simply was not
updated when the split root+part emission (#1866) and the storage class
emitters landed. The reason core shipped in-memory-only was the
`dart_io_boundary_test` ban on `dart:io` outside `lib/src/runtime/link/` —
that is an architecture decision to revisit explicitly, not a reason to keep
the bootstrap crippled.

## Proposed Remediation

**Preferred**: make the core target mirror the umbrella emission:

1. `emitCoreDi` builds the bootstrap spec with `durableBackends:
   DurableStorageBackend.all` (jsonl+sqlite) and emits the complete set:
   bootstrap root + lifecycle part (the root currently references a part the
   tool never writes), the jsonl/sqlite storage classes under
   `lib/src/infrastructure/durable/` (reusing `DurableStorageFactory`, same as
   the package emitter), and the core container/owner provider.
2. The emitted core bootstrap then imports `dart:io` + the storage files (the
   core emitters already add those imports when the flags are set — verified:
   `di_bootstrap_core_emitters.dart:282-298`) and the run emitters wire the
   real `JsonlDurableStorage.open` / `SqliteDurableStorage.open` arms.
3. Record the `dart:io` boundary decision explicitly: the core DI/durable
   tier is admitted as platform-bound (matching the umbrella), not a silent
   gate widening. The `dart_io_boundary_test` lives in zuraffa_core (downstream);
   this PR records the decision in the emitter and the PR body, and the
   zuraffa_core regeneration carries the matching test update.

**Files likely to change**:
- `lib/src/core/builder/factories/di_bootstrap_core_target.dart` (the fix)
- `test/core/builder/factories/di_bootstrap_core_target_test.dart` (new
  regression: source-golden on `emitCoreDi`, compiles-clean against real
  zuraffa_core, runtime `run(FileWal)`/`run(Sqlite)` -> `Ok`)

**Tests to add or update**:
- source-golden: the emitted core set is complete (root+part+jsonl storage +
  parts + sqlite storage + parts + owner provider), the part contains the real
  storage arms and no `storage.unsupported_backend`, the root imports
  `dart:io` + the storage files, and no third `durableBackends: {}` regression.
- compiles-clean: the emitted core set analyzes clean against the real
  zuraffa_core (fixture adds `sqlite3`, as the package emitter's gate does).
- runtime: regenerate the core DI, overlay it on a zuraffa_core copy, run
  `ZuraffaBootstrap.run` with FileWal and Sqlite, assert `Ok` — the issue's
  acceptance criterion 2.

## Risks & Considerations

- The emitted sqlite storage needs `package:sqlite3` in zuraffa_core's pubspec;
  the published 8.0.0-dev.67 does not declare it. The zuraffa_core
  regeneration must add that dependency (downstream, with the regeneration).
  The compiles-clean/runtime fixture supplies `sqlite3` directly, so the
  emitted code's correctness is provable here.
- `dart_io_boundary_test` (zuraffa_core) must be updated in the regeneration
  to admit the core DI/durable tier — recorded as an explicit architecture
  decision, never a silent widening.
- The core owner provider stays the non-`dart:io` random-id provider (minimal
  diff); only the durable tier becomes platform-bound.

## Open Questions

- [NEEDS CLARIFICATION: none blocking — the issue body fixes scope, root
  cause and acceptance criteria.]
