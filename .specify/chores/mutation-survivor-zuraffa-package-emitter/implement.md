# Chore Implementation: pin the survivors in `lib/src/self_host/zuraffa_package_emitter.dart`

- **Slug**: mutation-survivor-zuraffa-package-emitter
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/self_host/zuraffa_package_emitter.dart` | modified | Source-shape fix: the barrel is emitted after the smoke test, so its module filter receives a non-`lib/` `.dart` path and the `&&`→`||` mutant is no longer equivalent. The filter still drops it, the module list is sorted, and the paired test stays green. |

## Verification

- the shard sweep of `mutation-scope-di-bootstrap.xml` over the file, judged by the paired test, reports 0 undetected mutants (quality A)
- `test/self_host/zuraffa_package_emitter_test.dart` green

## Deviations from Assessment

None.
