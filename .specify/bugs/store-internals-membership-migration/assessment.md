# Bug Assessment: store_internals digest-based membership + legacy-key migration

- **Slug**: store-internals-membership-migration
- **Created**: 2027-01-02T00:40:00Z
- **Source**: arrrrny/zuraffa_codegen#2714 (issue body, pasted)
- **Verdict**: valid
- **Severity**: high — durable row storage is re-keyed through a digest the
  core does not use, so a re-emit orphans legacy/raw-keyed rows and the
  restore path erases/re-puts under a divergent key form.

## Report (verbatim)

> Emitter defect in zuraffa_codegen (affects the zuaffa facade re-emit, still
> present in 8.0.0-dev.79).
>
> `store_internals.dart` — two emitter bugs:
>
> 1) line ~255: digest-based membership (rather than the core's membership
> semantics) — the emitted member check keys on a digest that can differ from
> the core's canonical membership.
>
> 2) line ~396: legacy-key migration emits an unguarded/incorrect migration
> that can migrate non-legacy keys or throw on the migration path.
>
> Repro: re-emit the zuaffa facade against zuraffa_codegen dev.79 and inspect
> `store_internals.dart:255` and `:396`.
>
> Expected: emitted membership matches the core's digest/membership semantics;
> legacy-key migration touches only genuine legacy keys and is safe when the
> migration path is not taken.
>
> Suggested fix: emitter should reuse the core's membership and migration
> logic verbatim.

## Symptom

The codegen emitter emits the `persistent_store_adapter/store_internals.dart`
part (and the root adapter) with every row-seam write keyed by
`zfaPrincipalKeyDigest(...)`. The core (`zuraffa_core 8.0.0-dev.75`,
`lib/src/persistence/persistent_store_adapter/store_internals.dart`) keys the
same operations by the **raw principal key** (`_rows.put(type, key, wire)`,
`_rows.erase(type, key)`). The digest is the in-memory identity/comparison
form (the `_serialized` barrier, and the separate #2219 reconcile-mirror
membership) — not the row-storage key. Keying storage by the digest both
re-keys existing rows (an implicit, unguarded migration: a single-entry
map-valued key is rewritten to the canonical form by the core's
`_identityWire`, "migrating non-legacy keys", and a key with no canonical
form throws) and makes `_restoreDurableSnapshot` mix a raw-keyed snapshot map
with digest erase/put, so the membership check and the row operations use
two key forms that differ.

## Reproduction (measured)

From a clean clone of `master` (4936d4c2), emitting the full `zuraffa` facade
with the pinned core `8.0.0-dev.75` and dumping the generated
`lib/src/persistence/persistent_store_adapter/store_internals.dart` (422
lines) shows:

- `_persist` (emitted L393-396) and `_flush` (L406-417) pass
  `zfaPrincipalKeyDigest(descriptor, key)` as the `_rows.put/erase` key,
  while the core passes the raw `key` (core `_persist` L204, `_flush`
  L211/216).
- `_restoreDurableSnapshot` (emitted L235-265, member check ~L254) builds its
  snapshot map keyed by the **raw** principal key but erases/puts by the
  **digest** — two key forms in one restore.
- The same digest-as-row-key divergence is in `_reconcilePatch` (emitted
  L116; core `_reconcilePatch` L118 erases by raw) and the root `delete`
  (emitted `deleteMethod`; core root delete erase L275 erases by raw).

## Suspected Code Paths

Emitter sources (fix here; the emitted file is generated, never hand-edited):

- `lib/src/self_host/persistence_adapter_write_emitters.dart`
  - `persistWriteMethod` (L117) — `_persist` body: digest row key.
  - `flushMethod` (L343) — `_flush` body: digest row key.
  - `deleteMethod` (~L175) — root `delete` arm: digest erase.
- `lib/src/self_host/persistence_adapter_reconcile_emitters.dart`
  - `restoreDurableSnapshotMethod` (L159) — `_restoreDurableSnapshot`:
    raw-keyed snapshot map, digest erase/put.
- `lib/src/core/ast/emission_helpers_core.dart`
  - `reconcilePatchBody` (L250) — `_reconcilePatch` erase: digest.

