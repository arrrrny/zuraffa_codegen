# Tasks: Update the Vendure patch codec gate

- [x] T001 [behavior: A1] Replace the expected patch failure with entity/patch nested-member and value assertions in `test/graphql/vendure_compiles_clean_test.dart` (mandatory).
- [x] T002 [behavior: A2] Add a patch set-value wire-map JSON round-trip assertion in the same generated-consumer check (mandatory).
- [x] T003 [behavior: A3] Run the focused emitted-consumer test against published Zorphy 3.10.1 and record green evidence (mandatory).
- [x] T004 [behavior: A4] Run the full Vendure compile/analyze test and analyzer; record results (mandatory).
- [x] T005 Run `zfa tdd verify` and write `fix.md` / `test.md`; open PR #1292 closing #1291.
