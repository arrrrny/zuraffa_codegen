# Chore Implementation: pin the survivors in `lib/src/self_host/persistence_wal_corruption_emitters.dart`

- **Slug**: mutation-survivor-persistence-wal-corruption-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/persistence_wal_corruption_emitters_test.dart` | modified | Assert the emitted torn-tail doc line (`a crash mid-append leaves a half-written record there`) in the paired test. Both survivors mutated words inside that emitted comment (`mid+append`, `half+written`), which the module test never pinned. |

## Verification

- `#1025` and `#1026`: each mutant applied to the source makes `test/self_host/persistence_wal_corruption_emitters_test.dart` fail (killed), verified one by one

## Deviations from Assessment

None.
