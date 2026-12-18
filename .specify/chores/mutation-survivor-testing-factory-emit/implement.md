# Chore Implementation: pin the survivors in `lib/src/self_host/testing_factory_emit.dart`

- **Slug**: mutation-survivor-testing-factory-emit
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/self_host/testing_factory_emit.dart` | modified | Source-shape fix: `_configureMembers` is only reached for non-barrel artifacts, so its `case TestingArtifact.barrel: break;` arm was dead code and the deleted-`break` mutant was equivalent. The switch became an if/else chain with no barrel arm. |

## Verification

- the strong shard sweep (paired test + `testing_factory_test.dart`) over the file reports 0 undetected mutants (quality A)

## Deviations from Assessment

None.
