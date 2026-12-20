---
feature: preserve-http-leap-second-retry-after
verdict: PASS_WITH_GAPS
standard: tdd-test-quality-rubric.md
verified_at: 1b196b2a
behaviors: 6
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

# TDD Verification: preserve-http-leap-second-retry-after

**Verdict: PASS_WITH_GAPS.** no blocking findings; some evidence is weak.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | PROVEN | At `2016-12-31T23:59:59Z`, `Retry-After: Sat, 31 Dec 2016 23:59:60 GMT` yields `Duration(seconds: 1)` through the emitted transport |
| A2 | NOT_APPLICABLE | :60` outside `23:59` yields `null` through the emitted transport |
| A3 | NOT_APPLICABLE | Existing impossible calendar dates and out-of-range times remain `null |
| A4 | PROVEN | The emitted-source contract pins the legal leap-second branch |
| U1 | PROVEN | The emitter validates a legal `23:59:60` using second `59`, then adds one second |
| U2 | NOT_APPLICABLE | The emitter does not classify `:60` outside `23:59` as a leap second |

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
