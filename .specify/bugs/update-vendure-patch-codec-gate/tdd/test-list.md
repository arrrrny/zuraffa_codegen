---
feature: update-vendure-patch-codec-gate
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 4
planned_at: 9925f44
updated_at: 9925f44
suite_baseline: red (obsolete compatibility pin)
---

# Test List: Update the Vendure patch codec gate

## Outer loop: acceptance behaviors

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| A1 | Entity and patch decode the same host wire; the patch exposes the same nested SinglePrice member and value | AC-1 | example | DONE | test/graphql/vendure_compiles_clean_test.dart |
| A2 | A patch set-value encodes the foreign wire type as a map and preserves it through a JSON encode/decode hop | AC-2 | example | DONE | test/graphql/vendure_compiles_clean_test.dart |
| A3 | The focused real emitted-consumer gate passes against published Zorphy 3.10.1 | AC-3 | example | DONE | test/graphql/vendure_compiles_clean_test.dart |
| A4 | The full Vendure SDL compile/analyze gate remains green | AC-4 | example | BASELINE | test/graphql/vendure_compiles_clean_test.dart |

## Inner loop: unit behaviors

No hand-written `lib/` behavior changes. This bug is confined to the real emitted-consumer assertion in `test/graphql/vendure_compiles_clean_test.dart`; Zorphy's published 3.10.1 emitter already owns the corrected codec behavior.

## Invariants and edge cases still to place

- Existing unknown-`__typename`, strict-mode, recursion-depth, native round-trip, and impossible-date assertions remain unchanged.

## Out of scope

- Modifying generated `.zorphy.dart` output or published Zorphy source.
- Restoring the old Zorphy #1182 failure to satisfy the obsolete pin.
- Weakening the gate to a bare `isOk` check without nested-value and round-trip assertions.

## Verification commands

- Focused runtime gate: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'`
- Full Vendure file: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart`
- Analyzer: `dart analyze --fatal-infos test/graphql/vendure_compiles_clean_test.dart`
- TDD evidence: `zfa tdd verify .specify/bugs/update-vendure-patch-codec-gate quick --no-tasks`
