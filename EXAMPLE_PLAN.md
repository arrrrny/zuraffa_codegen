---
schema_version: 1
repo: arrrrny/zuraffa_codegen
layout: cli-dart
primary_package: zuraffa_codegen@8.0.0-dev.68
generated_from_commit: 49fe262f
existing_example_status: stub
packages:
  - name: zuraffa_codegen
    path: .
    kind: cli
    example_dir: example
    entrypoint: example/bin/zuraffa_codegen_example.dart
total_requirements: 20
---

# Example Plan — zuraffa_codegen

## 1. Package Mission, Ecosystem Role & Repo Rules

- **Mission**: `zuraffa_codegen` is the Layer 2 hand-written code generator and `zfa` CLI of the Zuraffa v8 framework. It reads `zuraffa_core` descriptor types via the Dart analyzer and emits deterministic, 100% `package:code_builder` Dart output for `zuraffa`, `zuraffa_flutter`, apps, and plugins — plus boundary hygiene auditing (`zfa proof`), self-hosting (`zfa self-host`), MCP/X-Ray tooling (`zfa mcp`), DDA decorator plugins, and TDD evidence auditing (`tdd_verify`).
- **Ecosystem role**: Layer 2 generator (`arrrrny/zuraffa#2259`). Dev-time-only dependency in consumer apps; sole owner of the `zfa` and `zfa_codegen` executables (and ships `bin/tdd_verify.dart`). Dependencies include `zuraffa_core: ^8.0.0-dev.67`, `zorphy: ^3.11.4`, `analyzer`, `code_builder`, `dart_style`, `build`, `vm_service`, `yaml`, `stack_trace`, `pub_semver`, `args`, `cli_completion`.
- **Package & barrel inventory**:
  - Package: `zuraffa_codegen@8.0.0-dev.68` (path `.`, SDK `^3.14.0`)
  - Public barrels (8):
    - `lib/zuraffa_codegen.dart` (508 total symbols: 348 primary, 160 Zorphy companions across 40 parents)
    - `lib/builder.dart` (3 primary symbols)
    - `lib/tdd_verify.dart` (17 primary symbols)
    - `lib/tdd_verify_audit.dart` (1 primary symbol)
    - `lib/tdd_verify_branch.dart` (1 primary symbol)
    - `lib/tdd_verify_models.dart` (10 primary symbols)
    - `lib/tdd_verify_waiver.dart` (1 primary symbol)
    - `lib/tdd_verify_test_graph.dart` (0 exported symbols — accounted for explicitly)
  - CLI executables & `bin/` entrypoints:
    - `executables:` `zfa` (`bin/zfa.dart`), `zfa_codegen` (`bin/zfa.dart`)
    - Additional `bin/`: `bin/tdd_verify.dart` (`dart run zuraffa_codegen:tdd_verify`)
    - `zfa` subcommands (15): `catalog`, `self-host`, `app`, `entity`, `make`, `mcp`, `plugin`, `init`, `verify`, `tdd`, `proof`, `doctor`, `audit`, `migrate`, `test` (plus `version` / `--version`)
- **Mandatory repo rules** (from `AGENTS.md` and `~/.agents/AGENTS.md`):
  - **100% `code_builder` emission, zero `StringBuffer`**.
  - **Deterministic output**: byte-identical output for identical inputs (no timestamps, absolute paths, or hash-order iteration).
  - **Colocated `<library>.zfa.dart` output** (`build_to: source`).
  - **No `zuraffa` import in `lib/`**: `zuraffa` is a dev-dependency fixture for compiles-clean tests only.
  - **No `*Impl` suffix, no numeric tier/version names**, and wire/persistence types must be Zorphy archetypes (`ZFA010`).
  - **Spelling rule**: GitHub owner is `arrrrny` (exactly four `r`s).

## 2. Current Example Audit & Pub.dev Compliance Gap

| Check | Current State | Required Target | Gap? |
| ----- | ------------- | --------------- | ---- |
| Example directory location | `example/` at repo root (pub.dev-discoverable) | Pub.dev-discoverable `example/` | No |
| `example/pubspec.yaml` | Present; `publish_to: none`; `zuraffa_codegen: {path: ../}` | `publish_to: none` + local `path: ../` | No |
| `example/README.md` | Present (42 lines); documents only `ZfaCatalog` | Full 20-REQ matrix covering all 8 barrels + all 3 `bin/` entrypoints | Yes |
| Entrypoint (`example/bin/zuraffa_codegen_example.dart`) | Present; 134 lines exercising ONLY `zfaDefaultRegistry()` + `ZfaCatalog` | Comprehensive self-verifying tour covering all barrels, plugins, AST emitters, auditors, MCP/X-Ray, `tdd_verify`, and CLI subprocesses | Yes |
| Headless verification test | Not applicable (pure Dart CLI package) | Runnable `dart run` exiting 0 with `ALL CHECKS PASSED` | Yes |
| Primary API coverage | `8 / 348` primary in `zuraffa_codegen.dart`; `0 / 3` `builder.dart`; `0 / 17` `tdd_verify*.dart`; `0 / 3` `bin/` subprocesses | 100% of all 8 barrels + all `bin/` CLIs | Yes |

## 3. Execution & Verification Harness

```bash
cd example
# 1. Resolve local path dependency to working copy
dart pub get

# 2. Format & static analysis
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos

# 3. Run self-verifying example (exercises programmatic APIs + CLI subprocesses in temp dirs)
dart run
```

- **Exit-code & output contract**: Prints `[PASS] REQ-XX: <title>` for each requirement, `[WORKAROUND arrrrny/zuraffa_codegen#N]` or `[BLOCKED arrrrny/zuraffa_codegen#N]` if an issue was filed, and ends with `ALL CHECKS PASSED` (exit 0). Any unexpected assertion failure exits non-zero.
- **Offline determinism strategy**: All emitter, transaction, plugin, self-host, and `tdd_verify` demos run against `InMemoryFileSystem` or isolated `Directory.systemTemp.createTempSync('zfa_codegen_example_')` cleaned up in `finally`. `ZfaMcpServer` and `zfa mcp` run over stdio/in-memory streams. `XrayVmBridge` uses a fake `XrayVmConnection` (zero live VM socket). Subprocess tests execute `dart run ../bin/zfa.dart` and `dart run ../bin/tdd_verify.dart` offline.

