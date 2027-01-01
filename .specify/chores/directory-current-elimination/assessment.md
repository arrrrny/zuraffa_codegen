# Chore Assessment: Eliminate Directory.current from 5 test files via a shared packageRoot() helper

- **Slug**: directory-current-elimination
- **Created**: 2026-12-31
- **Source**: GitHub issue arrrrny/zuraffa_codegen#2319 (pasted via forklift brief; task f6d7c220-4d88-4fbe-91e1-d739c2d11593)
- **Verdict**: in scope
- **Size**: small

## Report (summarized)

Issue #2319 ([TDD6] Eliminate 21 `Directory.current` references across 15 test files) asks to replace `Directory.current` coupling in test files with a shared `packageRoot()` helper (`Isolate.resolvePackageUriSync`) and explicit `workingDirectory:` arguments. The issue's "Exact Test File Path(s) to Create or Modify" and its acceptance criterion ("Run all 5 files concurrently under `dart test -j 5`") name exactly 5 files. A census of `master` shows 21 `Directory.current` references across 15 files, of which the 5 named files hold 11. Scope follows the issue's named files (5), per the brief's SCOPE rule; the other 10 files (10 refs) are out of scope for this task and are recorded here so nothing is silently dropped.

## Summary

Replace process-working-directory coupling in five zuraffa_codegen test files with a shared, CWD-independent `packageRoot()` helper (resolved via `Isolate.resolvePackageUriSync`) and explicit `workingDirectory:` arguments. This is a chore (test-infrastructure refactor), not a bug or feature. No production API changes (issue non-goal: "Do not alter `ProcessManager` production API").

## Constitution Check

Repo `AGENTS.md` rules honored: rule 9 (`dart analyze --fatal-infos` clean, `dart test` green on every commit) — to be verified; rule 10 (commit identity `ARRRRNY <ahmettok@gmail.com>`) — configured in the clone; rule 11 (TDD pairing) — no new `lib/src` sources, so no pairing obligation; misfire rule — any unexpected failure is stopped/reported/workaround-tracked. Codegen integrity: no generated files touched.

## Affected Paths

- `test/support/package_root.dart` (new) — shared `packageRoot()` helper via `Isolate.resolvePackageUriSync` (package: URIs resolve under `lib/`, so the root is the grandparent; fail-closed `StateError` if unresolved or the manifest is missing).
- `test/cli/process_manager_test.dart` — 5 refs: in-process `Directory.current` mutation (parallel-race hazard) → child probe with explicit `workingDirectory:`; `--packages=$CWD/...` → `packageRoot()`; child-script cwd print → marker-file-in-cwd (child never calls `Directory.current`).
- `test/release/workflow_cron_test.dart` — 2 refs: walk-up start → `packageRoot()`; error message → starting root.
- `test/self_host/zuraffa_flutter_testing_vm_test.dart` — 2 refs: both `--packages=$CWD/...` → `packageRoot()`.
- `test/cli/causal_failure_subprocess_test.dart` — 1 ref: `bin/zfa.dart` path + `workingDirectory:` → `packageRoot()`.
- `test/release/consumer_fixtures_gate_test.dart` — 1 ref: `file()` base → `packageRoot().path`.

## Proposed Approach

**Preferred**: add `test/support/package_root.dart` exporting `Directory packageRoot()` that resolves `package:zuraffa_codegen/pubspec.yaml` via `Isolate.resolvePackageUriSync` and returns the grandparent (the repo root; fail-closed with `StateError` if unresolved or the manifest is missing). Rewire the 5 files to use it and explicit `workingDirectory:`; replace the in-process CWD mutation in `process_manager_test.dart` with a child probe (mirroring the neighboring PATH-lookup test) so no global CWD is mutated; replace the child-script cwd print with a marker-file-in-cwd assertion. Verify: the 5 files green from the package root AND from a temp CWD (via a shim project that path-depends on the clone), `dart analyze --fatal-warnings`, format check on touched files. Full suite deferred to the merge gate (forklift#1184).

**Alternatives**: (a) inline a tiny helper per file — rejected; the issue asks for a shared helper and the 5 files share one need. (b) `Platform.script`-based root — rejected; in `dart test` the script is the runner, not the test.

**Paths likely to change**: the 5 test files + the new helper.

**Verification to run**:
- RED: original 5 from a temp CWD → CWD-dependent tests fail (evidence captured).
- GREEN: fixed 5 from the same temp CWD and from the package root → all pass.
- `dart analyze --fatal-warnings` (package-wide) and `dart format` check on touched paths.
- Sliced only (5 files); full suite deferred to the merge gate.

## Risks & Considerations

- Test-only change; no production API risk (non-goal respected). The `process_manager_test.dart` refactor changes two test mechanisms (child probe for the CWD-relative `canRun` case; marker file for the cwd-honouring case) while preserving the asserted properties — verified by GREEN from both CWDs. The marker-file approach proves the child ran in `workingDirectory` via a relative write, which is equivalent to — and non-racy vs — the former global CWD mutation.
- The issue title says 21 refs / 15 files but its named scope is 5 files / 11 refs; the other 10 files are out of scope per the brief's SCOPE rule (documented, not silently dropped).

## Open Questions

- None on the core path. The 5-vs-15 scope is resolved by the issue's own "Exact Test File Path(s)" + "Run all 5 files" acceptance text; the census is recorded above.