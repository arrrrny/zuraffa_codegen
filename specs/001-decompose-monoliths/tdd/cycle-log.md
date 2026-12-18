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

## U7 · testing_factory.dart (test-first)

- Pin: `test/self_host/testing_factory_test.dart` green before the move (10
  passed).
- RED (driver): 2,049 lines at a 500 ceiling.
- GREEN: five extension parts (`emit` 193 public, world 276, faults 426,
  faulted 262, refresh cycle 462); parent 2,049 → 455. Suite 16 green with the
  five new paired tests.
- Refactor: baseline entry removed, budget 8,505 → 7,056; parts join
  `mutation-scope-di-bootstrap.xml` beside the parent.

## U8 · browser_rpc_plugin.dart (test-first)

- Pin: `test/plugins/browser_rpc` green before the move (17 passed).
- RED (driver): 2,072 lines at a 500 ceiling.
- GREEN: five parts (client 374, contract 245, catalog 278, runtime 344,
  contract suite 414); parent 2,072 → 438. Suite 22 green with five new paired
  tests.
- Refactor: baseline entry removed, budget 7,056 → 5,584; parts join
  `mutation-scope.xml`.

## U9 · di_bootstrap_factory.dart (test-first)

- Pin: four DI/bootstrap suites green before the move (69 passed).
- RED (driver): 2,341 lines at a 500 ceiling.
- GREEN: five parts (core 404, lifecycle 378, run 466, runtime 374, container
  394); parent 2,341 → 347. The `zorphy` part stays generated. Suite 69 green.
- Refactor: baseline entry removed, budget 5,584 → 3,843; parts join
  `mutation-scope-di-bootstrap.xml` beside the parent.

## U10 · durable_storage_factory.dart (test-first)

- Pin: `durable_storage_factory_test` + `durable_emitters_compiles_clean_test`
  green before the move (21 passed).
- RED (driver): 2,393 lines at a 500 ceiling.
- GREEN: six parts (class 425, task 348, journal 349, engine 494, rewrite 425,
  container 244); parent 2,393 → 132. Public statics (`importUris`,
  `importUrisFor`) stay on the class. Suite 21 green.
- Refactor: baseline entry removed, budget 3,843 → 2,050; parts join
  `mutation-scope-di-bootstrap.xml`.

## U11 · xray_seam_factory.dart (test-first)

- Pin: `test/app/xray_seam_factory_test.dart` green before the move (16
  passed).
- RED (driver): 2,650 lines at a 500 ceiling.
- GREEN: first split into six parts (model, install, query, probe, test client,
  test suite); parent 2,650 → 451.
- Merge resolution: `origin/master` had split the same monolith itself
  (zuraffa_codegen#868: eight parts, parent 504). The upstream split is
  authoritative and was adopted; this branch's duplicate parts and their tests
  were dropped. The merged parent was 504 lines at the 500 ceiling, so
  `_header` / `_emit` moved into `xray_wire_helpers.dart`
  (`XraySeamFactory.generatedHeader` qualified — a static member of the
  extended type does not resolve unqualified from an extension): parent
  **504 → 495**, part 358 → 367. X-Ray suites 38 green.
- Refactor: baseline entry removed, budget 2,050 → 0 (baseline empty); the
  exemption registry keeps master's eight X-Ray entries (43 → 77 entries
  across both changes), `mutationBacklogBudget` 46 → 77 (51 on master, +26
  parts of already-exempt monoliths from this branch; only exempt parents add
  entries, the manifest-backed parts do not).

## U12 · the nineteen modules between 501 and 597 lines (test-first)

- RED (driver): each file over 500 while the ceiling was still 600.
- GREEN: one part per file, every parent ≤ 498: graphql document/reader, SDL
  parser/raw defs, operation emitter/dart types, MCP server/catalog, app hygiene
  auditor/support, runtime factory/spec helpers, proof chain runner/models, the
  bootstrap AST emitter and durable use-case factory tails, route and entity
  plugin helpers, app manifest parsing, Flutter shortcut bridges, durable DDA
  readers, file WAL rows methods, persistence adapter CAS and write emitters,
  the v7→v8 codemod runner, and the app composition smoke emitter.
- Paired test per part (19 new files), all green; the parts join their
  parent's manifest.
- Refactor: **ceiling lowered 600 → 500** with an **empty** baseline and a
  **zero** backlog budget.

## Merge + final validation

- Merged `origin/master` (5 commits, #871/#868) onto the branch: the X-Ray
  monolith had been split upstream too; the upstream split was adopted and
  this branch's duplicate dropped (see U11).
- `dart analyze --fatal-infos` clean; `--check-tdd-pairing --all` green;
  `dart test test/release` green; full suite `dart test -j 2` green:
  **4,110 passed, 1 skipped** (16:29) at `cff3e60`.
