# Chore Implementation: pin the survivors in `lib/src/self_host/persistence_adapter_write_emitters.dart`

- **Slug**: mutation-survivor-persistence-adapter-write-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/persistence_adapter_write_emitters_test.dart` | modified | Pin both serialized-chain tail guards (`identical(_mutations[identity], tail)` and `identical(_barrier, tail)`) in the paired test. The survivors were the inverted-`identical` mutants: the chain clears its own tail only, and no test asserted the guard text. |

## Verification

- `#1030` and `#1031`: each mutant applied to the source makes `test/self_host/persistence_adapter_write_emitters_test.dart` fail (killed), verified one by one

## Deviations from Assessment

None.
