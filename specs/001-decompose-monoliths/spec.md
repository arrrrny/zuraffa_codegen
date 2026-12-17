# Feature: decompose the generator monoliths under a 500-line module ceiling

## Why

`zuraffa_codegen` (issue #749, following #737/#746) still carries eleven
hand-written monoliths of 822–2,650 lines, recorded as a ratchet baseline by
`test/release/module_size_ceiling_test.dart` (600-line ceiling, backlog budget
11,820). A generator file that large is not reviewable as one unit: its
emitters, helpers and contracts blur into one diff surface, and the mutation
backlog cannot be worked down file by file.

## What

Decompose every hand-written source under `lib/` to at most 500 lines, keeping
behavior byte-identical (every existing golden stays green), and tighten the
module-size gate to a 500-line ceiling with an **empty** baseline and a **zero**
backlog budget.

## Acceptance criteria

- A1: `moduleSizeCeiling` is 500, `module_size_baseline.txt` is empty and
  `moduleSizeBacklogBudget` is 0; the gate is green.
- A2: every file produced by a split has a paired asserting test
  (`tool/mutation_gate.dart --check-tdd-pairing --all` green) and is registered
  in a mutation-scope manifest or the exemption registry
  (`test/release/mutation_scope_inventory_test.dart` green).
- A3: `dart analyze --fatal-infos` is clean and the full `dart test -j 2` suite
  is green.
- A4: issue #749's "Decompose the 10 monoliths" line is ticked, with the
  evidence in the PR body.

## Non-goals

- No behavior change: every emitted golden, contract and compiles-clean gate
  stays byte-identical.
- No public API removal: factories keep their names and call sites; extensions
  and parts only move members.
