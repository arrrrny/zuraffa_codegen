# Oracle Deep Audit, SWOT Analysis & Gap Matrix — `zuraffa_codegen` (`8.0.0-dev.71`)

> **Audit Scope:** Read-only deep dive of `/Users/arrrrny/Developer/zuraffa_codegen` verified against live remote `arrrrny/zuraffa_codegen` `master` HEAD **`73cbd25c4a459efdaa3f0663fa0b3df265806294`** (`chore(release): 8.0.0-dev.71`) and `arrrrny/zuraffa_ci` **`2fc6960fb7ddc015fc860ad292f98c8164f73e6a`**. Zero repository files were modified.

---

## 1. Executive Summary & Live Metrics Baseline

Seven parallel deep-audit slices covered the entire codebase: **Plugins (Core/Data)**, **Plugins (UI/Ecosystem)**, **Core Builder / Factories / Patterns**, **Make / DDA / App / X-Ray**, **CLI / Commands / MCP / Migration / Skew**, **Self-Host & GraphQL**, and **CI / Gates / Packaging / Scripts**. Every candidate defect was verified against live `73cbd25c` sources (including recently split files) and deduplicated against all **125 pre-existing open GitHub issues** and **4 open PRs** (`#2092`, `#2022`, `#2021`, `#2019`), plus cross-repo open issues on `zuraffa_core`, `zuraffa`, `zuraffa_flutter`, and `zuraffa_ci`.

