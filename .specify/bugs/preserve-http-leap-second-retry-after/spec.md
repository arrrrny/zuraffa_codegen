# Preserve HTTP leap-second Retry-After handling

## Behavior

The emitted `HttpJsonSyncTransport` must accept an RFC 7231 HTTP-date whose time is `23:59:60`, validate the represented calendar date, and preserve the exact wait through the leap second. A `:60` value outside `23:59`, an impossible calendar date, and an out-of-range time must still be rejected.

## Acceptance

- [ ] AC-1: Given a clock at `2016-12-31T23:59:59Z` and `Retry-After: Sat, 31 Dec 2016 23:59:60 GMT`, the emitted transport returns `Duration(seconds: 1)`.
- [ ] AC-2: Given `Retry-After: Wed, 21 Oct 2015 12:30:60 GMT`, the emitted transport returns `null`.
- [ ] AC-3: Existing impossible-date and out-of-range cases remain `null`.
- [ ] AC-4: The emitted-source contract pins the leap-second branch and the behavioral consumer test executes it.
