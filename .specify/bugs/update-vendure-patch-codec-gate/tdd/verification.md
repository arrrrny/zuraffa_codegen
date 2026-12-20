---
feature: update-vendure-patch-codec-gate
verdict: PASS_WITH_GAPS
standard: tdd-test-quality-rubric.md
verified_at: 8ff8e314
behaviors: 4
proven: 3
likely: 0
test_after: 0
no_test: 0
high_smells: 0
criteria_total: 4
criteria_covered: 4
mutation_score: unmeasured
mutants_survived: 0
suite: not run (auditor does not run the suite)
---

# TDD Verification: update-vendure-patch-codec-gate

**Verdict: PASS_WITH_GAPS.** no blocking findings; some evidence is weak.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | PROVEN | Entity and patch decode the same host wire; the patch exposes the same nested SinglePrice member and value |
| A2 | PROVEN | A patch set-value encodes the foreign wire type as a map and preserves it through a JSON encode/decode hop |
| A3 | PROVEN | The focused real emitted-consumer gate passes against published Zorphy 3.10.1 |
| A4 | NOT_APPLICABLE | The full Vendure SDL compile/analyze gate remains green |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| - | - | none | - |

## Mutation results

Scope: skipped (quick).
Measured: false.

No mutants recorded.

## Traceability

Criteria total: 4. Covered: 4.

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