## 4. Exhaustive Requirements Matrix

| ID | Package / Barrel | Feature Area | Public Surface | Core Assertions | Status |
| -- | ---------------- | ------------ | -------------- | --------------- | ------ |
| REQ-01 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Catalog, Registry & Version Constants | `zfaDefaultRegistry`, `ZfaCatalog*`, `Zfa*Symbol*`, `packageVersion`, `zfaToolVersion`, `*Constraint`, `layerLine`, `sdkLanguageVersion` | Byte-identical JSON rebuild, symbol derivation, version/constraint parity | PASS |
| REQ-02 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Plugin System, External Discovery & Conflicts | `PluginTransport`, `ExternalPluginConfig`, `kZfaPluginContractMethod`, `discoverExternalPlugins`, `loadExternalPlugin`, `PluginRegistry`, `ZfaPluginContract*`, `ConflictDetector`, `BatchExtensionPlanner`, exceptions | Cycle/duplicate/capability conflict detection, contract JSON round-trip | PASS |
| REQ-03 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Pipeline, FS, Formatter & Transactions | `ContextStore`, `FileSystem`, `Default`/`InMemoryFileSystem`, `Progress*`, `Generation*`, `CodegenMandate*`, `GenerationTransaction`, `PlannedFile`, `PlanBatch`, `ArchetypeValidator`, `PreCommitPipeline`, `SourceFormatter`, `DartFormatterSeam`, `TransactionResult` | Atomic write/rollback, formatting determinism, empty plan rejected | PASS |
| REQ-04 | `zuraffa_codegen` / `zuraffa_codegen.dart` | UseCase AST & Durable Phase Emitters | `UseCaseFactory`, `Durable*`, `UseCaseAstEmitter`, `UseCase*Spec`, `UseCaseKind`, `UseCasePatterns`, `UseCaseEmissionException`, `UseCaseBackpressure*`, `UseCaseReplayPolicy*` | Emitted use case passes formatter & determinism check, zero `StringBuffer` | PASS |
| REQ-05 | `zuraffa_codegen` / `zuraffa_codegen.dart` | DI Bootstrap & Durable Storage Emitters | `DiArtifact`, `DiBootstrap*`, `DurableUseCaseBinding*`, `Bootstrap*`, `SupervisedIntentBindingSpec`, `ReactionBindingSpec`, `DurableStorageBackend`, `DurableStorageFactory` | Emitted bootstrap wires descriptors, storage backend, tasks, reactions | PASS |
| REQ-06 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Route, VPC, UI Node, Skin, Theme, i18n & Semantics | `RouteFactory`, `VpcFactory`, `UiNode*`, `Skin*`, `ThemeSpec`, `Icu*`, `I18n*`, `Vpc*`, `RouteSpec*`, `RouterSpec`, `ZfaDiagnostic*`, `SemanticsAudit` | Skin constant naming, ICU plural/gender, semantics audit flags gaps | PASS |
| REQ-07 | `zuraffa_codegen` / `zuraffa_codegen.dart` | App Composition & Manifests | `AppComposition`, `AppCompositionFactory`, `AppManifest`, `AppTaskSpec*`, `AppReactionSpec*`, `AppRouteSpec`, `appManifestFileName` | Manifest round-trip and composed app emission in memory | PASS |
| REQ-08 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Emitter Plugins — Domain, Data & Infra | `EntityPlugin`, `IntentSpec`, `MockSeed`, `EntitySpec`, `MockPlugin`, `EntityDescriptor`, `DataSource*`, `RepositoryPlugin`, `CachePlugin`, `SqlitePlugin`, `StrategyPlugin`, `SyncPlugin`, `Service*`, `Provider*`, `UseCasePlugin`, `UnresolvedTypeException`, `UseCaseTestRunner`, `UseCaseSpec` | Each plugin emits deterministic files from descriptors without disk I/O | PASS (#1960 closed — barrel exports ResolvedField, SyncPlugin throws ZfaMisuseError) |
| REQ-09 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Emitter Plugins — UI, DI, Module, Package, Skin/Theme/TUI & DSL | `ControllerPlugin`, `PresenterPlugin`, `RoutePlugin`, `StatePlugin`, `ViewPlugin`, `CapabilityBinding`, `DiPlugin`, `I18nPlugin`, `Module*`, `Package*`, `Skeleton*`, `CompositeScaffolder`, `UiPayload*`, `UiNodeRegistry`, `UiNodeContract`, `VocabularySchemaExporter`, `uiVocabularySchemaPath`, `Skin*`, `PubspecAssetScanner`, `ThemePlugin`, `Tui*`, DSL helpers | Payload validation, vocabulary export, asset scan, DSL AST helpers | PASS |
| REQ-10 | `zuraffa_codegen` / `zuraffa_codegen.dart` | DDA Scanner, Pipeline & Decorator Plugins | `AstScanner`, `BuildPlan`, `PipelineResult`, `BuildPipeline`, `DdaPlugin`, `DdaEmitResult`, `DispatchResult`, `DecoratorDispatcher`, `PluginDiscovery`, `ZorphyDecoratorPlugin`, `Decorator*`, `CacheDdaPlugin`, `DIDdaPlugin`, `MiddlewareDdaPlugin`, `RouteDdaPlugin` | Scan fixture AST, dispatch all 4 built-in decorator plugins | PASS |
| REQ-11 | `zuraffa_codegen` / `builder.dart` + `zuraffa_codegen.dart` | `make` Chain Engine & Builder | `MakeRunnerCall`, `MakeBuilder`, `makeBuilder`, `CheckOutcome`, `runCheckSandbox`, `parseChainYaml`, `chainToYaml`, `MakeOutcome`, `MakePluginResolver`, `runMake`, `makeFixLine`, `makeOutcomeJson`, `MakeStep`, `parseStepToken`, `decodeInlineSpec`, `pluginFromStep`, `defaultSpecFor`, `synthesizedSpecFor`, `declaredEntityPayload`, `dependencyTargetFor` | YAML chain round-trip, step parsing, inline spec decode, builder extensions | PASS |
| REQ-12 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Boundary Hygiene Auditor & Proof Chain | `BoundaryHygieneAuditor`, `BoundaryRule`, `BoundaryViolation`, `BoundaryViolationReport`, `BoundaryAuditEntryPoints`, `ProofChainRunner`, `ProofReceipt`, `ProofChainResult`, `proofReceiptFromJson`, `ProofSeverity`, `ProofReport`, `ProofDiagnostic`, `ProofDiagnosticForms`, `ReceiptCheck` | Detects `ZFA010`/`ZFA014` violations, clean fixture passes, receipt JSON round-trip | PASS |
| REQ-13 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Self-Host Manifest, Verifier & Layer 3 Emitters | `ManifestReader`, `CapabilityDescriptor*`, `WidgetBridgeDescriptor*`, `Manifest*`, `VerifyResult`, `VerifyOutcome`, `SelfHostVerifier`, `ZuraffaFlutterPackageEmitter`, `ZuraffaPackageEmitter`, `ZuraffaPackagePubspecEmitter`, `ZuraffaPackageSmokeTestEmitter` | Reads manifest, emits Layer 3 packages deterministically in temp dir | WORKAROUND(#1961) |
| REQ-14 | `zuraffa_codegen` / `zuraffa_codegen.dart` | MCP Server & VM-Service X-Ray Bridge | `VmServiceXrayConnection`, `xray*`, `XrayVm*`, `XrayIntentOutcome*`, `kXray*`, `XrayStore*`, `ZfaMcpServer`, `kZfaMcp*ProtocolVersion*` | URI/eval helpers, fake VM bridge query/dispatch, MCP protocol constants | PASS |
| REQ-15 | `zuraffa_codegen` / `zuraffa_codegen.dart` | Mutation Pairing Helpers | `normalizeSeparators`, `isGeneratedPart`, `pairedTestPath`, `findUnpairedSources` | Cross-platform separators, generated part detection, unpaired audit | PASS |
| REQ-16 | `zuraffa_codegen` / `zuraffa_codegen.dart` | CLI Framework, Scaffolding, Staleness & Formatting | `appCommand`, `catalogCommand`, `initCommand`, `makeCommand`, `verifyCommand`, `selfHostCommand`, `ZfaProcess*`, `LocalZfaProcessManager`, `kLocalZfaProcessManager`, `ScaffoldFile`, `App`, `seedEntity`, `seedChainYaml`, `scaffold*`, `isValidAppName`, `isFlutterProject`, `resolve*Executable`, `Staleness*`, `zfaBuildCommitMarker`, `isVmExecutableName`, `CausalFailureFormatter`, `Cli*`, `ExitProtocol`, `ZfaCompilationException`, `ZfaExecutable`, `kZfa*` | Command wiring, app name validation, scaffold output, staleness verdict, causal formatting | PASS |
| REQ-17 | `zuraffa_codegen` / `tdd_verify*.dart` | `tdd_verify` Library Barrels | `Modifiers`, `Verdict`, `Evidence`, `Behavior`, `Cycle`, `Finding`, `Mutant`, `Verification`, `BranchEvidence`, `BranchFileAudit`, `BranchAudit`, `tddWaiverPath`, `parseModifiers`, `findRepoRoot`, `dartTestAsserts`, `runAudit`, `runBranchAudit` (note: `tdd_verify_{audit,branch,models,waiver,test_graph}.dart` are `part of 'tdd_verify.dart'`) | Parse modifiers, find repo root, waiver path, audit + branch audit on temp feature | PASS |
| REQ-18 | `zuraffa_codegen` / CLIs `zfa` & `zfa_codegen` | Core CLI Subprocess Workflow | `bin/zfa.dart`: `--version`, `--help`, `catalog --json`, `init`, `entity migrate`, `make`, `app`, `verify` | Exit codes (0/1/2/3/4), scaffolded app compiles/validates, JSON catalog matches REQ-01 | PASS |
| REQ-19 | `zuraffa_codegen` / CLI `zfa` | Audit, Proof, Self-Host, Plugin, MCP & Migrate CLIs | `proof check/boundary/skew`, `doctor`, `audit`, `migrate v7-to-v8`, `plugin create/verify/ci`, `self-host emit/verify`, `mcp`, `tdd verify`, `test --help` | Subcommands execute offline cleanly; MCP stdio lists tools | PASS |
| REQ-20 | `zuraffa_codegen` / CLI `bin/tdd_verify.dart` | Standalone `tdd_verify` CLI Subprocess | `bin/tdd_verify.dart` CLI entrypoint | Usage exit 64, pass exit 0, fail exit 1 with structured verdict | PASS |

### REQ-01: Symbol Catalog, Default Registry & Version Constants

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `zfaDefaultRegistry`, `ZfaCatalogInput`, `ZfaCatalog`, `ZfaFieldSymbol`, `ZfaEntitySymbol`, `ZfaServiceSymbol`, `ZfaProviderSymbol`, `ZfaRouteSymbol`, `ZfaFieldSymbolJson`, `ZfaEntitySymbolJson`, `ZfaProviderSymbolJson`, `ZfaRouteSymbolJson`, `packageVersion`, `zfaToolVersion`, `packageSdkConstraint`, `packageZorphyConstraint`, `packageZorphyAnnotationConstraint`, `emittedSdkConstraint`, `emittedFlutterConstraint`, `layerLine`, `sdkLanguageVersion`
- **Scenario to Implement**: Extend the existing catalog tour to include services and providers alongside entities and routes, verify `*Json` round-trips, assert byte-identical `toJsonString()` across rebuilds, and check all version/constraint constants (`packageVersion`, `zfaToolVersion`, `sdkLanguageVersion`, `layerLine`, emitted/package constraints).
- **Assertions Required**:
  - `ZfaCatalog.fromSymbols` yields byte-identical JSON across repeated calls.
  - `ZfaFieldSymbol`, `ZfaEntitySymbol`, `ZfaServiceSymbol`, `ZfaProviderSymbol`, and `ZfaRouteSymbol` survive JSON round-trips.
  - `packageVersion == '8.0.0-dev.68'` and all constraint constants parse as valid pub constraints.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `emittedSdkConstraint` or `packageZorphyConstraint` drifting behind `pubspec.yaml`.

### REQ-02: Plugin System, External Discovery, Conflict Detection & Contracts

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `PluginTransport`, `ExternalPluginConfig`, `kZfaPluginContractMethod`, `externalPluginConfigFromJson`, `discoverExternalPlugins`, `loadExternalPlugin`, `PluginContext`, `GenerationPlan`, `ZuraffaCodegenPlugin`, `PluginLifecycleStage`, `ValidationResult`, `DuplicatePluginException`, `CapabilityConflictException`, `MissingCapabilityException`, `PluginCycleException`, `PluginRegistry`, `GeneratedFileSpec`, `ZfaPluginContract`, `GeneratedFileSpecJson`, `ZfaPluginContractJson`, `zfaPluginApiVersion`, `generatedFileSpecFromJson`, `zfaPluginContractFromJson`, `ConflictDetector`, `FileOperationType`, `FileOperation`, `ConflictPolicy`, `BatchExtensionPlanner`
- **Scenario to Implement**: Build custom `ZuraffaCodegenPlugin` fixtures, trigger every typed registry exception (`DuplicatePluginException`, `CapabilityConflictException`, `MissingCapabilityException`, `PluginCycleException`), round-trip `GeneratedFileSpec`/`ZfaPluginContract`/`ExternalPluginConfig` JSON, run `discoverExternalPlugins` on a temp `zfa.yaml` (plus exercise `loadExternalPlugin` signature with `PluginTransport` and `kZfaPluginContractMethod`), and test `ConflictDetector` across every `ConflictPolicy`/`FileOperationType` plus `BatchExtensionPlanner`.
- **Assertions Required**:
  - Registry raises the exact typed exception for duplicate ID, conflicting capability, missing dependency, and cycle.
  - `zfaPluginContractFromJson` round-trips preserving `zfaPluginApiVersion`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `discoverExternalPlugins` crashing on malformed `zfa.yaml` instead of failing cleanly.

### REQ-03: Generation Pipeline, File System, Formatting & Transactions

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `VoidCallback`, `ContextStore`, `FileSystem`, `DefaultFileSystem`, `InMemoryFileSystem`, `ProgressEvent`, `ProgressReport`, `ProgressReporter`, `NullProgressReporter`, `ConsoleProgressReporter`, `ZfaMisuseError`, `GenerationOptions`, `GenerationContext`, `plannedOutputPathsKey`, `CodegenMandateExemption`, `CodegenMandatePolicy`, `GenerationTransaction`, `PlannedFile`, `PlanBatch`, `ArchetypeDiagnostic`, `ArchetypeValidator`, `UnavailableArchetypeValidator`, `PipelineFileSystem`, `PipelineOutcome`, `EmptyPlanException`, `PreCommitPipeline`, `SourceFormatter`, `DartFormatterSeam`, `TransactionResult`
- **Scenario to Implement**: Exercise `ContextStore` (`plannedOutputPathsKey`), `InMemoryFileSystem` & `DefaultFileSystem` (temp dir), `NullProgressReporter`/`ConsoleProgressReporter` (`ProgressEvent`, `ProgressReport`), `CodegenMandatePolicy`/`CodegenMandateExemption`, `SourceFormatter`/`DartFormatterSeam`, `UnavailableArchetypeValidator`/`ArchetypeDiagnostic`, and commit/rollback a `GenerationTransaction` inside `PreCommitPipeline` (including `EmptyPlanException`).
- **Assertions Required**:
  - `PreCommitPipeline` rejects empty plans with `EmptyPlanException`.
  - Rolled-back `GenerationTransaction` leaves zero partial files on disk.
  - `SourceFormatter` formats deterministically across repeated calls.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `DefaultFileSystem` failing to create nested parent directories atomically.

### REQ-04: UseCase AST & Durable Phase Emitters

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `UseCaseFactory`, `DurablePhaseCall`, `PhaseArgument`, `DurableFanOut`, `DurableCodec`, `DurablePhase`, `DurableInvocation`, `DurableIdentifier`, `UseCaseAstEmitter`, `UseCaseDependencySpec`, `DurablePhaseSpec`, `UseCaseEmissionSpec`, `UseCaseEmissionException`, `UseCaseFieldParameter`, `UseCaseShellField`, `UseCaseShellParameter`, `UseCaseEntrySpec`, `UseCaseShellSpec`, `UseCaseBackpressure`, `UseCaseReplayPolicy`, `UseCaseStreamingSpec`, `UseCaseDurableGuardSpec`, `UseCaseStoreFreshnessSpec`, `UseCaseBackpressureFactory`, `UseCaseReplayPolicyName`, `UseCaseKind`, `UseCasePatterns`
- **Scenario to Implement**: Build sync, async, streaming (with `UseCaseBackpressure`, `UseCaseStreamingSpec`), and durable multi-phase (with `DurablePhaseSpec`, `DurablePhaseCall`, `DurableFanOut`, `DurableCodec`, `UseCaseReplayPolicy`, `UseCaseDurableGuardSpec`, `UseCaseStoreFreshnessSpec`) specs; emit Dart code via `UseCaseFactory` and `UseCaseAstEmitter`; verify invalid specs raise `UseCaseEmissionException`.
- **Assertions Required**:
  - Emitted code passes `SourceFormatter` cleanly and matches identically across two emissions.
  - Every `UseCaseKind` produces the expected base class name (`ZfaUseCase`, `ZfaSyncUseCase`, `ZfaStreamUseCase`, `ZfaBackgroundUseCase`).
- **Battle-Test Probes (Likely Real Gaps)**:
  - Duplicate phase names not triggering `UseCaseEmissionException`.

### REQ-05: DI Bootstrap & Durable Storage Emitters

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `DiArtifact`, `DiBootstrapSpec`, `DiBootstrapFactory`, `DurableUseCaseBindingNames`, `DiBootstrapCoreEmitters`, `DiBootstrapCoreBuilders`, `DiBootstrapCoreTarget`, `BootstrapAstEmitter`, `BootstrapStorageBackend`, `BootstrapTaskRegistrationSpec`, `BootstrapSpec`, `DurableUseCaseBindingSpec`, `SupervisedIntentBindingSpec`, `ReactionBindingSpec`, `DurableStorageBackend`, `DurableStorageFactory`
- **Scenario to Implement**: Construct `DiBootstrapSpec` and `BootstrapSpec` with `DurableUseCaseBindingSpec`, `SupervisedIntentBindingSpec`, `ReactionBindingSpec`, and `BootstrapTaskRegistrationSpec` across every `BootstrapStorageBackend` / `DurableStorageBackend`, emit via `DiBootstrapFactory`, `BootstrapAstEmitter`, and `DurableStorageFactory`, and verify `DiArtifact` determinism.
- **Assertions Required**:
  - Every storage backend emits the matching persistence descriptor and registers all tasks/reactions.
  - Two emissions produce byte-identical output.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Unsorted reaction/task registration lists breaking output determinism.

### REQ-06: Route, VPC, UI Vocabulary, Skin, Theme, i18n & Semantics Core Specs

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `RouteFactory`, `VpcFactory`, `UiNodeKind`, `UiSemanticsRole`, `UiNode`, `SkinAssetDeclaration`, `SkinAsset`, `SkinFont`, `SkinSpec`, `UiNodeSemantics`, `skinAssetConstantName`, `skinFontFamilyConstantName`, `ThemeSpec`, `IcuPlural`, `IcuGender`, `I18nMessage`, `I18nSpec`, `VpcIntent`, `VpcFeature`, `RouteSpec`, `RouterSpec`, `RouteSpecNames`, `ZfaDiagnosticCode`, `SemanticsAudit`, `ZfaDiagnostic`, `ZfaDiagnosticReport`
- **Scenario to Implement**: Emit route/VPC specs via `RouteFactory`/`VpcFactory`, build a `UiNode` tree with `UiNodeSemantics` and audit with `SemanticsAudit` inspecting `ZfaDiagnosticReport`/`ZfaDiagnostic`/`ZfaDiagnosticCode`, convert asset/font names with `skinAssetConstantName`/`skinFontFamilyConstantName`, and construct `SkinSpec`, `ThemeSpec`, and `I18nSpec` with `IcuPlural` and `IcuGender`.
- **Assertions Required**:
  - `SemanticsAudit` flags interactive nodes missing accessibility labels with typed `ZfaDiagnosticCode`.
  - `skinAssetConstantName` and `skinFontFamilyConstantName` produce valid camelCase Dart identifiers.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Reserved Dart keyword asset names producing uncompilable constant names.

### REQ-07: App Composition & Manifests

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `AppComposition`, `AppCompositionFactory`, `AppManifest`, `AppTaskSpec`, `AppReactionSpec`, `AppRouteSpec`, `AppTaskSpecNames`, `AppReactionSpecExpressions`, `appManifestFileName`
- **Scenario to Implement**: Build an `AppManifest` with `AppTaskSpec`, `AppReactionSpec`, and `AppRouteSpec`, round-trip through wire/JSON codec, emit `AppComposition` via `AppCompositionFactory`, and assert `appManifestFileName`.
- **Assertions Required**:
  - `AppManifest` round-trips preserving task, reaction, and route declarations.
  - Emitted composition includes every declared route and task binding deterministically.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `AppReactionSpecExpressions` producing invalid Dart references on qualified intent names.

### REQ-08: Built-in Emitter Plugins — Domain, Data & Infrastructure

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `EntityPlugin`, `IntentSpec`, `MockSeed`, `EntitySpec`, `MockPlugin`, `EntityDescriptor`, `DataSourceSpec`, `DataSourcePlugin`, `RepositoryPlugin`, `CachePlugin`, `SqlitePlugin`, `StrategyPlugin`, `SyncPlugin`, `ServiceSpec`, `ServicePlugin`, `ProviderSpec`, `ProviderPlugin`, `UseCasePlugin`, `UnresolvedTypeException`, `UseCaseTestRunner`, `UseCaseSpec`
- **Scenario to Implement**: Plan and generate files in memory for each domain/data/infra plugin using representative specs (`Product` entity, intents, mock seeds, remote/local datasource, repository, cache, sqlite, strategy, sync, service, provider, use case) and verify `UnresolvedTypeException` fires on unknown types.
- **Assertions Required**:
  - Every plugin returns a non-empty `GenerationPlan` with valid Dart source and zero `StringBuffer` / `*Impl` identifiers.
  - `UseCasePlugin` raises `UnresolvedTypeException` when given an unresolvable return type.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `MockPlugin` emitting non-deterministic seeds across runs.

### REQ-09: Built-in Emitter Plugins — Presentation, DI, Module, Package, UI/Skin/Theme/I18n/TUI & DSL

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `ControllerPlugin`, `PresenterPlugin`, `RoutePlugin`, `StatePlugin`, `ViewPlugin`, `CapabilityBinding`, `DiPlugin`, `I18nPlugin`, `ModuleSpec`, `ModulePlugin`, `PackageSpec`, `PackagePlugin`, `SkeletonSpec`, `SkeletonPlugin`, `CompositeScaffolder`, `UiPayload`, `ValidationOutcome`, `UiPayloadValidator`, `UiNodeRegistry`, `UiNodeContract`, `VocabularySchemaExporter`, `uiVocabularySchemaPath`, `SkinScanException`, `PubspecAssetScanner`, `SkinPlugin`, `ThemePlugin`, `TuiScreen`, `TuiPlugin`, `generatedFileHeader`, `zfa`, `core`, `generatedFile`, `finalClass`, `finalField`, `method`
- **Scenario to Implement**: Run every presentation/DI/module/package/skeleton/i18n/skin/theme/TUI plugin in memory, exercise `CompositeScaffolder`, validate valid/invalid `UiPayload` via `UiPayloadValidator` + `UiNodeRegistry`/`UiNodeContract`, export JSON schema via `VocabularySchemaExporter` (checking `uiVocabularySchemaPath`), scan a temp `pubspec.yaml` via `PubspecAssetScanner` (and trigger `SkinScanException` on missing asset), and emit a small class with DSL helpers (`generatedFileHeader`, `zfa`, `core`, `generatedFile`, `finalClass`, `finalField`, `method`).
- **Assertions Required**:
  - Invalid `UiPayload` yields failing `ValidationOutcome` with field diagnostics.
  - `generatedFileHeader` carries the exact package version stamp.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `PubspecAssetScanner` throwing raw `FileSystemException` instead of `SkinScanException`.

### REQ-10: DDA AST Scanner, Build Pipeline & Built-in Decorator Plugins

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `AstScanner`, `BuildPlan`, `PipelineResult`, `BuildPipeline`, `DdaPlugin`, `DdaEmitResult`, `DispatchResult`, `DecoratorDispatcher`, `PluginDiscovery`, `ZorphyDecoratorPlugin`, `DecoratorKind`, `DecoratorAnnotation`, `DecoratorImport`, `DecoratorAST`, `DecoratorMethod`, `DecoratorInvocation`, `DecoratorIdentifier`, `DecoratorSymbol`, `DecoratorField`, `DecoratorParameter`, `CacheDdaPlugin`, `DIDdaPlugin`, `MiddlewareDdaPlugin`, `RouteDdaPlugin`
- **Scenario to Implement**: Scan a temp Dart fixture annotated with cache/DI/middleware/route decorators via `AstScanner`, construct `DecoratorAST` metadata, dispatch through `DecoratorDispatcher` and `BuildPipeline` across all 4 built-in plugins (`CacheDdaPlugin`, `DIDdaPlugin`, `MiddlewareDdaPlugin`, `RouteDdaPlugin`) plus `PluginDiscovery`, and inspect `BuildPlan`, `PipelineResult`, `DdaEmitResult`, and `DispatchResult`.
- **Assertions Required**:
  - Each decorator plugin emits deterministic code for its matching `DecoratorKind`.
  - Unrecognized decorators are ignored or reported cleanly without crashing the pipeline.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `DecoratorField` / `DecoratorParameter` wire round-trip losing nullability flags.

### REQ-11: `make` Chain Engine & `builder.dart`

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/builder.dart`, `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `MakeRunnerCall`, `MakeBuilder`, `makeBuilder`, `CheckOutcome`, `runCheckSandbox`, `parseChainYaml`, `chainToYaml`, `MakeOutcome`, `MakePluginResolver`, `runMake`, `makeFixLine`, `makeOutcomeJson`, `MakeStep`, `parseStepToken`, `decodeInlineSpec`, `pluginFromStep`, `defaultSpecFor`, `synthesizedSpecFor`, `declaredEntityPayload`, `dependencyTargetFor`
- **Scenario to Implement**: Parse and re-serialize a multi-step chain YAML (`parseChainYaml` / `chainToYaml`), parse step tokens (`parseStepToken`, `decodeInlineSpec`, `pluginFromStep`, `defaultSpecFor`, `synthesizedSpecFor`, `declaredEntityPayload`, `dependencyTargetFor`), run `runMake` in a temp dir with `MakePluginResolver` inspecting `MakeOutcome`/`makeFixLine`/`makeOutcomeJson`, run `runCheckSandbox` returning `CheckOutcome`, and verify `makeBuilder` / `MakeBuilder` / `MakeRunnerCall`.
- **Assertions Required**:
  - `parseChainYaml` → `chainToYaml` → `parseChainYaml` is idempotent.
  - `makeBuilder(BuilderOptions.empty)` returns a valid `MakeBuilder` declaring expected build extensions.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `decodeInlineSpec` failing loudly on invalid JSON without an actionable fix line.

### REQ-12: Boundary Hygiene Auditor, Proof Chain & Receipt Models

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `BoundaryHygieneAuditor`, `BoundaryRule`, `BoundaryViolation`, `BoundaryViolationReport`, `BoundaryAuditEntryPoints`, `ProofChainRunner`, `ProofReceipt`, `ProofChainResult`, `proofReceiptFromJson`, `ProofSeverity`, `ProofReport`, `ProofDiagnostic`, `ProofDiagnosticForms`, `ReceiptCheck`
- **Scenario to Implement**: Audit both a clean temp library and a dirty library (hand-written `toWire`/`fromWire` triggering `ZFA010`, `// ignore:` triggering `ZFA014`) via `BoundaryHygieneAuditor` and `BoundaryAuditEntryPoints`; round-trip `ProofReceipt` via `proofReceiptFromJson`; exercise `ReceiptCheck`, `ProofReport`, `ProofDiagnostic`, `ProofDiagnosticForms`, `ProofSeverity`, and `ProofChainRunner` (`ProofChainResult`).
- **Assertions Required**:
  - Clean fixture yields zero violations; dirty fixture reports exact `BoundaryRule` codes.
  - `proofReceiptFromJson` rejects tampered/incomplete receipt JSON.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `ZFA010` false-positive on behaviour-only classes or false-negative on concrete `toWire` classes.

### REQ-13: Self-Host Manifest Reader, Verifier & Layer 3 Emitters

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `ManifestReader`, `CapabilityDescriptor`, `WidgetBridgeDescriptor`, `Manifest`, `CapabilityDescriptorNames`, `WidgetBridgeDescriptorNames`, `ManifestSymbols`, `VerifyResult`, `VerifyOutcome`, `SelfHostVerifier`, `ZuraffaFlutterPackageEmitter`, `ZuraffaPackageEmitter`, `ZuraffaPackagePubspecEmitter`, `ZuraffaPackageSmokeTestEmitter`
- **Scenario to Implement**: Parse a minimal `Manifest` fixture via `ManifestReader`, inspect `CapabilityDescriptor` / `WidgetBridgeDescriptor` derived names/symbols, emit `zuraffa` and `zuraffa_flutter` package trees (including pubspec and smoke test) via all 4 emitters into temp dirs, and compare with `SelfHostVerifier` (`VerifyResult`, `VerifyOutcome`).
- **Assertions Required**:
  - Re-emitting into a second temp dir produces byte-identical files.
  - `SelfHostVerifier` reports pass on matching tree and drift on a single mutated byte.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `ZuraffaPackagePubspecEmitter` drifting version constraints relative to `zuraffa_core`.

### REQ-14: MCP Server & VM-Service X-Ray Bridge

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `VmServiceXrayConnection`, `xrayWebSocketUri`, `xrayLibraryCandidates`, `xrayStringOf`, `xrayEvaluateFailure`, `xrayDartUriFromArgs`, `XrayVmConnection`, `XrayVmBridge`, `XrayVmLibrary`, `XrayIntentOutcome`, `XrayIntentOutcomeJson`, `kXraySeamLibrarySuffix`, `kXrayQueryStoreProbe`, `kXrayDispatchIntentProbe`, `XrayStoreQuery`, `XrayStoreRecord`, `XrayStoreQueryResult`, `kXrayFilterOps`, `ZfaMcpServer`, `kZfaMcpProtocolVersion`, `kZfaMcpSupportedProtocolVersions`
- **Scenario to Implement**: Exercise every pure X-Ray helper (`xrayWebSocketUri`, `xrayLibraryCandidates`, `xrayStringOf`, `xrayEvaluateFailure`, `xrayDartUriFromArgs`), run `XrayVmBridge` over a fake `XrayVmConnection` querying `XrayStoreQuery` (returning `XrayStoreQueryResult`/`XrayStoreRecord`) and dispatching an intent (`XrayIntentOutcome` JSON round-trip), verify all `kXray*` and `kZfaMcp*` constants, and instantiate `ZfaMcpServer` dispatching an in-memory `initialize` / `tools/list` request.
- **Assertions Required**:
  - `kZfaMcpProtocolVersion` is contained in `kZfaMcpSupportedProtocolVersions`.
  - Fake VM bridge returns structured `XrayStoreQueryResult` and `XrayIntentOutcome` without opening any socket.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `xrayEvaluateFailure` leaking raw RPC error maps instead of formatted diagnostic text.

### REQ-15: Mutation Pairing Helpers

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `normalizeSeparators`, `isGeneratedPart`, `pairedTestPath`, `findUnpairedSources`
- **Scenario to Implement**: Test Windows/POSIX separator normalization, detect `*.zorphy.dart` and `*.zfa.dart` generated parts via `isGeneratedPart`, map `lib/src/foo.zorphy.dart` via `pairedTestPath`, and detect unpaired generated files via `findUnpairedSources`.
- **Assertions Required**:
  - Backslashes normalize to `/`.
  - Unpaired generated part is reported; paired part is omitted.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Nested relative paths losing directory prefixes in `pairedTestPath`.

### REQ-16: CLI Framework, Process Manager, Scaffolding, Staleness & Causal Formatting

- **Package & Barrel(s)**: `zuraffa_codegen` — `package:zuraffa_codegen/zuraffa_codegen.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `appCommand`, `catalogCommand`, `initCommand`, `makeCommand`, `verifyCommand`, `selfHostCommand`, `ZfaProcessResult`, `ZfaProcess`, `ZfaProcessManager`, `LocalZfaProcessManager`, `kLocalZfaProcessManager`, `ScaffoldFile`, `App`, `seedEntity`, `seedChainYaml`, `scaffoldZorphyConstraint`, `isValidAppName`, `scaffoldFiles`, `isFlutterProject`, `resolveFlutterExecutable`, `resolveDartExecutable`, `StalenessSkipReason`, `StalenessProbeResult`, `BinaryStaleness`, `StalenessReport`, `StalenessReportVerdict`, `zfaBuildCommitMarker`, `isVmExecutableName`, `CausalFailureFormatter`, `CliRunner`, `CliUsageException`, `CliRunContext`, `CliCommand`, `ExitProtocol`, `ZfaCompilationException`, `ZfaExecutable`, `kZfaAllowJitEnv`, `kZfaTimeoutScaleEnv`, `kZfaCompileBaseTimeout`, `kZfaBinaryCacheDir`, `kZfaBinaryName`, `kZfaBuildLockName`
- **Scenario to Implement**: Wire a `CliRunner` with all exported commands, test `ExitProtocol` and `CliUsageException`, invoke `scaffoldFiles`/`seedEntity`/`seedChainYaml`/`isValidAppName`/`scaffoldZorphyConstraint`, evaluate `BinaryStaleness` / `StalenessReport` / `StalenessReportVerdict` / `StalenessProbeResult` / `StalenessSkipReason` / `zfaBuildCommitMarker` / `isVmExecutableName`, format an async chained error via `CausalFailureFormatter`, and verify `ZfaProcess*`, `isFlutterProject`, `resolve*Executable`, `ZfaCompilationException`, `ZfaExecutable`, and all `kZfa*` constants.
- **Assertions Required**:
  - `isValidAppName` accepts `my_app` and rejects `123-bad` / `MyApp`.
  - `StalenessReport` distinguishes fresh, stale, and skipped verdicts cleanly.
  - `CausalFailureFormatter` preserves causal chain links without crashing on bare exceptions.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `scaffoldZorphyConstraint` drifting behind `pubspec.yaml` zorphy line.

### REQ-17: `tdd_verify` Library Barrels

- **Package & Barrel(s)**: `zuraffa_codegen` — `tdd_verify.dart`, `tdd_verify_audit.dart`, `tdd_verify_branch.dart`, `tdd_verify_models.dart`, `tdd_verify_waiver.dart`, `tdd_verify_test_graph.dart`
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `Modifiers`, `Verdict`, `Evidence`, `Behavior`, `Cycle`, `Finding`, `Mutant`, `Verification`, `BranchEvidence`, `BranchFileAudit`, `BranchAudit`, `tddWaiverPath`, `parseModifiers`, `findRepoRoot`, `dartTestAsserts`, `runAudit`, `runBranchAudit` (plus verifying `tdd_verify_test_graph.dart` imports cleanly with 0 exported symbols)
- **Scenario to Implement**: Parse modifier flags (`quick`, `deep`, `branch`, `--no-tasks`) via `parseModifiers`, resolve `tddWaiverPath` and `findRepoRoot`, inspect `dartTestAsserts`, construct model types (`Evidence`, `Behavior`, `Cycle`, `Finding`, `Mutant`, `Verification`, `BranchEvidence`, `BranchFileAudit`, `BranchAudit`), and run `runAudit` + `runBranchAudit` against a synthetic temp feature directory.
- **Assertions Required**:
  - Passing feature yields `Verdict.pass` (or documented non-fail verdict); missing evidence yields `Verdict.fail` with concrete `Finding`.
  - `tddWaiverPath` resolves deterministically relative to repo root.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `findRepoRoot` infinite-looping or throwing when executed outside any git repo.

### REQ-18: CLI Subprocess — `zfa` & `zfa_codegen` Core Workflow

- **Package & Barrel(s)**: `zuraffa_codegen` — CLIs `zfa` & `zfa_codegen` (`bin/zfa.dart`)
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `zfa --version`, `zfa --help`, `zfa catalog --json`, `zfa init <app>`, `zfa entity migrate`, `zfa make`, `zfa app`, `zfa verify`
- **Scenario to Implement**: Run `dart run ../bin/zfa.dart` in an isolated temp directory: check `--version` output format, verify `catalog --json` matches REQ-01 JSON, scaffold an app with `init`, inspect `entity --help` / `make --help` / `app --help` / `verify --help`, and exercise invalid-usage exit code `2`.
- **Assertions Required**:
  - `catalog --json` exits 0 and parses cleanly as valid JSON matching the default registry.
  - Unknown subcommand exits with code `2` (`CliUsageException`).
- **Battle-Test Probes (Likely Real Gaps)**:
  - `zfa --version` failing to report `zuraffa_codegen 8.0.0-dev.68` or throwing when run outside a git checkout.

### REQ-19: CLI Subprocess — `zfa` Secondary Subcommands

- **Package & Barrel(s)**: `zuraffa_codegen` — CLI `zfa` (`bin/zfa.dart`)
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `proof check/boundary/skew`, `doctor`, `audit`, `migrate v7-to-v8`, `plugin create/verify/ci`, `self-host emit/verify`, `mcp`, `tdd verify`, `test --help`
- **Scenario to Implement**: Invoke each secondary subcommand offline against temp fixtures: `proof boundary` on clean/dirty fixtures, `proof skew --help`, `doctor --help`, `audit --help`, `migrate v7-to-v8` on a temp v7 snippet, `plugin create` in temp dir, `self-host --help`, `mcp` JSON-RPC stdio `initialize` + `tools/list`, `tdd verify` on temp feature dir, and `test --help`.
- **Assertions Required**:
  - `zfa mcp` returns valid JSON-RPC `initialize` and `tools/list` responses and exits cleanly on stdin EOF.
  - `zfa proof boundary` exits 0 on clean fixture and non-zero on `ZFA010`/`ZFA014` violation.
- **Battle-Test Probes (Likely Real Gaps)**:
  - `zfa mcp` hanging after stdin closes.
  - `zfa doctor` exiting non-zero on `--help`.

### REQ-20: CLI Subprocess — Standalone `bin/tdd_verify.dart`

- **Package & Barrel(s)**: `zuraffa_codegen` — `bin/tdd_verify.dart` (`dart run zuraffa_codegen:tdd_verify`)
- **Target Example File(s)**: `example/bin/zuraffa_codegen_example.dart`
- **Public Surface Covered**: `bin/tdd_verify.dart` CLI entrypoint
- **Scenario to Implement**: Spawn `dart run ../bin/tdd_verify.dart` with zero args (assert exit 64 + usage on stderr), with a temp passing feature dir (exit 0), and with a temp failing feature dir (exit 1 + `FAIL:` label).
- **Assertions Required**:
  - Empty args returns exit code `64`.
  - Verdict line matches `Verdict.label` formatting contract.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Missing `feature-dir` throwing an unhandled `PathNotFoundException` instead of returning `Verdict.fail`.

## 5. Public API Coverage Accounting

| Package | Barrel | Total Symbols | Primary Symbols | Zorphy Companions (Parents) | Covered by REQs | Unaccounted |
| ------- | ------ | ------------- | --------------- | --------------------------- | --------------- | ----------- |
| `zuraffa_codegen` | `builder.dart` | 3 | 3 | 0 (0) | `REQ-11` | `0` |
| `zuraffa_codegen` | `tdd_verify.dart` | 17 | 17 | 0 (0) | `REQ-17` | `0` |
| `zuraffa_codegen` | `tdd_verify_audit.dart` | 1 | 1 | 0 (0) | `REQ-17` | `0` |
| `zuraffa_codegen` | `tdd_verify_branch.dart` | 1 | 1 | 0 (0) | `REQ-17` | `0` |
| `zuraffa_codegen` | `tdd_verify_models.dart` | 10 | 10 | 0 (0) | `REQ-17` | `0` |
| `zuraffa_codegen` | `tdd_verify_test_graph.dart` | 0 | 0 | 0 (0) | `REQ-17` | `0` |
| `zuraffa_codegen` | `tdd_verify_waiver.dart` | 1 | 1 | 0 (0) | `REQ-17` | `0` |
| `zuraffa_codegen` | `zuraffa_codegen.dart` | 508 | 348 | 160 (40) | `REQ-01..REQ-16` | `0` |

Note: `tdd_verify.dart` re-exports the 13 symbols from `tdd_verify_audit.dart`, `tdd_verify_branch.dart`, `tdd_verify_models.dart`, and `tdd_verify_waiver.dart` plus its 4 local helpers. `tdd_verify_test_graph.dart` exports 0 symbols and is checked for clean import in `REQ-17`. The 40 Zorphy companion parents in `zuraffa_codegen.dart` are rolled up under their parent archetypes across `REQ-01..REQ-16`. All 3 `bin/` entrypoints (`zfa`, `zfa_codegen`, `tdd_verify`) are exercised as subprocesses in `REQ-18..REQ-20`.

## 6. Gap & Workaround Log

| Req ID | Owning Repo | Misfire Summary | Issue (`/oracle-create-issue`) | Workaround / Status |
| ------ | ----------- | --------------- | ------------------------------ | ------------------- |
| REQ-08 | `arrrrny/zuraffa_codegen` | Public barrel omits `ResolvedField` (plus `EntityIntrospection`, `EntityFieldResolver`, `ZorphyArchetype`, `PatternField`, `ServiceMethodSpec`, `ServiceReturnKind`, `StorePersistence`); `SyncPlugin.plan()` throws raw `StateError` on empty `EntityDescriptor.fields` | https://github.com/arrrrny/zuraffa_codegen/issues/1960 | Fixed (#1960 closed 2026-12-27): barrel exports `ResolvedField` (`lib/zuraffa_codegen.dart:21`) and `SyncPlugin` throws typed `ZfaMisuseError` with fixHint (`sync_plugin.dart:61`); `.workarounds/missing-barrel-exports-resolved-field` retired |
| REQ-13 | `arrrrny/zuraffa_codegen` | `ZuraffaPackagePubspecEmitter` emits duplicate `zuraffa_ci` mapping key in `dev_dependencies` (`^1.5.7` and `^1.5.9`), failing strict `loadYaml()` | https://github.com/arrrrny/zuraffa_codegen/issues/1961 | `WORKAROUND(#1961)` — `.workarounds/duplicate-zuraffa-ci-pubspec-key/workaround.md`; catches `YamlException` and continues verifying determinism & `SelfHostVerifier` |
