# Chore Implementation: pin the survivors in `lib/src/self_host/sync_in_memory_emitters.dart`

- **Slug**: mutation-survivor-sync-in-memory-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/sync_in_memory_emitters_test.dart` | modified | Pin the in-memory remote's stale-cursor diagnostic (`the in-memory remote no longer holds $cursor`); the survivor mutated `in-memory` to `in+memory`. |

## Verification

- `#1052`: the mutant applied to the source makes `test/self_host/sync_in_memory_emitters_test.dart` fail (killed)

## Deviations from Assessment

None.
