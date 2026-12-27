# zuraffa_codegen example

A complete, offline, self-verifying runnable tour of `zuraffa_codegen` covering
all 20 requirements (`REQ-01..REQ-20`) in `../EXAMPLE_PLAN.md`: the default
plugin registry and symbol catalog, plugin conflict/discovery/contract APIs,
generation pipeline & atomic transactions, AST/bootstrap/durable storage
emitters, route/VPC/UI/skin/theme/i18n/semantics specs, app composition,
built-in emitter plugins, the DDA scanner & decorator plugins, the `make` chain
engine & `builder.dart`, boundary hygiene & proof chain, self-host manifest &
Layer 3 emitters, MCP server & X-Ray VM bridge (with fake connection), mutation
pairing helpers, CLI framework & scaffolding, `tdd_verify` library APIs, and
offline subprocess checks for `bin/zfa.dart` and `bin/tdd_verify.dart`.

It depends on `zuraffa_codegen` by local path (`../`), so it always runs
against the working copy in this checkout — never a published version.

## Setup & Run

```bash
# from the repository root (the zuraffa_codegen checkout itself)
dart pub get
cd example
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run
```

No live network, API keys, or running VM service are required. All file writes
and CLI subprocess tests execute inside temporary directories cleaned up in
`finally`. `bin/zuraffa_codegen_example.dart` preserves the `#region entity` and
`#region catalog` markers cited by the root `README.md` (`dart run snippets
validate`).

## Coverage Matrix (`REQ-01..REQ-20`)

| Req | Feature Area | Public Surface | Verification / Status |
| --- | ------------ | -------------- | --------------------- |
| `REQ-01` | Catalog, Registry & Version Constants | `zfaDefaultRegistry`, `ZfaCatalog*`, `Zfa*Symbol*`, `packageVersion`, `zfaToolVersion`, `*Constraint`, `layerLine`, `sdkLanguageVersion` | Byte-identical JSON, wire round-trips, constraint parsing — `PASS` |
| `REQ-02` | Plugin System, Discovery & Conflicts | `PluginRegistry`, `ZuraffaCodegenPlugin`, `ZfaPluginContract*`, `discoverExternalPlugins`, `loadExternalPlugin`, `ConflictDetector`, `BatchExtensionPlanner`, exceptions | Topological sort, all 4 typed exceptions, JSON-RPC contract round-trip — `PASS` |
| `REQ-03` | Pipeline, FS, Formatter & Transactions | `ContextStore`, `Default`/`InMemoryFileSystem`, `Progress*`, `CodegenMandate*`, `PreCommitPipeline`, `GenerationTransaction`, `SourceFormatter` | Empty plan rejection, Gate 2/4 checks, atomic rollback — `PASS` |
| `REQ-04` | UseCase AST & Durable Phase Emitters | `UseCaseFactory`, `Durable*`, `UseCaseAstEmitter`, `UseCase*Spec`, `UseCaseKind`, `UseCasePatterns`, `UseCaseEmissionException` | All 5 kinds, streaming/freshness/fan-out/guard, `ZFA009` refusal — `PASS` |
| `REQ-05` | DI Bootstrap & Durable Storage Emitters | `DiBootstrapFactory`, `BootstrapAstEmitter`, `DurableStorageFactory`, `DiArtifact`, `*BindingSpec`, `*Backend` | Deterministic bootstrap, core DI target, jsonl/sqlite split emitters — `PASS` |
| `REQ-06` | Route, VPC, UI, Skin, Theme, i18n & Semantics | `RouteFactory`, `VpcFactory`, `UiNode*`, `Skin*`, `ThemeSpec`, `Icu*`, `I18nSpec`, `SemanticsAudit`, `ZfaDiagnostic*` | Router/VPC emission, `ZFA008` audit, reserved-word asset naming — `PASS` |
| `REQ-07` | App Composition & Manifests | `AppComposition`, `AppCompositionFactory`, `AppManifest`, `App*Spec`, `appManifestFileName` | Manifest parse, wire round-trips, byte-identical composition — `PASS` |
| `REQ-08` | Emitter Plugins — Domain, Data & Infra | `EntityPlugin`, `MockPlugin`, `DataSourcePlugin`, `RepositoryPlugin`, `CachePlugin`, `SqlitePlugin`, `StrategyPlugin`, `SyncPlugin`, `ServicePlugin`, `ProviderPlugin`, `UseCasePlugin`, `UnresolvedTypeException` | 10 plugins deterministic; `SyncPlugin` empty-fields defect logged — `WORKAROUND(#1960)` |
| `REQ-09` | Emitter Plugins — UI, DI, Module, Package, Skin/Theme/TUI & DSL | `State/Controller/Presenter/View/Route/Di/I18n/Module/Package/Skeleton/Skin/Theme/TuiPlugin`, `CompositeScaffolder`, `UiPayloadValidator`, `VocabularySchemaExporter`, DSL helpers | Non-empty plans, payload validation, `SkinScanException`, DSL header — `PASS` |
| `REQ-10` | DDA Scanner, Pipeline & Decorator Plugins | `AstScanner`, `BuildPipeline`, `DecoratorDispatcher`, `PluginDiscovery`, `ZorphyDecoratorPlugin`, `Cache/DI/Middleware/RouteDdaPlugin`, `Decorator*` | AST scan, wire round-trips, 4-plugin dispatch & commit — `PASS` |
| `REQ-11` | `make` Chain Engine & `builder.dart` | `makeBuilder`, `MakeBuilder`, `MakeRunnerCall`, `parseChainYaml`, `chainToYaml`, `parseStepToken`, `decodeInlineSpec`, `runMake`, `runCheckSandbox`, `pluginFromStep` | YAML idempotence, dry-run make, empty sandbox refusal — `PASS` |
| `REQ-12` | Boundary Hygiene Auditor & Proof Chain | `BoundaryHygieneAuditor`, `BoundaryRule`, `BoundaryViolation*`, `ProofChainRunner`, `ProofReport`, `ProofDiagnostic*`, `proofReceiptFromJson`, `ReceiptCheck` | Clean passes; dirty flags `ZFA010` + `ZFA014`; report summary — `PASS` |
| `REQ-13` | Self-Host Manifest, Verifier & Layer 3 Emitters | `ManifestReader`, `Manifest*`, `ZuraffaPackageEmitter`, `ZuraffaFlutterPackageEmitter`, `SelfHostVerifier`, `VerifyResult`, `VerifyOutcome` | Determinism + drift detection pass; duplicate `zuraffa_ci` key logged — `WORKAROUND(#1961)` |
| `REQ-14` | MCP Server & VM-Service X-Ray Bridge | `VmServiceXrayConnection`, `xray*`, `XrayVmBridge`, `XrayStore*`, `XrayIntentOutcome*`, `ZfaMcpServer`, `kZfaMcp*` | Pure URI/eval helpers, fake VM query/dispatch, MCP `initialize`/`tools/list` — `PASS` |
| `REQ-15` | Mutation Pairing Helpers | `normalizeSeparators`, `isGeneratedPart`, `pairedTestPath`, `findUnpairedSources` | Backslash normalization, generated part skip, nested mirror paths — `PASS` |
| `REQ-16` | CLI Framework, Scaffolding, Staleness & Formatting | `CliRunner`, `ExitProtocol`, `*Command`, `scaffoldFiles`, `isValidAppName`, `BinaryStaleness`, `CausalFailureFormatter`, `ZfaExecutable`, `ZfaProcessManager` | In-process `catalog --json`, app name rules, staleness & JIT policy — `PASS` |
| `REQ-17` | `tdd_verify` Library Barrels | `tdd_verify.dart` (parts: `audit`, `branch`, `models`, `waiver`, `test_graph`) | Modifiers, AST assertion check, temp pass/fail audits, non-git refusal — `PASS` |
| `REQ-18` | Core CLI Subprocess (`bin/zfa.dart`) | `--version`, `--help`, `catalog --json`, `entity migrate`, `make --dry-run`, subcommand `--help`, unknown exit `2` | Compiled once to temp `.dill`, all assertions pass — `PASS` |
| `REQ-19` | Secondary CLI Subprocesses (`bin/zfa.dart`) | `proof boundary`, `plugin create`, `migrate v7-to-v8`, `--help` sweeps, `mcp` stdio EOF | Clean/dirty boundary exits, plugin scaffold, MCP JSON-RPC EOF exit `0` — `PASS` |
| `REQ-20` | Standalone `bin/tdd_verify.dart` CLI | No args (`64`), passing feature (`0`), failing feature (`1` + `FAIL:`) | All 3 subprocess modes pass — `PASS` |

