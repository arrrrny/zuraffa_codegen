# Cycle Log

Append-only. One entry per red→green cycle.

## 2026-12-17 · baseline

- Full suite at `d1f250a`: **green** (3,926 passed, 1 skipped) in 12m54s.
- Module-size baseline held 11 entries, backlog budget 11,820, ceiling 600.

## U1 · agent_tools_plugin.dart (test-after)

- RED (driver): 822 lines at a 500 ceiling.
- GREEN: split into `agent_tools_specs.dart`, `agent_tool_emitter_support.dart`,
  `agent_tool_command_emitters.dart`, `agent_tool_test_emitters.dart`; parent
  822 → 120.
- Paired tests written after the move (4 new files). Existing plugin suite
  (`test/plugins/agent_tools`) green: 17 passed.
- Refactor: baseline entry removed, budget 11,820 → 11,598; four parts added to
  `mutation-scope.xml`.

## U2 · store_binding_factory.dart (test-after)

- RED (driver): 882 lines at a 500 ceiling.
- GREEN: static-only god class became `const StoreBindingFactory()` with four
  public extension parts: data source 103, registration 219, read 173, write
  309; parent 882 → 91.
- Paired tests written after the move (4 new files). `store_binding_factory_test`
  and `test/plugins/repository` green: 65 passed.
- Refactor: baseline entry removed, budget 11,598 → 11,316; five paths in
  `mutation-scope.xml`.

## U3 · zuraffa_package_emitter.dart (test-after)

- RED (driver): 938 lines at a 500 ceiling.
- GREEN: `zuraffa_package_pubspec.dart` (135) and
  `zuraffa_package_smoke_test.dart` (469) parts; parent 938 → 341.
- Paired tests written after the move (2 new files). The emitter's own suite
  green: 56 passed.
- Refactor: baseline entry removed, budget 11,316 → 10,978; two paths in
  `mutation-scope-di-bootstrap.xml`.

## Process correction

U1–U3 were implemented before this record existed and their tests were written
after the split. From U4 on the loop is strictly test-first: paired test first,
then the move, then the baseline banking.

## U4 · tdd_verify.dart (test-first)

- Pin: `dart test test/tdd_verify_test.dart` green before the move (17 passed).
- RED (driver): 960 lines at a 500 ceiling.
- GREEN: parts `tdd_verify_models.dart` (198), `tdd_verify_audit.dart` (311),
  `tdd_verify_branch.dart` (286); parent 960 → 175. Suite still 17 green.
- Refactor: baseline entry removed, budget 10,978 → 10,618. The three parts join
  `mutation-scope-exempt.txt` beside the parent (same unswept code, now four
  files), so `mutationBacklogBudget` moves 43 → 46 with the PR's stated reason:
  entry count is a proxy, and the unswept line count fell by 785.

## U5 · boundary_hygiene_auditor.dart (test-first)

- Pin: `dart test test/proof` green before the move (354 passed).
- RED (driver): 1,602 lines at a 500 ceiling.
- First run after the move: `proof_rules_doc_test` failed because it scanned
  only the parent file for `BoundaryRule.contractSkew` raise sites. Fixed the
  test, not the code: it now reads the parent plus every declared `part`.
- GREEN: parts `boundary_rules.dart` (212), `boundary_audit_entry_points.dart`
  (265), `boundary_tree_audit.dart` (314), `boundary_class_audit.dart` (314),
  `boundary_visitors.dart` (400); parent 1,602 → 113. Proof suite 354 green.
- Paired tests: 5 new files, 28 assertions, all green.
- Refactor: baseline entry removed, budget 9,616. Five parts join the
  exemption registry beside the parent, `mutationBacklogBudget` 46 → 51.

## U6 · plugin_from_step.dart (test-first)

- Pin: `dart test test/make` green before the move (181 passed).
- RED (driver): 1,711 lines at a 500 ceiling.
- GREEN: six parts (wiring 299, specs 196, ui_specs 465, entities 158,
  agents 342, dependencies 197); parent 1,711 → 73. Make suite 202 green.
- Paired tests: 6 new files. One expectation corrected against measured
  behavior (an absent phase `call` stays null at parse time).
- Refactor: baseline entry removed, budget 9,616 → 8,505. Six parts join the
  exemption registry, `mutationBacklogBudget` 51 → 57.