**Filed Output:** **85 surgical, single-PR Oracle GitHub issues** created in 3 dependency-ordered stages with zero errors and zero duplicate collisions:
- **`arrrrny/zuraffa_ci`**: [zuraffa_ci#376](https://github.com/arrrrny/zuraffa_ci/issues/376) (1 upstream workflow enhancement)
- **`arrrrny/zuraffa_codegen`**: [#2139](https://github.com/arrrrny/zuraffa_codegen/issues/2139)–[#2178](https://github.com/arrrrny/zuraffa_codegen/issues/2178) and [#2180](https://github.com/arrrrny/zuraffa_codegen/issues/2180)–[#2223](https://github.com/arrrrny/zuraffa_codegen/issues/2223) (84 issues; `#2179` was created concurrently on GitHub outside this batch)

### Codebase & Gate Baseline (`73cbd25c` / `8.0.0-dev.71`)

| Metric | Value | Notes |
| --- | --- | --- |
| Hand-written `lib/` files | **419 files / 102,846 LOC** | Largest: `self_host` (92 / 27,874), `core` (97 / 19,942), `plugins` (77 / 18,768) |
| Generated `lib/` parts | **27 `.zorphy.dart` / 24,273 LOC** | Regenerated strictly via `zorphy build` |
| Remaining subsystems | `graphql` (24 / 5,477), `proof` (18 / 5,047), `make` (19 / 5,043), `app` (16 / 5,017), `cli` (21 / 4,348), `mcp` (17 / 3,876), `dda` (15 / 2,965), `commands` (7 / 1,608), `skew` (3 / 436) | Plus top-level `tdd_verify*` helpers |
| Module-size ceiling | **0 files > 500 LOC** | `moduleSizeBacklogBudget = 0` |
| Coverage floor | **95%** | [coverage-floor.txt](file:///Users/arrrrny/Developer/zuraffa_codegen/coverage-floor.txt) |
| Mutation backlog | **69 exempt files** | `mutationBacklogBudget = 69` in [mutation-scope-exempt.txt](file:///Users/arrrrny/Developer/zuraffa_codegen/mutation-scope-exempt.txt) |
| `dart analyze --fatal-infos` | **PASS** (exit `0`, 0 issues) | Verified on clean checkout |
| `dart run bin/zfa.dart proof check --json` | **PASS** (`errors: 0, warnings: 0`) | Self-host exemptions still apply to `ZFA011`/`ZFA012` |
| Static hygiene in `lib/` | **0 `StringBuffer`**, **0 `dynamic` AST**, **0 bare `catch`** | 2 `// ignore` literals inside emitted templates (tracked by `#1940` / PR `#2022`) |
| Pre-existing open GitHub state | **125 open issues**, **4 open PRs** | Audited & deduplicated before filing |

---

## 2. Three-Layer Architecture Diagram

```mermaid
flowchart TD
  L0["Layer 0: zorphy (Archetype & Wire Codec CLI)"] --> L1["Layer 1: zuraffa_core (Descriptors, Ports, Durable Kernel)"]
  L1 --> CG["Layer 2: zuraffa_codegen (zfa CLI & Hand-Written Generator)"]

  subgraph CG["Layer 2: zuraffa_codegen Subsystems (419 files, 102.8k LOC)"]
    CORE["Core Builder / AST / Patterns (97 files, 19.9k LOC)"]
    PLUG["Plugins: Core, Data, UI & Ecosystem (77 files, 18.8k LOC)"]
    DDA["DDA Compiler & Durable Plugin (15 files, 3.0k LOC)"]
    MAKE["Make Pipeline & Port Resolver (19 files, 5.0k LOC)"]
    APP["App Composition & X-Ray Seams (16 files, 5.0k LOC)"]
    GQL["GraphQL Schema, SDL, Docs & Codegen (24 files, 5.5k LOC)"]
    SH["Self-Host Layer 3 Emitters (92 files, 27.9k LOC)"]
    OPS["CLI, Commands, MCP, Proof, Skew & TDD (66 files, 15.3k LOC)"]
  end

  SH --> L3["Layer 3: Generated zuraffa / zuraffa_flutter Packages"]
  PLUG --> CA["Consumer Apps (zuraffa_ui, zuraffa_agent, zik_zak, commerce)"]
  APP --> CA
  GQL --> CA
  DDA --> CA
  MAKE --> CORE
  OPS --> MAKE
  OPS --> APP
```

---

## 3. SWOT Analysis

### Strengths
- **Strict generator discipline:** Zero `StringBuffer` calls, zero `dynamic` annotations, and zero bare `catch` blocks in hand-written `lib/`. All emission flows through `package:code_builder`.
- **Enforced structural ratchets:** 0 files exceed 500 LOC (`moduleSizeBacklogBudget = 0`), coverage floor is ratcheted at `95%` ([coverage-floor.txt](file:///Users/arrrrny/Developer/zuraffa_codegen/coverage-floor.txt)), and `zfa proof check --json` passes with 0 errors on self.
- **Pure-plan atomic architecture:** Make/DDA pipelines separate pure planning from filesystem commits with receipt hashing and sandboxed `--check` verification.
- **Clean DI & testability seams:** `ZfaProcessManager`, `CliRunContext`, and `XrayVmConnection` enable hermetic CLI/MCP testing.
- **Real consumer compilation gates:** `scripts/verify_consumer_fixtures.sh` and Vendure GraphQL goldens catch end-to-end drift that isolated unit tests miss.
- **Supply-chain hygiene:** CI workflows SHA-pin third-party actions and enforce least-privilege permissions.

### Weaknesses
- **Raw string smuggling & `literalString` dual trap:** Widespread `Code('''...''')` emission plus `code_builder`'s `literalString(raw: false)` (escapes only `'` and `\n`, breaking `$`, `\`, `\r`) and `literalString(raw: true)` (throws `ArgumentError` on `'`). Fixed systematically by [`W2-01` (#2149)](https://github.com/arrrrny/zuraffa_codegen/issues/2149).
- **Two-tier plugin maturity:** Core plugins are well-hardened, whereas `mock`, `di`, `datasource`, `service`, `provider`, `route`, `theme`, `sqlite`, `module`, and `sync` emit uncompilable code, missing imports, or proof-rule violations (`ZFA002`/`ZFA006`/`ZFA007`/`ZFA015`).
- **Parallel drifting stacks:** 4 naive `_snake()` helpers ([`W2-20a` #2150](https://github.com/arrrrny/zuraffa_codegen/issues/2150)), duplicated `package_config.json`/`pubspec.yaml` readers across CLI commands ([`W4-09a` #2222](https://github.com/arrrrny/zuraffa_codegen/issues/2222)), unregistered `DdaMakePlugin(DurableDdaPlugin)` in `zfaDefaultRegistry()` ([`W5-08a` #2203](https://github.com/arrrrny/zuraffa_codegen/issues/2203)), and 338 LOC of dead `route_navigation_adapter.dart` / `route_deep_link_buffer.dart` emitters ([`W5-08b` #2204](https://github.com/arrrrny/zuraffa_codegen/issues/2204)).
- **Hollow / masked verification gates:** Stubbed fakes mask broken `fromWire` and `MockPlugin` contracts; `generator-differential.yaml` and `provenance.yaml` only execute `test/tdd_verify_test.dart` ([`W5-04` #2198](https://github.com/arrrrny/zuraffa_codegen/issues/2198)); `emitted_layer3_contract_test.dart` uses a 1-capability toy manifest ([`W5-06a` #2199](https://github.com/arrrrny/zuraffa_codegen/issues/2199)); `example/` (20 runnable scenarios) is completely unverified in CI and has drifted to `zorphy_annotation: ^3.11.4` ([`W5-05` #2220](https://github.com/arrrrny/zuraffa_codegen/issues/2220)).
- **CI waste & publish bloat:** [ci.yaml](file:///Users/arrrrny/Developer/zuraffa_codegen/.github/workflows/ci.yaml) executes the full ~240-minute test suite twice per PR/push ([`W5-02` #2223](https://github.com/arrrrny/zuraffa_codegen/issues/2223)); `.pubignore` mirrors `.gitignore`, shipping ~6.8 MB / ~790 internal files in the pub.dev archive ([`W5-01` #2196](https://github.com/arrrrny/zuraffa_codegen/issues/2196)); `mutation-weights.txt` duplicates +40 inflated mutants ([`W5-07a` #2201](https://github.com/arrrrny/zuraffa_codegen/issues/2201)); 69 files remain in [mutation-scope-exempt.txt](file:///Users/arrrrny/Developer/zuraffa_codegen/mutation-scope-exempt.txt).
- **X-Ray & MCP wire drift:** Emitted `XraySeamFactory` payloads diverge from `XrayBridgeHandlers.tree`, `XrayVmBridge._decode`, and `XrayStoreQuery._predicates` ([`W1-04` #2142](https://github.com/arrrrny/zuraffa_codegen/issues/2142)–[`W1-06` #2144](https://github.com/arrrrny/zuraffa_codegen/issues/2144)), and `ArchCapability.zfa_make` is a non-functional echo stub ([`W4-06b` #2178](https://github.com/arrrrny/zuraffa_codegen/issues/2178)).

### Opportunities
- **Shared primitives eliminate bug classes:** One `dartStringLiteral()` helper in [spec_library.dart](file:///Users/arrrrny/Developer/zuraffa_codegen/lib/src/core/builder/shared/spec_library.dart), one `naming.snakeCase()`, and unified `ZfaPackageConfig`/`ZfaPubspec` readers collapse repeated defects across 20+ files.
- **Halve PR CI runner minutes:** Adding `upload-coverage-artifact` to `arrrrny/zuraffa_ci` ([zuraffa_ci#376](https://github.com/arrrrny/zuraffa_ci/issues/376)) lets `ci.yaml` run the full suite once instead of twice (~240 runner-minutes saved per PR/push).
- **Full-manifest self-host & non-plugin gate floors:** Extending `emitted_layer3_contract_test.dart` and `compiles_clean_inventory_test.dart` ([`W5-06a` #2199](https://github.com/arrrrny/zuraffa_codegen/issues/2199)) converts 14 unguarded gates into durable ratchets.
- **Clean pub.dev distribution:** Excluding internal tests/scripts/fixtures in `.pubignore` ([`W5-01` #2196](https://github.com/arrrrny/zuraffa_codegen/issues/2196)) dramatically slims published artifacts.
- **Strict proof coverage on self-host & CLI:** Lifting `ZFA011` exemption on `selfHost` ([`W5-06b` #2200](https://github.com/arrrrny/zuraffa_codegen/issues/2200)) and enforcing 1:1 parity between `zfaDefaultRegistry()` and `pluginFromStep` ([`W5-08a` #2203](https://github.com/arrrrny/zuraffa_codegen/issues/2203)).

### Threats
- **Destructive `--check` overwrite (Wave 1 critical):** Absolute paths in `DurableDdaPlugin.companionOperations` bypass `check_sandbox.dart` and overwrite live user source files on `zfa make dda.durable --check` ([`W1-01` #2139](https://github.com/arrrrny/zuraffa_codegen/issues/2139)).
- **Security & token resurrection (Wave 1 critical):** Unsynchronized `PersistedSessionProvider._hydrate` can resurrect logged-out tokens after concurrent `clear()` ([`W1-07` #2145](https://github.com/arrrrny/zuraffa_codegen/issues/2145)); `McpOutputWriter._realPath` allows relative symlink escape under symlinked parents ([`W1-03` #2141](https://github.com/arrrrny/zuraffa_codegen/issues/2141)); raw `${{ github.base_ref }}` / `${{ github.event.before }}` shell interpolation sits in `ci.yaml` and `mutation-gate.yaml` ([`W1-09` #2147](https://github.com/arrrrny/zuraffa_codegen/issues/2147)).
- **Silent gate erosion:** 4 CI workflows skip Flutter compiles-clean gates silently without Flutter SDK installed ([`W5-03` #2197](https://github.com/arrrrny/zuraffa_codegen/issues/2197)); `.zfa/tdd-waiver.txt` grants permanent unscoped waivers to 5 core files ([`W1-10` #2148](https://github.com/arrrrny/zuraffa_codegen/issues/2148)).
- **Version-skew breakage on downstream apps:** Held `layerLine = '8.0.0-dev.66'` emits `zuraffa_core: ^8.0.0-dev.66` while `xray_ui_probe_emitter.dart` requires `ZfaStore.seedFromWire` (`dev.68+`) ([`W4-05c` #2216](https://github.com/arrrrny/zuraffa_codegen/issues/2216)), and `di_bootstrap_core_emitters.dart` omits `ZfaStartupReport` from `hide:` causing `ambiguous_import` on `dev.68+` ([`W5-08c` #2205](https://github.com/arrrrny/zuraffa_codegen/issues/2205)).
- **Production dependency leakage:** Emitted `XrayTestClient` ships inside consumer `lib/`, pulling `vm_service: ^15.4.0` into production `dependencies:` ([`W4-05d` #2221](https://github.com/arrrrny/zuraffa_codegen/issues/2221)).

---

## 4. Deduplication Ledger (vs. 125 Pre-Existing Open Issues)

### Dropped Completely (already covered by open issues)
- **`#2123`–`#2138` concurrent wave:** `decode(computePool:)` (`#2123`), `FeatureFlagProvider.write` `.tmp` (`#2124`), `JsonlDurableStorage._rewrite` `.tmp` (`#2125`), `JsonlDurableStorage._readLines` streaming (`#2126`), `MapI18nProvider` `activeLocale`/`defaultLocale`/`fallbackChainFor`/`close()` (`#2127`), `FileKeyValueStoreProvider` LRU dispose/`ZfaMisuseError` (`#2128`), `HttpJsonSyncTransport.decodeKey` (`#2129`), `InMemorySyncTransport` `pushed`/`seed()` (`#2130`), `WorldDifferentialGate` `'Hive'` (`#2131`), `FaultInjecting*Storage` `:hang` (`#2132`), `InProcessZfaLink.patches` (`#2133`), `ZfaContainer` post-dispose (`#2134`), `ZfaSyncCoordinator` `pendingKeys` (`#2135`), `ZuraffaBootstrap.run` `durationMillis` (`#2136`), terminal task resurrection (`#2137`), web-safe `zuraffa_web.dart` (`#2138`).
- **Earlier open waves:** `#1940` / PR `#2022` (emitted `// ignore` literals), `#2020`/`#2028`, `#2026`/`#2120`, `#2030`–`#2033`, `#2035`–`#2059`, `#2060`–`#2078`, `#2079`–`#2089`, `#2093`–`#2119`, `#2121`–`#2122`.

### Sequenced Cleanly via `Depends on:` (no duplicate scope)
- Pre-existing issue edges honored: `#2026` (`W3-02`), `#2030` (`W4-03`), `#2038` (`W4-10c`), `#2039` (`W4-10e`), `#2040` (`W4-09a`), `#2050` (`W4-08b`), `#2056` (`W3-07`, `W3-08`), `#2058`/`#2059` (`W4-10g`), `#2067` (`W2-19`), `#2068` (`W2-10`), `#2070` (`W4-11a`, `W4-11d`), `#2072`/`#2081` (`W5-05`), `#2076` (`W2-13`, `W4-09c`), `#2077` (`W5-08a`), `#2083` (`W5-06a`), `#2088` (`W4-08a`), `#2089` (`W5-07b`), `#2119`/`#2125`/`#2137` (`W3-05`), `#2127` (`W4-10b`), `#2128` (`W5-06a`), `#2129` (`W4-10e`), `#2131` (`W4-10f`).

---

## 5. Complete 85-Issue Oracle Gap Matrix

### Wave 1 (10 issues)

| Key | Issue | Labels | Title | Depends on |
| --- | --- | --- | --- | --- |
| `W1-01` | [#2139](https://github.com/arrrrny/zuraffa_codegen/issues/2139) | `bug`, `layer-2` | fix(dda): emit session-relative paths in DurableDdaPlugin.companionOperations so make --check cannot overwrite live user files | — |
| `W1-02` | [#2140](https://github.com/arrrrny/zuraffa_codegen/issues/2140) | `bug`, `layer-2` | fix(migration): check ignored segments on relative paths and handle positional args in LegacyMigrationScanner and migrate_command | — |
| `W1-03` | [#2141](https://github.com/arrrrny/zuraffa_codegen/issues/2141) | `bug`, `layer-2` | fix(mcp): resolve parent symlinks before joining relative symlink targets in McpOutputWriter._realPath | — |
| `W1-04` | [#2142](https://github.com/arrrrny/zuraffa_codegen/issues/2142) | `bug`, `layer-2` | fix(app): fix concrete-descriptor orderBy TypeError and malformed and/or filter acceptance in emitted zfaXrayQueryStoreJson | — |
| `W1-05` | [#2143](https://github.com/arrrrny/zuraffa_codegen/issues/2143) | `bug`, `layer-2` | fix(app): unwrap Result in emitted zfaXrayDispatchIntentJson and buffer pre-install UI hooks in zfaXrayRegisterUiHook | — |
| `W1-06` | [#2144](https://github.com/arrrrny/zuraffa_codegen/issues/2144) | `bug`, `layer-2` | fix(mcp): align XrayBridgeHandlers.tree, XrayVmBridge._decode, and XrayStoreQuery._predicates with emitted XraySeamFactory wire contracts | — |
| `W1-07` | [#2145](https://github.com/arrrrny/zuraffa_codegen/issues/2145) | `bug`, `layer-2`, `self-host` | fix(self_host): guard PersistedSessionProvider._hydrate against concurrent clear() token resurrection and prune _failedTombstones on persist | — |
| `W1-08` | [#2146](https://github.com/arrrrny/zuraffa_codegen/issues/2146) | `bug`, `layer-2` | fix(store_binding): support composite keys in synced StoreDataSource/OutboxCodec and add ctx.abortFailure guard to save() and patch() | — |
| `W1-09` | [#2147](https://github.com/arrrrny/zuraffa_codegen/issues/2147) | `bug`, `layer-2` | fix(ci): eliminate direct github.base_ref and github.event.before shell interpolation in ci.yaml and mutation-gate.yaml | — |
| `W1-10` | [#2148](https://github.com/arrrrny/zuraffa_codegen/issues/2148) | `bug`, `layer-2` | fix(tdd): scope .zfa/tdd-waiver.txt entries to specific commits, retire merged waivers, and harden scripts/tdd_verify_ci.sh PR-body bypass | — |

### Wave 2 (22 issues)

| Key | Issue | Labels | Title | Depends on |
| --- | --- | --- | --- | --- |
| `W2-01` | [#2149](https://github.com/arrrrny/zuraffa_codegen/issues/2149) | `bug`, `layer-2` | fix(core): add dartStringLiteral() helper and eliminate unsafe literalString(raw: false) escaping across core and plugin emitters | — |
| `W2-20a` | [#2150](https://github.com/arrrrny/zuraffa_codegen/issues/2150) | `bug`, `layer-2` | fix(plugins): replace four naive _snake() helpers with naming.snakeCase() so acronym entities resolve cleanly across plugins | — |
| `W2-03` | [#2151](https://github.com/arrrrny/zuraffa_codegen/issues/2151) | `bug`, `layer-2` | fix(mock): fix FakePortEmitter sync Result driver/unused_field, ZfaContext wrapper match, getter @override, identifier collisions, and Result<T, E> bounds | — |
| `W2-05` | [#2152](https://github.com/arrrrny/zuraffa_codegen/issues/2152) | `bug`, `layer-2` | fix(datasource): decode ZorphyBoundaryResult from fromWire, add generatedFile header/imports, and guard watch() abort/errors in RepositoryFactory and DataSourcePlugin | — |
| `W2-06` | [#2153](https://github.com/arrrrny/zuraffa_codegen/issues/2153) | `bug`, `layer-2` | fix(service): return Result.err on cancelled ZfaContext, bridge async stream errors, emit generatedFile header/imports, omit dead _failure, and enforce ZFA007 | — |
| `W2-07` | [#2154](https://github.com/arrrrny/zuraffa_codegen/issues/2154) | `bug`, `layer-2` | fix(route): fix RoutePlugin emitRouteArgs Zorphy schema/decoding, missing route_params import, guard @override, and nullable parameter _read | — |
| `W2-08` | [#2155](https://github.com/arrrrny/zuraffa_codegen/issues/2155) | `bug`, `layer-2` | fix(route): normalize root tab paths, rename lint-dirty _guard, and reject nested tab shells and AppComposition collisions in RouteFactory | — |
| `W2-10` | [#2156](https://github.com/arrrrny/zuraffa_codegen/issues/2156) | `bug`, `layer-2` | fix(dynamic_ui): make contractIds static on emitted UiCodecRegistry and validate registryClass identifier | `#2068` |
| `W2-11` | [#2157](https://github.com/arrrrny/zuraffa_codegen/issues/2157) | `bug`, `layer-2` | fix(presentation_test): import flutter/rendering.dart for golden OffsetLayer, wrap visual semantics check in ensureSemantics(), and preserve MediaQuery size and dark theme brightness | — |
| `W2-12` | [#2158](https://github.com/arrrrny/zuraffa_codegen/issues/2158) | `bug`, `layer-2` | fix(theme): align ThemePlugin emitted ThemeService and providers with ZFA002, ZFA006, and generatedFileHeader | — |
| `W2-13` | [#2159](https://github.com/arrrrny/zuraffa_codegen/issues/2159) | `bug`, `layer-2` | fix(federated): fix Flutter platform emitter lints/dartPluginClass/web Registrar, use flutter test in Flutter workspaces, and register root app-facing package in FederatedWorkspaceReader | `#2076` |
| `W2-14` | [#2160](https://github.com/arrrrny/zuraffa_codegen/issues/2160) | `bug`, `layer-2` | fix(i18n): escape $ in emitted messages, gate package:intl import on ICU usage, validate required 'other' case, and pass activeLocale to Intl.plural/gender | — |
| `W2-15` | [#2161](https://github.com/arrrrny/zuraffa_codegen/issues/2161) | `bug`, `layer-2` | fix(form): dispose all ZfaSignals, handle throwing/stale debounced validators, and clear resolved field errors in FormPlugin | — |
| `W2-16` | [#2162](https://github.com/arrrrny/zuraffa_codegen/issues/2162) | `bug`, `layer-2` | fix(vpc): guard submitSlice collision and honor feature.entityPath in StatePlugin; migrate Presenter/View/Form imports to zuraffa_core and drop unused imports | — |
| `W2-19` | [#2163](https://github.com/arrrrny/zuraffa_codegen/issues/2163) | `bug`, `layer-2` | fix(migrate): preserve BuildContext arg in Provider.of, require BuildContext type for GetIt->ZfaScope, fix library directive import offset, detect const hiveCe, and track inferred CancelToken locals | `#2067` |
| `W2-20b` | [#2164](https://github.com/arrrrny/zuraffa_codegen/issues/2164) | `bug`, `layer-2` | fix(plugins): preserve custom in-package entity paths in RepositoryPlugin, thread coreVersion and reject composite keys in SyncPlugin, and validate empty principalKey / empty codec tests in EntityPlugin | — |
| `W2-20c` | [#2165](https://github.com/arrrrny/zuraffa_codegen/issues/2165) | `bug`, `layer-2` | fix(plugins): resolve descriptor imports in ModulePlugin and fix SqlitePlugin member collisions, unnecessary_cast on Object?, $ escaping, and non-core field imports | — |
| `W2-02` | [#2206](https://github.com/arrrrny/zuraffa_codegen/issues/2206) | `bug`, `layer-2` | fix(mock): rewrite MockPlugin._mockDataSource over real ZfaStore APIs and import <Capability>Service in _mockProvider | `#2150` |
| `W2-04` | [#2207](https://github.com/arrrrny/zuraffa_codegen/issues/2207) | `bug`, `layer-2` | fix(di): fix DiPlugin._capabilityModule invalid ZfaReactionBus.onSuccess call and preserve existing modules across multi-entity AppComposition runs | `#2150` |
| `W2-09` | [#2208](https://github.com/arrrrny/zuraffa_codegen/issues/2208) | `bug`, `layer-2` | fix(skin): emit concrete UiNodeDescriptor in VocabularySchemaExporter, fix PubspecAssetScanner._joinUnder ancestor collision, and validate binding URIs in UiPayloadValidator | `#2149` |
| `W2-17` | [#2209](https://github.com/arrrrny/zuraffa_codegen/issues/2209) | `bug`, `layer-2` | fix(browser_rpc): escape JSON Schema strings ($schema/$ref/pattern), reject Dart keywords and invoke-shadowing args, guard dynamic?, filter transport.* in contract suite, and harden fromWire casts | `#2149` |
| `W2-18` | [#2210](https://github.com/arrrrny/zuraffa_codegen/issues/2210) | `bug`, `layer-2` | fix(agent_tools): validate empty outputType, keyword/duplicate args, and normalized/cross-pack collisions; escape descriptions and use ZorphyWireMode.strict | `#2149` |

### Wave 3 (9 issues)

| Key | Issue | Labels | Title | Depends on |
| --- | --- | --- | --- | --- |
| `W3-01` | [#2166](https://github.com/arrrrny/zuraffa_codegen/issues/2166) | `bug`, `layer-2` | fix(patterns): support Dart 3 records, generic function types, and untyped params in UseCasePatterns, fix String?? in CommonPatterns.copyWithMethod, and stop stripping dots in skinFontFamilyConstantName | — |
| `W3-03` | [#2167](https://github.com/arrrrny/zuraffa_codegen/issues/2167) | `bug`, `layer-2` | fix(usecase): fix UseCaseAstEmitter dev.68+ ZorphyWireMode import, _guardedPhaseExecute stepInput and custom codecs, AST closure detection, and conflicting template validation | — |
| `W3-05` | [#2168](https://github.com/arrrrny/zuraffa_codegen/issues/2168) | `bug`, `layer-2`, `self-host` | fix(durable): decode legacy outbox rows via zfaDecodeOutboxEntry, guard SQLITE_FULL savepoint rollback, seal commit() status, and keep _terminalOrder consistent on eviction failure | `#2119`, `#2125`, `#2137` |
| `W3-06` | [#2169](https://github.com/arrrrny/zuraffa_codegen/issues/2169) | `bug`, `layer-2` | fix(bootstrap): close durable storage on AppBootstrap.open setup failure and reject duplicate/reserved task parameter collisions | — |
| `W3-07` | [#2170](https://github.com/arrrrny/zuraffa_codegen/issues/2170) | `bug`, `layer-2` | fix(dda): decode bare identifiers, negative literals, and prefixed annotations in AstScanner and fail closed on invalid compensate/children in DurableDdaPlugin | `#2056` |
| `W3-02` | [#2211](https://github.com/arrrrny/zuraffa_codegen/issues/2211) | `bug`, `layer-2` | fix(usecase): unwrap durable Library shells, resolve generic/nullable types, fix IntentFieldAudit false positives/bypasses, and harden UseCasePlugin validation | `#2026`, `#2166` |
| `W3-04` | [#2212](https://github.com/arrrrny/zuraffa_codegen/issues/2212) | `bug`, `layer-2` | fix(durable): fix ZFA009 IdentityExpressionAstInspector params/nested maps/label bypass, deduplicate durableGuard fields, and harden DurableFanOut nullable output & ZfaPool cleanup | `#2167` |
| `W3-08` | [#2213](https://github.com/arrrrny/zuraffa_codegen/issues/2213) | `bug`, `layer-2` | fix(dda): resolve generic/nullable phase type imports with local shadowing, wrap private fan-out child maps, and reject static/named-param phases in DurableDdaPlugin | `#2056`, `#2170` |
| `W3-09` | [#2214](https://github.com/arrrrny/zuraffa_codegen/issues/2214) | `bug`, `layer-2` | fix(dda): normalize Windows paths in DdaPlugin.originImport, deduplicate repeated annotations, and reject colliding top-level symbols in BuildPipeline | `#2139` |

### Wave 4 (31 issues)

| Key | Issue | Labels | Title | Depends on |
| --- | --- | --- | --- | --- |
| `W4-01` | [#2171](https://github.com/arrrrny/zuraffa_codegen/issues/2171) | `bug`, `layer-2` | fix(make): follow ExportDirectives in PortSpecResolver, parse function/annotated params via AST, and handle operator members | — |
| `W4-02` | [#2172](https://github.com/arrrrny/zuraffa_codegen/issues/2172) | `bug`, `layer-2` | fix(make): merge browser_rpc defaults, forward theme/form specs, enforce _relativePath on entity.path, allow nullable VpcIntent resultType, and replace raw TypeError casts in plugin_from_step | — |
| `W4-04a` | [#2173](https://github.com/arrrrny/zuraffa_codegen/issues/2173) | `bug`, `layer-2` | fix(make): resolve Flutter-bundled Dart SDK from PATH wrapper in DartToolchainPaths.resolveSdkPath | — |
| `W4-04b` | [#2174](https://github.com/arrrrny/zuraffa_codegen/issues/2174) | `bug`, `layer-2` | fix(ast): fix AstModifier unnamed constructor idempotency and EOF comment anchor, MethodAppendStrategy getter/setter collision, and ValidationResult.merge empty-reason failure | — |
| `W4-05a` | [#2175](https://github.com/arrrrny/zuraffa_codegen/issues/2175) | `bug`, `layer-2` | fix(app): fix mergeAppPubspec section-comment placement, empty/null inline sections, leading --- markers, and quoted keys | — |
| `W4-05b` | [#2176](https://github.com/arrrrny/zuraffa_codegen/issues/2176) | `bug`, `layer-2` | fix(app): validate blank fieldName, empty UseCase stems, blank constructorArgs, and duplicate derived fields in AppManifest | — |
| `W4-06a` | [#2177](https://github.com/arrrrny/zuraffa_codegen/issues/2177) | `bug`, `layer-2` | fix(mcp): forward -C cwd from mcpCommand, thread workingDirectory into TestCapability, return null on empty handleHttp body, catch ArgumentError in proofCheck, and expose 8 missing usecase schema fields | — |
| `W4-06b` | [#2178](https://github.com/arrrrny/zuraffa_codegen/issues/2178) | `bug`, `layer-2` | fix(mcp): wire ArchCapability zfa_make to real plugin planning instead of echoing a non-functional stub | — |
| `W4-07` | [#2180](https://github.com/arrrrny/zuraffa_codegen/issues/2180) | `bug`, `layer-2` | fix(cli): use resolveFlutterExecutable and print failing child output in init --with-flutter; exclude flutter_tester from resolveDartExecutable and parse pubspec YAML in isFlutterProject | — |
| `W4-08b` | [#2181](https://github.com/arrrrny/zuraffa_codegen/issues/2181) | `bug`, `layer-2` | fix(cli): defer zfa app --migrate writes and stdout until after conflict checks, parse _pubspecName via YAML, fix make -- --spec RangeError, and fix CliCommand.run subcommand index slicing | `#2050` |
| `W4-08c` | [#2182](https://github.com/arrrrny/zuraffa_codegen/issues/2182) | `bug`, `layer-2` | fix(cli): replace nonexistent 'zfa make --regenerate' hint and support pub workspace pubspec.lock in proof_header_skew.dart | — |
| `W4-09c` | [#2183](https://github.com/arrrrny/zuraffa_codegen/issues/2183) | `bug`, `layer-2` | fix(ci): parse workflow YAML structurally in CiHealth and stop forwarding Git pre-push args in ci_scaffold.dart hooks/pre_push.sh | `#2076` |
| `W4-10a` | [#2184](https://github.com/arrrrny/zuraffa_codegen/issues/2184) | `bug`, `layer-2`, `self-host` | fix(self_host): make VirtualClockProvider advance time, suspend sleep() until advanced, and return UTC DateTime | — |
| `W4-10b` | [#2185](https://github.com/arrrrny/zuraffa_codegen/issues/2185) | `bug`, `layer-2`, `self-host` | fix(self_host): prevent double-interpolation injection, delegate plural to I18nService.pluralCategoryFor, and add @override in MapI18nProvider | `#2127` |
| `W4-10c` | [#2186](https://github.com/arrrrny/zuraffa_codegen/issues/2186) | `bug`, `layer-2`, `self-host` | fix(self_host): pass canonical principal-key digests across PersistentStoreRows so DateTime/Enum and reordered composite Map keys persist and erase cleanly | `#2038` |
| `W4-10e` | [#2187](https://github.com/arrrrny/zuraffa_codegen/issues/2187) | `bug`, `layer-2`, `self-host` | fix(self_host): decode HttpJsonSyncTransport responses as UTF-8 via bodyBytes and deduplicate case-insensitive Authorization headers | `#2039`, `#2129` |
| `W4-10f` | [#2188](https://github.com/arrrrny/zuraffa_codegen/issues/2188) | `bug`, `layer-2`, `self-host` | fix(self_host): preserve ZfaDiffOutcome.passed and checkpoints/cursors in WorldDifferentialGate and record firedAt before await in RefreshCycleProof | `#2131` |
| `W4-10g` | [#2189](https://github.com/arrrrny/zuraffa_codegen/issues/2189) | `bug`, `layer-2`, `self-host` | fix(self_host): hide compiler-only Zfa*Descriptor types in ZuraffaFlutterPackageEmitter._barrel and detect symlinks in SelfHostVerifier.verify(strict: true) | `#2058`, `#2059` |
| `W4-11a` | [#2190](https://github.com/arrrrny/zuraffa_codegen/issues/2190) | `bug`, `layer-2` | fix(graphql): populate SchemaParser Pass 1 stubs in place (fixing forward/recursive refs) and preserve nullable '?' on non-scalar GraphQLType.dartType | `#2070` |
| `W4-11b` | [#2191](https://github.com/arrrrny/zuraffa_codegen/issues/2191) | `bug`, `layer-2` | fix(graphql): support federated schema @directives, escaped block strings, and SdlPrinter defaults/@deprecated/empty unions | — |
| `W4-11c` | [#2192](https://github.com/arrrrny/zuraffa_codegen/issues/2192) | `bug`, `layer-2` | fix(graphql): preserve directives on operations, fragments, spreads, and inline fragments and escape newlines in GraphqlDocumentParser and Printer | — |
| `W4-11d` | [#2193](https://github.com/arrrrny/zuraffa_codegen/issues/2193) | `bug`, `layer-2` | fix(graphql): emit nullable getters for conditional GraphQL selections (@include/@skip and interface fragments), handle aliased __typename, and map envelope.errors in GraphqlDataSourceEmitter | `#2070` |
| `W4-11e` | [#2194](https://github.com/arrrrny/zuraffa_codegen/issues/2194) | `bug`, `layer-2` | fix(graphql): fix ErrorMappingConfig uncompilable boundaryViolation & ZFA012 fromJson and fix GraphqlCustomFieldsEmitter wireName & nullable types | — |
| `W4-11f` | [#2195](https://github.com/arrrrny/zuraffa_codegen/issues/2195) | `bug`, `layer-2` | fix(graphql): fix GraphqlEntityEmitter deprecated id & typeOverrides, GraphqlUnionEmitter member className, GraphqlEnumEmitter reserved constants, and GraphqlSliceGenerator root-type/unknown-seed handling | — |
| `W4-03` | [#2215](https://github.com/arrrrny/zuraffa_codegen/issues/2215) | `bug`, `layer-2` | fix(make): return ExitProtocol.conflict on transaction conflicts, forward force and entity principalKey/fields in capability closure, and fix declaredEntityPayload fallback & FieldDeclarations | `#2030`, `#2172` |
| `W4-05c` | [#2216](https://github.com/arrrrny/zuraffa_codegen/issues/2216) | `bug`, `layer-2` | fix(app): pin emitted zuraffa_core floor to packageZuraffaCoreConstraint (dev.68+ for seedFromWire) instead of held layerLine dev.66 | `#2149` |
| `W4-08a` | [#2217](https://github.com/arrrrny/zuraffa_codegen/issues/2217) | `bug`, `layer-2` | fix(cli): resolve relative path flags against -C context.cwd across plugin, self-host, migrate, test --matrix --run, and ZfaExecutable._compileCached, and validate plugin create --name | `#2088`, `#2140` |
| `W4-09b` | [#2218](https://github.com/arrrrny/zuraffa_codegen/issues/2218) | `bug`, `layer-2` | fix(migration): visit ConstructorName/TypeLiteral and avoid non-type false positives in LegacyMigrationScanner and align CancelToken replacement with LegacyToCurrentCodemod | `#2140` |
| `W4-10d` | [#2219](https://github.com/arrrrny/zuraffa_codegen/issues/2219) | `bug`, `layer-2`, `self-host` | fix(self_host): reconcile all affected entity types with canonical key digests in _reconcileMirrorToDurable, guard post-republish patch persist, catch unaddressable keys in read(), and guard watch() disposal & initial snapshot | `#2186` |
| `W4-05d` | [#2221](https://github.com/arrrrny/zuraffa_codegen/issues/2221) | `spec`, `layer-2` | spec(app): move emitted XrayTestClient out of production lib/ into test/ and move vm_service from dependencies to dev_dependencies | `#2216` |
| `W4-09a` | [#2222](https://github.com/arrrrny/zuraffa_codegen/issues/2222) | `bug`, `layer-2` | fix(skew): restrict SkewContract._resolvePackages to SkewLayer packages, retain unavailable findings alongside skewed, fix URI decoding on Windows/%20, and deduplicate package_config/pubspec readers across CLI commands | `#2040`, `#2217` |

### Wave 5 (13 issues)

| Key | Issue | Labels | Title | Depends on |
| --- | --- | --- | --- | --- |
| `W5-02-UP` | [zuraffa_ci#376](https://github.com/arrrrny/zuraffa_ci/issues/376) | `enhancement` | feat(workflows): add upload-coverage-artifact input to reusable-dart.yml so PR mutation callers do not run their full test suite twice | — |
| `W5-01` | [#2196](https://github.com/arrrrny/zuraffa_codegen/issues/2196) | `chore`, `layer-2` | chore(publish): exclude ~6.8 MB of internal tests, scripts, fixtures, and mutation metadata from pub.dev archive in .pubignore | — |
| `W5-03` | [#2197](https://github.com/arrrrny/zuraffa_codegen/issues/2197) | `bug`, `layer-2` | fix(ci): install pinned Flutter SDK in mutation-gate, mutation-secondary, mutation-ratchet, and deps-autoupdate workflows so Flutter compiles-clean gates do not silently skip | — |
| `W5-04` | [#2198](https://github.com/arrrrny/zuraffa_codegen/issues/2198) | `bug`, `layer-2` | fix(ci): wire real generator golden and determinism suites into generator-differential.yaml and provenance.yaml and enforce --enforce-lockfile in 3 workflows | — |
| `W5-06a` | [#2199](https://github.com/arrrrny/zuraffa_codegen/issues/2199) | `bug`, `layer-2` | fix(gates): drive emitted_layer3_contract_test over full ManifestReader and ZuraffaFlutterPackageEmitter and add inventory floor for all 14 non-plugin compiles-clean gates | `#2083`, `#2128` |
| `W5-06b` | [#2200](https://github.com/arrrrny/zuraffa_codegen/issues/2200) | `bug`, `layer-2` | fix(gates): scan nested interpolations inside AdjacentStrings in emitted_source_hygiene_test, lift selfHost ZFA011 exemption, and scan bin/ and tool/ in hand_written_source_hygiene_test | — |
| `W5-07a` | [#2201](https://github.com/arrrrny/zuraffa_codegen/issues/2201) | `bug`, `layer-2`, `mutation` | fix(mutation): remove duplicate rows in mutation-weights.txt, move persistence_adapter_crud_emitters.dart to graded scope, and generalize ungraded-file manifest coverage check | — |
| `W5-07b` | [#2202](https://github.com/arrrrny/zuraffa_codegen/issues/2202) | `bug`, `layer-2` | fix(scripts): flatten multiline issue bodies in ci_failure_triage.sh, handle zero-mutant reports and gate exit 2 in mutation_secondary.sh, and fix prerelease rewrite & real script test in deps_autoupdate.sh | `#2089` |
| `W5-08a` | [#2203](https://github.com/arrrrny/zuraffa_codegen/issues/2203) | `bug`, `layer-2` | fix(registry): register DdaMakePlugin(DurableDdaPlugin) in zfaDefaultRegistry() and pin 1:1 parity between zfaDefaultRegistry() and pluginFromStep | `#2077` |
| `W5-08b` | [#2204](https://github.com/arrrrny/zuraffa_codegen/issues/2204) | `chore`, `layer-2` | chore(route): retire orphaned 338-LOC GoRouterNavigationAdapter and ZfaDeepLinkBuffer emitters (zero callers in lib/) | — |
| `W5-08c` | [#2205](https://github.com/arrrrny/zuraffa_codegen/issues/2205) | `bug`, `layer-2` | fix(di): hide ZfaStartupReport from zuraffa_core barrel in di_bootstrap_core_emitters.dart to prevent ambiguous_import on dev.68+ kernels | — |
| `W5-05` | [#2220](https://github.com/arrrrny/zuraffa_codegen/issues/2220) | `chore`, `layer-2` | chore(ci): format, analyze, and execute example/ in CI and release workflows and align example/pubspec.yaml zorphy_annotation floor | `#2072`, `#2081`, `#2147` |
| `W5-02` | [#2223](https://github.com/arrrrny/zuraffa_codegen/issues/2223) | `chore`, `layer-2` | chore(ci): eliminate duplicate ~240-minute full test suite execution between standard and verify jobs in ci.yaml | `zuraffa_ci#376[issueClosed]`, `#2220` |

---

## 6. Recommended Execution Order (Critical Path)

1. **Immediate safety & security (Wave 1, parallelizable):** Land [#2139](https://github.com/arrrrny/zuraffa_codegen/issues/2139) (`--check` overwrite), [#2141](https://github.com/arrrrny/zuraffa_codegen/issues/2141) (MCP symlink escape), [#2145](https://github.com/arrrrny/zuraffa_codegen/issues/2145) (token resurrection), [#2147](https://github.com/arrrrny/zuraffa_codegen/issues/2147) (CI shell interpolation), [#2148](https://github.com/arrrrny/zuraffa_codegen/issues/2148) (unscoped TDD waivers), plus X-Ray wire alignment ([#2142](https://github.com/arrrrny/zuraffa_codegen/issues/2142)–[#2144](https://github.com/arrrrny/zuraffa_codegen/issues/2144)) and composite store keys ([#2146](https://github.com/arrrrny/zuraffa_codegen/issues/2146)).
2. **Core unblocking foundations (unlocking 10 downstream PRs):**
   - [`W2-01` (#2149)](https://github.com/arrrrny/zuraffa_codegen/issues/2149) `dartStringLiteral()` -> unlocks `W2-09` (#2208), `W2-17` (#2209), `W2-18` (#2210), `W4-05c` (#2216) -> `W4-05d` (#2221).
   - [`W2-20a` (#2150)](https://github.com/arrrrny/zuraffa_codegen/issues/2150) `naming.snakeCase()` -> unlocks `W2-02` (#2206), `W2-04` (#2207).
   - [`W3-01` (#2166)](https://github.com/arrrrny/zuraffa_codegen/issues/2166) -> `W3-02` (#2211); [`W3-03` (#2167)](https://github.com/arrrrny/zuraffa_codegen/issues/2167) -> `W3-04` (#2212); [`W3-07` (#2170)](https://github.com/arrrrny/zuraffa_codegen/issues/2170) -> `W3-08` (#2213).
   - [`W1-02` (#2140)](https://github.com/arrrrny/zuraffa_codegen/issues/2140) -> `W4-08a` (#2217) -> `W4-09a` (#2222) and `W4-09b` (#2218).
   - [`W4-10c` (#2186)](https://github.com/arrrrny/zuraffa_codegen/issues/2186) -> `W4-10d` (#2219).
   - [`W5-02-UP` (zuraffa_ci#376)](https://github.com/arrrrny/zuraffa_ci/issues/376) + [`W5-05` (#2220)](https://github.com/arrrrny/zuraffa_codegen/issues/2220) -> [`W5-02` (#2223)](https://github.com/arrrrny/zuraffa_codegen/issues/2223) (cuts ~240 runner-minutes per PR/push).
3. **Downstream fleet unlocks:** Landing [#2205](https://github.com/arrrrny/zuraffa_codegen/issues/2205) (`ZfaStartupReport` hide), [#2216](https://github.com/arrrrny/zuraffa_codegen/issues/2216) (`zuraffa_core` `dev.69` emitted floor), and [#2189](https://github.com/arrrrny/zuraffa_codegen/issues/2189) (Flutter barrel descriptor hides) directly unblocks clean `dev.68+` compilation across consumer apps (`zuraffa`, `zuraffa_flutter`, `zuraffa_commerce`, `zik_zak`, `zuraffa_browser`).
