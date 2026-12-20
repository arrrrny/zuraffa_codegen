# Bug Verification: Update the Vendure patch codec gate for fixed Zorphy foreign wire types

- **Slug**: update-vendure-patch-codec-gate
- **Tested**: 2026-12-20T20:31:30Z
- **Assessment**: ./assessment.md
- **Fix**: ./fix.md
- **Result**: verified
- **TDD verification**: ./tdd/verification.md

## Summary

The original symptom no longer reproduces. The real emitted consumer now proves that entity and patch decode the same nested foreign wire value and that a patch preserves a changed value through a JSON round-trip. Both Vendure tests, formatting, analysis, and the deterministic TDD audit pass; no regression was found in the affected file.

## Checks Performed

| Check | Command / Action | Result | Notes |
|-------|------------------|--------|-------|
| Reproduction (post-fix) | `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` | pass | Original `BoundaryOk` failure is gone; nested values and round-trip pass. |
| New / updated tests | Same focused emitted-consumer command | pass | `00:55 +1: All tests passed!`. |
| Regression suite | `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart` | pass | `02:03 +2: All tests passed!`, including full SDL compile/analyze. |
| Lint / type-check | `dart analyze --fatal-infos test/graphql/vendure_compiles_clean_test.dart` | pass | `No issues found!`. |
| Format | `dart format --output=none --set-exit-if-changed test/graphql/vendure_compiles_clean_test.dart` | pass | 0 changed. |
| TDD audit | `zfa tdd verify .specify/bugs/update-vendure-patch-codec-gate quick --no-tasks` | pass with gaps | `PASS_WITH_GAPS`; no findings, all 4 criteria covered. |

## Output Excerpts

- Focused reproduction: `00:55 +1: All tests passed!`
- Full Vendure file: `00:56 +1: the full Vendure SDL slice generates, zorphy-builds and analyzes clean`; `02:03 +2: All tests passed!`
- Analyzer: `No issues found!`
- Audit: `PASS_WITH_GAPS: no blocking findings; some evidence is weak`

## Residual Risks

- Mutation was not run locally; hosted CI remains responsible for the mutation gate.
- The TDD audit's gaps are unmeasured mutation and uncommitted history at audit time; the actual test commands were run independently and are quoted above.
- Codegen #1290 remains a separate module-size release blocker; this verification covers only #1291.

## Recommendation

Proceed with pool review of the #1291 PR. Do not publish codegen until #1290 is also resolved and the complete suite is green.
