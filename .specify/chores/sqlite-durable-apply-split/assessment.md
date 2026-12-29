# Chore Assessment: SQLite durable facade `_apply` emits JSONL-only replay ops + unreachable `_requireOpen`

- **Slug**: sqlite-durable-apply-split
- **Created**: 2026-12-28T11:30:00Z
- **Source**: pasted text — arrrrny/zuraffa_codegen issue #2010 (chore label)
- **Verdict**: in scope
- **Size**: medium

## Report (verbatim or summarized)

Issue #2010 (arrrrny/zuraffa_codegen): after the #591 regeneration of the core
DI / durable facades (zuraffa_codegen 8.0.0-dev.69), the generated SQLite facade
`lib/src/infrastructure/durable/sqlite_durable_storage/task_records.dart`
carries 12 lines no public-API test can execute (task `evict`/`status`
branches in `_apply`, idempotency `delete`, the outbox `previousEntry != null`
guard, and the `_requireOpen` throw). `zuraffa_core` needs per-line exemptions
in `scripts/coverage_unreachable_dead_code.txt` instead of an empty manifest.

Root cause: `_applyMethod()` in
`lib/src/core/builder/factories/durable_storage_engine_emitters.dart` is shared
by the JSONL and SQLite engines and emits the full op surface
(`task evict`/`status`, `idem delete`, outbox `previousEntry` guard, cursor
`clear`). JSONL replay parses `kind`/`op` from the record envelope so those
branches are live there; SQLite `_sqliteReplayBody` (in
`durable_storage_rewrite_emitters.dart`) calls `_apply` only with fixed literals
(`task/cp/idem/wal upsert`, `out upsert`/`deliver`, `cursor save`). Also
`durable_outbox.id` is `PRIMARY KEY NOT NULL`, so the `previousEntry != null`
guard can never be true from the database, and the `_requireOpen` guard
(`_lockReleased && !_closed`) is unreachable because `close()` sets `_closed`
before `_lockReleased` and `_serialized` already refuses `_closed`.

## Summary

Split the emitter so the SQLite facade's `_apply` carries only the ops
`_sqliteReplayBody` can pass, keep the JSONL `_apply` with the full op set, and
drop the unreachable `_requireOpen` from the SQLite-emitted code. Add an emitter
regression test that pins the SQLite replay op set. Regenerate zuraffa_core and
confirm the coverage exemption manifest can stay empty.

It is a chore (tooling/emitter maintenance), not a bug (no user-visible
behavior changes — the SQLite runtime is equivalent, just without dead branches)
and not a feature.

## Constitution Check

- zuraffa_codegen AGENTS.md rule 3 (deterministic output) and rule 4 (two tests
  per generator: golden fixture + compiles-clean) apply; the new regression test
  is the emitter behavior pin.
- Rule 2 (100% code_builder emission, no StringBuffer) — the fix stays in the
  emitter's `Code`/`Method` builders, no string concatenation of emitted logic.
- Rule 11 (test files paired 1:1 with lib/src sources) — the new test pairs with
  the emitter change; the existing paired test files already cover the emitters.
- Generated-code integrity: the fix edits the GENERATOR, never a generated
  `.zfa.dart`/`*.dart` fixture by hand; zuraffa_core's facade is regenerated,
  not hand-edited.

## Affected Paths

- `lib/src/core/builder/factories/durable_storage_engine_emitters.dart` —
  `_applyMethod()` (split SQLite/JSONL `_apply`) and `_requireOpenMethod()`
  (stop emitting the unreachable SQLite guard).
- `lib/src/core/builder/factories/durable_storage_rewrite_emitters.dart` —
  `_sqliteAppendBody`/`_sqliteRewriteBody` drop the now-unneeded
  `_requireOpen()` calls on the SQLite path (the method is removed there).
- `test/core/builder/factories/durable_storage_engine_emitters_test.dart` (or a
  new focused test) — regression pinning the SQLite replay op set and the JSONL
  full op set.
- zuraffa_core (verification, separate regeneration): regenerated
  `lib/src/infrastructure/durable/sqlite_durable_storage/task_records.dart` with
  the fixed codegen; `scripts/coverage_unreachable_dead_code.txt` stays empty.

## Proposed Approach

**Preferred**: 
1. `_applyMethod` gains the backend and emits a SQLite-specific `_apply` whose
   switch handles only `task/cp/idem/wal` upserts, `out upsert`/`deliver`, and
   `cursor save` — no `evict`, `status`, idem `delete`, outbox
   `previousEntry` guard, or cursor `clear`. The JSONL `_apply` keeps the full
   op set.
2. `_requireOpenMethod` is emitted for JSONL only; the SQLite `_append`/
   `_rewrite` bodies drop their `_requireOpen()` calls (their `_serialized`
   guard already refuses a closed storage, and the `_lockReleased && !_closed`
   predicate is provably unreachable).
3. Add a regression test generating both facades and asserting the SQLite
   `_apply` contains no dead op constructs while the JSONL `_apply` retains
   them.

**Alternatives**: give SQLite replay an explicit op column (keeps one `_apply`)
— rejected: it changes the storage schema and replay envelope for a symptom the
op-split fixes without a schema change.

**Paths likely to change**:
- `lib/src/core/builder/factories/durable_storage_engine_emitters.dart`
- `lib/src/core/builder/factories/durable_storage_rewrite_emitters.dart`
- a new/extended emitter regression test

**Verification to run**:
- New regression test red-first, then green.
- `dart analyze` + `dart format --set-exit-if-changed` on touched paths.
- Slice tests (`durable_storage_*_test.dart`), then the full suite once before push.
- Regenerate zuraffa_core's SQLite facade with the fixed codegen (path override)
  and diff: dead constructs gone; `scripts/coverage_unreachable_dead_code.txt`
  stays empty; coverage floor satisfiable.

## Risks & Considerations

- The SQLite `_apply` split must not alter runtime behavior: every op the
  SQLite replay passes must still be handled exactly as today. The removed
  branches are provably unreachable on the SQLite path, so behavior is
  unchanged; the JSONL path is untouched.
- `_requireOpen` removal for SQLite: `_serialized` still refuses closed
  mutations, so no closed-write guard is lost. JSONL keeps `_requireOpen`.
- Regenerating zuraffa_core touches a committed generated file; per fleet
  codegen-integrity rules the generator is fixed here and zuraffa_core is
  regenerated from it (never hand-edited).

## Open Questions

- [NEEDS CLARIFICATION: none — the issue body is a complete spec with root
  cause, remediation, and acceptance criteria.]
