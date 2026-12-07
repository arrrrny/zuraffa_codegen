## Unreleased

- Resolve **one** `UseCase` suffix for every use-case name (#171, follow-up to
  #138). The default-name fix only covered the bare-target spelling: an
  explicitly suffixed spec still reached `UseCaseFactory.durableUseCase`, which
  appended `UseCase` again, so `make usecase:UpdateProductUseCase` emitted
  `class UpdateProductUseCaseUseCase`, `registerUpdateProductUseCaseDurableTask`,
  `taskName: 'UpdateProductUseCase'` and wrote `update_product_use_case.dart`.
  `naming.dart` now owns the rule (`useCaseClassName` / `useCaseTaskName`) and
  the AST emitter's spec, the plugin's spec, the factory and
  `DurableUseCaseBindingSpec` all resolve through it, so both spellings of a
  use case emit the same class, registry helper, task id and file stem. A
  project generated from the suffixed spelling keeps its old
  `update_product_use_case.dart`: nothing deletes it, so delete that file by
  hand — the new `update_product.dart` is its replacement, not a duplicate.

- Raise the declared Dart SDK floor from `^3.11.0` to `^3.13.0` (#166). The
  `^3.11.0` floor was already unsatisfiable — `zorphy` declares
  `sdk: ">=3.12.0 <4.0.0"`, so nothing could resolve on 3.11 — and the program
  decision is 3.13. CI pins Dart 3.14.0, so the new floor is exercised on
  every run. The same change raises `zorphy` / `zorphy_annotation` to
  `^3.1.0` and `zuraffa_core` to `^8.0.0-dev.9`.

- Add the five-gate pre-commit pipeline (`PreCommitPipeline`, #126). Gates 1–4
  run before a byte reaches the tree: Gate 1 fails a 0-op plan closed with the
  typed `EmptyPlanException` unless the plugin declares `allowEmptyReason`;
  Gate 2 runs the `ArchetypeValidator` seam (backed by zorphy's
  `ZorphyArchetypeValidator`, zorphy#601) over every emitted file and fails
  closed — naming the missing dependency — when the published zorphy predates
  the validator; Gate 3 formats every `.dart` payload through the existing
  `DartFormatterSeam`; Gate 4 commits atomically and writes a SHA-256 receipt
  under `.zfa/receipts/`. Gate 5 (compile smoke) stays in `make --check`
  (`check_sandbox.dart`), never the write path. `runMake` now enforces Gate 1
  per step, and `GenerationPlan` carries the per-plugin `allowEmptyReason`
  opt-in.

## 8.0.0-dev.7

- The emitted `zuraffa` facade pins `zuraffa_core ^8.0.0-dev.6` by default
  (`ManifestReader.defaultCoreVersion`, previously `dev.3`). The facade's
  bootstrap and durable storage consume `package:zuraffa_core/durable.dart`,
  which first ships on that line; an older pin resolved to a kernel without
  the barrel, so the emitted package could not compile against the core it
  was read from.
- The curated `lib/zuraffa.dart` barrel re-exports the durable runtime surface
  the emitted `ZuraffaBootstrap` exposes: the sealed `ZfaPersistenceDescriptor`
  family, `ZfaSupervisor`, `ZfaTaskRegistry`, `ZfaTaskRunner`,
  `ZfaIdempotencyStore`, `ZfaWalJournal`, `ZfaOutboxStorage`, and
  `ZorphyEntityDescriptor`. An application importing only `package:zuraffa` can
  now name every type in `initialize(persistence:, registerUseCases:)` and the
  bootstrap's public runtime fields. The persistence descriptors are runtime
  input, not compiler-only surface, and are the exception to the barrel's
  `*Descriptor` hiding rule (arrrrny/zuraffa_codegen#116, #106).
- Add `zuraffa_facade_consumer_compiles_clean_test`: a consumer package that
  imports only the facade barrel and names the bootstrap's whole public
  surface must analyze clean, so a type the allowlist omits fails the suite
  instead of shipping invisible to applications.
- `zuraffa_package_compiles_clean_test` resolves `zuraffa_core` to the copy
  this generator resolved, so the gate measures the emitted code against the
  kernel it was read from.
- `package:zuraffa_codegen` exports the durable emitter, factory and proof
  surface (action plans 36/44/45): `BootstrapAstEmitter` and its specs,
  `UseCaseAstEmitter` (with `DurablePhaseSpec`, `UseCaseDependencySpec`,
  `UseCaseEmissionException`), `DiBootstrapFactory` and its three specs,
  `DurableStorageFactory`, `BoundaryHygieneAuditor`, `ProofChainRunner`,
  `ProofDiagnostic`, `ProofReport`, `ProofSeverity` and `ReceiptVerifier`.
  The emitter's `UseCaseSpec` is hidden from the barrel because the plugin
  kernel's same-named spec already owns the bare name there; the emitter's
  stays reachable by its import path.
- Export `usecase_patterns.dart`, so `UseCaseKind` is nameable through the
  barrel. `UseCaseSpec` was already exported with a required `kind:` parameter
  typed `UseCaseKind`, which lived in a file the barrel never exported — a
  consumer could name the class but not construct it.
- `test/zuraffa_codegen_test.dart` pins the durable and proof surface the
  barrel must expose, including which of the two `UseCaseSpec` classes the
  bare name resolves to.
- Add `DiBootstrapFactory` (ZCG-011 / #106). It consumes
  `ZfaLayerSpec.diContract` and emits the three DI and bootstrap files for
  Layer 3: `lib/src/di/zfa_container.dart` (a zero-reflection typed locator),
  `lib/src/di/get_it_container_adapter.dart` (a `get_it`-shaped bridge) and
  `lib/src/di/zuraffa_bootstrap.dart` — the composition root that registers
  every `ZorphyEntityDescriptor<T>` into a `ZfaTypeRegistry`, honors
  `ZfaDiBootstrapDescriptor.eagerSingletons` (eager versus first-resolve store),
  and supervises the `ZfaSyncOutbox` / `ZfaReactionBus`.
- Add `TestingFactory` (#107). It consumes
  `ZfaLayerSpec.testingContract` and emits the `lib/zuraffa_testing.dart` barrel
  plus the four testing support files — `zfa_proof_harness.dart`,
  `world_differential_gate.dart`, `fault_injecting_datasource.dart` and
  `fault_injecting_provider.dart`. Each emitted file imports only the published
  `package:zuraffa_core` surface it consumes (no cross-factory imports), so the
  output resolves and compiles clean against pub.dev.
- Both axes emit through `package:code_builder` (zero `StringBuffer`), are
  byte-deterministic, and signal contract misuse through the typed
  `ZfaMisuseError` with a `fixHint` rather than a raw exception.

## 8.0.0-dev.6

- Add `ZfaLayerSpec` (curated `publicExports` allowlist) and
  `BarrelFactory`, emitting `lib/zuraffa.dart` as one
  `Directive.export(show:)` per source library so compiler-only `Zfa*Descriptor`
  types are structurally hidden; wired into `ZuraffaPackageEmitter._barrel`
  (arrrrny/zuraffa_codegen#116, ZFA-002).

## 8.0.0-dev.5

- Move every active core gate and scaffold from bootstrap git/path sources to
  hosted `zuraffa_core ^8.0.0-dev.3`; pin the self-host emitter default and
  provenance to dev.3 (arrrrny/zuraffa_codegen#111).
- Pin `zorphy` and `zorphy_annotation` to the hosted `^3.0.2` stable release
  (the `3.0.0-dev.N` prerelease line is retired); the dependency boundary test
  holds both the declared constraint and the committed lock.
- Retire bootstrap-era `publish_to: none` and `zuraffa_core` path assumptions
  from release/PUBLISH guidance and hosted dependency gates.

## 8.0.0-dev.4

- Pub-points pass: the two 10-point checks pana held the package at 140/160 for
  are fixed. The `pubspec.yaml` `description` is shortened to the 60–180
  character window pub.dev scores, and the package gains a runnable `example/`
  (`example/bin/zuraffa_codegen_example.dart`) — the "Package has an example"
  documentation check.

## 8.0.0-dev.3

- Staging publishability pass: add `repository`/`homepage` to the pubspec and
  consolidate the top-level `tools/` scripts into the singular `tool/` directory
  so `dart pub publish --dry-run` is warning-free (the staging gate before a
  production publish).

## 8.0.0-dev.2

- First publish of the Layer 2 generator to pub.dev. `zuraffa_core` moves from
  the git source to the hosted `^8.0.0-dev.2` constraint now that the kernel is
  published on the `8.0.0-dev.N` line (arrrrny/zuraffa#2257) — a git-sourced
  dependency cannot be published, so this is what makes the carrier publishable.

## 8.0.0-dev.1

- First published carrier of the Zuraffa v8 Layer 2 generator line, carrying
  the closed upstream epic #15 (ZCG-000 — pure-Dart AST generator & verifier
  split anchored on zorphy 3.0.0-dev.10 and zuraffa_core v8.0.0). Unblocks the
  consumers locked on `arrrrny/zuraffa_codegen#15`.

## 0.0.1

- Initial scaffold (pre-release line `8.0.0-dev.N` begins with the first published carrier).