# Bug Assessment: Expose a storage-close failure seam on the emitted bootstrap

- **Slug**: bootstrap-close-storage-seam
- **Created**: 2026-12-21
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1325
- **Verdict**: valid
- **Severity**: medium

## Report (verbatim or summarized)

The emitted `ZuraffaBootstrap.dispose()` isolates every injected failure
(`module.stop()`, `closeSyncTransport`, `_container.dispose()`) but the final
durable-storage close is unguarded:

```dart
taskRunner.dispose();
await _closeStorage();
```

`ZuraffaBootstrap` is a `final class` with a private constructor, and `run(...)`
exposes no override, so a consumer test can neither construct a bootstrap whose
`dispose()` throws nor force the storage close to fail. Both storage `close()`
implementations are idempotent, their lock handles are private, and
`ZfaPersistenceDescriptor` is sealed in `zuraffa_core`, so no public-API
sequence can make `_closeStorage()` throw.

## Symptom

A consumer (`arrrrny/zuraffa_flutter#90`) cannot assert that unmounting
`ZuraffaAppRunner` / `ZfaAppLifecycleBridge` completes and reports through
`FlutterError.reportError` when the bootstrap's `dispose()` throws.

## Reproduction

1. Emit the bootstrap: `const DiBootstrapFactory().emitBootstrap(spec)`.
2. Inspect `run`'s parameter list and `dispose()`: there is no seam that makes
   the close fail, and no testing factory exists in the emitted testing barrel.

## Suspected Code Paths

- `lib/src/core/builder/factories/di_bootstrap_core_emitters.dart:264` — the
  `_closeStorage` field, the private constructor's positional parameter, and
  the run/constructor wiring.
- `lib/src/core/builder/factories/di_bootstrap_lifecycle_emitters.dart:85` —
  `_runParameters`, the public `run` signature a consumer can reach.
- `lib/src/core/builder/factories/di_bootstrap_runtime_emitters.dart:59` — the
  emitted `dispose()` that awaits `_closeStorage()` unguarded.
- `lib/src/core/builder/factories/di_bootstrap_run_emitters.dart:364` — the
  `ZuraffaBootstrap._(...)` call site.

## Root Cause Hypothesis

High confidence: the emitted bootstrap has no injectable seam at the
durable-storage close, so the one failure path a consumer cannot provoke is the
one they must test. The generator owns the shape; the consumer cannot reach it
from outside the final class.

## Proposed Remediation

**Preferred**: add a public named parameter `closeStorageOverride` to the
emitted `ZuraffaBootstrap.run`, store it in a private final field, and await it
in `dispose()` immediately after the real `_closeStorage()` and before
`_disposed = true`. The real close (and its single-owner lock release) always
runs first; the override only injects the failure, and because `_disposed` is
not set the bootstrap stays retryable exactly as a real close failure leaves it.
The parameter is public rather than `@visibleForTesting` because the emitted
package does not declare a `meta` dependency.

**Alternatives**:
- A testing factory in the emitted testing barrel: rejected, it touches the
  testing-barrel emitter for the same behavior and hides the seam behind more
  generated surface.

**Files likely to change**:
- `lib/src/core/builder/factories/di_bootstrap_core_emitters.dart`
- `lib/src/core/builder/factories/di_bootstrap_lifecycle_emitters.dart`
- `lib/src/core/builder/factories/di_bootstrap_run_emitters.dart`
- `lib/src/core/builder/factories/di_bootstrap_runtime_emitters.dart`
- `test/core/builder/factories/di_bootstrap_runtime_emitters_test.dart`
- `test/core/builder/factories/di_bootstrap_self_host_test.dart`

**Tests to add or update**:
- Unit: the emitted source carries the parameter, the field, and the order
  real close → override → `_disposed = true`.
- Self-host end-to-end: boot with an override that throws, assert `dispose()`
  surfaces it, and assert the same directory boots again (lock released).

## Risks & Considerations

- The seam must not replace the real close, or the lock leaks.
- The default path (no override) must stay byte-identical in behavior.

## Open Questions

- None.
