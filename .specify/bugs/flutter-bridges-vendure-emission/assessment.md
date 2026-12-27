# Bug Assessment: restore flutter_bridges (ZorphyIntentBase) and vendure reactionBus.onSuccess emission

- **Slug**: flutter-bridges-vendure-emission
- **Created**: 2026-12-27T04:35:00Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1922 (already tracked; no duplicate filed — the bug IS this issue and the pool task implements it)
- **Verdict**: valid
- **Severity**: high (release blocker — blocks codegen releases #1898/#1900/#1906 and downstream zuraffa#2594/#2595/#2597, zuraffa_flutter#134)

## Report (verbatim or summarized)

Issue #1922: three zuraffa_codegen release tasks cannot publish `8.0.0-dev.67` because the release gate (`dart test -j 2`) is deterministically red on `master` (`99da7433` / `73c94811`) with two pre-existing emission regressions unrelated to their release/docs changes.

Measured failures on master:

1. **Flutter-bridge emission regression** (introduced by commit `574582ff`, `#1890`):
   - `test/self_host/flutter_bridges_test.dart`: golden now emits `package:zuraffa_core` where it previously emitted `package:zuraffa`.
   - `test/self_host/flutter_bridges_compiles_clean_test.dart`: emitted `controlled_widget.dart:21` uses `ZorphyIntentBase`, which fails to resolve under the `package:zuraffa_core` import. (Passes 26/26 on `8.0.0-dev.66` / `c4f2e626`; fails deterministically on `master`.)
   - Note: check `arrrrny/zuraffa_core#564` / `8.0.0-dev.68` re-export timing — emitted code targeting `dev.67` must still resolve `ZorphyIntentBase`.
2. **Vendure / app-composition emission mismatch** (resolved by this PR — see Resolution):
   - `test/self_host/app_composition_factory_test.dart`: a stale root-only
     expectation pinned `reactionBus.onSuccess<ScrapeRunCompleted,
     ScrapeRunOutcome>(` in the root file, but the #1866 root+part split moved
     the reaction registration into `demo_app_bootstrap/lifecycle.dart`; the
     assertion now reads the part and pins the current bytes.
   - `test/graphql/vendure_compiles_clean_test.dart` does NOT assert
     `reactionBus.onSuccess<...>` and passes — the earlier claim that it fails
     on that assertion was a conflation (the string belongs to the DI-bootstrap
     and app-composition emitters, not the vendure compiles gate).
   - Verify whether any remaining `*_compiles_clean` / `emit` tests also fail deterministically (as opposed to host-load timeouts).

## Symptom

Code the generator emits for the self-hosted Flutter bridges does not match what the checked-in flutter-bridge expectations require: the flutter-bridges golden imports `package:zuraffa_core` but the emitted controlled widget uses `ZorphyIntentBase`, which does not resolve under that import. The app-composition emitted output once omitted the reaction registration from the root-only expectation, fixed by reading the #1866 part. (The vendure compiles-clean test asserts no `reactionBus.onSuccess<...>` string and passes; that claim was a conflation.)

## Reproduction

1. Clone `arrrrny/zuraffa_codegen` at `master`, `dart pub get`.
2. `dart test -j 2 test/self_host/flutter_bridges_test.dart test/self_host/flutter_bridges_compiles_clean_test.dart test/graphql/vendure_compiles_clean_test.dart test/self_host/app_composition_factory_test.dart`
3. Expected red (pre-fix tree): the flutter-bridges golden/compiles-clean pair and the app-composition root-only `reactionBus.onSuccess<` expectation fail; the vendure compiles-clean test passes (it asserts no `reactionBus.onSuccess<` string — do not reproduce a failure it never had).

## Suspected Code Paths

- `lib/src/core/builder/factories/di_bootstrap_run_emitters.dart:472-480` — emits one `reactionBus.onSuccess<${inputType}, ${outputType}>(` per declared reaction; the DI-bootstrap and app-composition assertions pin this string and pass (the kernel `di_bootstrap_factory_test` and the app-composition test, which now reads the #1866 part). The vendure compiles-clean gate asserts no such string.
- `lib/src/self_host/flutter_bridges.dart:177` and `lib/src/self_host/flutter_bridge_controlled_widgets.dart:126` — emit `_zfa('ZorphyIntentBase')` for the bridge intent type; the import scope (`zuraffa_core` vs `zuraffa`) is decided elsewhere (issue points at `ZfaScope.golden` / `flutter_bridge_platform.dart`).
- `test/self_host/flutter_bridges_test.dart` (golden) and `test/self_host/flutter_bridges_compiles_clean_test.dart` — pin the flutter-bridge output and its clean compile.
- `test/self_host/app_composition_factory_test.dart` — pins the app-composition emission incl. the reaction registration (now reading the #1866 part).
- `test/graphql/vendure_compiles_clean_test.dart` — the vendure compiles-clean gate; asserts no `reactionBus.onSuccess<` string and passes.

## Root Cause Hypothesis

Commit `574582ff` (#1890) switched the flutter-bridge golden/import to `package:zuraffa_core`, but `ZorphyIntentBase` is not re-exported from `zuraffa_core` on the `dev.67` line (see `arrrrny/zuraffa_core#564` re-export timing), so emitted controlled widgets using `ZorphyIntentBase` fail to resolve — a genuine emitter/import-scope mismatch, fixable here by keeping the emitted import the golden pins (or emitting the scope that resolves `ZorphyIntentBase`). Separately, the app-composition test's stale root-only `reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(` expectation was the failure (the #1866 split moved the reaction registration into `demo_app_bootstrap/lifecycle.dart`); the vendure compiles-clean test never asserted that string and was not red. Fixed by this PR (the test now reads the part; the vendure test is untouched). Confidence: high for the flutter `ZorphyIntentBase`/import mismatch (issue-pinned, reproduces deterministically); the app-composition expectation is now corrected by this PR.

## Proposed Remediation

Per the issue, three steps: (1) fix the flutter-bridge emission / `ZorphyIntentBase` import resolution and update `ZfaScope.golden` if the intended import changed — done by this PR (the emitters target the umbrella `zuraffa` barrel); (2) the app-composition root-only `reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(` expectation was stale (the #1866 split moved the registration into `demo_app_bootstrap/lifecycle.dart`) and is corrected by this PR — the vendure compiles-clean test asserted no such string and is untouched; (3) re-run the affected test files and confirm zero deterministic failures — green on this branch (26/39/26/23 across suites plus vendure 2, per the review).

**Files likely to change**: the flutter-bridge emitters/import-scope (`lib/src/self_host/flutter_bridges.dart`, `flutter_bridge_controlled_widgets.dart`, and the `ZfaScope`/golden the issue names) and the reaction/emission path (`lib/src/core/builder/factories/di_bootstrap_run_emitters.dart`) or the stale test expectation, plus the goldens/tests the issue names.

**Tests to add or update**: the issue's acceptance tests already are the regression tests (fail-then-pass); no new test file is required unless reproduction shows the expectation is the bug and needs a corrected expectation rather than an emitter change.

## Risks & Considerations

- Output must stay byte-deterministic (rule 3) — goldens pin the bytes; changing an import or emitted call changes goldens deliberately and must be shown in the diff.
- 100% `package:code_builder` emission, zero `StringBuffer` (rule 2) — the fix must go through the emitter, not string patching.
- Do not weaken any gate (`dart analyze --fatal-infos`, `dart format --set-exit-if-changed`, compiles-clean).
- If the `ZorphyIntentBase` non-export is an upstream `zuraffa_core` gap (#564) rather than this repo's, the fix may be externalized/blocked upstream instead of patched here.
- Commit identity: `ARRRRNY <ahmettok@gmail.com>` per the repo AGENTS.md.

## Open Questions

- Does the app-composition `reactionBus.onSuccess<` drop come from the emitter or a stale expectation? (Resolved: stale root-only expectation — the #1866 split moved the registration into the part; fixed by this PR. The vendure compiles-clean test never asserted the string and was never red.)
- Is `ZorphyIntentBase` exported from `zuraffa_core` on `dev.67`, or is #564 the upstream gap? (Needs a check against the pinned `zuraffa_core` in the clone's pubspec/lock.)