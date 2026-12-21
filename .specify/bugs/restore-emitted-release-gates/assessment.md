# Bug Assessment: restore emitted release gates

- **Slug**: restore-emitted-release-gates
- **Created**: 2026-12-20T23:57:39Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1324
- **Verdict**: valid; reproduced on clean master `6e3fed2d91cfe335b74e75e022c20e1ae66b68c5`
- **Severity**: release blocker

## Report

Clean-master `dart test -j 2` produced three failing gates: emitted Flutter lint analysis, the hand-written module-size ceiling, and the emitted Layer 3 raw-throw contract. The full log is `/tmp/zuraffa-codegen-master-6e3fed2-full.log` on the release worker.

## Symptom

The generator emits navigation tests with unnecessary braced simple interpolations, four hand-written sources exceed 500 lines, and emitted container disposal throws raw `StateError` instead of a contract-approved typed failure.

## Reproduction

1. Clone `arrrrny/zuraffa_codegen` at `6e3fed2d91cfe335b74e75e022c20e1ae66b68c5`.
2. Resolve dependencies and run `dart test -j 2`.
3. Inspect failures in `test/self_host/flutter_bridges_compiles_clean_test.dart`, `test/release/module_size_ceiling_test.dart`, and `test/release/emitted_layer3_contract_test.dart`.

## Suspected Code Paths

- `lib/src/self_host/flutter_navigation_test_delegate_lifecycle.dart` and the other `flutter_navigation_test_*.dart` emission fragments for simple braced interpolations.
- `lib/src/plugins/usecase/usecase_plugin.dart`, `lib/src/proof/federated_plugin_audit.dart`, `lib/src/self_host/flutter_bridge_test_emitters.dart`, and `lib/src/self_host/flutter_navigation_test_delegate.dart` for decomposition.
- `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart`, especially `_disposeContainerMethod`, for the raw aggregate throw.

## Root Cause Hypothesis

Recent emitter features added output and behavior without updating all repository-wide contracts: simple property accesses were emitted with unnecessary braces, new source modules crossed the size ceiling, and retryable disposal used `StateError` as an aggregate even though the emitted Layer 3 contract permits only typed failures or `ZfaMisuseError`.

## Proposed Remediation

Add failing regression assertions first. Emit simple interpolations without braces where the expression is a simple identifier/property access, split the four oversized modules along their existing responsibility boundaries with paired tests, and replace the raw disposal exception with the contract-compliant typed failure while preserving reverse-order draining, failed-adapter requeueing, retryability, and overlap protection. Regenerate affected goldens through the emitter and run the focused gates followed by the complete suite.

## Risks & Considerations

- Do not edit generated `*.zorphy.dart` or emitted facade files by hand.
- Do not raise `moduleSizeBacklogBudget` or add baseline entries to hide the size violations.
- Do not weaken the raw-throw or lint gates.
- Preserve the intentional disposal behavior introduced by #1303; only its failure shape should change if the kernel provides a suitable typed seam.
- The pool already tracks this issue; confirm task ownership before implementing to avoid duplicate work.

## Open Questions

- Which existing kernel typed failure best represents an aggregate disposal drain failure without changing the public disposal signature?
- Can each oversized module be split without changing its public API or golden output beyond the intended lint fixes?
