---
feature: restore-emitted-release-gates
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 4
planned_at: 6e3fed2d
updated_at: 04926630
suite_baseline: red (three focused release gates)
---

# Test List: Restore emitted release gates

## Outer loop: acceptance behaviors

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| A1 | Emitted Flutter navigation tests are lint-clean; simple interpolations lose only unnecessary braces | AC-1 | example | GREEN | `test/self_host/flutter_navigation_test_delegate_test.dart`, `test/self_host/flutter_bridges_compiles_clean_test.dart` |
| A2 | Four oversized hand-written modules are decomposed without behavior drift | AC-2 | characterization | GREEN | `test/release/module_size_ceiling_test.dart` plus each paired behavior suite |
| A3 | Incomplete adapter disposal throws retryable typed storage failure and no raw exception | AC-3 | example | GREEN | `test/core/builder/factories/di_bootstrap_container_emitters_test.dart`, `test/release/emitted_layer3_contract_test.dart` |
| A4 | Full fixed tree passes format, analysis and the complete test suite | AC-4 | characterization | PENDING | `dart format`, `dart analyze --fatal-infos`, `dart test -j 2` |

## Inner loop: unit behaviors

### Navigation emission fragments

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| U1 | `name`, `path`, and builder emit `$index`, not `${index}` | AC-1 | example | GREEN | `test/self_host/flutter_navigation_test_delegate_test.dart` |
| U2 | Redirect arithmetic retains `${index + 1}` because braces are required | AC-1 | example | BASELINE | `test/self_host/flutter_navigation_test_delegate_test.dart` |

### Container disposal emission

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| U3 | Failed adapters are requeued in reverse order and `_disposed` remains false | AC-3 | characterization | BASELINE | `test/core/builder/factories/di_bootstrap_container_emitters_test.dart` |
| U4 | Failure branch resets `_disposing` before `throw AppFailure.storage(...)` | AC-3 | example | GREEN | `test/core/builder/factories/di_bootstrap_container_emitters_test.dart` |
| U5 | Overlapping disposal remains a no-op and successful cleanup order is unchanged | AC-3 | characterization | BASELINE | `test/core/builder/factories/di_bootstrap_container_emitters_test.dart` |

### Module decomposition

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| U6 | Use-case spec models/validation and plugin orchestration have separate paired homes | AC-2 | characterization | GREEN | `test/plugins/usecase/usecase_plugin_test.dart` and `test/plugins/usecase/usecase_spec_test.dart` |
| U7 | Federated workspace discovery/scanning and audit rules have separate paired homes | AC-2 | characterization | GREEN | `test/proof/federated_plugin_audit_test.dart` and `test/proof/federated_plugin_audit_workspace_test.dart` |
| U8 | Flutter bridge test emission fragments are split by bridge responsibility with paired tests | AC-2 | characterization | GREEN | `test/self_host/flutter_bridge_test_suites_test.dart` and existing Flutter bridge emitter suites |
| U9 | Navigation delegate test fragments are split by contract with paired tests | AC-2 | characterization | GREEN | `test/self_host/flutter_navigation_test_redirects_test.dart` and existing navigation emitter suites |
| U10 | Browser RPC client error taxonomy is a separate paired part with unchanged emission | AC-2 | characterization | GREEN | `test/plugins/browser_rpc/browser_rpc_error_emitters_test.dart` and existing browser_rpc suites |
| U11 | The emitted `runContractSuite` builder is a separate paired part with unchanged emission | AC-2 | characterization | GREEN | `test/plugins/browser_rpc/browser_rpc_contract_test_suite_emitters_test.dart` and existing browser_rpc suites |

## Out of scope

- Analyzer suppressions, module-size baseline additions, or budget increases.
- Hand-edited generated files or facade output.
- Unrelated generator refactoring or public API changes.

## Verification commands

- Focused gates: `dart test -j 2 test/release/module_size_ceiling_test.dart test/release/emitted_layer3_contract_test.dart`
- Emission behavior: `dart test -j 2 test/core/builder/factories/di_bootstrap_container_emitters_test.dart test/self_host/flutter_navigation_test_delegate_test.dart`
- Real emitted lint: `dart test -j 2 test/self_host/flutter_bridges_compiles_clean_test.dart`
- Pairing: `dart run tool/mutation_gate.dart --check-tdd-pairing --all`
- Full suite: `dart test -j 2`
- Evidence: `zfa tdd verify --branch --base origin/master`
