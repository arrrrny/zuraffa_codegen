# Chore Implementation: pin the survivors in `lib/src/self_host/zuraffa_flutter_package_emitter.dart`

- **Slug**: mutation-survivor-zuraffa-flutter-package-emitter
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/zuraffa_flutter_package_emitter_test.dart` | modified | Assert the emitted bridge-test path `test/bridges/clean_view_test.dart`; both survivors rewrote a `/` in that path to `*`. |

## Verification

- `#1053` and `#1054`: each mutant applied to the source makes `test/self_host/zuraffa_flutter_package_emitter_test.dart` fail (killed), verified one by one

## Deviations from Assessment

None.
