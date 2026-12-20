# Cycle Log: Preserve HTTP leap-second Retry-After handling

Append only. Newest last. Every entry's `red` block is the evidence that the test existed and failed before the implementation.

## Baseline

- suite: `dart test -j 2 test/self_host/sync_http_json_emitters_test.dart test/self_host/sync_http_json_support_emitters_test.dart test/self_host/sync_factory_test.dart` -> 28 passed, 0 failed
- commit: `163f50dfc96251310a9768c7041fe861a188d311`
- recorded: cycle 0, before any behavior change

## Cycle 1: A1 legal leap second preserves the exact Retry-After wait

- test: `test/self_host/sync_factory_test.dart` `_roundtripTest` → `HttpJsonSyncTransport a legal HTTP leap second preserves the exact Retry-After wait` (new)
- red: `dart test -j 1 test/self_host/sync_factory_test.dart --plain-name 'the emitted modules analyze clean and round-trip a real drain (compiles-clean, #379)'`
  -> `Expected: Duration:<0:00:01.000000> Actual: <null>`; 55 other emitted-consumer tests passed, one failed
- green: `lib/src/self_host/sync_http_json_support_emitters.dart` emits `isLeapSecond`, `checkedSecond`, and the one-second rollover. Focused suite -> 29 passed, 0 failed
- refactor: none needed; the change is confined to the existing date parser
- commit: pending

## Cycle 2: A4 emitted-source contract pins the leap-second branch

- test: `test/self_host/sync_http_json_support_emitters_test.dart::the HTTP-JSON module preserves a legal leap second only at 23:59` (new; initially placed in the neighboring suite and moved to the mirrored pair before commit)
- red: `dart test -j 1 test/self_host/sync_http_json_emitters_test.dart --plain-name 'the HTTP-JSON module preserves a legal leap second only at 23:59'` (executed at the initial location before the move)
  -> `Expected: contains 'final isLeapSecond = second == 60 && hour == 23 && minute == 59;' Actual: emitted source without that declaration`
- green: same emitter change as cycle 1. Focused suite -> 29 passed, 0 failed
- refactor: none needed
- commit: pending

## Cycle 3: A2 rejects a leap second outside 23:59

- test: `test/self_host/sync_factory_test.dart` `_roundtripTest` → `an impossible HTTP-date is dropped, never rolled over`, extended with `Wed, 21 Oct 2015 12:30:60 GMT`
- red: `dart test -j 1 test/self_host/sync_factory_test.dart --plain-name 'the emitted modules analyze clean and round-trip a real drain (compiles-clean, #379)'` before the generator change; the accepted `23:59:60` case failed with `Actual: <null>`, proving the consumer gate was sensitive. The invalid-`:60` assertion itself passed before and after the fix and is a boundary characterization, not a new red behavior.
- green: focused suite -> 29 passed, 0 failed, including invalid `:60`
- refactor: none needed
- commit: pending

## Cycle 4: A3 existing invalid HTTP-dates remain rejected

- test: `test/self_host/sync_factory_test.dart` `_roundtripTest` → `an impossible HTTP-date is dropped, never rolled over` (pre-existing)
- red: not applicable; this is a characterization baseline for behavior that must not change
- green: focused suite -> 29 passed, 0 failed before and after the generator change
- refactor: none needed
- commit: pending

## Cycle 5: U1 emitted parser validates and rolls over only the legal leap second

- test: `test/self_host/sync_http_json_support_emitters_test.dart` and `test/self_host/sync_factory_test.dart`
- red: cycles 1 and 2 record the failing source and consumer contracts before the emitter change; U2 is a pre-existing invalid-input baseline and has no new red behavior
- green: `lib/src/self_host/sync_http_json_support_emitters.dart` uses `checkedSecond` for validation and adds one second only when `second == 60 && hour == 23 && minute == 59`; focused suite -> 29 passed, 0 failed
- refactor: none needed
- commit: pending

## Cycle 6: U2 invalid `:60` remains outside the leap-second exception

- test: `test/self_host/sync_factory_test.dart` `_roundtripTest` → `an impossible HTTP-date is dropped, never rolled over`, including `Wed, 21 Oct 2015 12:30:60 GMT`
- red: not applicable; the invalid-input rejection is a characterization baseline, while cycles 1 and 2 prove the new exception is test-first
- green: focused suite -> 29 passed, 0 failed; the guard remains `second == 60 && hour == 23 && minute == 59`
- refactor: none needed
- commit: pending
