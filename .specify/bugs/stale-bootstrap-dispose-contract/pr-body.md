## Summary

Updates the stale bootstrap factory assertion to match the retryable container-disposal contract intentionally introduced by #1303. The test now selects `ZfaContainer.dispose` through the AST and proves:

- disposed and overlapping calls return before a new drain;
- accepted adapters drain in reverse registration order;
- failed adapters and errors are collected, failed adapters are requeued, and the aggregate throw leaves the container retryable;
- successful completion marks `_disposed`, clears `_disposing`, and clears owned registries in order.

No production or generated source changed. The dedicated container/runtime disposal tests remain unchanged.

## Root cause

PR #1303 (`53585eac`) fixed the zuraffa#2540 disposal findings and added dedicated emitter tests, but the older broad factory assertion still required eager `_disposed = true` and claimed adapter failures never throw. Current master `b7acae8f` was therefore red on a stale expectation.

## Verification

- Pre-fix focused reproduction on `b7acae8f`: failed in 4 seconds with the old `_disposed`-only regex.
- Corrected focused test: 1/1 passed.
- Factory + container-emitter + runtime-emitter suites: 30/30 passed.
- Previously wrapper-interrupted plugin compile gates: 16/16 passed independently.
- Format: 0 changed; fatal-infos analysis: no issues.
- Feature TDD audit: `PASS_WITH_GAPS`, no findings; A1–A4 PROVEN, A5/A6 NOT_APPLICABLE, 6/6 criteria covered.
- Branch TDD audit: PASS; no `lib/` behavior changes. It is rerun on every pushed head and the exact result is reported on the PR.

The installed `zfa 8.0.0-dev.56` exposes only `tdd verify`; `tdd plan` and `tdd run` are unavailable. The red→green evidence uses the repository's established manual cycle format, with the deviation recorded in `fix.md`.

The complete master suite still needs a post-merge run without the 300-second external wrapper that interrupted two compile gates in the first run.

Closes #1315
