# Bug Assessment: Align the bootstrap factory test with retryable disposal

- **Slug**: stale-bootstrap-dispose-contract
- **Created**: 2026-12-21T02:10:09+03:00
- **Source**: pasted full-suite failure on codegen master `b7acae8f8cb21a15b18a794d6c295981c3a1ff98`
- **Verdict**: valid; reproduced in the full suite and isolated test
- **Severity**: high (release-blocking test defect; no production behavior change proposed)

## Report (verbatim or summarized)

`dart test -j 2` on current master reports:

```text
test/core/builder/factories/di_bootstrap_factory_test.dart:
DiBootstrapSpec field propagation (review finding on #358)
the container is a scoped locator: typed services, profile child scopes and an owning dispose (#739) [E]

Expected: match 'Future<void> dispose\(\) async \{\s+if \(_disposed\) \{\s+return;\s+\}\s+_disposed = true;'
```

The emitted container instead starts disposal with `if (_disposed || _disposing) { return; } _disposing = true;`, retains failed adapters, rethrows an aggregate, and marks `_disposed = true` only after a complete drain.

## Symptom

The older bootstrap factory assertion requires the disposal shape intentionally replaced by PR #1303. The current master suite is red even though the dedicated container/runtime emitter tests pass and pin the intended retry/overlap behavior.

## Reproduction

1. Check out codegen master `b7acae8f8cb21a15b18a794d6c295981c3a1ff98` and resolve its enforced lockfile.
2. Run `dart test -j 1 test/core/builder/factories/di_bootstrap_factory_test.dart --plain-name 'the container is a scoped locator: typed services, profile child scopes and an owning dispose'`.
3. Observe the old `_disposed`-only regular expression fail against the emitted `_disposed || _disposing` guard and deferred `_disposed = true`.

## Suspected Code Paths

- `test/core/builder/factories/di_bootstrap_factory_test.dart:748-787` — stale regular expression and obsolete comment saying a failed adapter never throws.
- `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart:361-424` — current intentional container-disposal contract introduced by #1303.
- `test/core/builder/factories/di_bootstrap_container_emitters_test.dart:23-74` — dedicated tests for retryable failures and overlapping disposal.
- `test/core/builder/factories/di_bootstrap_runtime_emitters_test.dart:48-94` — dedicated tests for propagated drain failure and retry-safe teardown.

## Root Cause Hypothesis

High confidence: PR #1303, commit `53585eac`, fixed zuraffa#2540 findings by adding `_disposing`, preserving failed adapters for retry, aggregating failures, and moving `_disposed = true` until after successful teardown. It added dedicated emitter tests but did not update this older broad factory assertion. The test, not the emitter, is stale.

## Proposed Remediation

**Preferred**: Change only `di_bootstrap_factory_test.dart`. Scope the emitted source to the `ZfaContainer` class before locating its `dispose` method so the assertion cannot accidentally match the bootstrap's separate dispose method. Assert the complete current container-disposal contract: disposed/in-flight calls return; an in-flight drain is entered; adapters drain in reverse registration order; failed adapters are requeued; failures reset `_disposing`, leave `_disposed` false, and throw one aggregate; successful completion sets `_disposed`, clears `_disposing`, and clears owned registries. Preserve the existing assertions for typed lookup, parent fallback, and LIFO registration.

**Alternatives**:
- Delete the obsolete regex and rely on the dedicated tests. Rejected: this broad factory test would lose its container-dispose coverage and the regression that motivated it could return undetected here.
- Revert the emitter to set `_disposed` eagerly and swallow failures. Rejected: that restores the zuraffa#2540 defect and contradicts the dedicated tests.

**Files likely to change**:
- `test/core/builder/factories/di_bootstrap_factory_test.dart`
- `.specify/bugs/stale-bootstrap-dispose-contract/**` (workflow evidence)

**Tests to add or update**:
- Update the scoped-locator test to pin the retryable/overlap-safe disposal contract.
- Keep the dedicated container retry/overlap and runtime propagation/retry tests unchanged and run them with the whole factory file.

## Risks & Considerations

- The emitted source contains both `ZuraffaBootstrap.dispose()` and `ZfaContainer.dispose()`; an unscoped search could pin the wrong method.
- A regex that only checks the new first guard would be weaker than the old assertion and would not protect retry semantics.
- No production or generated source should change; generated output is never hand-edited.
- The full suite also reported two compile gates as `did not complete` at the 300-second wrapper timeout. They require independent reruns and must not be misreported as assertion failures without evidence.

## Open Questions

- Do the two interrupted compile gates pass when run independently with enough time? Track their result separately from this confirmed stale assertion.
