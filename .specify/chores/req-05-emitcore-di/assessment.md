# Chore Assessment: sync REQ-05 emitCoreDi scenario assertion to the actual emitter output

- **Slug**: req-05-emitcore-di
- **Created**: 2026-12-31T13:00:00Z
- **Source**: GitHub issue arrrrny/zuraffa_codegen#2590 (pasted via the forklift work-order brief; task 7471d93c-c57c-42e9-9ef9-2b71beada974)
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #2590 (label: chore, author arrrrny):

> **Failure** — `Implement issue arrrrny/zuraffa_codegen#2220` (task
> 993e5443-4f3a-4674-8edf-5d59152c6aca) completed the in-scope wiring
> (`.github/workflows/ci.yaml` example job, `release.yml` gate step,
> `example_sdk_floor_test.dart`) and pushed branch `feat/issue-2220` @
> `1ee6345c`, but acceptance #3 (`cd example && dart pub get --enforce-lockfile
> && dart format --output=none --set-exit-if-changed bin && dart analyze
> --fatal-infos && dart run`) fails deterministically on clean `origin/master`
> (`895608b2`): `example/bin/scenarios/req_01_05.dart:896` asserts `emitCoreDi`
> emits 3 files, while `lib/src/core/builder/factories/di_bootstrap_core_target.dart`
> now emits 6 (container + owner provider + split bootstrap root/part from
> #1866, + jsonl/sqlite durable storage from #1958/#2009). The scenario file is
> outside #2220's 5-file blast radius; re-running confirms determinism (exit 255
> both times).
>
> **Remediation** — Update `example/bin/scenarios/req_01_05.dart` (the REQ-05
> `emitCoreDi` assertion) to match the current 6-file emitCoreDi output (or
> derive the expected count from the emitted manifest), then re-run acceptance
> #3 on branch `feat/issue-2220` so #2220 can open its closing PR.
>
> **Acceptance criteria**
> - [ ] `cd example && dart pub get --enforce-lockfile && dart format --output=none --set-exit-if-changed bin && dart analyze --fatal-infos && dart run` exits 0 on current master (REQ-05 passes)
> - [ ] `example/bin/scenarios/req_01_05.dart` assertion matches the actual `emitCoreDi` file count (no hardcoded stale 3)
> - [ ] Re-run #2220 acceptance #3 on branch `feat/issue-2220` exits 0

## Summary

The REQ-05 scenario hardcodes the old `emitCoreDi` count (3). The emitter has
evolved since the issue was filed: the finding's "6" was already stale against
the master it cited (`895608b2`), and the current checked-out master
(`dc3b4c2c`) emits **14** files (bootstrap split into root + facade + lifecycle,
`durable_shared.dart`, and each durable backend split into 4 part files), while
the `feat/issue-2220` branch (`1ee6345c`, one file behind master) emits **13**.
This is a chore — a stale test expectation in the example scenario — not a bug:
the emitter is correct and the scenario is the stale side. The fix updates the
assertion to the actual per-branch count (14 on master, the basis of the
deliverable PR; 13 verified on `feat/issue-2220` for acceptance criterion 3).

## Constitution Check

No `.specify/constitution.md` exists. Repo law (`AGENTS.md`) applies:

- Rule 3 (deterministic output) — the change does not touch the emitter; the
  scenario assertion is updated to the verified deterministic per-branch count.
- Rule 9 (`dart analyze --fatal-infos` clean, `dart test` green on every
  commit) — the fix is validated by the acceptance #3 command (which includes
  both) before commit.
- Rule 11 (test pairing 1:1 with `lib/src`) — not applicable: no `lib/src`
  source is added or changed; the scenario is an example asset.
- No violations; no principle is contradicted.

## Affected Paths

- `example/bin/scenarios/req_01_05.dart:896` — the stale assertion
  `check(coreOps.length == 3, 'emitCoreDi emits 3 files');` — the only file
  changed in the deliverable (master-based; set to 14).
- `lib/src/core/builder/factories/di_bootstrap_core_target.dart:30`
  (`emitCoreDi`) — read-only context: returns the full core DI file set (14 on
  master, 13 on `feat/issue-2220`). Not modified.

## Proposed Approach

**Preferred**: update the assertion to the actual current count —
`check(coreOps.length == 14, 'emitCoreDi emits 14 files');` on master (the
deliverable branch). `emitCoreDi` returns a plain `List<FileOperation>` with no
separate manifest to derive the count from, so the remediation's "derive from
the manifest" option has no source here; hardcoding the verified count (with
the message stating it) is the minimal honest fix, and the scenario's existing
determinism checks (`boot1`/`boot2`, per-backend determinism) still guard the
emitter. Acceptance criterion 3 re-runs the same shape on `feat/issue-2220`,
whose actual count is 13 (one file behind master), so that scratch verification
uses 13.

**Alternatives** (optional):
- Derive the count by re-listing the emitter's contributions in the scenario —
  duplicates emitter logic and would itself go stale; rejected as more code for
  the same stale risk, and no manifest exists to derive from.

**Paths likely to change**:
- `example/bin/scenarios/req_01_05.dart` (deliverable: 14 on master)

**Verification to run**:
- RED first: the full acceptance #3 command on clean master (expected exit 255
  at `req_01_05.dart:896` with the old `== 3` assertion).
- GREEN master: the same command with `== 14` (expected exit 0).
- GREEN `feat/issue-2220`: the same command with `== 13` in a scratch worktree
  (expected exit 0) — acceptance criterion 3.

## Risks & Considerations

- The count is an exact snapshot of the emitter and has already moved 3 → 6 →
  14 as the emitter evolved; a future emitter change could shift it again. The
  scenario is a canary, so that failure mode is loud, not silent — acceptable,
  and the assertion is updated whenever it moves.
- The finding's "6" is stale against current master (14) and against
  `feat/issue-2220` (13); the assertion uses the verified actual counts, not
  the issue's stale number. This is called out in the PR body so a reviewer
  does not read 14/13 as a typo for 6.
- Acceptance criterion 3 requires verifying on `feat/issue-2220`, a separate
  branch with its own (13-file) emitter; the fix is verified there in a scratch
  worktree and is not pushed to that lane's branch (the pool owns it).

## Open Questions

- none
