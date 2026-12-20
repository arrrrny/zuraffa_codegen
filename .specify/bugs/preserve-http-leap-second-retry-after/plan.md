# Plan: Preserve HTTP leap-second Retry-After handling

## Component

`lib/src/self_host/sync_http_json_support_emitters.dart` owns the emitted `_parseHttpDate` behavior. `SyncFactory.httpJsonLibrary()` composes that method into the real `HttpJsonSyncTransport` consumed by `test/self_host/sync_factory_test.dart`.

## Contract

- Input: an RFC 7231 IMF-fixdate string and the transport's injected clock.
- Output: the exact non-negative wait, or `null` for an invalid date.
- Boundary: seconds `59`, legal leap second `60` at `23:59`, and invalid `60` elsewhere.
- Invariant: impossible dates and out-of-range values never normalize into a different valid date.

## Verification

- Source contract: `test/self_host/sync_http_json_support_emitters_test.dart`.
- Emitted consumer: the `_roundtripTest` package executed by `test/self_host/sync_factory_test.dart`.
- Regression suite: `dart test -j 2 test/self_host/sync_http_json_emitters_test.dart test/self_host/sync_http_json_support_emitters_test.dart test/self_host/sync_factory_test.dart`.