## Known Gaps & Workarounds

- **[arrrrny/zuraffa_codegen#1960](https://github.com/arrrrny/zuraffa_codegen/issues/1960)** (`REQ-08`): `package:zuraffa_codegen/zuraffa_codegen.dart` does not export `ResolvedField` (nor `EntityIntrospection`, `EntityFieldResolver`, `ZorphyArchetype`, `PatternField`, `ServiceMethodSpec`, `ServiceReturnKind`, `StorePersistence`), and `SyncPlugin.plan()` throws raw `StateError: Bad state: No element` when `EntityDescriptor.fields` is empty. Tracked in `../.workarounds/missing-barrel-exports-resolved-field/workaround.md`.
- **[arrrrny/zuraffa_codegen#1961](https://github.com/arrrrny/zuraffa_codegen/issues/1961)** (`REQ-13`): `ZuraffaPackagePubspecEmitter._pubspec` emits `zuraffa_ci` twice in `dev_dependencies` (`^1.5.7` and `^1.5.9`), causing strict `loadYaml()` parsing to throw `YamlException: Duplicate mapping key.`. Tracked in `../.workarounds/duplicate-zuraffa-ci-pubspec-key/workaround.md`.

## Layout

- `bin/zuraffa_codegen_example.dart` — main entrypoint (preserves `README.md` snippet regions)
- `bin/scenarios/support.dart` — shared assertion, temp-dir, and outcome-tracking helpers
- `bin/scenarios/req_01_05.dart` — catalog, plugins, pipeline/transactions, UseCase AST, DI/storage
- `bin/scenarios/req_06_10.dart` — route/VPC/UI/skin/theme/i18n, app manifests, plugins, DDA
- `bin/scenarios/req_11_15.dart` — `make`/builder, boundary/proof, self-host, MCP/X-Ray, pairing
- `bin/scenarios/req_16_20.dart` — CLI framework, `tdd_verify`, and subprocess tests
