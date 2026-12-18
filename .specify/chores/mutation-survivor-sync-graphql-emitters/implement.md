# Chore Implementation: pin the survivors in `lib/src/self_host/sync_graphql_emitters.dart`

- **Slug**: mutation-survivor-sync-graphql-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/sync_graphql_emitters_test.dart` | modified | Assert the emitted GraphQL pull diagnostic (`syncPull answered a non-list entries`) in the paired test; the survivor mutated the hyphen to `+` inside that message. |

## Verification

- `#1042`: the mutant applied to the source makes `test/self_host/sync_graphql_emitters_test.dart` fail (killed)

## Deviations from Assessment

None.
