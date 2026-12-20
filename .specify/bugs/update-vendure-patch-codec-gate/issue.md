# Bug Issue: Update Vendure patch codec gate for fixed Zorphy foreign wire types

- **Slug**: update-vendure-patch-codec-gate
- **Fetched**: 2026-12-20T20:22:30Z
- **Issue**: 1291
- **URL**: https://github.com/arrrrny/zuraffa_codegen/issues/1291
- **State**: open
- **Severity**: unknown
- **Author**: arrrrny
- **Labels**: bug

## Body

## What happened

The `zuraffa_codegen 8.0.0-dev.55` post-publish suite fails `test/graphql/vendure_compiles_clean_test.dart`: `the Vendure slice generates, compiles and decodes`.

```text
Expected: <0>
Actual: <255>
Bad state: the patch codec now routes a foreign wire type (remove the pin), or fails differently: Instance of 'BoundaryOk<UnionHostPatch>' (arrrrny/zorphy#1182)
```

## Root cause

The test still pins the old Zorphy limitation at `test/graphql/vendure_compiles_clean_test.dart:201-223`: `UnionHostPatch.fromWire(hostWire)` must return a `/price` violation for a foreign wire type.

`arrrrny/zorphy#1182` was fixed by merged PR `arrrrny/zorphy#1183` (merge commit `96c79510f87770e254937dcf1ba8b03fb338ee79`). Published `zorphy 3.10.1` contains that fix: `wire_stage_encode.dart` routes `wireTypes` through `toWire()`, and the corresponding decode path routes them through `fromWire`. The resolved codegen package config uses `zorphy 3.10.1` and `zorphy_annotation 3.10.1`.

The codegen test therefore rejects the corrected behavior rather than detecting a new generator regression.

## Acceptance criteria

- [ ] Replace the obsolete failure pin with assertions that the patch decodes the nested foreign wire type and preserves it through a patch wire round-trip.
- [ ] Keep entity and patch behavior aligned for the same `hostWire` input.
- [ ] `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'` passes against published Zorphy 3.10.1.
- [ ] The full Vendure compile/analyze gate remains green.

## Evidence

- Published release commit: `163f50dfc96251310a9768c7041fe861a188d311` (`8.0.0-dev.55`).
- Full-suite log: `/tmp/zuraffa-codegen-dev55-postpublish-full-test.log` on the release host.
- Isolated reproduction command: `dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'`.
- Upstream fix: https://github.com/arrrrny/zorphy/pull/1183

## Comments

**arrrrny** (2026-12-20T20:19:43Z): Isolated reproduction confirmed on release commit `163f50dfc96251310a9768c7041fe861a188d311`:

```text
dart test -j 2 test/graphql/vendure_compiles_clean_test.dart --plain-name 'the Vendure slice generates, compiles and decodes'
00:55 +0 -1: Some tests failed.
Bad state: the patch codec now routes a foreign wire type ... Instance of 'BoundaryOk<UnionHostPatch>'
```

The resolved fixture uses published `zorphy 3.10.1` and `zorphy_annotation 3.10.1`.

**arrrrny** (2026-12-20T20:22:26Z): Forklift marked task `62b9d0e4-9342-439e-a7a7-1dbdda53ef4c` in flight on lane `i9`.
