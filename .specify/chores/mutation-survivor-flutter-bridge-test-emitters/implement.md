# Chore Implementation: pin the survivors in `lib/src/self_host/flutter_bridge_test_emitters.dart`

- **Slug**: mutation-survivor-flutter-bridge-test-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/self_host/flutter_bridge_test_emitters.dart` | modified | Golden-pin every bridge test library (20 new fixtures, one per bridge) and merge the adjacent closing-paren lines the whitespace mutants fed on. The goldens kill every content mutant; the merged closers remove the equivalent whitespace shapes. |

## Verification

- the shard sweep of `mutation-scope-di-bootstrap.xml` over the file, judged by the paired test, reports 0 undetected mutants (quality A)
- every golden regenerated from the emitter and compared byte-for-byte by the paired test

## Deviations from Assessment

None.
