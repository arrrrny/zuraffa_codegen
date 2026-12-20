# Bug Fix: Preserve HTTP leap-second Retry-After handling

- **Slug**: preserve-http-leap-second-retry-after
- **Fixed**: 2026-12-20T23:20:00+03:00
- **Assessment**: ./assessment.md
- **Status**: applied
- **TDD artifacts**: ./tdd/test-list.md, ./tdd/cycle-log.md, ./tdd/verification.md

## Summary

Restored the legal RFC 7231 `23:59:60` rollover in the generator after the facade-only fix was lost during dev.55 re-emission. The emitted transport now validates the leap second as `:59` and adds one second back, while invalid dates and `:60` elsewhere remain rejected.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/self_host/sync_http_json_support_emitters.dart` | modified | Emit `isLeapSecond`, `checkedSecond`, field validation, and the conditional one-second rollover. |
| `test/self_host/sync_http_json_support_emitters_test.dart` | modified | Pin the emitted-source leap-second contract in the mirrored support suite. |
| `test/self_host/sync_factory_test.dart` | modified | Execute the accepted leap-second case through the real emitted consumer and add invalid `:60` coverage. |
| `.specify/bugs/preserve-http-leap-second-retry-after/**` | added | Issue, assessment, plan, tasks, and TDD evidence. |

## Tests Added or Updated

- `test/self_host/sync_factory_test.dart` → `a legal HTTP leap second preserves the exact Retry-After wait`: proves `Duration(seconds: 1)` through the emitted transport.
- `test/self_host/sync_factory_test.dart` → `an impossible HTTP-date is dropped, never rolled over`: adds `12:30:60` to the rejected boundaries.
- `test/self_host/sync_http_json_support_emitters_test.dart` → `the HTTP-JSON module preserves a legal leap second only at 23:59`: pins the generator contract.

## Local Verification

- Red consumer gate before the fix → expected `Duration(seconds: 1)`, actual `null`; 55 other consumer tests passed.
- Red source contract before the fix → missing `isLeapSecond` declaration.
- `dart test -j 2 test/self_host/sync_http_json_emitters_test.dart test/self_host/sync_http_json_support_emitters_test.dart test/self_host/sync_factory_test.dart` → 29 passed.
- `dart analyze lib/src/self_host/sync_http_json_support_emitters.dart test/self_host/sync_http_json_support_emitters_test.dart test/self_host/sync_factory_test.dart --fatal-infos` → no issues.
- `dart format` on the three touched Dart files → zero changes required.
- `zfa tdd verify .specify/bugs/preserve-http-leap-second-retry-after quick --no-tasks` → `PASS_WITH_GAPS`, no blocking findings; mutation unmeasured and history not yet committed at audit time.
- Commit: `b64ac18f8ad8a452741fb3fd002d9a6810d8ae08`.

## Deviations from Assessment

- The initial issue commentary incorrectly suggested dev.51 emitted the explicit leap-second branch. Source-history inspection showed that branch existed only in the facade PR; the issue record was corrected before the fix.
- Invalid `:60` and impossible-date cases were already covered and are recorded as characterization baselines rather than fabricated new red behaviors.

## Follow-ups

- Merge and publish this generator patch as `8.0.0-dev.56`.
- Re-emit `zuraffa` and `zuraffa_flutter`; do not hand-edit their generated files.
- Run the facade leap-second regression and strict self-host verification after re-emission.
