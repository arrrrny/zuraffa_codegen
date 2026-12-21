# Bug Fix: Align the bootstrap factory test with retryable disposal

- **Slug**: stale-bootstrap-dispose-contract
- **Fixed**: 2026-12-21T02:12:41+03:00
- **Assessment**: ./assessment.md
- **Status**: applied
- **TDD artifacts**: ./tdd/test-list.md, ./tdd/cycle-log.md, ./tdd/verification.md

## Summary

Updated only the stale scoped-locator factory assertion to pin the intentional #1303 container-disposal contract. The test now selects `ZfaContainer.dispose` through the AST and proves guard entry, reverse-order draining, failed-adapter requeue, aggregate failure, retryability, and successful cleanup order. No production or generated source changed.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/core/builder/factories/di_bootstrap_factory_test.dart` | modified | Replaced the obsolete eager-`_disposed` regex and incorrect never-throws comment with scoped contract assertions. |
| `.specify/bugs/stale-bootstrap-dispose-contract/**` | added | Issue, assessment, spec, tasks, and TDD evidence for #1315. |

## Tests Added or Updated

- `test/core/builder/factories/di_bootstrap_factory_test.dart` → `the container is a scoped locator: typed services, profile child scopes and an owning dispose (#739)` — proves the complete current container-disposal contract without matching the bootstrap's separate dispose method.

## Local Verification

- Pre-fix reproduction on master `b7acae8f` → exit 1 in 4 seconds; old regex rejected the intentional `_disposing` guard (`/tmp/zuraffa-codegen-1315-red.log`).
- Focused corrected test → `00:00 +1: All tests passed!`.
- `dart test -j 2 test/core/builder/factories/di_bootstrap_factory_test.dart test/core/builder/factories/di_bootstrap_container_emitters_test.dart test/core/builder/factories/di_bootstrap_runtime_emitters_test.dart` → `00:02 +30: All tests passed!` (`/tmp/zuraffa-codegen-1315-related.log`).
- `dart test -j 2 test/plugins/compiles_clean_test.dart test/plugins/controller/controller_compiles_clean_test.dart` → `00:15 +16: All tests passed!`; the earlier `did not complete` markers were caused by the 300-second wrapper.
- `dart format --output=none --set-exit-if-changed test/core/builder/factories/di_bootstrap_factory_test.dart` → 0 changed.
- `dart analyze --fatal-infos test/core/builder/factories/di_bootstrap_factory_test.dart` → `No issues found!`.
- `zfa tdd verify .specify/bugs/stale-bootstrap-dispose-contract quick --no-tasks` → `PASS_WITH_GAPS`, no findings; A1–A4 PROVEN, A5/A6 NOT_APPLICABLE, all 6 criteria covered.

## Deviations from Assessment

- The installed `zfa 8.0.0-dev.56` exposes only `tdd verify`; `tdd plan` and `tdd run` are unavailable (both exit 2). The red→green cycle and deterministic verification were completed manually in the repository's established evidence format, matching the prior `update-vendure-patch-codec-gate` cycle. The stale skill delegation is recorded as a follow-up.
- A5/A6 are characterization behaviors, so the auditor classifies them NOT_APPLICABLE rather than requiring new red phases.
- The initial audit rejected multi-path/non-file test traces and missing cycle/task entries. Those evidence records were corrected without changing the passing assertions.

## Follow-ups

- Correct the stale TDD skill wrappers through the skills source-of-truth flow.
- Let the pool review and merge the PR; rerun the complete master suite after merge without the short external wrapper.