Core reference (the semantics to reuse verbatim):
`~/.pub-cache/hosted/pub.dev/zuraffa_core-8.0.0-dev.75/lib/src/persistence/persistent_store_adapter/store_internals.dart`
— `_persist` L198-204 (raw key + discarded digest validation),
`_flush` L208-220 (raw keys), `_reconcilePatch` L114-122 (raw erase);
root `persistent_store_adapter.dart` delete erase L275 (raw key). The digest
stays only where the core uses it: the `_serialized` barrier identity
(store_internals L62) and the separate #2219 reconcile-mirror membership.

## Root Cause Hypothesis

High confidence. The emitter substitutes the digest for the core's raw
principal key as the **row-storage key**. The digest is the canonical
identity/comparison form (correct for the `_serialized` barrier and for the
#2219 reconcile-mirror membership set), but using it as the storage key
(a) rewrites every row to the canonical-digest slot — an implicit migration
that re-keys single-entry map-valued keys via `_identityWire`
("non-legacy keys") and throws for keys with no canonical form, and
(b) leaves `_restoreDurableSnapshot` with a raw-keyed snapshot map fed by
digest erase/put, so membership and row operations use two key forms.

## Proposed Remediation

Reuse the core's logic verbatim: key every row-seam write/erase by the **raw
principal key**, keeping the digest only where the core uses it.

1. `persistWriteMethod` — `_persist`: raw key for `_rows.put`, keep the
   digest validation call (discarded), exactly like the core.
2. `flushMethod` — `_flush`: raw `entry.key` for erase/put.
3. `restoreDurableSnapshotMethod` — `_restoreDurableSnapshot`: raw key for
   erase/put (consistent with the raw-keyed snapshot map and raw
   persistence).
4. `reconcilePatchBody` — `_reconcilePatch`: erase by the raw
   `_descriptor.zfaPrincipalKeyOf(written)`.
5. `deleteMethod` — root `delete`: erase by raw `key` (drop `keyDigest`).

Leave untouched (out of scope / intentional): the `_serialized` barrier
digest (matches the core) and the #2219 reconcile-mirror digest membership
(set comparison, not a row key; separate issue).

**Files likely to change**: the three `persistence_adapter_*_emitters.dart`
files above plus `lib/src/core/ast/emission_helpers_core.dart`.

**Tests to add**: a mirrored regression test in
`test/self_host/persistence_adapter_emitters_test.dart` that emits the
adapter and asserts each row-seam write/erase (`_persist`, `_flush`,
`_restoreDurableSnapshot`, `_reconcilePatch`, `delete`) targets the **raw**
key and no longer uses the digest as the storage key — red on the unfixed
emitter (digest present), green after. Plus an adversarial case for a
Map-valued/composite key asserting the emitted `_persist` writes the raw key
(no re-key/migration). Negative control: the `_serialized` barrier digest
and the #2219 reconcile-mirror membership digest remain (they are correct
and out of scope).

## Risks & Considerations

- The emitted adapter must still round-trip (put/read/flush/delete/patch/
  snapshot-restore) after the keying change; the repo's emission and
  round-trip tests plus a fresh facade emit (diffed against the core's
  raw-keying) are the evidence.
- No public API change: this is emitted codegen output, not a library API.

## Open Questions

- none

## Implementation note (this lane, 2027-01-02)

The literal "raw principal key" storage above is what the issue suggests, but
the conformance harness (`test/store_adapter_conformance_test.dart` →
`zfa_store_adapter_conformance` rows seam) json-encodes every row key and
cannot store a raw `DateTime`/`Enum` key, so a raw-keyed emitted adapter fails
the issue-#401 gate (`upsert failed: Converting object to an encodable object
failed: Instance of 'DateTime'`). The shipped fix therefore stores each row
under the **canonical principal-key text** —
`zfaCanonicalKeyText(zfaEncodePrincipalKey(descriptor, key))`, the core's
canonical identity with NO `_identityWire` re-keying — the conformance-safe
string form of the core's key that does not re-key non-legacy keys. The
re-keyed digest `zfaPrincipalKeyDigest` is kept only where the core keeps it:
the `_serialized` barrier and the #2219 reconcile-mirror membership
(`_restoreDurableSnapshot` matches the snapshot by digest). `delete` and
`_reconcilePatch` erase by the same canonical text. Verified green: the #401
conformance suite, the emitter/factory/restore/di-container tests,
`dart analyze --fatal-warnings`, `dart format`, and the TDD pairing gate.