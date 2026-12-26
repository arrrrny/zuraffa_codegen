# Chore Assessment: standardize zuraffa_ci (dep, reusable-dart)

- **Slug**: zuraffa-ci-standardization
- **Created**: 2026-12-26T00:00:00Z
- **Source**: pasted text — arrrrny/zuraffa_codegen issue #1859 (REQUEUE)
- **Verdict**: in scope
- **Size**: small

## Report

Issue #1859 (chore, audited 2026-12-25) asks to bring zuraffa_codegen onto the
standardized `zuraffa_ci ^1.5.7` local + hosted CI contract in 1 PR: add the
dev_dependency, wire `.github/workflows/ci.yaml` to call
`arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml` pinned to a full
commit SHA, and verify with `scripts/local_ci.sh --dry-run` +
`zci version --satisfies "^1.5.7"`.

This run found a REQUEUE: the remote `feat/issue-1859` branch already carried a
prior lane's AC1-3 implementation (`7ccd39ba`, `7838e220`) with AC4 noted
"blocked upstream #224". Upstream **#224 is CLOSED** ("reusable-dart: add
coverage job + configurable test timeout") and **#1892 (which blocked #1859) is
MERGED**, so AC4 is unblocked. The prior lane's branch had two defects vs the
repo's own gates: (1) it renamed the repo coverage job `verify`→`coverage`,
breaking `fast_pr_ci_test` (which expects a `verify` job with the budget,
coverage-once + upload, and mutation-pr using it); and (2) it pinned the
reusable workflow to the #224 fix commit `f86164b317` instead of a current
master SHA. Both were fixed on the branch.

## Summary

Add `zuraffa_ci: ^1.5.7` to `dev_dependencies` and make CI call the shared
`reusable-dart.yml` gate (pinned to current master `2fc6960`, which carries the
#224 `test-timeout`/`coverage-min` inputs; v1.5.7 hardcodes a 20-minute test cap
that kills this package's ~240m full suite), while preserving every
repo-specific gate (coverage floor, `pr-coverage` artifact for `mutation-pr`,
example lock-drift, mutation shards, proof, tdd-verify, consumer-fixtures,
zorphy-parts, snippets).

## Constitution Check

No `.specify/constitution.md`. AGENTS.md rules respected: `dart analyze
--fatal-infos` clean, `dart test -j 2` green, commit identity pinned
(`ARRRRNY <ahmettok@gmail.com>`), no generated-file edits, no gate widening,
no force-push.

## Affected Paths

- `pubspec.yaml` — `zuraffa_ci: ^1.5.7` under `dev_dependencies` (hosted; no path override).
- `pubspec.lock` — zuraffa_ci 1.5.9 from pub, `source: hosted`, no path leak.
- `.github/workflows/ci.yaml` — `standard` job = reusable-dart call @2fc6960
  (manifest-profile kernel, test-timeout 300, test-concurrency 2, coverage-min 0);
  `verify` = repo coverage floor + pr-coverage artifact + example lock-drift
  (kept named `verify` so `fast_pr_ci_test` and the ratchet anchor hold);
  `mutation-pr needs: verify`. Other jobs untouched.

## Proposed Approach (final, on the requeue branch)

The prior lane's `standard` (reusable) + `coverage`→renamed `verify` split was
adopted; two minimal fixes applied: restore the job id `verify` (so
`fast_pr_ci_test` and the ratchet anchor pass) and pin the reusable workflow to
current master `2fc6960` per the issue's "v1.5.7 (or current master)". The
floor is enforced once, in `verify` (via `check_coverage.sh --min`);
`standard` uses `coverage-min: 0` so it is not double-enforced (the reusable
workflow does not emit the `pr-coverage` artifact `mutation-pr` consumes).

**Why 2 suites**: the repo's `coverage_floor_ratchet_test` requires a live
`run: bash scripts/check_coverage.sh --min "$(cat coverage-floor.txt)"` line in
`ci.yaml` (a suite), and a job cannot be both a reusable call and a step, and
the reusable workflow does not emit `pr-coverage`. So the repo coverage/artifact/
example gate stays in `verify` (1 suite) and the standardized standard gate is
`standard` (1 suite), in parallel (wall-time neutral, ~2x CI minutes). A
zuraffa_ci that emitted `pr-coverage` would let the reusable own the suite and
collapse this to one (follow-up, out of scope).

**Verification**: `bash scripts/local_ci.sh --dry-run` exits 0 and prints the
standardized plan (`standard__analyze/test` + `verify`); `dart run
zuraffa_ci:zci version --satisfies "^1.5.7"` exits 0; `dart analyze` clean;
42/42 slice tests pass (including `fast_pr_ci_test` and
`coverage_floor_ratchet_test`). Full lib suite deferred to the merge gate (§5:
the merge task is the whole-suite owner).

## Risks & Considerations

- The reusable workflow does not emit `pr-coverage`, so `mutation-pr`'s artifact
  dependency stays on the repo `verify` job (unchanged).
- Pin is current master `2fc6960` (issue-literal); #224 closed means the
  `test-timeout`/`coverage-min` inputs are in master.
- 2 suites in parallel (forced by the ratchet test + the reusable call).

## Open Questions

- None blocking. Follow-up (out of scope): zuraffa_ci emitting `pr-coverage`
  would let the reusable own the single suite.
