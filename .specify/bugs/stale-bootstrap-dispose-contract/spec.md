# Align the bootstrap factory test with retryable disposal

## Behavior

The broad `DiBootstrapFactory` scoped-locator test must inspect `ZfaContainer.dispose`, not the bootstrap's separate dispose method. It must pin the intentional #1303 contract: an already disposed or currently draining container returns without repeating work; a new drain enters the in-flight guard and walks every accepted adapter in reverse registration order; failed adapters are requeued and their errors are aggregated and thrown while the container remains retryable; a completely successful drain marks the container disposed, clears the in-flight guard, and clears its owned adapter, outbox, and service registries. Existing typed resolution and parent fallback assertions remain intact.

## Acceptance

- [ ] AC-1: The test isolates the `ZfaContainer` class and its `dispose` method before making disposal assertions, so identically named bootstrap methods cannot satisfy them.
- [ ] AC-2: The test proves the disposed/in-flight guard precedes `_disposing = true`, and the adapter drain uses `_storeAdapterDisposals.reversed` after that guard.
- [ ] AC-3: The test proves failures are collected, failed adapters are restored with `failed.reversed`, `_disposing` is reset before the aggregate `StateError`, and `_disposed = true` does not occur on that failure path.
- [ ] AC-4: The test proves successful completion sets `_disposed = true`, resets `_disposing`, and clears `_storeAdapters`, `_syncOutboxes`, and `_services` in that order.
- [ ] AC-5: The focused scoped-locator test and the complete `di_bootstrap_factory_test.dart`, `di_bootstrap_container_emitters_test.dart`, and `di_bootstrap_runtime_emitters_test.dart` files pass without production changes.
- [ ] AC-6: Format, fatal-infos analysis, and the bug's TDD evidence audit pass.

## Reproduction

On unmodified master `b7acae8f`, run:

```sh
dart test -j 1 test/core/builder/factories/di_bootstrap_factory_test.dart --plain-name 'the container is a scoped locator: typed services, profile child scopes and an owning dispose'
```

The test fails at its old `if (_disposed) ... _disposed = true` regex because the emitted container now implements the retryable contract. Evidence: `/tmp/zuraffa-codegen-1315-red.log` on the release host.
