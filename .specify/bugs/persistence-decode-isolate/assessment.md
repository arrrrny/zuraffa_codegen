# Bug Assessment: isolate-safe persistence decode closures emitted by zuraffa_codegen

- **Slug**: persistence-decode-isolate
- **Created**: 2027-01-01T09:20:00Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/2635 (issue #2635, label `bug`)
- **Related**: PR arrrrny/zuraffa#2681 (fix for #2668) fails the emitted-facade gate
- **Verdict**: valid — the emitted persistence `decode` closure can capture `this`
  and be rejected when handed to an isolate `computePool`
- **Severity**: high (any consumer that offloads `decode` to a pool gets `Err`
  instead of the decoded entity on the codegen-emitted adapters)

## Report (verbatim, condensed)

PR arrrrny/zuraffa#2681 (fix for issue #2668) fails the emitted-facade gate
because the zuraffa_codegen-emitted persistence decode closure captures `this`,
making it unusable from `computePool`/isolates and producing `Err`. The
generated files are forbidden to edit directly.

Remediation:
- Fix the zuraffa_codegen emitter to emit a static/closed decode closure in
  persistence facades.
- Preserve strict wire-mode extra-key behavior.
- Add test coverage for both `InMemoryStoreDataSource.decode` and
  `FileWalStoreDataSource.decode` with a non-sendable listener under
  `computePool`.

Acceptance criteria:
- [ ] `InMemoryStoreDataSource.decode(raw, computePool: pool)` returns `Ok` with a non-sendable listener.
- [ ] `FileWalStoreDataSource.decode(raw, computePool: pool)` returns `Ok` with a non-sendable listener.
- [ ] Unknown extra wire keys remain `Err` under strict wire mode.
- [ ] The focused zuraffa fast suite exits 0.
- [ ] PR arrrrny/zuraffa#2681 can pass the emitted-facade gate.

## Symptom

The generated adapter's `decode(raw, {computePool})` runs the decode through
`pool.run` when a pool is given. If the worker/closure passed to `pool.run`
captures the adapter instance (`this`) or the mutable store, it is not sendable
across the isolate boundary; the pool answers a typed `Err` instead of the
decoded entity. The fix must emit a sendable closure (record input + static
worker) so the isolate path works, while keeping strict mode rejecting
undeclared keys.

## Reproduction

1. Emit the persistent adapters (`PersistenceFactory().emit`) for
   `in_memory` and `file_wal`.
2. Instantiate `InMemoryStoreDataSource` / `FileWalStoreDataSource` and
   register a live listener (non-sendable `StreamController` in the watch
   registry) so the adapter is non-sendable.
3. Call `decode(raw, computePool: <isolate pool>)` with a valid raw row.
   Old code: `Err` (send failure / non-sendable capture). Fixed code: `Ok`.
4. Call `decode` with an undeclared key under strict mode: must be `Err`.

## Suspected Code Paths

- `lib/src/self_host/persistence_adapter_stream_emitters_load.dart`
  — `decodeMethod()` (the emitted `decode` body), `decodeStrictHelperMethod()`
  (static `_decodeStrict`), `decodePooledHelperMethod()` (static
  `_decodePooled` record worker). This is where the closure shape is emitted.
- `lib/src/self_host/persistence_adapter_emitters.dart` — includes the same
  three helpers in `adapterMethods` / `_adapterPublicMethods` for the non-stream
  adapters (`InMemoryStoreDataSource`, the durable `PersistentStoreDataSource`
  root).

## Root Cause Hypothesis

The emitted `decode` originally passed an instance closure or a descriptor-only
lambda to `pool.run`, capturing `this`/`_store` (non-sendable) — the isolate
send failed and the pool answered `Err`. The fix (issues #2123, #2691, #2620)
emits: a `_decodeStrict<E>` **static** helper (migration seam + fail-closed
`schemaVersion` guard + strict boundary), and a `_decodePooled<T>` **static**
record-taking worker (`(descriptor, raw)` record input) that the `pool.run`
worker is — capturing nothing. The `pool == null` path still delegates to
`_store.decode` strict. Confidence: high (the emitted source is pinned by
`test/self_host/persistence_adapter_stream_emitters_load_test.dart`, #2691/#2123).

## Proposed Remediation (already landed in master under #2123/#2691/#2620)

Preferred: keep the landed static-helper + record/static-worker emission; the
remaining work is the **behavioral** coverage the issue names — a running test
that decodes under a real isolate `computePool` with a non-sendable listener
for both adapters, and asserts strict extra-key stays `Err`. That coverage is
what `persistence_factory_test.dart`'s behavior probe gained here.

Files likely to change (only if the fix were missing): the three emitter
methods in `persistence_adapter_stream_emitters_load.dart` (+ their inclusion
in `persistence_adapter_emitters.dart`).

## Tests to add / update

- Runtime: `InMemoryStoreDataSource.decode` and `FileWalStoreDataSource.decode`
  under an isolate-backed `ZfaComputePool` with a registered non-sendable
  listener → `Ok`; strict undeclared key → `Err`.
- Source pins (already present): the emitted `decode` uses `_decodePooled<T>`
  and the record, not `(input) => _store.decode` / `(input) => _decodeStrict`.

## Risks & Considerations

- The record input and static worker must be sendable; the descriptor must be
  sendable (it travels in the record). A non-sendable descriptor would fail
  even the fixed path — verified by the runtime probe.
- Do not weaken strict mode: extra keys must stay `Err`.
- The `pool == null` path must keep delegating to `_store.decode` strict.

## Open Questions

- None blocking. (The `non-sendable listener` is realized as a live watch
  listener holding a non-sendable `StreamController` on the adapter, which the
  old `this`-capturing closure would have tried to send.)