# Plan: decompose the monoliths

## Approach

Behavior-preserving decomposition, one library at a time, using the two
patterns the repo already ships:

1. **`part` files** for one cohesive library whose members share private
   helpers (`flutter_bridges.dart` precedent). Parts share the library's
   private scope, so moved members keep their code verbatim; the parent keeps
   its doc, imports, public entry points and `part` directives.
2. **Extension parts** for a god class: cohesive method groups move into
   `extension <Role> on <Factory>` declarations in parts of the same library.
   The extended class is instantiated at the call site (`const
   StoreBindingFactory().dataSource(...)`) where it was static-only before.

Each moved member keeps its body byte-for-byte. The only edits a move may
require are:
- `static` removed from members that become extension members;
- a cross-extension call qualified (or left bare where the analyzer resolves it);
- a private static reference qualified with its defining type.

## Test-first loop (per AGENTS.md rule 11 and the tdd extension)

For each target:

1. **List the behaviors** in `tdd/test-list.md` and pin each with a test in the
   paired `test/.../*_test.dart` path *before* moving code. On a pure refactor
   these characterization tests are green on the monolith by design; the red
   signal is the module-size gate for that file, observed with the ceiling at
   500.
2. **RED**: `dart test test/release/module_size_ceiling_test.dart` names the
   file as over 500 lines.
3. **GREEN**: perform the split, `dart format`, `dart analyze`, run the paired
   tests and the file's existing suite.
4. **REFACTOR**: bank the baseline entry (remove it, lower
   `moduleSizeBacklogBudget` by `lines - 500`), register every new source in a
   mutation manifest, re-run the release gates.
5. Append the cycle to `tdd/cycle-log.md`.

## Order

Smallest first, hardest last: agent_tools, store_binding, zuraffa_package
(already landed test-after; recorded honestly), then tdd_verify,
boundary_hygiene, plugin_from_step, testing_factory, browser_rpc,
di_bootstrap, durable_storage, xray_seam, then the nineteen modules between
501 and 597 lines.

## Verification

- `dart test test/release/module_size_ceiling_test.dart`
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all`
- `dart test test/release/mutation_scope_inventory_test.dart`
- `dart analyze --fatal-infos`
- `dart test -j 2` (full suite)
