## Summary

Replaced the Vendure gate's obsolete Zorphy #1182 expected-failure pin with positive real-consumer assertions. Published Zorphy 3.10.1 contains the #1183 fix, so `UnionHostPatch.fromWire` now correctly returns `BoundaryOk`; the test was failing because it still required the old `/price` violation.

The generated consumer now proves:

- entity and patch decode the same `SearchResultPriceSinglePrice` and `ZfaMoney` values;
- a patch set-value encodes the foreign wire type as a map;
- the nested value survives a JSON encode/decode round-trip.

No production or generated source was changed.

## Changes

- `test/graphql/vendure_compiles_clean_test.dart`: replace the expected-failure block with nested-value and round-trip assertions; add `dart:convert`, `single_price.dart`, and `zuraffa_core.dart` imports to the generated `bin/check.dart` fixture.
- `.specify/bugs/update-vendure-patch-codec-gate/**`: issue, assessment, spec, tasks, fix/verification reports, and TDD evidence.

Assessment: `.specify/bugs/update-vendure-patch-codec-gate/assessment.md`

## Acceptance criteria

- [x] Replace the obsolete failure pin with assertions that the patch decodes the nested foreign wire type and preserves it through a patch wire round-trip.
- [x] Keep entity and patch behavior aligned for the same `hostWire` input.
- [x] `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` passes against published Zorphy 3.10.1.
- [x] The full Vendure compile/analyze gate remains green.

## Verification

- Pre-fix reproduction on fresh master `9925f44b4fde2af512f5e0d016a080e2009dd70c`: exit 1 in 53 seconds; generated check rejected `BoundaryOk<UnionHostPatch>`.
- `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` → `00:55 +1: All tests passed!`
- `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart` → `02:03 +2: All tests passed!`; full SDL compile/analyze passed at `00:56 +1`.
- `dart analyze --fatal-infos test/graphql/vendure_compiles_clean_test.dart` → `No issues found!`
- `dart format --output=none --set-exit-if-changed test/graphql/vendure_compiles_clean_test.dart` → 0 changed.
- `zfa tdd verify .specify/bugs/update-vendure-patch-codec-gate quick --no-tasks` → `PASS_WITH_GAPS`, no findings; A1/A2/A3 PROVEN, A4 NOT_APPLICABLE, all 4 criteria covered.

Mutation was not run locally. Codegen #1290 remains a separate module-size release blocker.

Closes #1291.
