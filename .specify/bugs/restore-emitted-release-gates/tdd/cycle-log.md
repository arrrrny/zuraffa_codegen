# Cycle Log: Restore emitted release gates

Append only. Newest last.

## Baseline

- commit: `6e3fed2d91cfe335b74e75e022c20e1ae66b68c5`.
- focused command: `dart test -j 2 test/release/module_size_ceiling_test.dart test/release/emitted_layer3_contract_test.dart`.
- result: RED; four modules exceed 500 lines and emitted `lib/src/di/zfa_container.dart` throws `StateError`.
- evidence: `/tmp/zuraffa-codegen-1324-focused-red.log`.
- full-suite evidence: `/tmp/zuraffa-codegen-master-6e3fed2-full.log` also records three emitted `unnecessary_brace_in_string_interps` infos in `test/self_host/flutter_bridges_compiles_clean_test.dart`.
- recorded before implementation changes.

## Engine deviation

The installed `zfa 8.0.0-dev.56` exposes only `zfa tdd verify`; `tdd plan` and `tdd run` are unavailable. The repository's established manual red-green format is used, with `zfa tdd verify --branch --base origin/master` as the final deterministic audit. Structural decomposition cycles use existing characterization suites and carry an explicit `test-after waiver:` only for behavior-preserving moves; new emission behavior has new red assertions first.

## Cycle 1: A1/U1 simple interpolation lint

- test: assert the hop-ceiling fragment emits `r$index` and `/r$index` in name/path/builder, while retaining `${index + 1}` in the redirect expression.
- red: Baseline records `test/self_host/flutter_bridges_compiles_clean_test.dart` failing with three `unnecessary_brace_in_string_interps` infos; the emitter source spelled the fragments `r\${index}`.
- green: the three fragments emit `$index`; `${index + 1}` retained. Focused set `29/29`, then golden set `37/37`.
- evidence: `/tmp/zuraffa-codegen-1324-red.log` (RED), `/tmp/zuraffa-codegen-1324-green.log` (GREEN).
- refactor: none needed beyond the emitter fix; real emitted Flutter analysis passes.
- commit: `453d223c`.

## Cycle 2: A3/U4 typed disposal failure

- test: assert the failure branch contains `throw AppFailure.storage(`, not `throw StateError(`, and resets `_disposing` before throwing.
- red: Baseline records `test/release/emitted_layer3_contract_test.dart` failing on `lib/src/di/zfa_container.dart: throw StateError`; the factory test previously asserted the raw `StateError`.
- green: `di_bootstrap_container_emitters.dart` throws `AppFailure.storage(message: ...)`; tests catch `StorageFailure` and assert `isRetryable`; emitted Layer-3 contract gate passes; real self-host emission analyzes and runs the durable composition root.
- evidence: `/tmp/zuraffa-codegen-1324-red.log`, `/tmp/zuraffa-codegen-1324-green.log`.
- refactor: retryability, requeue order, overlap guard and successful cleanup unchanged.
- commit: `453d223c`.

## Cycle 3: A2 module decomposition (four modules)

- test: `test/release/module_size_ceiling_test.dart` plus all existing paired behavior suites for the four modules.
- red: Baseline records 648 (`usecase_plugin`), 589 (`federated_plugin_audit`), 667 (navigation delegate) and 510 (bridge emitters) lines against the 500-line ceiling; baseline is empty and the budget is 0.
- green:
  - navigation redirect contracts → `flutter_navigation_test_redirects.dart` (159 lines); golden byte-identical to `453d223c`; evidence `/tmp/zuraffa-codegen-1324-navigation-split.log`; commit `fa289b85`.
  - bridge mount-test suites → `flutter_bridge_test_suites.dart` (465 lines, part of `flutter_bridges.dart`); every emitted bridge golden green; evidence `/tmp/zuraffa-codegen-1324-bridge-split.log`; commit `3e47f1f2`.
  - use-case spec model → `usecase_spec.dart`; plugin re-exports it so every existing importer resolves; paired `usecase_spec_test.dart` (25 assertions) plus full `test/plugins/usecase` green; commit `5b259f98`.
  - federated workspace discovery → `federated_plugin_audit_workspace.dart` (part of `federated_plugin_audit.dart`); paired `federated_plugin_audit_workspace_test.dart` (5 discovery assertions) plus full `test/proof/federated_plugin_audit_test.dart` green; commit `5b259f98`.
  - module ceiling: all tests pass, zero offenders; pairing gate `every source has a paired test`; mutation-scope inventory passes with both new sources declared.
- refactor: behavior-preserving extraction; one paired test per new hand-written source; no baseline or budget edit; `mutation-scope.xml` gains both new sources in the same commit.
- test-after waiver: the two structural splits (navigation redirects, bridge suites) are byte-level behavior-preserving moves verified by the unchanged goldens; the two new spec/workspace suites were written against already-shipped behavior (characterization), recorded here.

## Cycle 4: A4 complete verification

- test: format, fatal-infos analysis, pairing, focused real-emission gates, full `dart test -j 2`, and deterministic branch audit.
- red: not applicable; final characterization and verification gate.
- green: first full run on the pre-rebase tree completed `+4489 ~3 -1` — the single failure was `mutation_weights_inventory_test` flagging the two new scoped files with no measured mass, the census gate doing its job. Rebased onto merged master `a79ecc7e` (#1321/#1323/#1327), gates re-run green, weights re-measured.
- pending: final full suite on the rebased tree (`/tmp/zuraffa-codegen-1324-full-fixed2.log`).
- green: **`+4611 ~3 -0`, EXIT=0** on the rebased tree with all six decompositions; deterministic audit `zfa tdd verify --branch --base origin/master` recorded in `tdd/verification.md` — 0/16 test-first by construction (same-commit pairing, behavior-preserving moves), dispositioned by the test-after waiver in the PR body.

## Cycle 5: A2 extension — browser_rpc emitters from merged master

- test: `test/release/module_size_ceiling_test.dart` flagged two NEW over-ceiling modules merged by #1321 (`browser_rpc_client_emitters.dart` 528, `browser_rpc_contract_test_emitters.dart` 601); no issue or pool row owned them, so the fix branch extends to keep master green.
- red: ceiling test red on the rebased tree for exactly those two files.
- green: error taxonomy → `browser_rpc_error_emitters.dart` (158 lines, sibling extension on `_BrowserRpcEmitter`); the `runContractSuite` builder plus its consumed locals → `browser_rpc_contract_test_suite_emitters.dart` (297 lines); both part directives registered. Existing 22 browser_rpc tests pass unchanged (byte-identical emission); paired tests written against the real emitted text (`browser_rpc_error_emitters_test.dart`, `browser_rpc_contract_test_suite_emitters_test.dart`), 28/28 green.
- refactor: behavior-preserving extraction; the suite builder needed its consumed method-locals (`arguments`, `requiredArguments`, `missingArgumentTest`, `embeddedLiteral`, `bridgeLiteral`, `reducedProvidedTest`, `supportedOverrideTest` and the `reducedTarget` discovery) moved with it because nothing else consumes them.
- test-after waiver: characterization extraction verified by the unchanged golden/compiles-clean suite; the two new paired suites pin already-shipped emission.
- commit: `04926630`, weights `ef176fe9` (4563 mutants / 198 files).
