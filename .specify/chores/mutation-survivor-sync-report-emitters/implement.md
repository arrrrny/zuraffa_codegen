# Chore Implementation: pin the survivors in `lib/src/self_host/sync_report_emitters.dart`

- **Slug**: mutation-survivor-sync-report-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/sync_report_emitters_test.dart` | modified | Pin the emitted `ZfaSyncEntityReport.toString` detail (`failure == null ? '' : ', failure: '`); the survivor inverted the null check. |

## Verification

- `#1043`: the mutant applied to the source makes `test/self_host/sync_report_emitters_test.dart` fail (killed)

## Deviations from Assessment

None.
