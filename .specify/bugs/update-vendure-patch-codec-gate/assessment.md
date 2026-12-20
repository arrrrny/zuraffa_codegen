# Bug Assessment: Update Vendure patch codec gate for fixed Zorphy foreign wire types

- **Slug**: update-vendure-patch-codec-gate
- **Created**: 2026-12-20T20:22:30Z
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1291
- **Verdict**: valid; reproduced independently on release commit `163f50dfc96251310a9768c7041fe861a188d311` and in a fresh master clone
- **Severity**: release-blocking test defect

## Report

The Vendure runtime gate still requires `UnionHostPatch.fromWire` to reject a nested foreign wire type. Zorphy PR #1183 fixed that limitation and published Zorphy 3.10.1 contains the fix, so the test now fails with `BoundaryOk<UnionHostPatch>` precisely because the dependency behaves correctly.

## Symptom

`dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` exits 1. Its generated `bin/check.dart` exits 255 after throwing that the patch codec now routes a foreign wire type.

## Reproduction

1. Resolve the codegen package on current master with published Zorphy 3.10.1.
2. Run `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'`.
3. Observe `Expected: <0>`, `Actual: <255>`, and `BoundaryOk<UnionHostPatch>` at `test/graphql/vendure_compiles_clean_test.dart:218-222`.

## Suspected Code Paths

- `test/graphql/vendure_compiles_clean_test.dart:201-223` — obsolete expected-failure assertion.
- Generated fixture `UnionHost` / `UnionHostPatch` and `SearchResultPriceGraphqlWire` — real emitted-consumer behavior under test.
- Published `zorphy 3.10.1` `lib/src/emission/polymorphic_patch_emitter/wire_stage_encode.dart` and corresponding decode path — upstream fixed behavior, not a codegen source to modify.

## Root Cause

The consumer test pins Zorphy issue #1182's former limitation. Zorphy PR #1183 merged the fix on 2026-12-19 and published 3.10.1 carries `wireElementTypes` routing through patch decode and encode. The assertion must be inverted rather than weakening or bypassing the test.

## Proposed Remediation

Replace the expected `/price` violation with positive assertions that:

1. `UnionHost.fromWire(hostWire).getOrThrow()` and `UnionHostPatch.fromWire(hostWire).getOrThrow()` both accept the same input.
2. The decoded entity and patch expose the same nested `SearchResultPriceSingleUnion` member and value.
3. `UnionHostPatch.fromWire(patch.toWire()).getOrThrow()` preserves the nested value through a patch wire round-trip.

Inspect the generated patch API from the real emitted output before naming accessors; do not hand-edit generated files. Keep all existing union, strict-mode, and recursion-guard assertions intact.

## Risks & Considerations

- A simple `isOk` assertion would not prove nested-value preservation; assert the actual decoded member/value and round-trip.
- The test's throwaway package resolves local `zorphy` through `resolvedPackageRoot`; verify it is published 3.10.1 in this fresh clone.
- Do not modify Zorphy generated output or restore the old upstream bug.
- The full Vendure compile/analyze test must remain green.

## Open Questions

- What exact generated accessors expose the patch's nested `price` value and delta state? Determine them from real emitted output during the red-green cycle.
