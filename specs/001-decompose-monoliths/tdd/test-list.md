---
feature: 001-decompose-monoliths
loop: inside-out
profile: .specify/memory/tdd-profile.md
spec_criteria: 4
planned_at: d1f250a
updated_at: 5809c51
suite_baseline: green
---

# Test List

The behaviors are module-level: a pure refactor has no new user-visible
surface (hence `loop: inside-out`). Each behavior is pinned by the paired test
of the source it names, and its RED signal is the module-size gate failing that
file at the 500-line ceiling.

## Acceptance behaviors

- [x] **A1** the module-size gate enforces a 500-line ceiling with an empty
  baseline and a zero backlog budget.
- [x] **A2** every split source is paired with an asserting test and registered
  in a mutation manifest.
- [ ] **A3** the analyzer and the full suite are green.
- [ ] **A4** issue #749's decompose line is ticked with evidence.

## Unit behaviors

| Id | Behavior (file) | Paired test | State |
| --- | --- | --- | --- |
| U1 | `agent_tools_plugin.dart` 822 → ≤500 | `test/plugins/agent_tools/*` | DONE (test-after) |
| U2 | `store_binding_factory.dart` 882 → ≤500 | `test/core/builder/factories/store_binding_*` | DONE (test-after) |
| U3 | `zuraffa_package_emitter.dart` 938 → ≤500 | `test/self_host/zuraffa_package_*` | DONE (test-after) |
| U4 | `tdd_verify.dart` 960 → ≤500 | `test/tdd_verify_test.dart` | DONE |
| U5 | `boundary_hygiene_auditor.dart` 1602 → ≤500 | `test/proof/boundary_*` | DONE |
| U6 | `plugin_from_step.dart` 1711 → ≤500 | `test/make/plugin_from_step_*` | DONE |
| U7 | `testing_factory.dart` 2049 → 455 | `test/self_host/testing_factory_*` | DONE |
| U8 | `browser_rpc_plugin.dart` 2072 → 438 | `test/plugins/browser_rpc/browser_rpc_*_emitters_test.dart` | DONE |
| U9 | `di_bootstrap_factory.dart` 2341 → 347 | `test/core/builder/factories/di_bootstrap_*_emitters_test.dart` | DONE |
| U10 | `durable_storage_factory.dart` 2393 → 132 | `test/core/builder/factories/durable_storage_*_emitters_test.dart` | DONE |
| U11 | `xray_seam_factory.dart` 2650 → 495 (upstream #868 split adopted at merge; trimmed 504 → 495) | `test/app/xray_*_test.dart` | DONE |
| U12 | the nineteen modules between 501 and 597 lines | their paired tests | DONE (19 parts, every parent ≤498) |

## Notes

- U1–U3 landed before this list was written (PR discipline slip, recorded in
  the cycle log): their paired tests were written after the split. U4 onward
  are strictly test-first.
- A behavior is DONE only when its file is out of the baseline at the 500
  ceiling, its paired test passes, and its sources are in a manifest.
