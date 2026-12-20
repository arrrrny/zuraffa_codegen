# Bug Issue: fix(self-host): preserve HTTP leap-second Retry-After handling

- **Slug**: preserve-http-leap-second-retry-after
- **Fetched**: 2026-12-20T22:55:00+03:00
- **Issue**: 1286
- **URL**: https://github.com/arrrrny/zuraffa_codegen/issues/1286
- **State**: open
- **Severity**: unknown
- **Author**: arrrrny
- **Labels**: 

## Body

## Summary

The dev.55 facade re-emit changed `HttpJsonSyncTransport._parseHttpDate` so a legal HTTP leap second (`Sat, 31 Dec 2016 23:59:60 GMT`) is rejected instead of producing the exact one-second `Retry-After` delay.

## Evidence

- `dart run tools/run_fast_suite.dart test/sync/http_json_sync_transport_test.dart` on the dev.55 emitted facade fails `retry-after a leap second is accepted at 23:59:60`: expected `Duration(seconds: 1)`, actual `null`.
- The previous emitted implementation validated `:60` only at `23:59`, parsed with `:59`, compared every date field, then added the second back.
- Current emitted code constructs `DateTime.utc(..., second)` directly and requires `date.second == second`; Dart normalizes `23:59:60` to the next day, so the field check returns `null`.
- The generator history was checked: `257c8cc9` and review-fix `a1856257` in codegen PR #1205 harden invalid-date handling, but their displayed emitter diffs do not explain removing the explicit leap-second branch. The behavior is present in the published dev.55 output.

## Expected

Restore the explicit RFC 7231 leap-second handling in the generator: accept `:60` only at `23:59`, validate the normalized base date field by field, and add one second back. Keep impossible dates and `:60` outside `23:59` rejected. Re-emit the facade and keep the existing facade regression test green.

## Acceptance

- [ ] The generator emits the leap-second rollover handling.
- [ ] `Sat, 31 Dec 2016 23:59:60 GMT` with a clock at `2016-12-31T23:59:59Z` yields `Duration(seconds: 1)`.
- [ ] Invalid dates, out-of-range times, and leap seconds outside `23:59` still yield `null`.
- [ ] Generator and emitted-facade regression tests pass.


## Comments

**arrrrny** (2026-12-20T19:54:49Z):
Additional source-history evidence:

- `v8.0.0-dev.51:lib/src/self_host/sync_http_json_support_emitters.dart` returned `DateTime.utc(...)` directly, without field validation or a leap-second branch. The explicit `isLeapSecond` implementation existed in the facade test/setup, not in that generator tag.
- Codegen `257c8cc9` added field-by-field validation to reject rollover dates. It did not add leap-second support; the new strict `date.second == second` comparison rejects `:60` after `DateTime.utc` normalizes it.
- Therefore the facade test expecting a one-second leap-second delay did not match the dev.51 generator contract. The release expectation should match the actual emitted behavior unless leap-second support is explicitly requested and implemented.

The release is not being used to silently rewrite this behavior: this issue remains the place to decide and implement RFC 7231 `:60` support in the generator, with tests in both generator and emitted facade.

