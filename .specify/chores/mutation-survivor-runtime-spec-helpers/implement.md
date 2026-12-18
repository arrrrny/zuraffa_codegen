# Chore Implementation: pin the survivors in `lib/src/self_host/runtime_spec_helpers.dart`

- **Slug**: mutation-survivor-runtime-spec-helpers
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/runtime_spec_helpers_test.dart` | modified | Assert that the shared `_class` helper forwards its modifier (`final class FileFlightRecorderArchive`); the survivor made the helper drop a non-null modifier. |

## Verification

- `#1045`: the shard sweep of `mutation-scope-di-bootstrap.xml` over the file no longer reports this mutant; the paired test kills it

## Deviations from Assessment

None.
