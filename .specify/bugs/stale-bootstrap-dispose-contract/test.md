# Bug Test: Align the bootstrap factory test with retryable disposal

- **Slug**: stale-bootstrap-dispose-contract
- **Tested**: 2026-12-21T02:12:41+03:00
- **Fix**: ./fix.md
- **Status**: verified
- **TDD verdict**: PASS_WITH_GAPS; no findings; A1–A4 PROVEN, A5/A6 NOT_APPLICABLE; 6/6 criteria covered

## Reproduction after fix

`dart test -j 1 test/core/builder/factories/di_bootstrap_factory_test.dart --plain-name 'the container is a scoped locator: typed services, profile child scopes and an owning dispose'` → `00:00 +1: All tests passed!`.

## Regression checks

| Check | Result |
| --- | --- |
| Factory + container-emitter + runtime-emitter files | 30/30 passed |
| Previously interrupted plugin compile gates | 16/16 passed independently |
| Format `--set-exit-if-changed` | 0 changed |
| Fatal-infos analysis | No issues found |
| `zfa tdd verify … quick --no-tasks` | PASS_WITH_GAPS, no findings |

No production or generated source changed. The auditor reads evidence and does not execute the suite; the suite results above come from the actual commands. Mutation was not run locally.

## Remaining validation

Run the complete master suite after the pool merges the PR, without the 300-second external wrapper that interrupted two compile gates in the first run.
