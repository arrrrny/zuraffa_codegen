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
2. **Vendure / app-composition emission mismatch**:
   - `test/graphql/vendure_compiles_clean_test.dart`: `Expected contains 'reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(' / Which does not contain` (appears twice).
   - `test/self_host/` `app_composition_factory_test.dart`: same missing `'reactionBus.onSuccess<'` expectation in emitted output.
   - Verify whether any remaining `*_compiles_clean` / `emit` tests also fail deterministically (as opposed to host-load timeouts).

## Symptom

Code the generator emits for the self-hosted Flutter bridges and for the vendure/app-composition graph does not match what the checked-in expectations require: the flutter-bridges golden imports `package:zuraffa_core` but the emitted controlled widget uses `ZorphyIntentBase`, which does not resolve under that import; and the vendure/app-composition emitted output omits the `reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(` call the expectations assert.

## Reproduction

1. Clone `arrrrny/zuraffa_codegen` at `master`, `dart pub get`.
2. `dart test -j 2 test/self_host/flutter_bridges_test.dart test/self_host/flutter_bridges_compiles_clean_test.dart test/graphql/vendure_compiles_clean_test.dart test/self_host/app_composition_factory_test.dart`
3. Expected red: the flutter-bridges golden/compiles-clean pair and the vendure/app-composition `reactionBus.onSuccess<` assertions fail for the reasons above.

## Suspected Code Paths

- `lib/src/core/builder/factories/di_bootstrap_run_emitters.dart:472-480` — emits one `reactionBus.onSuccess<${inputType}, ${outputType}>(` per declared reaction; the vendure/app-composition expectations assert this string, so either the vendure graph does not reach this emitter or the expectation is stale (reproduction decides).
- `lib/src/self_host/flutter_bridges.dart:177` and `lib/src/self_host/flutter_bridge_controlled_widgets.dart:126` — emit `_zfa('ZorphyIntentBase')` for the bridge intent type; the import scope (`zuraffa_core` vs `zuraffa`) is decided elsewhere (issue points at `ZfaScope.golden` / `flutter_bridge_platform.dart`).
- `test/self_host/flutter_bridges_test.dart` (golden) and `test/self_host/flutter_bridges_compiles_clean_test.dart` — pin the flutter-bridge output and its clean compile.
- `test/graphql/vendure_compiles_clean_test.dart` and `test/self_host/app_composition_factory_test.dart` — pin the vendure/app-composition output incl. the `reactionBus.onSuccess<` assertion.

## Root Cause Hypothesis

Commit `574582ff` (#1890) switched the flutter-bridge golden/import to `package:zuraffa_core`, but `ZorphyIntentBase` is not re-exported from `zuraffa_core` on the `dev.67` line (see `arrrrny/zuraffa_core#564` re-export timing), so emitted controlled widgets using `ZorphyIntentBase` fail to resolve — a genuine emitter/import-scope mismatch, fixable here by keeping the emitted import the golden pins (or emitting the scope that resolves `ZorphyIntentBase`). Separately, the vendure/app-composition emission omits `reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(` — either a gap in the reaction emission path for that graph or a stale expectation; reproduction on the unfixed tree distinguishes the two. Confidence: high for the flutter `ZorphyIntentBase`/import mismatch (issue-pinned, reproduces deterministically), medium for the vendure drop until reproduction shows whether the emitter or the expectation is at fault.

## Proposed Remediation

Per the issue, three steps: (1) fix the flutter-bridge emission / `ZorphyIntentBase` import resolution and update `ZfaScope.golden` if the intended import changed; (2) fix the `reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(` emission or the stale expectation in `vendure_compiles_clean_test.dart` / `app_composition_factory_test.dart`; (3) re-run the affected test files and confirm zero deterministic failures.

**Files likely to change**: the flutter-bridge emitters/import-scope (`lib/src/self_host/flutter_bridges.dart`, `flutter_bridge_controlled_widgets.dart`, and the `ZfaScope`/golden the issue names) and the reaction/emission path (`lib/src/core/builder/factories/di_bootstrap_run_emitters.dart`) or the stale test expectation, plus the goldens/tests the issue names.

**Tests to add or update**: the issue's acceptance tests already are the regression tests (fail-then-pass); no new test file is required unless reproduction shows the expectation is the bug and needs a corrected expectation rather than an emitter change.

## Risks & Considerations

- Output must stay byte-deterministic (rule 3) — goldens pin the bytes; changing an import or emitted call changes goldens deliberately and must be shown in the diff.
- 100% `package:code_builder` emission, zero `StringBuffer` (rule 2) — the fix must go through the emitter, not string patching.
- Do not weaken any gate (`dart analyze --fatal-infos`, `dart format --set-exit-if-changed`, compiles-clean).
- If the `ZorphyIntentBase` non-export is an upstream `zuraffa_core` gap (#564) rather than this repo's, the fix may be externalized/blocked upstream instead of patched here.
- Commit identity: `ARRRRNY <ahmettok@gmail.com>` per the repo AGENTS.md.

## Open Questions

- Does the vendure `reactionBus.onSuccess<` drop come from the emitter or a stale expectation? (Reproduction decides.)
- Is `ZorphyIntentBase` exported from `zuraffa_core` on `dev.67`, or is #564 the upstream gap? (Needs a check against the pinned `zuraffa_core` in the clone's pubspec/lock.)