# Chore Assessment: [CQ02] code_builder AST helpers for raw `Code(...)` emissions

- **Slug**: ast-emission-helpers
- **Created**: 2026-12-30T22:40:00Z
- **Source**: GitHub issue arrrrny/zuraffa_codegen#2299 (existing issue; not re-filed)
- **Verdict**: in scope
- **Size**: large

## Report (verbatim or summarized)

Issue #2299 ([CQ02] Introduce code_builder AST helpers to reduce 931 raw
`Code(...)` string emissions in self_host and core factories). `lib/` contains
931 raw `Code(...)` calls (497 in `lib/src/self_host/`, 133 in the top 11
`core/plugins` files) that bypass `code_builder` symbol allocation, import
tracking, and syntax safety. Prescribed implementation: create a small shared
`code_builder` AST helper module for recurring emitted patterns (`Result` error
returns, `try/catch` blocks, JSON envelope decoding, and DI registrations) and
migrate the heaviest raw `Code(...)` hotspots while keeping golden outputs
byte-identical.

Evidence & Locations (verbatim from the issue):

- `lib/src/self_host/sync_http_json_emitters.dart:279-398`
- `lib/src/self_host/persistence_adapter_cas_emitters.dart:64-201`
- `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart:226-235`

A prior issue #2075 covered the *triple-quoted* `Code(...)` epic plus a ratchet
ceiling test (646 delimiters); this issue is the remainder — the non-triple-quoted
raw `Code`/string-body emissions. A live comment on the issue records that split.

## Summary

Add a shared `code_builder` emission-helper module (`lib/src/core/ast/`) that
constructs the recurring emitted patterns as AST instead of raw source strings,
then migrate the heaviest multi-statement raw `Code`/string-body blocks in the
three named hotspots (with import-only edits to two parent libraries) to it,
deferring the two heaviest remaining emitters to a follow-up. This is a chore
(refactor/tooling), not a bug or feature:
no runtime behavior or public API changes; the emitted output must stay
byte-identical (golden-pinned).

## Constitution Check

No `.specify/constitution.md` content exists to bind this chore. The binding
rules are the repo's own `AGENTS.md`: deterministic byte-identical output
(rule 3), 100% `package:code_builder` emission with zero `StringBuffer`
(rule 2), `dart analyze --fatal-infos` clean + `dart test` green on every commit
(rule 9), test pairing 1:1 with new `lib/src` sources (rule 11), and every new
hand-written `lib/**` file declared in a mutation manifest or the exempt list
(rule 13 / inventory gate). The approach honors all of them: AST emission (rule
2), byte-identity guarded by goldens (rule 3), analysis+tests per commit (rule
9), paired test + new test for the new source (rule 11), and an exempt-list
entry with a reason for the new pure-construction helper (rule 13).

## Affected Paths

- `lib/src/core/ast/emission_helpers.dart` (NEW) — shared code_builder AST
  helpers: `Result` error returns, `try/catch` blocks, JSON envelope decoding,
  DI registrations.
- `test/core/ast/emission_helpers_test.dart` (NEW) — paired test (rule 11) with
  an equivalence test asserting helper output == current string-based emission,
  plus adversarial edges.
- `lib/src/self_host/persistence_adapter_cas_emitters.dart` — named hotspot
  (:64-201, the two `compareAndSet` body string constants).
- `lib/src/self_host/sync_http_json_emitters.dart` — named hotspot
  (:279-398, the `remotePatches` body and sibling multi-statement blocks).
- `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart` — named
  hotspot (:226-235, `_requireServiceMethod` plus `_resolve`/`_unregister`).
- `lib/src/core/builder/factories/di_bootstrap_factory.dart` — parent library
  (import-only): carries the helper import for its `part`.
- `lib/src/self_host/persistence_adapter_emitters.dart` — parent library
  (import-only): carries the helper import for its `part`.
- `lib/src/self_host/persistence_adapter_write_emitters.dart` — heaviest
  remaining in-scope persistence emitter sharing the CAS/write patterns.
  Deferred to a follow-up; not migrated by this PR.
- `lib/src/self_host/sync_graphql_emitters.dart` — heavy in-scope JSON-envelope
  emitter sharing the pattern set.
  Deferred to a follow-up; not migrated by this PR.
- `mutation-scope-exempt.txt` — declare the new pure-construction helper with a
  reason (inventory gate, rule 13).

## Proposed Approach

**Preferred**: Create `lib/src/core/ast/emission_helpers.dart` with static
builders for the four pattern families, each returning `Code`/`Expression` AST
that is semantically identical to the current emitted text. Add a paired
equivalence test that asserts helper-built output equals the current string-based
emission byte-for-byte (the RED→GREEN seam), then migrate the five files block by
block, running the affected goldens + `compiles-clean` after each file so any
byte drift is caught immediately. New lib file is exempt from the mutation sweep
with a measured reason (pure construction, no flippable operators beyond branch
selection; every branch pinned by the equivalence test), matching the existing
`ast_helper.dart`/`ast_modifier.dart` precedent.

**Alternatives**: (a) exempt-and-leave-the-strings — rejected, it does not
implement the issue; (b) migrate all 931 — rejected, out of the issue's stated
blast radius (top hotspots only, goldens green).

**Paths likely to change**: the five emitter files, the new helper + test, the
exempt list.

**Verification to run**:

- New equivalence test green (helper == current emission).
- Affected goldens byte-identical (e.g.
  `test/self_host/sync_http_json_support_emitters_golden_test.dart` and any
  golden/compiles-clean covering the five files).
- `dart format` clean on touched paths; `dart analyze --fatal-infos` clean;
  `dart test -j 2` on the touched slice only (full suite deferred to merge gate,
  #1184).
- `tool/mutation_gate.dart --check-tdd-pairing --all` green (rule 11).
- `test/release/mutation_scope_inventory_test.dart` green (rule 13).

## Risks & Considerations

- **Byte-identity drift**: a rebuilt AST that differs textually after formatting
  breaks a golden. Mitigation: run the covering golden/compiles-clean after each
  file; revert any block that drifts. The formatter normalizes, so equivalent AST
  should match; the goldens are the proof.
- **Scope ambiguity**: the issue names 3 files but AC1 says "top 5 hotspots".
  This PR resolves the scope as the 3 named hotspots (+ the new helper) with
  import-only edits to two parent libraries; the 2 heaviest remaining emitters
  are deferred to a follow-up rather than migrated here. Recorded so the PR
  body mirrors it 1:1.
- **Large unique blocks** (e.g. the 137-line CAS body) resist pure helper
  composition; they are rebuilt as AST using the helpers for their recurring
  sub-patterns (try/catch → `Result.err(AppFailure.storage(...))`, envelope
  decode) with the remainder as explicit AST, not raw strings.

## Open Questions

- None blocking. This PR migrates the 3 named hotspots (+ helper); the 2 heaviest
  in-scope emitters are deferred to a follow-up. Recorded here so the PR body
  can mirror it 1:1.