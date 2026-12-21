# Cycle Log: Align the bootstrap factory test with retryable disposal

Append only. Newest last. Every entry's `red` block records evidence before the behavior change.

## Baseline

- suite: `dart test -j 1 test/core/builder/factories/di_bootstrap_factory_test.dart --plain-name 'the container is a scoped locator: typed services, profile child scopes and an owning dispose'`
- result: RED in 4 seconds on master `b7acae8f8cb21a15b18a794d6c295981c3a1ff98`; the old regex expects `if (_disposed) ... _disposed = true`, while the emitted container uses the intentional retryable contract.
- evidence: `/tmp/zuraffa-codegen-1315-red.log` on the release host.
- related compile gates: `dart test -j 2 test/plugins/compiles_clean_test.dart test/plugins/controller/controller_compiles_clean_test.dart` -> 16/16 passed independently; their earlier `did not complete` markers came from the 300-second wrapper.
- recorded: cycle 0, before any test correction.

## Engine deviation

`zfa --version` reports `zuraffa_codegen 8.0.0-dev.56` and `.zfa.json` exists, but this installed CLI exposes only `zfa tdd verify`; `zfa tdd plan` exits 2 with `Could not find a subcommand named "plan"`, and `zfa tdd run ... --timeout 25` exits 2 with `Could not find an option named "--timeout"`. The red-green evidence is therefore recorded manually in the repository's established format, as in the prior `update-vendure-patch-codec-gate` bug cycle; `zfa tdd verify` remains the final audit.

## Cycle 1: A1 container-specific disposal source

- test: parse the emitted library, select the `ZfaContainer` class, then select its `dispose` method before reading disposal statements.
- red: Baseline records the focused test failing against the old unscoped regex before the correction; evidence `/tmp/zuraffa-codegen-1315-red.log`.
- green: the focused corrected test -> `00:00 +1: All tests passed!`.
- refactor: none; AST selection prevents the bootstrap's separate dispose method from satisfying this behavior.

## Cycle 2: A2 guard and reverse-order drain

- test: assert the `_disposed || _disposing` guard precedes `_disposing = true`, which precedes the `_storeAdapterDisposals.reversed` drain and `await adapter.dispose()`.
- red: Baseline records the same focused test failing before these assertions replaced the obsolete `_disposed`-only regex.
- green: the focused corrected test -> `00:00 +1: All tests passed!`.
- refactor: none; dedicated overlap and LIFO tests remain unchanged.

## Cycle 3: A3 retryable aggregate failure

- test: assert adapter/error collection, `failed.reversed` requeue, failure branch, `_disposing = false`, then `throw StateError`; assert no `_disposed = true` occurs inside that failure branch.
- red: Baseline records the focused test failing before these assertions replaced the obsolete eager-disposal regex.
- green: the focused corrected test -> `00:00 +1: All tests passed!`.
- refactor: none; the dedicated failed-adapter retry test remains unchanged.

## Cycle 4: A4 successful completion and cleanup

- test: assert `_disposed = true` follows the aggregate throw, then `_disposing = false`, `_storeAdapters.clear()`, `_syncOutboxes.clear()`, and `_services.clear()` in order.
- red: Baseline records the focused test failing before these assertions replaced the obsolete eager-disposal regex.
- green: the focused corrected test -> `00:00 +1: All tests passed!`.
- refactor: `dart format` normalized line wrapping; the corrected test remained green.

## Cycle 5: A5 related-suite characterization

- test: run the complete factory, container-emitter, and runtime-emitter files, plus the two compile gates interrupted by the earlier wrapper.
- red: not applicable; this is a characterization baseline for behavior that must not change. The confirmed pre-fix failure is recorded in Baseline.
- green: related disposal suites -> `00:02 +30: All tests passed!` (`/tmp/zuraffa-codegen-1315-related.log`); interrupted compile gates -> `00:15 +16: All tests passed!`.
- refactor: none; no production source changed.

## Cycle 6: A6 static-gate characterization

- test: run format with `--set-exit-if-changed`, fatal-infos analysis, and the deterministic TDD evidence audit.
- red: not applicable; these are static characterization gates. The initial evidence audit correctly rejected malformed path/cycle records, which were corrected without changing test assertions.
- green: format -> 0 changed; analyzer -> `No issues found!`; final audit result is recorded in `tdd/verification.md`.
- refactor: none.
