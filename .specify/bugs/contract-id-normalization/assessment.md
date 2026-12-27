# Bug Assessment: normalize `zfa:` to the canonical dotted prefix in the X-Ray driver

- **Slug**: contract-id-normalization
- **Created**: 2026-12-27T05:40:00Z
- **Source**: GitHub issue arrrrny/zuraffa_codegen#1926 (already filed; this is an assessment of the existing issue, not a new report)
- **Verdict**: valid
- **Severity**: medium

## Report (verbatim or summarized)

After #1860, `ZfaFlutterXrayDriver._contractIdOf` recognizes `contract:`, `zfa:`, and `zfa.` prefixes but strips both `zfa:` and `zfa.` (`value.substring('zfa:'.length)` / `value.substring('zfa.'.length)` → `'zikzak.scorecard.root'`). Meanwhile `zuraffa_ui` (`ZfaContractMarker`) and `ZfaE2eDriver` address nodes with the canonical dotted `'zfa.'` prefix (e.g. `'zfa.zikzak.scorecard.root'`). Stripping `'zfa.'` makes `tap('zfa.zikzak.scorecard.root')` throw `StateError('no contract node ...')` and forces consumers like `zik_zak` to maintain manual `_toE2eId` / `_toRawId` shims (`zik_zak/lib/main.dart:1148-1155`).

## Symptom

A node keyed `zfa:foo.bar` or `zfa.foo.bar` resolves to the wrong contract id (`foo.bar` instead of `zfa.foo.bar`), so addressing it with the canonical `zfa.` id throws `StateError: no contract node` in the driver.

## Reproduction

1. Emit the testing entrypoint (`ZuraffaFlutterTestingEmitter().emit(...)`), or read the golden fixture `test/self_host/fixtures/testing_emit/zfa_flutter_xray_driver.dart`.
2. Call `ZfaFlutterXrayDriver._contractIdOf` on a `ValueKey('zfa:foo.bar')` / `ValueKey('zfa.foo.bar')` / `Semantics(label: 'zfa:foo.bar')`.
3. Observe: all three return `'foo.bar'`; expected `'zfa.foo.bar'` for the two `zfa.` forms, `'btn.ok'` for `contract:btn.ok`.

([NEEDS CLARIFICATION: none — the issue body and the emitter source pin the exact mapping.])

## Suspected Code Paths

- `lib/src/self_host/zuraffa_flutter_testing_xray.dart:206-250` — the `_contractIdOf` emitter template: `idFromKey` and the `Semantics` label branch each inline the prefix stripping; the `zfa.` branch wrongly returns `value.substring('zfa.'.length)`.
- `test/self_host/fixtures/testing_emit/zfa_flutter_xray_driver.dart:122-153` — the emitted golden carries the same buggy body (regenerated from the emitter).

## Root Cause Hypothesis

High confidence. The emitter's `_contractIdOf` template duplicates the prefix logic inline in two places and, in the `zfa.` branch, strips the canonical prefix it is supposed to preserve. The fix extracts one `normalizeId(String)` helper and routes both the `ValueKey` and the `Semantics` label paths through it, mapping `zfa:` → `zfa.<rest>` and `zfa.` → unchanged.

## Proposed Remediation

**Preferred**: in the emitter template, replace the inline `idFromKey` / label branches with a single local `String? normalizeId(String value)` (three branches: `contract:` → strip, `zfa:` → `'zfa.'+rest`, `zfa.` → return `value` unchanged, else `null`) and call it from both paths. Regenerate `test/self_host/fixtures/testing_emit/zfa_flutter_xray_driver.dart` from the emitter and add regression tests pinning the mapping and the shared helper.

**Alternatives**: none needed — the issue names one helper and both paths.

**Files likely to change**:
- `lib/src/self_host/zuraffa_flutter_testing_xray.dart` (emitter template)
- `test/self_host/zuraffa_flutter_testing_xray_test.dart` (regression tests)
- `test/self_host/fixtures/testing_emit/zfa_flutter_xray_driver.dart` (regenerated from the emitter, never hand-edited)

**Tests to add or update**:
- `ValueKey('zfa:foo.bar')` → `'zfa.foo.bar'`
- `ValueKey('zfa.foo.bar')` → `'zfa.foo.bar'`
- `Semantics(label: 'zfa:foo.bar')` / `(label: 'zfa.foo.bar')` → `'zfa.foo.bar'`
- `contract:btn.ok` still → `'btn.ok'`; non-prefixed → `null`
- one shared helper used by both paths

## Risks & Considerations

- The golden test pins emitted bytes; the fixture must be regenerated from the emitter (not hand-edited) or the golden fails.
- The existing xray test asserts the emitted driver contains `substring('zfa:'.length)`; the fixed helper still contains that expression, so it stays green, but its comment describes the old stripping and should be updated to the normalization.

## Open Questions

- None blocking. Scope is limited to the three named files per the issue.
