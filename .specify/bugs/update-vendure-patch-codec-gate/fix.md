# Bug Fix: Update the Vendure patch codec gate for fixed Zorphy foreign wire types

- **Slug**: update-vendure-patch-codec-gate
- **Fixed**: 2026-12-20T20:29:47Z
- **Assessment**: ./assessment.md
- **Status**: applied
- **TDD artifacts**: ./tdd/test-list.md, ./tdd/cycle-log.md, ./tdd/verification.md

## Summary

Replaced the Vendure gate's obsolete Zorphy #1182 expected-failure pin with positive real-consumer assertions. The entity and patch now must decode the same nested `SinglePrice` / `ZfaMoney`, and a patch set-value must survive a JSON wire round-trip. No production or generated source was changed.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/graphql/vendure_compiles_clean_test.dart` | modified | Decode entity/patch values, compare them, assert map encoding, and prove a patch JSON round-trip. Add imports only to the generated `bin/check.dart`. |
| `.specify/bugs/update-vendure-patch-codec-gate/**` | added | Fetched issue, confirmed assessment, spec, tasks, and TDD evidence. |

## Tests Added or Updated

- `test/graphql/vendure_compiles_clean_test.dart` → `the Vendure slice generates, compiles and decodes`: proves entity/patch nested-value alignment and patch encode/decode preservation through JSON.

## Local Verification

- Pre-fix reproduction on fresh master `9925f44b4fde2af512f5e0d016a080e2009dd70c` → exit 1 in 53 seconds; generated check rejected `BoundaryOk<UnionHostPatch>` (`/tmp/zuraffa-codegen-1291-red.log`).
- First post-fix attempt → exposed a missing `dart:convert` import in generated `bin/check.dart`; added it to the fixture template.
- `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` → `00:55 +1: All tests passed!` (`/tmp/zuraffa-codegen-1291-green-attempt2.log`).
- `dart format --output=none --set-exit-if-changed test/graphql/vendure_compiles_clean_test.dart` → 0 changed.
- `dart analyze --fatal-infos test/graphql/vendure_compiles_clean_test.dart` → `No issues found!` (`/tmp/zuraffa-codegen-1291-analyze-final.log`).
- `zfa tdd verify .specify/bugs/update-vendure-patch-codec-gate quick --no-tasks` → `PASS_WITH_GAPS`, no findings; A1/A2/A3 PROVEN, A4 NOT_APPLICABLE, all 4 criteria covered.
- `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart` → `02:03 +2: All tests passed!`; full SDL compile/analyze passed (`/tmp/zuraffa-codegen-1291-full-vendure.log`).

## Deviations from Assessment

- The installed `speckit-tdd-plan` / `speckit-tdd-run` skills still delegate to `zfa tdd plan/run`, but published `zfa 8.0.0-dev.55` intentionally exposes only `tdd verify` after `arrrrny/zuraffa#2169`. The actual red→green loop and deterministic verifier were completed with the repository's established evidence format; the stale skill delegation is recorded as a follow-up rather than treated as a missing Zorphy/codegen feature.
- The first generated-check compile failure was a fixture import omission, corrected without changing the new assertions.

## Follow-ups

- Correct the stale TDD skill wrappers through the skills source-of-truth flow.
- Let the pool review and merge the PR; do not publish codegen until #1290 and this fix are both resolved and the full suite is green.
