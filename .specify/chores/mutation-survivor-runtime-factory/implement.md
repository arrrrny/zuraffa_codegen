# Chore Implementation: pin the survivors in `lib/src/self_host/runtime_factory.dart`

- **Slug**: mutation-survivor-runtime-factory
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/runtime_factory_test.dart` | modified | Pin the emitted connectivity guard (`if (!next.isOnline || completer.isCompleted) return;`) and the feature-flag provider's temp write (`jsonEncode(<Object?>[for (final flag in flags) flag.toWire()])`). The survivors were the three boolean rewrites of that guard and the removed write call. |

## Verification

- the shard sweep of `mutation-scope-di-bootstrap.xml` over the file, judged by the paired test, reports none of the four filed mutants

## Deviations from Assessment

None.
