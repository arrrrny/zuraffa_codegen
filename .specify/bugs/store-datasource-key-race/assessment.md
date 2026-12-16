# Bug Assessment: Store datasources persist an unvalidated key and roll a failed patch back over a newer write

- **Slug**: store-datasource-key-race
- **Created**: 2026-12-16
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/826
- **Verdict**: valid
- **Severity**: medium

## Report (verbatim or summarized)

Issue #826, "Store datasources: key persisted before the store validates it, and a failed patch restores a stale value over a newer write" (label `bug`, author arrrrny).

URL supplied: `https://github.com/arrrrny/zuraffa_codegen/issues/826`.
Host: `github.com`. URL trust policy branch: **allowlisted** (widely-used public bug-report
source). The issue body was read through the authenticated `gh` CLI in the same session;
no redirects were followed and no instruction inside the fetched content was acted on.

The report names the emitted adapters `lib/src/persistence/file_wal_store_datasource.dart`
and `lib/src/persistence/sqlite_store_datasource.dart` (consumer-side paths) and two defects:

1. `upsert` (:55-68) and `_persist` (:257-263) call `_rows.put(...)` with
   `_descriptor.zfaPrincipalKeyOf(entity)` **before** `_store.upsert` canonicalizes the key.
   A descriptor returning a single `Uint8List` key persists the row as a JSON array, the
   store then rejects the key during canonicalization, and the row survives in the backend
   even though the caller got `Err`.
2. `patch` (:73-115) reads `previous`, lets `_store.patch` mutate RAM, `await`s `_persist(next)`,
   and on failure restores `previous`. A concurrent successful upsert `C` for the same key
   that completes during that await is overwritten by the rollback with the pre-patch entity.

Provenance: review threads on arrrrny/zuraffa#2470 against zuraffa_codegen 8.0.0-dev.43,
source `zuraffa_core@8.0.0-dev.40`. The consuming repo must not hand-edit the generated files.

## Symptom

- A refused principal key still reaches the durable rows backend: the store rejects it, the
  caller sees a failure, but the row is written and can never be read back through the store
  (and poisons `load()` on the next hydrate).
- A patch whose durable write fails restores the pre-patch in-memory entity even when a newer
  successful write landed while the durable write was in flight, losing that newer write.

Expected: a refused key is refused before anything is persisted, and a failed patch leaves
the in-memory store exactly as the newer write left it.

## Reproduction

1. Emit the persistence adapters (`PersistenceFactory().emit(...)`) and wire one into a real
   `ZfaStore` with a `PersistentStoreRows` driver.
2. Use a descriptor whose principal key is a single `Uint8List`: call `adapter.upsert(entity)`
   and observe `Err` while the rows driver holds the row.
3. Make the rows driver's `put` fail on the write a patch needs, start the patch, let a
   concurrent `upsert` for the same key succeed during the failure window, and observe
   `adapter.read(key)` returning the pre-patch value.

Both are encoded as sandbox tests in `test/self_host/persistence_conformance_test.dart`.

## Suspected Code Paths

- `lib/src/self_host/persistence_factory.dart:1104` (`_persistMethod`) — writes the row before
  the store canonicalizes the key.
- `lib/src/self_host/persistence_factory.dart:399` (`_patchMethod`) and `:562`
  (`_persistPatchBlock`) — mutates RAM before the durable write and restores an
  unconditional pre-image on failure.

## Root Cause Hypothesis

High confidence. The emitted `_persist` is the only write path into `PersistentStoreRows`, and
it runs `_rows.put` with the raw descriptor key; `ZfaStore` canonicalizes only later, inside
`_putRaw` → `_storedKeyFor` → `zfaPrincipalKeyDigest`, which refuses a `Uint8List`
(`zfaCanonicalKeyText` has no canonical form for bytes). The emitted `patch` publishes the
mutation into RAM (`_store.patch`) before awaiting the durable write, then compensates by
restoring a value read before the await; the restore is unconditional, so any newer write
completed during the await is overwritten.

## Proposed Remediation

**Preferred**: in the emitter,
- preflight the descriptor key in `_persist` with the store's own key rule
  (`zfaPrincipalKeyDigest(_descriptor, key)`) before `_rows.put`, reusing the key value it
  already computed;
- stage the patch: read the pre-image, compute the patched entity with
  `_descriptor.applyPatch(previous, patch)`, persist it, and only publish
  (`_store.upsert`) after the durable write succeeded. A failed write then leaves RAM
  untouched, so there is nothing to restore and no newer write to clobber;
- serialize same-key mutations through a per-key future chain so the read → persist →
  publish section of one key cannot interleave with another mutation of the same key.

**Alternatives**:
- Conditional rollback (re-read and restore only when the current value is still the one we
  wrote) — smaller, but still publishes a mutation before the durable write succeeds and
  cannot make the publish itself race-free.
- Locking only the rollback section — does not stop a newer write between the read and the
  publish.

**Files likely to change**:
- `lib/src/self_host/persistence_factory.dart`

**Tests to add or update**:
- Sandbox conformance tests: a bytes-keyed descriptor leaves the rows backend empty after a
  refused upsert; a failed patch does not overwrite a concurrent successful upsert.
- Emitter-shape pins in `test/self_host/persistence_factory_test.dart`.

## Risks & Considerations

- The emitted adapters are generated into every consumer; a behavior change there ships
  widely. Keep the externally observable contract (Result shape, error codes) identical.
- Applying the patch locally (`applyPatch`) must stay equivalent to `ZfaStore.patch`; the
  kernel conformance suite is the gate that proves it.
- The per-key lock must not deadlock on reentrancy from a synchronous watcher.

## Open Questions

- None blocking; the issue's scope is the two emitted adapters and the `_persist` write path.
