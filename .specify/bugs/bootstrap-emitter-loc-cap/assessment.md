# Bug Assessment: bootstrap emitter emits zuraffa_core root at 461 LOC, over the 450-LOC cap

- **Slug**: bootstrap-emitter-loc-cap
- **Created**: 2026-12-28T17:05:00Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/2020 (consumer: arrrrny/zuraffa_core#575)
- **Verdict**: valid
- **Severity**: medium — a build-output cap violation in the generated zuraffa_core DI root; no runtime breakage, but it blocks the consumer from meeting its ≤450-LOC-per-file rule and its ≤600-LOC-per-lib rule.

## Report (verbatim or summarized)

Re-emitting the zuraffa_core DI set with zuraffa_codegen 8.0.0-dev.70 (and
master) reproduces `lib/src/di/zuraffa_bootstrap.dart` at 461 LOC (its part
`zuraffa_bootstrap/lifecycle.dart` is 414 LOC). zuraffa_core#575 requires every
emitted file in `lib/src/di/` to be ≤450 LOC, so the 461-LOC root fails the
cap. Measured on master: re-emitting zuraffa_core's DI with the unfixed tool
reproduces the root byte-identically at 461 LOC (only the two sibling files
`process_idempotency_owner_provider.dart` / `zfa_container.dart` differ, the
known #2009 WORKAROUND drop and container hygiene).

## Symptom

The bootstrap emitter's root+part split (#1866) moved the `run` BODY into
`lifecycle.dart` but left the `ZuraffaBootstrap` facade CLASS (~420 LOC) in the
root. The root is therefore 461 LOC — over the 450 cap — while its largest
cohesive chunk (the facade class) sits alone in it.

## Reproduction

1. Clone `arrrrny/zuraffa_codegen` (master, `c29e6e47`), `dart pub get`.
2. Clone `arrrrny/zuraffa_core` (pristine) and run
   `dart run tool/gen_core_di.dart <core-checkout> 8.0.0-dev.70`.
3. `wc -l lib/src/di/zuraffa_bootstrap.dart` → **461** (over the 450 cap);
   the root contains `final class ZuraffaBootstrap` (~lines 19–438, ~420 LOC)
   plus `final class ZfaStartupReport` (~22 LOC) and the header/imports (~18).
   The unfixed emit is byte-identical to zuraffa_core's checked-in root except
   the two known sibling files.

## Suspected Code Paths

- `lib/src/core/builder/factories/di_bootstrap_core_emitters.dart` —
  `_bootstrapLibrary` (root body = `_buildClass` facade + optional module/
  container + `_startupReportClass`) and `emitBootstrapFiles` (root + one
  `lifecycle.dart` part). The facade class is built by
  `_buildClass` in `di_bootstrap_core_emitters_builders.dart:207`.
- `tool/gen_core_di.dart` — the re-emit driver (`DiBootstrapFactory.emitCoreDi`).
- Consumer cap: `arrrrny/zuraffa_core#575` (≤450 LOC per `lib/src/di/` file).

## Root Cause Hypothesis

The #1866 split hoisted only the `run` BODY (`_runBootstrap`) into
`lifecycle.dart`; the `ZuraffaBootstrap` facade CLASS stayed in the root. For
the real zuraffa_core target the facade class is ~420 LOC, so the root totals
461 — over the 450 cap. High confidence.

## Proposed Remediation

Move the `ZuraffaBootstrap` facade class (the root's largest cohesive chunk)
into an additional part file `lib/src/di/zuraffa_bootstrap/facade.dart`, leaving
the root with only the header/imports, the part directives, the optional
module/container classes and `ZfaStartupReport` (~40 LOC for the real target).
The facade part is library-internal (`part of` the root), so the public API is
unchanged; `run` still forwards to the lifecycle part's `_runBootstrap`. The
single-file view (`emitBootstrap`) is untouched (golden-pinned). Then re-emit
zuraffa_core with the fixed build and release zuraffa_codegen.

**Files likely to change**:
- `lib/src/core/builder/factories/di_bootstrap_core_emitters.dart` (root body,
  new facade part, `emitBootstrapFiles` map, part-path helpers).
- `test/core/builder/factories/di_bootstrap_core_emitters_test.dart` (update the
  #1866 structure assertion; add a fail-before/pass-after regression asserting
  the real `emitCoreDi` root ≤450 with the facade in its own part).
- `test/core/builder/factories/di_bootstrap_self_host_test.dart` (update the
  sorted-path list and the golden split test to the 3-file bootstrap; gather
  the facade class from the new part).

**Tests to add or update**:
- Regression: `emitCoreDi(coreVersion: '8.0.0-dev.70')` → root ≤450 LOC, root
  does not declare `ZuraffaBootstrap`, facade part does. Fails at 461 before,
  passes after.
- Updated #1866/self-host golden structure assertions (facade in its own part).

## Risks & Considerations

- The facade class references `ZfaStartupReport` (kept in the root) and calls
  the lifecycle part's `_runBootstrap` — cross-part references within one
  library are legal; the compiles-clean gate and `dart analyze` verify.
- The single-file view must stay byte-identical (golden-pinned); only the split
  path changes.
- The fixture `_spec()` has a larger facade (~689) than the real target
  (~420); the 450 cap is asserted on the real `emitCoreDi` emission, not the
  synthetic fixture.

## Open Questions

- None blocking. The release (`zuraffa_codegen` 8.0.0-dev.NN) and the zuraffa_core
  re-emit PR (closing #575) are the downstream steps after the fix PR merges.