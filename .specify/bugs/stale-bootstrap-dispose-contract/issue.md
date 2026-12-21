# Bug Issue: Align the bootstrap factory test with retryable disposal

- **Slug**: stale-bootstrap-dispose-contract
- **Filed**: 2026-12-21T02:10:09+03:00
- **Issue**: 1315
- **URL**: https://github.com/arrrrny/zuraffa_codegen/issues/1315
- **State**: open
- **Severity**: high (release-blocking test defect)
- **Labels**: bug

## Body

See `assessment.md`: current master `b7acae8f` fails the scoped-locator factory test because its regex still requires the pre-#1303 eager `_disposed` shape. PR #1303 intentionally introduced overlap protection, aggregate failure propagation, failed-adapter retry, and deferred `_disposed`. Update only the stale test to pin that complete contract; do not change the emitter or weaken the dedicated retry tests.

## Acceptance criteria

- [ ] Scope the assertion to `ZfaContainer.dispose`, not the bootstrap's separate dispose method.
- [ ] Pin disposed/overlapping no-op behavior, reverse-order draining, failed-adapter requeue and aggregate throw, retryability, and successful completion state.
- [ ] Keep dedicated container/runtime disposal tests unchanged and green.
- [ ] Run the full bootstrap factory file, format, fatal-infos analysis, and TDD evidence audit.
- [ ] Separately rerun the two compile gates interrupted by the 300-second wrapper; do not classify them without results.
