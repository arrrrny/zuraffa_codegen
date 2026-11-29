---
feature: sample-feature
verdict: PASS_WITH_GAPS
standard: tdd-test-quality-rubric.md
verified_at: deadbeef
behaviors: 3
proven: 0
likely: 3
test_after: 0
no_test: 0
high_smells: 0
criteria_total: 2
criteria_covered: 2
mutation_score: unmeasured
mutants_survived: 0
suite: not run (auditor does not run the suite)
---

# TDD Verification: sample-feature

**Verdict: PASS_WITH_GAPS.** no blocking findings; some evidence is weak.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | LIKELY | A signed-in user sees only their own orders |
| A2 | LIKELY | An expired session is rejected with a 401 |
| U1 | LIKELY | Filters orders to the requesting user id |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| - | - | none | - |

## Mutation results

Scope: skipped (quick).
Measured: false.

No mutants recorded.

## Traceability

Criteria total: 2. Covered: 2.

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
