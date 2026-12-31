# Chore Assessment: Split `emission_helpers.dart` statics into top-level functions across 2 parts

- **Slug**: emission-helpers-split
- **Created**: 2026-12-31T21:15:00Z
- **Source**: pasted text — arrrrny/zuraffa_codegen issue #2608 ("Split emission_helpers.dart (1136 lines, all-static) via static→top-level refactor — follow-up to #2604"); issue body quoted verbatim in the pool task brief 50cdb7fa-9eb5-4da9-ac94-5bacf31ed9b5
- **Verdict**: in scope
- **Size**: large

## Report (verbatim or summarized)

Issue #2608 (chore, follow-up to #2604): `zuraffa_codegen/lib/src/emission/emission_helpers.dart` was reported as 1136 lines / a single all-static class, not splittable by the sanctioned `dart-600-loc-split` method (that moves only private INSTANCE methods to extensions; extensions cannot hold statics). The ask: refactor by splitting the statics into top-level functions across 2 `part` files, preserving behavior exactly, and re-land the #2604 file-length gate. Verify: `dart analyze --fatal-warnings` clean, the 600-loc gate green, and the #2604 PR CI green. Note: the flaky #1964/crash-recovery subprocess tests pass locally but fail under CI load — infra/flaky, not content bugs; they should not block the split once the file-length item is resolved.

**Drift found during assessment (measured, not assumed):**
1. The issue's path `lib/src/emission/emission_helpers.dart` **does not exist** on `master`. The file lives at `lib/src/core/ast/emission_helpers.dart` — the #2299 AST-helper module (`class EmissionPatterns`, all-static). The issue's finding path is stale; the content matches exactly (a single all-static class that the sanctioned method cannot split).
2. The file has **grown 1136 → 1395 lines** since the issue was filed: the #2299 AST-helper migration and the #2501 CAS/sync_http work added builders, so the monolith is now 1395 lines. The split is still required (still one all-static class).
3. The live gate is **`test/release/module_size_ceiling_test.dart`**, ceiling **500** (not 600 — the issue's "600" is looser than the repo's actual ratchet). `emission_helpers.dart` is baselined at 1395 in `test/release/module_size_baseline.txt`; `moduleSizeBacklogBudget = 1255` is the summed excess (only moves down). Decomposing the file removes 895 excess → budget 360, and the root must leave the baseline. The gate counts part files too, so root + 2 parts must each be ≤500.
4. `lib/src/core/ast/emission_helpers.dart` is in `mutation-scope.xml` (swept). New part files must enter the mutation bookkeeping (`undecidedSources` fails otherwise) — per the #2504/#184 precedent: parent stays scoped, parts exempt (not double-counted).
5. `EmissionPatterns` is **internal** (`lib/src`, not in `api.txt`, not exported from the public facade, no type-usage — only `.method` calls), so a direct static→top-level conversion is API-safe and literal to the issue. 56 call sites in `lib/` + `test/` name `EmissionPatterns.<method>` and must drop the prefix.

## Summary

Split the 1395-line all-static `EmissionPatterns` helper module into a library root plus two `part` files, converting its statics to top-level functions (public names preserved, private helpers keep `_`), removing the class wrapper, and updating the 56 internal call sites. Behavior is preserved by construction (mechanical move, reconstruction-pure) and proven by the existing equivalence/golden tests. The module-size ratchet is re-banked in the same PR (baseline entry removed, budget lowered 1255→360) — a decomposition lowers the constant, per the gate's own rule. This is a chore (pure refactor), not a bug or feature.

## Constitution Check

The repo `AGENTS.md` rules that bind this chore and how the approach honors them:

