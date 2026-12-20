# Bug Assessment: Preserve HTTP leap-second Retry-After handling

- **Slug**: preserve-http-leap-second-retry-after
- **Created**: 2026-12-20T22:55:00+03:00
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1286
- **Verdict**: valid, reproduced in the dev.55 emitted facade
- **Severity**: high — a valid rate-limit response loses its retry delay

## Report

`zuraffa` PR #2525 fixed `_parseHttpDate` in generated facade output so `23:59:60` is parsed as `:59`, validated, then advanced by one second. That manual generated-file fix never reached the generator. Re-emitting with codegen dev.55 restored the generator's strict field comparison and rejects the legal leap second because `DateTime.utc` normalizes it to the next day.

## Symptom

A `429` response carrying `Retry-After: Sat, 31 Dec 2016 23:59:60 GMT` produces `RateLimitFailure.retryAfter == null` instead of the exact remaining delay.

## Reproduction

1. Resolve the dev.55 `zuraffa` candidate and run `dart run tools/run_fast_suite.dart test/sync/http_json_sync_transport_test.dart --plain-name 'retry-after a leap second is accepted at 23:59:60'`.
2. Observe expected `Duration(seconds: 1)`, actual `null`.
3. Inspect `lib/src/self_host/sync_http_json_support_emitters.dart`: it constructs `DateTime.utc(..., second)` and requires `date.second == second` without the explicit leap-second branch.

## Suspected Code Paths

- `lib/src/self_host/sync_http_json_support_emitters.dart` — `_parseHttpDate` emitter.
- `test/self_host/sync_http_json_emitters_test.dart` — emitted-source contract.
- `test/self_host/sync_factory_test.dart` — emitted consumer behavior through `_roundtripTest`.

## Root Cause

The leap-second behavior was fixed only in `zuraffa` generated output (PR #2525, commit `5466b23`), not in `zuraffa_codegen`. Strict invalid-date validation added by codegen `257c8cc9` then rejected `:60` during the next emission.

## Proposed Remediation

Emit `isLeapSecond = second == 60 && hour == 23 && minute == 59`, construct with `checkedSecond = isLeapSecond ? 59 : second`, validate every field against `checkedSecond`, and return `date.add(const Duration(seconds: 1))` only for the leap-second case. Add source and emitted-consumer regression coverage for the accepted case and `:60` outside `23:59`.

## Risks & Considerations

- Do not hand-edit generated facade output; regenerate after the generator patch publishes.
- Preserve the existing impossible-date and out-of-range rejection.
- The published dev.55 artifact is immutable; ship this as a new patch prerelease.

## Open Questions

- None. The expected behavior and source history are pinned by `zuraffa` PR #2525 and its review-fix record.
