## [Unreleased]

### Fixed

- Close `arrrrny/zuraffa_codegen#2598`: the `ZfaRouterDelegate` single-parse +
  literal-map emission fix is on `master` (in `8.0.0-dev.75` via #2659 and
  `8.0.0-dev.82`); the `zuraffa_flutter` re-emit that carries the router fix
  is delivered in `arrrrny/zuraffa_flutter#276` (cross-repo companion, scoped
  #188-only re-emit at the green `zuraffa_codegen 8.0.0-dev.75` pin —
  `zfa self-host verify --strict` OK byte-identical, nav 62/62 green).

## [8.0.0-dev.82] - 2027-01-02

### Changed

- Publish the lockstep 8.0.0-dev.82 release carrying closed fixes #2754, #2696, and #2760.

### Fixed

- Match the committed facade emitter for the clean hosted gate pin (#2754).
- Finish the zorphy 5.x train and emitted-app compiles-clean gate migration (#2696).
- Keep `dart:ffi` out of the facade web barrel and preserve the platform-safe barrel split (#2760).

## [8.0.0-dev.81] - 2027-01-02

### Changed

- Track `zuraffa_core ^8.0.0-dev.81` (platform-free `zfa_link_core.dart` export on `runtime.dart` enabling `InProcessZfaLink` on web builds, plus `zuraffa_core#918` composite-key equality fix).

## [8.0.0-dev.80] - 2027-01-02

### Changed

- Upgraded to `zorphy`/`zorphy_annotation ^5.0.1` (`ZorphyDescriptorField`, `grouped_part_threshold: 0`, regenerated all `*.zorphy.dart` parts and golden fixtures), `zuraffa_core ^8.0.0-dev.80`, `zuraffa_ci ^1.5.16`, `zuraffa_mutation_gate ^0.20.7`, `zuraffa_mutation_test ^2.0.13`, and `zuraffa_graphql ^8.0.0-dev.76` (#2682, #2696, #2607, #2738).

### Added

- Conditional web/native platform barrel split for `zuraffa_core >= 8.0.0-dev.77` (`lib/zuraffa.dart` → `io.dart` / `zuraffa_web.dart`, #2760 / zuraffa#2757), plus sync coordinator regression tests (#909).

### Fixed

- Split `zuraffa_package_smoke_emitter.dart` below 600 LOC (#2761).
- Removed redundant `dynamic?` guard in `browser_rpc_plugin.dart` (#2762).
- Braced single-statement `if` in `persistence_adapter_reconcile_emitters.dart` (#2668).
- Emitted `@ZorphyField(wireName: ...)` without double-nullable in GraphQL custom fields (#2194).
- Avoided `FakeAsync` `dart:io` deadlocks in emitted `ZfaAppLifecycleBridge` widget tests by using synchronous temp-dir ops and `tester.runAsync(() => bootstrap.dispose())` inside `try`/`finally` (zuraffa#2761).

## [8.0.0-dev.75] - 2027-01-01

### Fixed

- Disambiguate `Field` under `zuraffa_core 8.0.0-dev.74`, whose umbrella re-exports
  `zorphy_annotation`'s `query/Field` and collides with `code_builder`'s `Field` in
  the self-host/DI factories and their parts (`di_bootstrap_factory`,
  `testing_factory`, `link_factory` — 11 files, 42 errors). Hide `Field` from the
  `zuraffa_core` import in the three root libraries so `code_builder`'s `Field`
  resolves; their parts inherit the hide (#2654).
- Pair with `zuraffa_core 8.0.0-dev.74` (the .72 umbrella hides `Field`; .74
  re-exports it) and add the ambiguous-`Field` regression test under the .74
  graph; re-pin the #1979 guard to the current pairing.

## [8.0.0-dev.72] - 2026-12-30

### Changed

- Release-prep: zuraffa_core ^8.0.0-dev.72, zuraffa_ci ^1.5.13, zuraffa_mutation_gate ^0.20.2, zuraffa_mutation_test ^2.0.11, zorphy/zorphy_annotation ^3.11.8.

### Added

- Emit the `zuraffa_flutter` workspace pubspec and pin `zuraffa_core` to 8.0.0-dev.70 (#1982, #2019).
- CI cancels PR runs on close with a daily full mutation sweep and aggregate reports; closed-PR cancellation and queue janitor across codegen workflows (#2092).

### Fixed

- Emit the `zuraffa_bootstrap` facade in its own part so the root stays ≤450 LOC (#2020, #2021).
- Drop emitted ignore suppressions and use `material_ui` in emitted Flutter suites (#1940, #2022).
- Commit the 74 generated `zorphy` parts under the Vendure golden fixtures so the zorphy-parts gate is green (#2224).
- Emit `zuraffa_core 8.0.0-dev.72` compatible output: hide the kernel's new umbrella persistence exports (`FileWalRows`, `FileWalStoreDataSource`, `PersistentStoreDataSource`, `PersistentStoreRows`, `WalCorruption`) on the facade persistence files' kernel import, and import `zorphy_annotation` directly in entity roots whose generated `.zorphy.dart` part names `Field` now that the umbrella hides it (zuraffa_core#2618, zuraffa_core#604).
- Update the release compiles-clean fixtures to import `zorphy_annotation` for `Field` where the kernel umbrella no longer re-exports it and to run the persistence behaviour probe against the resolved kernel.
- Drop the redundant `hide Field` combinator from generator imports now that the `zuraffa_core` umbrella hides `zorphy_annotation.Field` (#2618), and retire the `zorphy-field-collision` workaround record.
- Import `zorphy_annotation` directly from GraphQL, route-args and agent-tool roots whose generated `.zorphy.dart` part names `Field`, drop the unused `zuraffa_core` import from the emitted `zfa_e2e_driver`, hide the kernel's dev.72 persistence exports in the persistence conformance and scheduler-proof fixtures, and re-pin the ambiguous-`Field` regression test to the supported dev.72 graph.

## [8.0.0-dev.71] - 2026-12-29

### Added

- Emit the widget E2E driver into `lib/` and export it from the testing
  barrel, so a generated Flutter test tree ships `ZfaWidgetE2eDriver`
  alongside its E2E suite (#2001).
- Concrete-aware X-Ray seed seeding through `ZfaStore.seedFromWire` (#1867).

### Changed

- Split the SQLite durable emitter's `_apply` into replay ops and drop the
  unreachable `_requireOpen` guard (#2010); decompose the apply emitters to
  the 500-line module ceiling.
- Drop duplicate `PersistenceFactory` member emitters from the crud extension
  (#1929) and collapse duplicate emitted imports centrally (#1946).

### Fixed

- Gate the redundant `zorphy_annotation` import on the kernel version: emitted
  files drop it for `zuraffa_core` >= 8.0.0-dev.68, whose umbrella re-exports
  it, so consumer fixtures analyze clean without `unnecessary_import`
  (#2004, #1915, zuraffa#2621); the consumer fixture resolves its lock before
  `zfa make` runs.
- Correct Layer-3 persistence emitter output for the core target (#604).
- Type GraphQL union-rooted mutation DTOs as the sealed union root (#1983).
- Share one handler chain for the `FlutterUncaughtErrorBridge` /
  `ZfaFlightRecorderTrigger` out-of-order dispose fix (#1967).
- Emit strict Zorro codecs for `ZfaE2eRect` / `ZfaE2eNode` / `ZfaE2eTreeDiff`
  in the `zuraffa_flutter` testing emitter instead of legacy
  `fromJson`/`toJson` (#1995).
- Emit a lint-clean core DI set (#2009).

## [8.0.0-dev.70] - 2026-12-28

### Fixed

- The emitted redirect hop-limit failure interpolates
  `${ZfaRouterDelegate._maxRedirectHops}` instead of printing the literal
  field path, so the emitted navigation test can read the ceiling back.
- The emitted E2E suite's fake VM client decodes the `{'request': <json>}`
  envelope before dispatching, matching the live `ZfaVmServiceClient` seam,
  so the VM backend runs the same store and navigation checks as the
  in-process backend.

## [8.0.0-dev.69] - 2026-12-28

### Changed

- Release-prep: zuraffa_core ^8.0.0-dev.69, zuraffa_ci ^1.5.12, zuraffa_mutation_gate ^0.20.1, zuraffa_mutation_test ^2.0.8, zorphy/zorphy_annotation ^3.11.7.

### Fixed

- Emitted files gate the `zorphy_annotation` import behind `zuraffa_core`
  ≥ 8.0.0-dev.68 (its umbrella re-exports it), so consumer fixtures analyze
  clean without `unnecessary_import`; duplicate plain imports collapse
  centrally and in the GraphQL slice renderer (`duplicate_import`).
- `zfa` CLI build-cache slot swaps tolerate concurrent isolated compiles.
- Self-host persistence conformance runs against `sqlite3` 3.x without the
  removed 2.x dynamic-library override.

## [8.0.0-dev.66] - 2026-12-25

### Added

- DDA emitter custom wire-codec hooks, always-on lineage and dynamic `Object?`
  codecs (#1844/#1478/#1486); `LiveVmServiceClient` sends the request JSON as
  `parameters[request]` (#1854).
- Self-host emitter golden tests pinning the app-runner disposers, staging
  sequence seed, WAL stale-staging guards and the required `contractId`
  (#1464/#1459/#1462/#1460/#1486).

### Changed

- Release-prep lock refresh for the dev.66 train: `zuraffa_core`
  ^8.0.0-dev.66, `zorphy`/`zorphy_annotation` ^3.11.4,
  `zuraffa_mutation_gate` 0.19.0, `zuraffa_mutation_test` 2.0.7, facade
  held at 8.0.0-dev.65 (#1862). `layerLine` moves to the hosted facade .65;
  `packageVersion` moves to .66.

## [8.0.0-dev.65] - 2026-12-24

### Added

- Self-host emitters for `ZfaFlutterXrayDriver` and `HydrateFacet` into `zuraffa_flutter` (#1709), so the generated Flutter facade testing library ships both alongside the v8 E2E/X-Ray drivers. Lockstep `8.0.0-dev.65` train release.

## [8.0.0-dev.64] - 2026-12-24

### Changed

- Align with the 8.0.0-dev.64 framework line: `zuraffa_core` ^8.0.0-dev.64,
  `zorphy`/`zorphy_annotation` ^3.11.3, `zuraffa_mutation_gate` 0.18.8 and
  `zuraffa_mutation_test` 2.0.6.

## [8.0.0-dev.63] - 2026-12-23

### Changed

- Align with the 8.0.0-dev.63 framework line: `zuraffa_core` ^8.0.0-dev.63,
  `zorphy`/`zorphy_annotation` ^3.11.2, `zuraffa_mutation_gate` 0.18.7 and
  `zuraffa_mutation_test` 2.0.5.

## [8.0.0-dev.62] - 2026-12-23

### Added

- Emit the `ZuraffaAppRunner` X-Ray registrar seam: an optional
  `xrayRegistrar` (`ZfaXrayUiRegistrar`) that attaches and detaches with the
  runner's lifecycle, giving the UI its tree/diff hook (#1411, PR #1420).

## [8.0.0-dev.61] - 2026-12-23

### Changed

- Align with the 8.0.0-dev.61 framework line: `zorphy`/`zorphy_annotation`
  ^3.11.1, `zuraffa_core` ^8.0.0-dev.61, `zuraffa_mutation_gate` 0.18.6 and
  `zuraffa_mutation_test` 2.0.4.

## [8.0.0-dev.60] - 2026-12-22

### Changed

- Align with the 8.0.0-dev.60 framework line: `zorphy`/`zorphy_annotation`
  ^3.11.0, `zuraffa_core` ^8.0.0-dev.60, `zuraffa_mutation_gate` 0.18.5 and
  `zuraffa_mutation_test` 2.0.3.

## [8.0.0-dev.59] - 2026-12-21

### Fixed

- Kernel emitters always import the pure `package:zuraffa/zuraffa.dart` aggregate, never the `zuraffa_flutter` facade, restoring pure-Dart kernel imports for generated apps (#1341, PR #1342).

## [8.0.0-dev.58] - 2026-12-21

### Added

- Support consumer-owned use-case output/test layouts, chained phase bodies, consumer body extensions, and existing-entity reuse in `zfa make` (#1249, PR #1296).

### Fixed

- Skip the X-Ray AOT probe under non-Dart executables such as `flutter_tester` (#1299, PR #1301).
- Resolve the self-host emitter lifecycle findings: mutable cache references, retryable container disposal, startup teardown, cancellation detachment, stream disposal, initial persistence snapshots, staging cleanup, and benign sync headers (#1295, PR #1303).
- Grade a federated module's platform lifecycle only when the module owns the platform contract, and keep the scanner within the zero-`StringBuffer` rule (#1267, PRs #1309/#1318).
- Restore Flutter navigation fallback guards, redirect-hop bounds, parked-generation invalidation, and redirected tab indices (#1306, PR #1310).
- Scope Flutter bridge refresh state to its generation so stale reads cannot block or clear replacement bindings (#1307, PR #1311).
- Align the bootstrap disposal contract assertion and restore the master regression gate (#1315/#1317, PRs #1316/#1318).

### Changed

- Raise the hosted kernel floor to `zuraffa_core` 8.0.0-dev.58 for the coherent framework train; regenerate every Zorphy part with zorphy 3.10.2 (union sealed-type/GraphQL codec + lens-cast fixes).

## [8.0.0-dev.56] - 2026-12-21

### Added

- Emit mountable `zuraffa_tui` screens with spec widgets and configurable output directories (#1252, PR #1287).

### Fixed

- Preserve legal HTTP leap-second `Retry-After` handling in the emitted sync transport (#1286, PR #1289).
- Accept fixed Zorphy foreign wire patch codecs in the Vendure consumer gate (#1291, PR #1292).
- Decompose five self-host modules below the 500-line ceiling and remove the duplicate mutation-scope row (#1290, PR #1294).
- Land the navigation review fixes and restore the master format gate (#1275, #1297; PRs #1288, #1298).
- Skip builder output only for the additive hygiene rules ZFA011/ZFA012/ZFA014 while retaining ZFA009/ZFA013 coverage (#1246, PR #1276).

### Changed

- Raise the local CI verify budget above the 45-minute engine cap (#1258, PR #1285).

## [8.0.0-dev.55] - 2026-12-20

### Fixed

- Emit durable persistence wrapper constructors with inferred super parameters and without obsolete imports, so real emitted facades pass `dart analyze --fatal-infos` (#1281).
- Align the analyzer-backed API closure test with core #421: `ZfaVirtualClock` is runtime surface from dev.53 and remains available from the testing barrel.
- Bound CLI pipe drains and sandbox checks, decode synchronous process output as malformed-tolerant UTF-8, and isolate concurrent check sandboxes (#1271, PR #1279); keep pipe capture within the zero-`StringBuffer` rule by joining decoded chunks.

### Changed

- Raise the hosted kernel floor to `zuraffa_core` 8.0.0-dev.55 for the coherent framework train.

## [8.0.0-dev.54] - 2026-12-20

### Changed

- Raise the hosted kernel floor to `zuraffa_core` 8.0.0-dev.54 and publish the completed codegen PR train, including strict Flutter emission, stable navigation stack/tab behavior, typed redirects, multi-line pubspec merging, and the release example-lock fix.
- Select generated kernel barrels by the referenced proof symbols and target core release, including the dev.53 virtual-clock runtime re-export.
- Quote non-caret dependency ranges in emitted pubspecs and refresh the Zorphy 3.10.1 emission golden so generated consumers resolve and analyze cleanly.

### Fixed

- **`ZfaSyncCoordinator` is hardened against map mutation and throwing
  callbacks** (zuraffa_codegen#1204, zuraffa#2518): the emitted coordinator
  holds its registrations in an unmodifiable map, `tick()` drains a snapshot of
  the entries (a registration removed by a listener can no longer mutate the
  map under a running drain), and a throwing `onConflict` callback is reported
  through `Zone.current.handleUncaughtError` instead of escaping into the
  tick. Re-emitting `zuraffa/lib/src/sync/zfa_sync_coordinator.dart` now
  matches the self-hosted facade.
- The fixes merged since 8.0.0-dev.53 (PRs #1199, #1203, #1204, #1215, #1218,
  #1220, #1224, #1228, #1235, #1250, #1257, #1265, #1278).

## [8.0.0-dev.53] - 2026-12-20

### Changed

- Raise the hosted floors to `zuraffa_core` 8.0.0-dev.53, `zorphy` /
  `zorphy_annotation` 3.10.1, `zuraffa_mutation_test` 2.0.1, and
  `zuraffa_mutation_gate` 0.18.1; replace upstream `mutation_test` throughout
  the package and emitted CI scaffolds.
- Regenerate the committed Zorphy outputs with the locked 3.10.1 builder,
  including the new wire-codec tables and nested `ZfaMoney` patch codec.
- Adopt the core #469 fast PR CI shape: shared `zuraffa_ci` 1.5.1 adapters,
  one package-scoped coverage run with exact-head evidence, and changed-only
  PR mutation with import selection, fail-fast tests, PR coverage and cache.
  Push, schedule and manual certification retain the full sharded scope.

## Unreleased

### Added

- **A use-case phase maps intent fields onto its callee's parameters**
  (zuraffa_codegen#947): a `phases[]` `arguments` entry may be a
  `{from: <expression>, to: <parameter>}` mapping beside a bare expression.
  A generated `*Repository` method orders the mapped arguments by its own
  contract and refuses an unknown, duplicated or missing parameter, so
  `{from: intent.id, to: id}` on `getById` emits
  `repository.getById(intent.id, ctx)`. Any other callee keeps the declared
  order, since its parameter list is not known to the generator.
- **`zfa audit`** (zuraffa_codegen#868): the canonical app gate. It runs the
  `zfa doctor` checks (proof chain, three-layer skew, v7 migration scan, CI
  health) and, with `--app <path>`, the consumer-application
  architecture/codegen hygiene pass (`ZFA015`–`ZFA018`, `ZFA020`). Exit codes
  are doctor's, so an agent parses one protocol.

### Changed

- **The emitted facade's concrete providers live under
  `lib/src/data/providers/`** (zuraffa_codegen#1179): the capability axis
  emitted its `*Provider` classes from `lib/src/capabilities/`, and the DI
  bootstrap and the HTTP-JSON sync transport declared private
  `IdempotencyOwnerService` / `ClockService` implementations inline. The proof's
  behavioral axis (`ZFA002`) grades a concrete provider by path, so every one
  was a finding on the generated `zuraffa` tree. The capability providers move
  to the `data/providers` segment, the bootstrap leases under one
  `processOwnerId` string, and the sync transport reuses
  `SystemClockProvider` (carried by the sync axis when the capability axis does
  not emit it). Re-emitting drops all 12 `ZFA002` findings; the remaining
  `ZFA013` (the `HiveCePersistenceDescriptor` switch arm) waits for a
  `zuraffa_core` release carrying arrrrny/zuraffa_core#427, since the sealed
  union still declares the leaf.
- **The app-side X-Ray emitter is decomposed** (zuraffa_codegen#868):
  `lib/src/app/xray_seam_factory.dart` (2,650 lines) is split into focused
  emitters (`xray_probe_emitter.dart`,
  `xray_extension_registrar_emitter.dart`, `xray_state_emitter.dart`,
  `xray_test_client_emitter.dart`, `xray_test_suite_emitter.dart`,
  `xray_test_fixtures.dart`, `xray_wire_helpers.dart`), each under the
  600-line module-size ceiling and each with its own paired suite. The
  emitted X-Ray seam, test client and E2E suite are byte-identical.
- **Generated controllers dispose their state signal** (zuraffa_codegen#868):
  the controller emitter's `dispose()` calls `_state.dispose()` instead of
  leaving an empty body, so a controller's `ZfaSignal` reverse-detaches its
  subscribers, clears its subscriber set and leaves its owner's bookkeeping.
  `ZfaSignal.dispose()` landed in `zuraffa_core` 8.0.0-dev.47
  (arrrrny/zuraffa_core#390), the floor this package declares. The controller
  compiles-clean gate proves the release at runtime with
  `ZfaSignalLeakDetector`, keeping the controller reachable while a
  throwaway subscriber is dropped.

### Fixed

- **The zuraffa_flutter emission is clean under flutter_lints 6 and the
  strict analyzer modes** (zuraffa_codegen#1223): `ControlledWidget.create` /
  `.value` now redirect to one private generative constructor, so
  `prefer_initializing_formals` is satisfied without widening their required
  parameters to nullable; `ZfaStoreQueryBuilder` (and its state) bound `T`
  with `ZorphyEntityBase<Object?>` under `strict-raw-types`; the sync-status,
  task-progress and app-runner bridges `unawaited(...)` the futures they drop
  in `initState` / `didUpdateWidget`; and `_NamedMatch` / `_ResolvedMatch` use
  initializing formals. The bridge compiles-clean gate now grades the emitted
  facade under flutter_lints 6, the three strict modes, and
  `unawaited_futures` / `discarded_futures` / `cancel_subscriptions` /
  `close_sinks`, so the 13 findings are pinned to zero.
- **The navigation router commits its state instead of mutating it while
  matching** (zuraffa_flutter#75): `_match` no longer assigns `_currentTab`,
  so a redirect that discards a tab match cannot leave the wrong tab
  selected; `_selectTabGuarded` expands a tab's path template with the
  current `pathParameters` before resolving it instead of putting a raw
  `:name` segment in the location (a missing parameter keeps the current
  valid location); `onDidRemovePage` removes the stack entry whose page key
  the navigator reported instead of the tail; and `ZfaRoutePattern`
  instances are precomputed once per destination/tab. The emitted
  `ZfaRouteInformationProvider` and `ZfaAppRouter` now dispose the
  resources they own. Typed multi-hop redirects, call-scoped contexts and
  stale-async generation guards from #1224 are preserved alongside the
  stable keyed stack entries.
- **A release tag names the commit that carries the released version**
  (zuraffa_codegen#1022): `scripts/release.sh` rewrote `pubspec.yaml` and
  `lib/src/version.dart` in the working tree and then tagged HEAD, so
  `v8.0.0-dev.49` pointed at a tree still saying `8.0.0-dev.48`. The script now
  commits the bump as the release commit before publishing, refuses to go on
  unless HEAD carries the release version, the tracked tree is clean and
  `v<version>` does not already name another commit, and tags that commit
  after the publish.
- **The release commit carries only release files, and it reaches its branch**
  (zuraffa_codegen#1023): `scripts/release.sh` commits exactly the release
  paths, so a pre-staged unrelated change is never folded into
  `chore(release): <v>` (the dirty-tree guard aborts on it instead, before the
  publish); that guard also refuses untracked, non-ignored files, which
  `dart pub publish` would ship but the tag would not record; and the release
  pushes its branch beside the tag, so the tagged commit is still reachable
  after the publish clone dies.
- **`zfa test --matrix` and the visual suite import the current testing
  harness** (zuraffa_codegen#980): `zuraffa_ui` retired its `testing.dart` in
  `8.0.0-dev.37`, and the surface the emitted suites call (`pumpUiScreen`,
  `byContractId`, `expectContractVisible`) now lives in `zuraffa_ui_testing`.
  Both emitters import
  `package:zuraffa_ui_testing/zuraffa_ui_testing.dart`, and the matrix suite
  disposes its semantics handle inside the test body, which `flutter_test`'s
  end-of-test verification requires. The matrix compiles-clean gate now also
  RUNS a two-cell matrix on a trivial `UiScreenDocument` + codec registry, so a
  suite that compiles but cannot render fails the gate.

## [8.0.0-dev.52] - 2026-12-20

### Added

- **`zfa tdd verify --branch` resolves non-mirror test layouts**
  (zuraffa_codegen#1160, #1168): a source is paired with its test wherever the
  repository lays the test out, instead of assuming `test/` mirrors
  `lib/src/`; the resolver is split into its own part.
- **X-Ray testing matchers and a reaction-intent codec** (#1166): the testing
  barrel exports the `ext.zuraffa.*` matchers, `ZfaReactionIntentCodec` is
  emitted for `@ZorphyIntent` families, and the app can opt into the
  background scheduler, which emits a headless worker.
- **Pooled streaming, a WAL + idempotency guard and store-freshness use-case
  templates** (#1167), with the mutation ratchet running from the shared gate.

### Changed

- **The proof check and the TDD evidence audit are gated in CI** (#1180),
  alongside a dogfooded project memory and v7→v8 migration classes named by
  role.
- **Boundary classification is kernel-aware** (#1183): `ZFA006`/`ZFA002`
  resolve against the kernel's layout instead of a path guess.

### Fixed

- **The SDL parser accepts a leading union pipe, numeric literals and
  truncated input** (#1189), with the token cursor moved beside the
  tokenizer.
- **X-Ray RPCs are bounded and session selection is atomic**, with tolerant
  stdio decoding (#1190).
- **Emitted code carries no `dynamic` and no bare catch** (#1188), and every
  emitted catch clause is typed (#1165).
- **GraphQL union fields decode through the `__typename` adapter** (#1154).
- **The navigation emitters are decomposed under the module ceiling**, fixing
  single pop, post-await disposal, the deep-link contract and tab-shell
  routing.
- **Hydrated adapters are disposed on failed startup**, the container on
  dispose, and `sync` is typed `Object?`.
- **Release hygiene**: stale allowlist entries and the unused bareCatch
  allowlist constructor are dropped.

## [8.0.0-dev.47] - 2026-12-17

### Changed
- **The zorphy floor moves to `^3.9.6` and the kernel floor to `^8.0.0-dev.47`.** zorphy 3.9.6 splits the descriptor surface into `ZorphyTypeDescriptor` (shared wire half) and the identity-free `ZorphyValueDescriptor` family seam (#1167); `zuraffa_core` 8.0.0-dev.47 carries the same floor.

## [8.0.0-dev.46] - 2026-12-17

### Changed
- **The kernel floor moves to `^8.0.0-dev.46`** in lockstep with `zuraffa_core` on the v8 line (arrrrny/zuraffa#2257).
- **The X-Ray seam emitter is decomposed, and `zfa audit` lands (#868).** The emitter no longer carries the seam inline, and the new audit command proves a generated tree against it.
- **The facade is gated against the consumer's own lint set (#871).** The self-host gate now analyzes the emitted facade with the lint set its consumers run.

### Fixed
- **GraphQL operation emission (#867, #870).** `__typename` is dropped from the emitted operation data classes and `$` is escaped in the emitted operation document constant, so the generated operation library parses cleanly; a golden asserts the parse.
- **MCP JSON-RPC batch refusals carry a pinned revision message (#875, #876)**, so a client sees a stable refusal contract instead of an incidental string.

## [8.0.0-dev.45] - 2026-12-17

### Changed
- **The zorphy floor moves to `^3.9.5` and the kernel floor to `^8.0.0-dev.45`.** zorphy 3.9.5 fixes the promoted-field `copyWith` carrier cast (#1160), so generated parts stay `--fatal-infos` clean; `zuraffa_core` 8.0.0-dev.45 carries the same zorphy floor. The committed `.zorphy.dart` parts are re-emitted with the 3.9.5 CLI.

## [8.0.0-dev.44] - 2026-12-16

### Added

- **The GraphQL generator slice** (zuraffa_codegen#742, #796). SDL parsing
  builds the schema model (`Money` → `ZfaMoney`, opaque scalars → `Object`),
  and the emitters write Dart enums with strict wire decoding, v8 Zorphy
  entity specs with parts and sigil references, unions and interfaces with a
  boundary decoder, typed custom-fields DTOs, decoders and fragments, typed
  `GraphqlOperation` libraries with APQ hashes, and `GraphqlPort` datasources
  with repository seams and fakes. The emitters compose into a Vendure slice
  pinned by goldens and compiled against the v8 runtime.

### Changed

- **Adopted the `zorphy` 3.9.3 line.** `zorphy` and `zorphy_annotation` are
  declared and locked at `^3.9.3`, so the emitted facade pubspec pins
  `zorphy_annotation: ^3.9.3` instead of `^3.9.1` (zuraffa_codegen#770).
- **Adopted the `zorphy` 3.9.4 line.** `zorphy` and `zorphy_annotation` are
  declared and locked at `^3.9.4`. 3.9.3 emitted a no-op `value as Object?`
  cast for `Object?` fields, which `dart analyze --fatal-infos` reports as
  `unnecessary_cast` and which turned the Vendure compiles-clean gate red on
  `master`; 3.9.4 skips the cast. The committed `.zorphy.dart` parts were
  regenerated with the locked builder.

### Fixed

- **An initializing formal no longer carries a type annotation.** The runtime
  axis emitted `int this.maxBytes = 4 * 1024 * 1024` for the flight-recorder
  archive, which the consumer lint set reports as `type_init_formals` — so the
  emitted facade was not analyze-clean. `_namedToThisWithDefault` drops the
  redundant type, and
  `test/self_host/runtime_provider_emitters_test.dart` fails on any emitted
  initializing formal that carries one.
- **Review findings on #792** (zuraffa_codegen#797): the federated workspace,
  app, platform and platform-interface emitters and the `ZFA019` audit were
  corrected, with their compile-clean and proof tests updated.
- **The capability-session contract test matches the emitter again.**
  `capabilitySessionMethods(persist: true)` routes a write through
  `_pendingWrites`, a captured `_generation` and `_enqueue`, but the test still
  asserted the older `unawaited(_persist(...))` shape, so `test/self_host` was
  red on master.

- **Review findings on #842** (zuraffa_codegen#842): the mechanism-backed
  persistence adapters now order every mutator of a principal key through the
  mutation chain (`compareAndSet`, `delete`, alongside `upsert` and `patch`),
  order `batch` and `load` through a bulk barrier, mirror `compareAndSet`
  durably before publishing it (no unconditional pre-image restore), reconcile
  a `patch` whose publication does not match the row it wrote instead of
  folding it into a success, and release the chain on `dispose` (a mutation
  after it answers a typed refusal instead of writing). The conformance test
  signals from the rows driver instead of racing a wall clock and covers the
  patch-vs-CAS and patch-vs-delete orderings.

## [8.0.0-dev.43] - 2026-12-15

### Changed

- **Moved onto the hosted `8.0.0-dev.40` line.** `zuraffa` and `zuraffa_core` are
  published at 8.0.0-dev.40, so the floors (`^8.0.0-dev.40`), the committed lock
  and the emitted `layerLine` all move with them — the three-layer line is
  realigned, and `facade_lock_line_test.dart` plus `layer_line_test.dart` read
  the same number again.
- **`zfa plugin` emits a federated plugin workspace** (zuraffa_codegen#751).
  `FederatedPluginSpec` describes a plugin family — the root package, its
  platform interface, and one adapter per platform — and the emitters write the
  whole workspace in one pass: root barrel, `*_platform_interface` seam,
  per-platform adapters, pubspecs with the family's path dependencies. A
  concrete `*Repository` / `*Service` implementation outside its layer is now
  `ZFA019`, and `FederatedPluginAudit` is what raises it.
- **The MCP server is no longer one monolith** (zuraffa_codegen#737). Tools,
  transports, output-path confinement, capability plumbing and the durable tool
  handlers live in their own modules, and `serve` moved to
  `mcp_transports.dart` — the recorder in `tool/record_mcp_session.dart`
  follows it.
- **The generated router is zero-`go_router`** (zuraffa_codegen#769). The route
  plugin emits a `Navigator 2.0` engine — `ZfaAppRouter`, `ZfaRouteInformationParser`,
  the navigation port, shell and support seams — instead of a `GoRouter`
  wrapper, and the platform plugin's method channel and lifecycle are typed
  rather than string-keyed.
- **Durable tasks register before recovery** (zuraffa_codegen#782). A restart
  recovers a task the registry knows about even when the failure happened
  before `start` completed, and every durable backend shares one SQLite
  connection instead of opening one per seam.

### Fixed

- **The emitted X-Ray seam analyzes clean under the consumer lint set.** Raw
  `ZorphyEntityBase`, redundant string escapes, `if (x != null)` map entries,
  a non-const `FormatException`, a `Result.ok(null)` without `const` and an
  untyped `main` each tripped a strict rule (`strict_raw_types`,
  `unnecessary_string_escapes`, `use_null_aware_elements`,
  `prefer_const_constructors`, `inference_failure_on_function_return_type`), and
  three `*_compiles_clean` gates were red for it. The fixes are in the emitted
  bytes: same operations, same files.
- **The presentation matrix suite splices only the harness half it uses**
  (issue #794). A plain app's matrix test carried `_MapPatch`, `_decodePatch`,
  `_contractIds`, `_nodes` and `_pumpWire` unreferenced, plus an unnecessary
  `flutter/rendering` import and a redundant `const` per cell, so
  `flutter analyze --fatal-infos` refused the file. The harness is now
  `visualTestHarnessCore` + `visualTestHarnessExtras`, and the matrix template
  takes the core.
- **`mutation-weights.txt` describes the scope again.** The decomposed files
  from #749 were registered in `mutation-scope.xml` with no weights row (they
  swept with mass 0), and the two test gates that compared the two files were
  red on master; the three rows are censused from a no-op `--measure-weights`
  pass.

## [8.0.0-dev.42] - 2026-12-14

### Changed

- **Adopted the `zorphy` 3.9.1 line.** The floors move to `zorphy: ^3.9.1` and
  `zorphy_annotation: ^3.9.1`. Nothing in the generator had to change: the
  analyzer already resolves the 3.9.1 surface clean. The bump is what keeps the
  declared floor honest — the generator emits code that names the 3.9.x
  archetype capabilities (`ZorphyIntentDigestible` off the `ZorphyIntentBase`
  marker), and 3.9.0 stopped re-exporting `@JsonKey`, which is why an emitted
  wire name is `@ZorphyField(wireName: ...)`.
- **The `zuraffa_core` floor stays at `^8.0.0-dev.38`, deliberately.** A caret on
  a prerelease admits every later `8.0.0-dev.N`, so it already resolves the
  published `8.0.0-dev.40`; advancing the declared floor would instead fork the
  three-layer line, which `test/release/facade_lock_line_test.dart` forbids —
  the locked `zuraffa` (Layer 3, published at `8.0.0-dev.38`) must share the
  line of the kernel this package resolves. Move it with the fleet, not alone.

## [8.0.0-dev.41] - 2026-12-13

### Added

- **The VPC emitter expresses a consumer's real domain** (#639 / #641): a
  `vpc` step now plans against the use-case paths, typed intents and
  per-intent slices the consumer actually declares, instead of the flat
  placeholder surface it emitted before. `dynamic_ui` and `presentation_test`
  join the sweep scope with it, and their measurements ride
  `mutation-weights.txt` (7 + 63 + 27 + 1 mutants).

## [8.0.0-dev.40] - 2026-12-13

### Added

- **`zfa make` emits the transport-neutral browser RPC seam** (#632): a step that
  declares a page capability now plans a `browser_rpc` plugin, so the RPC surface
  reaches the app as generated code instead of a hand-written client. The plugin
  ships with its own compiles-clean gate, and the capability is registered in the
  default plugin registry so `zfa make` addresses it by name.
- **`@ZorphyIntent` hierarchies emit their declared names and their boundary
  tests** (#633): `IntentTestEmitter` writes the intent gate tests beside the
  intents it generates, and `EntityPlugin` composes them, so a hierarchy's wire
  contract is asserted by the generator rather than by a hand-written follow-up.

### Fixed

- **The review findings on both features** (#635, #636): the seam's dispatch and
  the intent emitter's declared-name handling.
- **`mutation-weights.txt` describes the widened scope again**: the two files
  #632/#633 added to `mutation-scope.xml` now carry their measured mass —
  `browser_rpc_plugin.dart` 90 mutants, `intent_test_emitter.dart` 13 — so
  `mutation-scope-check`'s file-set guard passes and the six shards stay a
  balanced slice of 2117 measured mutants.

## [8.0.0-dev.39] - 2026-12-13

### Changed

- **The Wave 2 tree, AST and hygiene specs are Zorphy archetypes** (#624), and
  `$UiNode.children` / `$RouteSpec.tabs` keep the generated `$`-spec spelling
  (#626), so a recursive field is typed by its generated sibling instead of a
  hand-written twin.
- **Test files are exempt from the codegen mandate** (#627): the mandate grades
  the code that ships, not the tests that prove it.
- **Emits against `zuraffa_core` 8.0.0-dev.38 and resolves `zorphy` 3.8.4** —
  the pins track the published floor.

### Fixed

- **The app emitters' escaping is pinned by assertions** (#631): a route name or
  path carrying a backslash, a single quote or a newline, the `", "` between two
  route literals, and the blank line after every generated header are asserted,
  so the mutation sweep can no longer delete any of them unnoticed.
  `enabledPlugins` also loses a dead `else` branch — a `plugins.defaults` map
  cannot repeat a key, so its `remove` could never run.
- **`ci-self-heal` and `ci-queue-janitor` install the Dart SDK** (#629), so the
  self-healing janitors no longer fail on a runner that has none.

## [8.0.0-dev.38] - 2026-12-13

### Added

- **`zfa make` wires every catalogued plugin into its dispatch** (#611 / #615),
  so a plugin in the catalogue is addressable by name instead of only through
  the plugins that happened to be hand-listed.
- **`zfa self-host --all` emits both facades, strictly verifies them, and checks
  they are in lockstep with the pinned `zuraffa_core` version** (#612); the same
  change adds v7 → v8 diagnostics that name the symbol a stale tree must move.

### Changed

- **The mock provider consumes `MockScenarioPolicy`** (#613), so an emitted mock
  honours the kernel's once / cycles / repeats policy instead of re-inventing a
  counter (zuraffa_core #318). This changes emitted bytes for every mock
  provider, which is why it rides the same dev.38 line as the facade re-emit.
- **21 Wave 1 boundary contracts across 12 libraries are Zorphy archetypes now**
  (#614), with the generated parts checked in beside them.
- **Emits against `zuraffa_core` 8.0.0-dev.38** and resolves `zuraffa`
  8.0.0-dev.38, so `layerLine` tracks the dev.38 line. The kernel's
  `ZfaPluginContract` archetype conversion is breaking; its migration is in the
  `zuraffa_core` 8.0.0-dev.38 CHANGELOG.

## [8.0.0-dev.37] - 2026-12-13

### Added

- **The self-host surface is closed, and `proof.v2` gates on skew.** The
  `zuraffa` barrel exports exactly its documented API, the testing surface moved
  into its own barrel, and `zfa proof` reports a receipt whose metadata
  disagrees with the tree it describes as `ZFA_RECEIPT_SKEW` instead of letting
  the mismatch reach a consumer (#591).

### Changed

- **Emits against `zuraffa_core` 8.0.0-dev.37 and `zorphy` / `zorphy_annotation`
  3.8.1.** The core pin is relaxed to the dev line rather than a single build,
  so a consumer resolves the newest core that satisfies it; zorphy 3.8.1 keeps
  the archetype bases memberless, so emitted parts keep compiling against an
  older generated part (#1056).
- **The queue janitor is an adapter over `zuraffa_ci`** (#592).

### Emitted surface

- **`ZfaModule` lifecycle, a federated platform/port scaffold, and package-mode
  `.zfa.json` with a v7 migration path** (#601).
- **Hardened Flutter bridge lifecycles and `ZfaScope<T>`** (#600 / #554): the
  emitted `ControlledWidget` splits into `.create` (owns its controller) and
  `.value` (borrows a parent's), `ZuraffaAppRunner.builder` is optional when a
  router is supplied, and `ZfaSignalBuilder` allocates its leak detector only in
  debug.
- **Durable storage emits `sqlite3: ^3.x` and calls `close()`** on the storage it
  opens (#599).
- **The mutation manifest's comments are well-formed XML** (#596), and the
  module bootstrap driver pins its classifier boundaries (#595).
- **The facade consumer gate names the route surface** it compiles against
  (#598 / #603).

## [8.0.0-dev.36] - 2026-12-13

### Changed

- **Emits against `zuraffa_core` 8.0.0-dev.36 and `zorphy` / `zorphy_annotation`
  3.8.0.** The generator's own pins move with the line, and the emitted surface
  follows the two zorphy fixes: a `@ZorphyValue`'s `fromTrusted` snapshots its
  collection fields with `<Type>.unmodifiable(...)` (zorphy #1040), and a generic
  `T` carrying a `List` / `Set` / `Map` encodes instead of throwing (zorphy
  #1039).
- **The route axis is emitted against the kernel's navigation ports (#551).**
  `<View>Route` is built from `ZfaRoute`, `ZfaRouteParams`, `ZfaRouteGuard` and
  `ZfaRouteState`, with observers and DI wired through `GoRouterNavigationAdapter`
  — the self-host axis list no longer names a `route` axis of its own, and its
  `--axes` help text and the axis count are now derived from
  `SelfHostAxis.ordered`, so a help string can no longer advertise an axis the
  CLI refuses.
- **DI emits `AppCompositionFactory` and a two-phase `ZfaModule` bootstrap
  (#552).** `GetItContainerAdapter` is deleted. Where the resolved kernel already
  ships `ZfaModule` / `ZfaBootstrapBuilder` (dev.34+), the emitted bootstrap
  inherits that contract instead of declaring a second one — the collision that
  made every consumer importing both the generated library and `durable.dart`
  fail — and phase 2 (`configure`) now runs between descriptor registration and
  store construction. A module reaction registrar whose classifier channel this
  bootstrap cannot drive is refused with
  `bootstrap.module_classifier_unsupported` rather than silently dropped.
- **A non-`.dart` test-list artifact is evidence-less, not a parse crash
  (#577).** `runAudit` reports a typed `MED` finding for an existing non-Dart
  evidence path, and `dartTestAsserts` parses with `throwIfDiagnostics: false`.

### Fixed

- The stale `coreVersion` stamp in `di_bootstrap_self_host_test`'s compiles-clean
  gate resolved a fixed `8.0.0-dev.6` while compiling against dev.35; it now reads
  `resolvedCoreVersion()`, so the gate measures the line the generator pinned
  (the same defect #583 fixed elsewhere).

## [8.0.0-dev.35] - 2026-12-13

### Changed

- Emits against zuraffa_core 8.0.0-dev.35 and zorphy_annotation 3.7.0: the emitted
  testing layer and smoke test import the kernel's
  package:zuraffa_core/testing.dart barrel (the proof harnesses moved out of the
  production surface), and every emitted wire stub carries the 3.7.0
  toWire({int depth, int maxDepth}) / intentDigest() surface.
- The emitted-code gates resolve the repo's own lock instead of the newest
  annotation in the pub cache, so a published annotation can no longer slip into
  a fixture that pins an older line.

## [8.0.0-dev.33] - 2026-12-13

### Changed

- `layerLine` is `8.0.0-dev.33` with `zuraffa_core` and `zuraffa`.

## [8.0.0-dev.32] - 2026-12-13

### Changed

- `layerLine` is `8.0.0-dev.32` with `zuraffa_core` and `zuraffa`.

### Fixed

- **The DI bootstrap composes the kernel's `ZfaContainer` instead of
  re-declaring it (#536),** and an app-level `run` accepts the caller's
  `ZfaStore`, so a container never holds a second store (#526).
- **`zfa make` merges the composed pubspec instead of clobbering an existing
  manifest (#535),** reuses an existing entity in the capability closure
  (#540/#541), and emits the missing half of a partially-present entity (#543).
- **The entity step accepts a composite `principalKey` list (#537),** the entity
  gate's versioned fixture library is declared (#542), and the state plugin
  declares the zorphy part so the concrete state is reachable (#546).

## [8.0.0-dev.31] - 2026-12-13

### Changed

- `layerLine` is `8.0.0-dev.31` with `zuraffa_core` and `zuraffa`.

### Fixed

- **A corrupt sync patch answers a typed `Err` (#522/#524).** Both emitted
  transports wrap `_decodePatch`, so a payload the codec cannot decode becomes
  `AppFailure.boundaryViolation` (`sync.pull.patch` / `sync.graphql.patch`)
  instead of escaping the `Result` contract as a raw throw.
- **A generated test imports `flutter_test` inside a Flutter package
  (#518/#523).** `GenerationContext` owns the session pubspec facts
  (`pubspec`, `packageNameOf`, `isFlutterPackage`), so the entity and use-case
  test emitters stop hand-rolling their own Flutter detection and the paired
  tests of a Flutter package are no longer red on arrival.

## [8.0.0-dev.30] - 2026-12-13

### Changed

- `layerLine` moves to `8.0.0-dev.30` with `zuraffa_core` and `zuraffa`, which
  is the version the facade, the kernel and this generator's emitted constraints
  all name (`test/release/layer_line_test.dart`).

## [8.0.0-dev.28] - 2026-12-13

### Changed

- Emits against `zuraffa_core 8.0.0-dev.28` and `zuraffa 8.0.0-dev.28`, and the
  Layer 3 line it stamps on generated output moves with them.

### Fixed

- **`zfa make di:<Entity>` emits a module that compiles (#500, #520).** The
  module registers by descriptor (`ZfaTypeRegistry.register` declares no type
  parameter), imports the entity and repository libraries it names instead of
  an unused `package:zuraffa` alias, and emits `bind<Entity>Repository` only
  when that contract exists on disk or was planned earlier in the same make run
  — returning the abstract contract rather than constructing it from data
  sources no v8 emitter generates. `runMake` now publishes its cumulative
  planned paths so a same-run chain sees its sibling's output before commit.

### Tests

- **`zfa make di` has a compiles-clean gate.** The emitted module is written
  into a throwaway package with a real `pubspec.yaml` and analyzed, so the
  arity, import and phantom-binding regressions above cannot ship green again.

## [8.0.0-dev.27] - 2026-12-12

### Changed

- **A store-bound repository is keyed by the entity's principal key (#400).** The
  emitted repository reads its key from the descriptor instead of guessing a
  `String`, and a `--sync` step that declares no fields is a usage error naming
  the missing fields rather than a silent key type.
- **Entity tests import `flutter_test` in a Flutter package (#495),** and an
  entity's referenced field types are resolved and imported (#498): a spec that
  names `NavigationState` gets the import, and a type that cannot be resolved is
  a `ZfaMisuseError` naming it.
- **The Flutter bridges emit real Layer 3 contracts (#489).** The DI bootstrap
  owns its process identity and drives recovery from the clock (#493).
- **`zfa make package` is wired (#491)** — the package plugin is reachable from
  `make`, and its descriptor says so.
- **Ephemeral UseCase emission is re-enabled with its test scaffold (#486).**

### Fixed

- **The conformance negative control allows the kernel's one raw throw (#494).**
  `store_adapter_suite.dart` answers `patched!` on a post-patch re-read by design,
  so a broken backend raises a `TypeError`; the control now accepts that one
  named case and still rejects any other non-`TestFailure`.
- **The mutation backlog ratchet promoted a batch (#488)** and the weights table
  is re-measured for what the merged emitters added.

## [8.0.0-dev.26] - 2026-12-11

### Added

- **Durable fault modes, `RefreshCycleScenario`, runner-level lease steal and a
  durable differential (#463).** The testing axis can inject the failure a proof
  needs against the runner and the lease, not only against a storage double.

### Changed

- `zorphy` and `zorphy_annotation` move to `^3.6.0`. `zuraffa_core` and
  `zuraffa` stay on `^8.0.0-dev.25`: the published facade pins its kernel
  exactly, so the generator's own resolution follows the facade one step behind
  the kernel release that follows it.
- The curated Layer 3 barrel names `ZfaSyncPull` and `ZfaSyncTransport` (#465),
  and the full-emission golden is regenerated from the emitter.

### Fixed

- **`zfa make` enqueues creates, skips no-op patches and rolls back a failed
  enqueue (#461).** A create that only registered locally left the outbox empty,
  so a later sync never saw it.
- The compiles-clean gate fixtures implement the 3.5.0 descriptor and patch
  members (`decodeKey`, `indexes`, `changedPaths`), so the emitted tree those
  gates judge is the one the resolver sees.

## [8.0.0-dev.25] - 2026-12-11

### Added

- **Emitted `sdk` floor (#460).** Every emitted pubspec now declares `^3.13.0` from
  one constant, the version the emitted tree is proven stable under, so
  `dart format` over an emitted tree stops rewriting the emitter's own bytes.
- **`zfa tdd verify` (#427).** The deterministic TDD evidence auditor and the
  branch test-first audit.
- **Reaction registrations (#459).** An emitted app declares and wires its
  reaction handlers.
- **`<Entity>OutboxCodec` (#375).** Key-typed outbox wiring emitted beside the
  entity.
- **Certified store adapters (#429).** The emitted adapters run the kernel's
  `runStoreAdapterConformanceSuite`.
- **Nightly secondary sweeps (#431).** The catalog, DI-bootstrap and GraphQL
  manifests sweep on a schedule and file each survivor as an issue.

### Changed

- **`SqliteDurableStorage` on `package:sqlite3` (#419)**, **`FileWalRows.erase`
  reads the WAL tail (#423)**, and the file-backed key/value store is keyed and
  bounded (#420).
- **Emitted apps pin the hosted layer line (#430)**, never the generator's own
  version, so an emitted app resolves while the release branch is preparing.
- **No unused `go_router` dependency (#422)** in the emitted Flutter facade.
- The shared merge gate moves to `zuraffa_mutation_gate ^0.11.0`, which carries
  `--aggregate-shards` — a sweep's shards are graded as one report instead of
  one verdict per shard.
- `zuraffa_core` and `zuraffa` are pinned to `^8.0.0-dev.25`.

### Fixed

- The GraphQL error-mapping wildcard mutant (#454) and the filed GraphQL
  survivors (#457) are killed.

## [8.0.0-dev.23] - 2026-12-11

### Added

- **Durable fault-injection doubles in the testing axis (`#391`).** The testing
  axis now emits `FaultInjectingTaskStorage`,
  `FaultInjectingJournalStorage`, `FaultInjectingOutboxStorage` and
  `FaultInjectingIdempotencyStorage` behind one `ZfaStoreOp` seam, plus
  `LeaseStealer` and `RefreshCycleProof`, so a durable test injects the failure
  it needs (a lost lease, a rejected write, a replayed refresh) instead of
  hand-rolling a fake per entity. `RefreshCycleProof.expectFired` raises the
  kernel's `ZfaMisuseError` — the Layer 3 contract allows no emitted `StateError`
  or `UnsupportedError`, because misuse is a typed contract failure, not a raw
  runtime one.
- **A container-held store adapter and outbox registration (`#393`).** The
  emitted `ZfaContainer` gains `storeAdapter`, `registerStoreAdapter` and
  `registerSyncOutbox`, and the per-entity registration files a `repository` step
  emits now route through them: the store adapter and the sync outbox are
  container members, so an app resolves one adapter and one outbox instead of
  constructing them in its composition root.

### Changed

- **The `zfa` grammar runs on `package:args` `CommandRunner` (`#394`).** The
  hand-rolled `CliInvocation` dispatcher is replaced by one declarative
  `CliCommand` tree over `cli_completion`'s `CompletionCommandRunner`:
  `ArgParser`-owned flags, nested subcommands, built-in `--help` and shell
  completion, while `ExitProtocol`, the global `-C` / `--verbose` extraction and
  the single error funnel with its `--> fix:` lines are preserved. `strict_args`
  is gone: `ArgParser` rejects an undeclared flag per command, and bare `zfa`
  prints its help with exit 0.

## [8.0.0-dev.22] - 2026-12-11

### Added

- **The self-host `sync` axis (`#379`, `#385`).** `zfa self-host emit --axes
  capability,sync` now emits `ZfaSyncCoordinator`, `ZfaSyncReport` and the
  `ZfaSyncTransport` adapters, so a Layer 3 facade declares one coordinator over
  many outboxes and its policy table instead of hand-wiring a codec, an outbox
  and a worker per synced entity. This is the release that unblocks
  `zuraffa#2376`: before it, the published emitter answered
  `self-host: unknown axis sync`, exit 2.
- **v8 spike acceptance and consumer proof controls (`#376`, `#384`).**
- **Domain entities ship with their paired test (`#361`).** `zfa make` emits the
  entity test beside its entity library, and the entity gate fixture carries its
  declaring library so the pair resolves.
- **The self-host `testing` axis emits the durable fault-injection doubles
  (`#391`).** `zfa self-host emit --axes testing` now emits
  `FaultInjecting{Task,Journal,Outbox,Idempotency}Storage`, the `LeaseStealer`
  and the `RefreshCycleProof`, so a Layer 3 facade can prove its durable wiring
  under injected faults and a virtual clock instead of hand-writing the
  doubles.

### Fixed

- **The emitted smoke test proves durable kill/resume (`#383`, `#387`).** The
  generated smoke test drains a durable task, kills it mid-phase and resumes it
  under fault injection, so the emitted durable wiring is proven rather than
  merely parsed.
- **`DiBootstrapSpec` propagates through one `copyWith` (`#361`)** instead of
  dropping the fields it does not name.
- **Release ignores the sweep report.** `mutation-test-report/` is ignored in git
  and mirrored into `.pubignore` (`#382`, `#386`), so a swept directory can no
  longer be committed or shipped in the archive.

### Mutation

- The ratchet promoted and killed its measured batches (`#364`, `#378`) and the
  sync sweep's five assertion gaps are closed (`#388`).

### Parity

- Floor matches `zuraffa_core 8.0.0-dev.22` and `zorphy_annotation ^3.3.7`.

## Unreleased

### Changed

- **Dart SDK floor `^3.14.0`.** `cli_completion 0.7.0` requires Dart
  `^3.14.0`, so `environment.sdk` in the root and example pubspecs now declares
  the floor both lockfiles already resolve, instead of a `^3.13.0` that cannot
  resolve at all.


## [8.0.0-dev.21] - 2026-12-10

### Added

- **Declarative durable task generation (`#232`).** `zfa make` emits the task
  graph the spec declares — phases, their ordering, the commit phase and its
  compensating call — instead of leaving the producer to hand-write the runtime
  wiring.
- **`zfa app` composes an application from `.zfa.json` (`#234`).** The CLI reads
  the application spec and emits the composition root, so a v8 app is declared
  once and generated rather than assembled by hand.

### Fixed

- **Every emitted Dart file is `dart format` clean (`#365`).** Self-host emit
  produced files the formatter disagreed with, so a generated package could not
  pass its own format gate.

### Changed

- **On the fleet's dev.21 line.** `zuraffa_core: ^8.0.0-dev.21`, and the
  `zorphy` / `zorphy_annotation` floors at `^3.3.6`. 3.3.6 carries the
  intent-descriptor fix the emitted intent surface depends on: a generic intent
  leaf's descriptor fails closed and names the call to make, instead of emitting
  a `fromWire(raw)` call the compiler rejects because the static takes one
  decoder per type parameter.

## [8.0.0-dev.20] - 2026-12-10

### Changed

- **On the fleet's dev.20 line.** `zuraffa_core: ^8.0.0-dev.20` and both version
  sources at 8.0.0-dev.20, so the four published layers report one version and
  the lockstep parity gate closes. dev.19's content is carried unchanged below.

## [8.0.0-dev.19] - 2026-12-10

### Changed

- **One `DiBootstrapFactory`, and `run` returns a `Result` (`#233`).** The
  self-host copy is gone; `ZuraffaPackageEmitter` composes the single
  `factories/` implementation. `ZuraffaBootstrap.run(...)` answers
  `Result<ZuraffaBootstrap, AppFailure>`, and the `eagerSingletons` /
  `recoverOnStartup` booleans became `ZfaSingletonPolicy` / `ZfaRecoveryPolicy`
  values whose defaults derive from the spec.
- **Emitted bindings call the kernel's `zfaPrincipalKeyOf`.** `zorphy_annotation`
  3.3.4 publishes `ZorphyScalarKeyAccess` on `ZorphyEntityDescriptor`, the same
  on-type the kernel extends, so the kernel renamed its pair to
  `zfaPrincipalKeyField` / `zfaPrincipalKeyOf`. The emitted member is the
  composite-safe one; a composite identity previously had nothing to resolve to.
- zorphy floors move to `^3.3.5`, `zuraffa_core` to `^8.0.0-dev.19`.

### Fixed

- **A crashed write no longer bricks the JSONL journal.** `_replay` discarded a
  torn tail from memory but left it on disk, and `_append` only ever appends — so
  the next record landed after the tear, the torn line stopped being last, and
  every later open failed with `storage.corrupt_record`. The reopen now rewrites
  the file from the replayed state.
- **The resume sweep honours `DeferRecoveryPolicy`**, and a per-task `Timer`
  cancels the child context so a deadline stops the task instead of only
  bounding the wait.
- **`_isTerminalMethod` was declared once and emitted once.** It existed twice in
  the factory and twice in `_engineMethods`, so every emitted backend carried a
  duplicate `_isTerminal`.
- **No `StringBuffer` under `lib/`.** The store binding's doc comment is built by
  a list join, which is what AGENTS rule 2 requires.
- `mutation-weights.txt` gains `lib/src/make/type_library_resolver.dart 85`,
  measured with the gate's own `--measure-weights`.

## 8.0.0-dev.18

- **The facade's version constants are emitter output.** `lib/src/version.dart`
  was hand-written inside the generated `zuraffa` package — the one file under
  its `lib/` the emitter never produced, invisible until `verify --strict`
  ran. It exists because the Layer 3 publish gate extracts the `version`
  constant and refuses a release whose two sources disagree, which made it
  load-bearing and therefore the emitter's job. `zuraffa` now emits it (with
  `packageVersion` as the fleet-wide alias), exports it from the barrel, and
  pins it byte-for-byte in the full-emission golden as a fourth shared derived
  file.
- The doc comments in that file deliberately avoid reproducing the gate's
  matcher pattern: a doc line repeating it is read as the version (measured in
  the Layer 3 repo).

## [8.0.0-dev.17] - 2026-12-10

### Changed

- **`zuraffa_mutation_gate` 0.10.0.** `--command-timeout SECONDS`, with
  `MUTATION_COMMAND_TIMEOUT` as the fallback, bounds each mutant's test command
  in the manifest a run emits. The scope manifest keeps its own value by
  default, so nothing changes unless a caller asks; the gate adapter now
  forwards the flag.
- **`zuraffa_ci` 0.3.0** is the local runner: `--mutation` runs the whole
  mutation chain and grades it, `--parallel N` runs jobs concurrently with a
  `git worktree` per job, `--optimal` derives the parallelism from this machine,
  and `--timeout` bounds a step.

### Fixed

- **The queue janitor's schedule was invalid.** `cron: '13 3,15 * * * *'` has six
  fields and GitHub takes five, so the workflow never scheduled and every push
  created a run named after the file path that failed with no job. The one job
  whose purpose is to free starved concurrency slots had itself been starved.
  `test/release/workflow_cron_test.dart` now fails on any cron that is not five
  fields, naming the file, line and expression.

### Fixed

- **The `zuraffa` constraint still named `^8.0.0-dev.1`**, three releases behind
  the package this generator emits into. It now names `^8.0.0-dev.17`.

## 8.0.0-dev.16

### Dependencies

- **The shared mutation gate is a hosted dependency again.**
  `zuraffa_mutation_gate: ^0.9.0` resolves from pub.dev, and the temporary
  `pubspec_overrides.yaml` — a git pin at `4c01de0c` — is deleted, together with
  the `.gitignore` ignore/`!` negation pair and the `.pubignore` rule that
  existed only to keep that file out of the archive. CI now runs exactly the gate
  code every consumer resolves, instead of a commit only this repository knew.
- **`zuraffa_core: ^8.0.0-dev.16`**, the kernel release that carries the same
  cleanup, so the three framework repositories stand on one number.

### Changed

- `test/release/publish_archive_test.dart` asserts the override's **absence**
  rather than its exclusion. A rule that excludes nothing proves nothing, and
  leaving the old assertion would have kept a passing test next to a deleted
  file.

## 8.0.0-dev.14

- **The capability axis is load-bearing.** `Manifest.capabilities` now drives
  the capability providers `zfa self-host emit` writes, and the two vocabularies
  are one: `CapabilityFactory.capabilityProviders` is the only set a manifest may
  declare, and `ManifestReader.kCapabilities` is that same set. Before, the
  manifest listed **nine** capabilities of which **six had no emitter**
  (`secure_storage`, `biometrics`, `share`, `clipboard`, `app_update`, `device`,
  `mcp`) while three emittable ones (`clock`, `random_id`, `crypto_hash`) were
  emitted unconditionally and never declared — so the facade shipped providers
  nobody asked for and silently dropped capabilities somebody did. Declaring an
  unemittable name now fails closed with `ArgumentError` listing the emittable
  set instead of emitting nothing.
  `kCapabilities` is now `clock`, `crypto_hash`, `i18n`, `random_id`, `session`
  — the five that fit the facade's dependency floor (`zuraffa_core`, `crypto`,
  `uuid`, `zorphy_annotation`).
- **The persisted data sources write and hydrate for real** (#192, #193): the
  four `ZfaStore` data sources take a `PersistentStoreRows` seam and emit
  `lib/src/persistence/persistent_rows.dart`, so a facade's persistence path is
  exercised rather than stubbed. This is a **breaking change to the emitted
  facade** — `zuraffa` and `zuraffa_flutter` must be re-emitted against this
  release (their `8.0.0-dev.13` trees predate it).

## 8.0.0-dev.13

- **The Layer 3 pins are read from the kernel, never literals.** `zfa self-host
  emit` wrote its own version and floors from two constants
  (`defaultCoreVersion = '8.0.0-dev.6'`, `_zorphyAnnotationConstraint =
  '^3.0.2'`), so against the published `8.0.0-dev.12` kernel it emitted a
  facade pinning `zuraffa_core: ^8.0.0-dev.6` — six prereleases behind the
  surface it had just read — plus an annotation floor below the kernel's own
  `^3.3.1`. Because `pubspec.yaml` is emitter output, the drift could not be
  patched downstream. `ManifestReader` now reads `<coreRoot>/pubspec.yaml` for
  the package owning the barrel and takes `version` and
  `dependencies.zorphy_annotation` from it; explicit arguments still win and an
  unreadable pubspec falls back to the documented defaults.
  `Manifest.zorphyAnnotationConstraint` sits in `==`/`hashCode`/`toString`, so
  the determinism gate covers it.

## 8.0.0-dev.12

- **The route emitter has a compiles-clean gate, and the gate is now a rule.**
  `RoutePlugin` emitted `ZfaRoute(path: path, name: name, middleware: [...])`
  while `zuraffa_core`'s decorator took one positional argument and had no
  `name` field, so every generated `<View>Route` definition in the fleet was
  uncompilable — and nothing noticed, because a per-plugin suite asserts
  substrings and `parseString(...).errors.isEmpty`, which is syntax, never
  semantics. `test/plugins/route/route_compiles_clean_test.dart` now emits the
  three units one route produces into a real package, resolves
  `zuraffa_core: ^8.0.0-dev.12`, runs `dart analyze`, and probes the kernel
  annotation by name with the exact argument shape the emitter passes.
- **Compiles-clean is a hard rule (AGENTS.md rule 14), enforced.**
  `test/release/compiles_clean_inventory_test.dart` pins a floor of five gates
  (`form`, `i18n`, `route`, `skin`, `theme`), fails a gate that stops running
  `analyze` or stops writing a fixture `pubspec.yaml`, and fails a gate whose
  plugin no longer exists.

## 8.0.0-dev.11

- **The mutation gate actually runs again.** `mutation-scope.xml` told
  `mutation_test` to sweep with `dart test test/mutation test/core/builder
  test/plugins`, but `8.0.0-dev.10` deleted `test/mutation/` along with the
  runner it tested. The sweep aborted before its first mutant — `Running the
  test commands failed with unmodified code!` — so the gate was red by
  construction. `test/mutation/mutation_gate_test.dart` is back, this time
  covering what survived the deletion: `isGeneratedPart`, `pairedTestPath` and
  `findUnpairedSources` (15 tests, fixtures in a temp tree, sorted output).
- **The scope is declared, not assumed.** `mutation-scope-exempt.txt` records
  every hand-written source the sweep does not grade, with the *measured*
  mutant count as its reason, and `test/release/mutation_scope_inventory_test.dart`
  fails when a `lib/**/*.dart` file is in neither a manifest nor that registry,
  when an entry is a ghost or unreasoned, when one file is declared by two
  shards, when a manifest stops pinning `<mutations version="1.2">`, and when a
  generated part is listed at all. The census over all 169 hand-written sources
  puts the repo at 4,377 mutants; 1,192 were in scope, so this release promotes
  the 15 zero-mutant files and registers the remaining 3,185 as backlog (#184).
- **Census and shard-plan passthrough.** `scripts/mutation_gate.sh` forwards
  `--measure-weights`, `--weights` and `--emit-shard-plan`, matching
  `zuraffa_core`'s adapter, so a shard's assignment can be partitioned by
  measured mass instead of file count.
- `zuraffa_mutation_gate` `^0.4.1` -> `^0.5.0`.

## 8.0.0-dev.10

- **The mutation gate is the shared package, and this repo's own engine is
  gone.** `tool/mutation_gate.dart` was a 402-line gate with its own scope
  resolver, shard maths, report model and textual mutant runner — a third engine
  beside `mutation_test`. It is now pairing-only
  (`--check-tdd-pairing [--all]`); everything else comes from
  `zuraffa_mutation_gate` 0.4.x through `scripts/mutation_gate.sh`, the same
  adapter shape `zorphy` and `zuraffa_core` use. Deleted:
  `MutationConfig`/`parseMutationConfig`/`resolveScopeFiles`,
  `ShardSpec`/`parseShardSpec`/`shardScopeFiles`/`renderShardConfig`, the
  `mutation_gate_runner` + `mutation_gate_report` pair, and their tests (the
  coverage they provided is the package's own suite plus the pairing tests).
- **The engine is `mutation_test`.** CI's shard jobs now emit their manifest with
  the adapter, sweep with `dart run mutation_test`, and grade the xunit report
  with the shared gate; `--run <config>` does sweep-and-grade in one step, so the
  `mutation-test-run` job no longer needs a local driver.
- **Generated parts are excluded from scope by the gate itself**, not by a
  filter in this repo: `*.zorphy.dart`, `*.g.dart` and `*.zfa.dart` are builder
  output, pinned by the contract suite the same descriptors emit.
- `zuraffa_mutation_gate: ^0.4.1` is a dev dependency; `zorphy`/`zorphy_annotation`
  stay at `^3.3.0` and `zuraffa_core` at `^8.0.0-dev.10`.

## 8.0.0-dev.8

- **Hand-written value objects became Zorphy archetypes.** Fifteen pure-data
  classes are now `@ZorphyValue()` archetypes, each emitting its part, its
  lenses, `copyWith`, its wire codec, its mock seeder and a contract suite under
  `test/contracts/`: `ZfaDiagnostic`, `ProofDiagnostic`, `PairingFinding`,
  `ReceiptCheck`, `SkewResult`, `ShadowFinding`, `MutationSurvivor`, `Mutant`,
  `ShardSpec`, the five `ZfaCatalog` symbol types and `CheckOutcome`. This
  package previously declared **no** archetype at all, so it also gains the
  `zorphy` / `zorphy_annotation` builder target and the contract-suite builder.
- **Bespoke `toString` renderings moved to extensions.** A generated archetype
  owns `toString`, so the report-shaped renderings are now named members
  (`ZfaDiagnosticReport.reportLine`, `ProofDiagnosticForms.reportLine`,
  `MutantRendering.label`, `ShardSpecSelector.label`). The generated `toJson()`
  shadows an extension member of the same name, so the catalogue projections are
  `toCatalogJson(...)` and the byte-identical hand-written `ProofDiagnostic` map
  is deleted in favour of the generated codec.
- **Generated parts left mutation scope; contract suites took over.** One
  predicate (`isGeneratedPart()`) now decides both the pairing rule and the
  mutation scope, so a `*.zorphy.dart` part is neither paired nor mutated.
- **Dependencies raised** to `zorphy` / `zorphy_annotation` `^3.3.0` and
  `zuraffa_core` `^8.0.0-dev.10`.
- **Mutation gate convergence recorded, not faked.** AGENTS.md now states that
  the fleet's gate model is the published `zuraffa_mutation_gate`, and that this
  repo's `tool/mutation_gate.dart` is the one declared exception — its manifest
  is a `mutation_test` recipe (`<mutation-test><targets>`), not the
  `<mutations><files>` shape the package serves, so convergence needs `<targets>`
  expansion in the package first. The tool must not grow in the meantime.

## 8.0.0-dev.9

- **The mutation scope is a declared file list, not a directory walk.**
  `mutation-scope.xml`, `mutation-scope-catalog.xml` and
  `mutation-scope-di-bootstrap.xml` are now `mutation_test`'s own schema —
  `<mutations version="1.2"><files>…</files><commands><command
  group="test">…</command></commands></mutations>` — with every file spelled
  out. A `<target>` directory was a scope rule that hid its own contents: when
  the Zorphy work added `lib/src/mutation/mutation_gate.zorphy.dart`, that part
  became mutation scope without a line changing in any manifest, and only a
  runtime `isGeneratedPart` filter kept it out. A declared list makes scope
  membership a reviewable diff, matches `zorphy` and `zuraffa_core`, and is the
  shape the shared gate and `mutation_test` both read.
- **`<command group="test">` is read as the test command** (`<test-command>`
  still parses for a scratch scope), so the committed manifests are
  `mutation_test`-native rather than this tool's private recipe.
- **Fix: `lib/src/version.dart` was stale.** It still reported `8.0.0-dev.7`, so
  the published `8.0.0-dev.8` would have answered `zuraffa_codegen --version`
  with the previous release's number. `test/version_test.dart` caught it on the
  next run; the constant is part of the release checklist again.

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