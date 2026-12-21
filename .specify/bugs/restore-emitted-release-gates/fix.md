# Bug Fix: Restore emitted release gates

- **Slug**: restore-emitted-release-gates
- **Fixed**: 2026-12-21
- **Assessment**: ./assessment.md
- **Status**: applied
- **TDD artifacts**: ./tdd/test-list.md, ./tdd/cycle-log.md, ./tdd/verification.md

## Summary

Restores the three release gates that merged red on `8.0.0-dev.57` (arrrrny/zuraffa_codegen#1324): emitted navigation tests carry unnecessary string-interpolation braces, four hand-written modules exceed the 500-line ceiling, and the emitted `ZfaContainer.dispose` failure branch throws a raw `StateError` instead of a retryable typed storage failure.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/self_host/flutter_navigation_test_delegate.dart` | modified | three `${index}` fragments emit `$index`; `${index + 1}` retained (braces required) |
| `lib/src/self_host/flutter_navigation_test_redirects.dart` | added | redirect contracts moved verbatim (159 lines); part of the navigation delegate library |
| `lib/src/self_host/flutter_navigation_test_core.dart` | modified | restores the redirect composition through the new part |
| `lib/src/self_host/flutter_bridge_test_suites.dart` | added | mount-test suites moved verbatim (465 lines); `part of 'flutter_bridges.dart'` |
| `lib/src/self_host/flutter_bridge_test_emitters.dart` | modified | `_bridgeSmokeTest` moved out; 205 lines |
| `lib/src/plugins/usecase/usecase_spec.dart` | added | `UseCaseTestRunner` + `UseCaseSpec` moved verbatim as a standalone library |
| `lib/src/plugins/usecase/usecase_plugin.dart` | modified | imports and re-exports `usecase_spec.dart`; 648 → 322 lines, every existing importer keeps resolving |
| `lib/src/proof/federated_plugin_audit_workspace.dart` | added | `_Workspace` discovery moved verbatim as `part of 'federated_plugin_audit.dart'` |
| `lib/src/proof/federated_plugin_audit.dart` | modified | 589 → 461 lines with the part directive |
| `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart` | modified | incomplete-disposal branch throws `AppFailure.storage(message: ...)` and resets `_disposing` first |
| `test/self_host/flutter_navigation_test_redirects_test.dart` | added test | pairs the redirect part; pins emitted `$index` fragments |
| `test/self_host/flutter_bridge_test_suites_test.dart` | added test | pairs the suite part; pins generation-scoped replacement ownership markers |
| `test/plugins/usecase/usecase_spec_test.dart` | added test | pins name/path resolution and the full `problems` grammar of the moved spec |
| `test/proof/federated_plugin_audit_workspace_test.dart` | added test | pins workspace discovery mechanics through the public audit |
| `test/core/builder/factories/di_bootstrap_container_emitters_test.dart` | modified | catches `StorageFailure`, asserts `isRetryable` and the `_disposing` reset |
| `test/release/emitted_layer3_contract_test.dart` | modified | asserts `throw AppFailure.storage(` in the emitted container |
| `test/self_host/**` goldens | regenerated | navigation and inline-container goldens updated through the emitter, never hand-edited |
| `lib/src/plugins/browser_rpc/browser_rpc_client_emitters.dart` | modified | 528 → 373 lines; error taxonomy moved out (merged master #1321 offender) |
| `lib/src/plugins/browser_rpc/browser_rpc_error_emitters.dart` | added | the emitted error taxonomy as a sibling extension (158 lines) |
| `lib/src/plugins/browser_rpc/browser_rpc_contract_test_emitters.dart` | modified | 601 → 314 lines; `runContractSuite` builder and its consumed locals moved out |
| `lib/src/plugins/browser_rpc/browser_rpc_contract_test_suite_emitters.dart` | added | the emitted transport contract suite (297 lines) |
| `test/plugins/browser_rpc/browser_rpc_error_emitters_test.dart` | added test | pins the wire dispatch switch and per-subclass wire codes |
| `test/plugins/browser_rpc/browser_rpc_contract_test_suite_emitters_test.dart` | added test | pins the transport-grouped suite emission and its guards |
| `mutation-scope.xml` | modified | declares all six new hand-written sources |
| `mutation-weights.txt` | re-measured | census pass: 4563 mutants / 198 files |

## Tests Added or Updated

- `usecase_spec_test.dart` — name convergence for both spellings, default/declared output paths, test-root normalization, durable identity/phase gaps, ephemeral chain typing, `phaseRuntime` rejection, template exclusivity, `bodyExtension` guard pair, path safety
- `federated_plugin_audit_workspace_test.dart` — declared `workspace:` members outside `packages/`, root-as-member inclusion (member-scoped audits see root overrides), layout fallback without `workspace:`, non-workspace silence
- `flutter_navigation_test_redirects_test.dart` / `flutter_bridge_test_suites_test.dart` — paired homes for the extracted fragments, per rule 11
- `di_bootstrap_container_emitters_test.dart` / `emitted_layer3_contract_test.dart` — typed retryable storage failure replaces the raw `StateError`

## Local Verification

- `dart test -j 2 test/release/module_size_ceiling_test.dart` → pass, zero offenders (baseline empty, budget 0 unchanged)
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all` → every source has a paired test
- `dart test -j 2 test/release/mutation_scope_inventory_test.dart` → pass with both new sources declared
- `dart test -j 2 test/plugins/usecase test/proof/... test/release/...` → 112 pass
- `dart analyze lib test --fatal-infos` → no issues; `dart format --set-exit-if-changed` → clean
- Real emitted Flutter analysis and real self-host emission (durable composition root run) → pass

## Deviations from Assessment

- The navigation split landed as a `part of` file with a restored composition in the core, matching the bridge split pattern the assessment proposed for the emitters.
- A durable `bodyExtension` spec trips both extension-point guards (`durable` and `phases`); the new spec test pins the pair explicitly instead of assuming an else-chain.
- The scope extended to two browser_rpc emitters (#1321's merge left them over the ceiling with no owner); decomposed on this branch so the release gate sees one green master, not two PRs.
- The suite-builder extraction carried its consumed method-locals along, since nothing outside the moved block reads them.

## Follow-ups

- Complete verification: full `dart test -j 2` and `zfa tdd verify --branch --base origin/master` (cycle 4).
- After merge, publish `8.0.0-dev.57` from the fixed master; the earlier red merge (`ab5f51f7`) is unpublished.
- Remove or restore the `.specify/feature.json` pin after the TDD run.
