# Cycle Log: Update the Vendure patch codec gate

Append only. Newest last. Every entry's `red` block records evidence before the behavior change.

## Baseline

- suite: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'`
- result: RED in 53 seconds on fresh master `9925f44b4fde2af512f5e0d016a080e2009dd70c`; `Expected: <0> Actual: <255>` because the generated check rejects `BoundaryOk<UnionHostPatch>`.
- resolved dependencies: published `zorphy 3.10.1` and `zorphy_annotation 3.10.1`.
- evidence: `/tmp/zuraffa-codegen-1291-red.log` on the release host.
- recorded: cycle 0, before any behavior change.

## Cycle 1: A1 entity and patch decode the same nested value

- test: `test/graphql/vendure_compiles_clean_test.dart` generated `bin/check.dart`, asserting `SearchResultPriceSinglePrice` and equal `ZfaMoney` values through entity and patch codecs.
- red: the pre-change focused command failed with `Expected: <0> Actual: <255>` because the old pin rejected `BoundaryOk<UnionHostPatch>`; evidence is recorded in Baseline above.
- green: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` -> `00:55 +1: All tests passed!` (`/tmp/zuraffa-codegen-1291-green-attempt2.log`).
- refactor: removed the unused outer `dart:convert` import; the generated check retains its own import. Analyzer -> `No issues found!`.
- commit: `7feca907d73c66f800036e653c96564dc1762061` (test and TDD evidence); review-documentation follow-up pending.

## Cycle 2: A2 patch foreign-wire JSON round-trip

- test: the same generated `bin/check.dart`, constructing `UnionHostPatch(price: PatchValue.set(...))`, asserting a map encoding, then decoding after `jsonDecode(jsonEncode(...))` and checking amount `221` / currency `USD`.
- red: the pre-change focused command in Baseline failed before these positive round-trip assertions could pass; the old block explicitly threw when the patch returned `BoundaryOk` instead of the required violation.
- green: the same focused command -> `00:55 +1: All tests passed!` (`/tmp/zuraffa-codegen-1291-green-attempt2.log`). The first attempt exposed only a missing generated-fixture `dart:convert` import, corrected before this green run.
- refactor: none; assertions remain nested-value checks rather than a bare `isOk`.
- commit: `7feca907d73c66f800036e653c96564dc1762061` (test and TDD evidence); review-documentation follow-up pending.

## Cycle 3: A3 focused emitted-consumer gate

- test: `test/graphql/vendure_compiles_clean_test.dart` -> `the Vendure slice generates, compiles and decodes` against published Zorphy 3.10.1.
- red: Baseline records the same command failing in 53 seconds with `BoundaryOk<UnionHostPatch>` before the test correction.
- green: `00:55 +1: All tests passed!` (`/tmp/zuraffa-codegen-1291-green-attempt2.log`).
- refactor: `dart format --output=none --set-exit-if-changed test/graphql/vendure_compiles_clean_test.dart` -> 0 changed; `dart analyze --fatal-infos test/graphql/vendure_compiles_clean_test.dart` -> `No issues found!`.
- commit: `7feca907d73c66f800036e653c96564dc1762061` (test and TDD evidence); review-documentation follow-up pending.

## Cycle 4: A4 full Vendure compile/analyze characterization

- test: `test/graphql/vendure_compiles_clean_test.dart` -> `the full Vendure SDL slice generates, zorphy-builds and analyzes clean`.
- red: not applicable; this is a characterization baseline for behavior that must not change, not a new behavior.
- green: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart` -> `02:03 +2: All tests passed!`; the full SDL compile/analyze case passed at `00:56 +1` (`/tmp/zuraffa-codegen-1291-full-vendure.log`).
- refactor: none planned; no production source changes.
- commit: `7feca907d73c66f800036e653c96564dc1762061` (test and TDD evidence); review-documentation follow-up pending.
