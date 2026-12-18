# Chore Implementation: pin the survivors in `lib/src/self_host/runtime_provider_emitters.dart`

- **Slug**: mutation-survivor-runtime-provider-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/runtime_provider_emitters_test.dart` | modified | Pin the emitted flight-recorder archive/export, version-gate temp write and market `_apply` fragments. The survivors were missing assertions on emitted source the paired test never pinned. |

## Verification

- the shard sweep of `mutation-scope-di-bootstrap.xml` over the file, judged by the paired test, reports none of the filed mutants

## Deviations from Assessment

None.
