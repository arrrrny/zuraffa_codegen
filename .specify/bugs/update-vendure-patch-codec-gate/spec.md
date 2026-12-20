# Update the Vendure patch codec gate for fixed Zorphy foreign wire types

## Behavior

The real emitted-consumer gate must accept the nested foreign wire type on both the entity and patch codecs. It must prove that the patch decodes the nested value and preserves it through its own wire encode/decode round-trip. Existing union, strict-mode, recursion-guard, and compile/analyze behavior remains unchanged.

## Acceptance

- [ ] AC-1: `UnionHost.fromWire(hostWire)` and `UnionHostPatch.fromWire(hostWire)` both accept the same input, and the patch's `price.valueOrNull` decodes to the same `SearchResultPriceSinglePrice` member and nested value as the entity.
- [ ] AC-2: A patch with `price: PatchValue.set(...)` encodes the nested value as a wire map; decoding that map preserves the member and value through a JSON transport hop.
- [ ] AC-3: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` passes against published Zorphy 3.10.1.
- [ ] AC-4: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the full Vendure SDL slice generates, zorphy-builds and analyzes clean'` remains green.

## Reproduction

On unmodified master, run AC-3's command. The generated `bin/check.dart` exits 255 because the test still expects a `/price` violation even though `UnionHostPatch.fromWire(hostWire)` returns `BoundaryOk<UnionHostPatch>`.