- Rule 2 (100% `package:code_builder`, zero `StringBuffer`): untouched — the split moves existing AST-building code, adds no string emission.
- Rule 3 (deterministic output): untouched — same functions, same inputs, same emitted bytes (goldens pin them).
- Rule 9 (`dart analyze --fatal-infos` clean + `dart test` green on every commit): the gate for every commit; the slice is run per commit, full suite deferred to the merge gate (#1184).
- Rule 11 (test pairing 1:1): no new `lib/src` source is added — the existing `lib/src/core/ast/emission_helpers.dart` is refactored in place into a root + 2 parts; the paired `test/core/ast/emission_helpers*_test.dart` remain paired to the library. No new unpaired source (the parts are parts of the scoped parent, per #184/#2504).
- Rule 13 (mutation manifest/exempt, backlog ratchet): the parent stays scoped in `mutation-scope.xml`; the 2 new parts are exempt with a reason ("part of scoped parent, swept with it, not double-counted" per #184/#2504); the module-size backlog constant is **lowered** (the ratchet only moves down) with the decomposition in the same PR.
- No `Impl` suffix / no numeration in names (rule 8): the split introduces no new types; the parts are `part of` siblings named by the root (`emission_helpers_part1/2.dart`), no type renames.

## Affected Paths

- `lib/src/core/ast/emission_helpers.dart` — the target: 1395-line all-static `EmissionPatterns` + `CatchSpec`; becomes a small root (header + `CatchSpec` + a cohesive chunk of top-level functions) with two `part` directives.
- `lib/src/core/ast/emission_helpers_part1.dart` (new) — `part of 'emission_helpers.dart';` + top-level functions (cohesive batch 1).
- `lib/src/core/ast/emission_helpers_part2.dart` (new) — `part of 'emission_helpers.dart';` + top-level functions (cohesive batch 2).
- `lib/src/self_host/persistence_adapter_cas_emitters.dart`, `lib/src/self_host/sync_http_json_emitters.dart`, `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart` — call-site updates `EmissionPatterns.foo(` → `foo(` (name the changed symbol).
- `test/core/ast/emission_helpers_test.dart`, `_interpolation_test.dart`, `_nullaware_test.dart`, `_cas_test.dart`, `_di_container_test.dart`, `_sync_http_test.dart`, `test/core/builder/factories/di_bootstrap_container_emitters_helpers_test.dart` — call-site updates + the green behavioral slice.
- `test/release/module_size_baseline.txt` — remove the `emission_helpers.dart 1395` entry (root now fits the ceiling).
- `test/release/module_size_ceiling_test.dart` — lower `moduleSizeBacklogBudget` 1255 → 360 (decomposition lowers the ratchet, same PR).
- `mutation-scope-exempt.txt` — add the 2 new parts with a reason (part of scoped parent; #184/#2504 precedent, not double-counted).
- `.specify/chores/emission-helpers-split/assessment.md` — this record.

## Proposed Approach

**Preferred**: Mechanical, reconstruction-pure split (no hand-retyping):

1. Extract every class member from the original by brace-matched, Dart-aware slicing (string/comment-aware), verifying **zero lost lines**: the concatenation of members equals the original class body exactly.
2. Convert each member to a top-level function (dedent 2, strip the `static` keyword, keep the name — public keep public, private keep `_`). Remove the `class EmissionPatterns { … }` wrapper; `CatchSpec` stays a class in the root.
3. Bin-pack whole members into root + part1 + part2 (cohesion: sync group, CAS group, core AST group) so **every file ≤ 500**; the root necessarily carries a cohesive chunk because the 500 ceiling × 2 parts cannot hold 1395 lines alone (the gate, not the issue's 600, is authoritative).
4. Update the 56 call sites `EmissionPatterns.foo(` → `foo(` (internal, not public API; safe because there is no type-usage and `api.txt` does not cover `lib/src`).
5. Bank the gate in the same PR: remove the baseline entry, set `moduleSizeBacklogBudget = 360`, add the 2 parts to `mutation-scope-exempt.txt` with a reason.
6. Verify per commit: `dart format`, `dart analyze --fatal-warnings` + `--fatal-infos`, the touched test slice (the six `emission_helpers*_test.dart` + `di_bootstrap_container_emitters_helpers_test.dart` + the three emitter caller suites), `module_size_ceiling_test.dart`, `mutation_scope_inventory_test.dart`, and a reconstruction diff (original member bodies present exactly once). Full suite deferred to the merge gate (#1184).

**Alternatives**:
- Keep an `EmissionPatterns` static facade delegating to top-level functions (preserves the internal class, zero call-site edits, ~40 extra lines, tighter 500 distribution). Rejected: the issue says "statics into top-level functions" (direct), the class is internal with no type-usage, and direct keeps distribution slack (1395 across 3 files).
- Split into root + 3 parts. Rejected: the issue says 2 parts; root + 2 suffices for the 500 ceiling with a root chunk.

**Paths likely to change**: the 3 emission_helpers files, the 4 caller files, the 7 test files, the baseline + ceiling constant, `mutation-scope-exempt.txt`, this assessment.

**Verification to run**:
- `dart format --output=none --set-exit-if-changed` on touched paths; `dart analyze --fatal-warnings` and `--fatal-infos` (package-wide).
- Reconstruction-purity diff: every original member body present exactly once across root+parts.
- Test slice (green): the six `emission_helpers*_test.dart`, `di_bootstrap_container_emitters_helpers_test.dart`, `persistence_adapter_cas_emitters_test`, `sync_http_json_emitters`/related, `di_bootstrap_container_emitters` — these pin exact emitted AST (the behavior-preservation proof).
- `dart test test/release/module_size_ceiling_test.dart` (green after banking) and `test/release/mutation_scope_inventory_test.dart` (green with the parts exempt).
- Red→green on the gate: the unbaked split fails `module_size_ceiling_test.dart` (baseline/budget mismatch); banking greens it.

## Risks & Considerations

- **Behavior-preservation by construction, not by retype**: the split must be a mechanical move. A scripted, reconstruction-verified extraction (zero lost lines) + the existing equivalence/golden tests (which assert exact emitted strings/AST) is the proof. Any manual retype risks drift — hence the script + reconstruction diff + full slice green.
- **500 vs 600**: the issue says 600; the live gate is 500. Splitting to ≤500 satisfies both; the PR body records the discrepancy (the gate is authoritative).
- **Root chunk necessity**: 1395 lines cannot fit in 2 parts under the 500 ceiling (2×500=1000 < 1395), so the root carries a cohesive chunk. The "2 part files" in the issue is satisfied for the bulk; the root holds the remainder to satisfy the gate. Recorded so the acceptance ticks honestly.
- **Mutation bookkeeping**: new parts must be exempt (with reason) or the inventory gate fails; the #2504/#184 precedent (parent scoped, parts exempt, not double-counted) is followed. If the inventory disagrees, a throwaway manifest validates before committing to the manifest (#2 skill §5).
- **Pure-relocation TDD**: no behavior is added, so there is no new failing behavior test; the fleet sanction (`dart-600-loc-split` §2/§4) is reconstruction-purity + green slice + an explicit `test-after waiver:` line in the PR body (a pure code move reports `FAIL 0/N` to `zfa tdd verify --branch`). The module-size gate itself goes red (unbaked split) → green (banked), which is the fail-then-pass the issue asks to re-land.
- **Call-site churn**: 56 sites across 17 files — mechanical (`EmissionPatterns.foo(` → `foo(`), internal, and verified by `dart analyze` (any missed caller fails to resolve) plus the green slice.

## Open Questions

- None blocking. Recorded for transparency: (a) the issue's `lib/src/emission/` path is stale — the real file is `lib/src/core/ast/emission_helpers.dart` (the #2299 module); (b) the gate ceiling is 500, not the issue's 600; (c) the root carries a cohesive chunk because 2×500 cannot hold 1395 under the gate.
