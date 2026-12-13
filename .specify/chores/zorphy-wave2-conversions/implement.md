# Chore Implementation: Convert Wave 2 tree/AST/hygiene specs to Zorphy archetypes

- **Slug**: zorphy-wave2-conversions
- **Implemented**: 2026-12-13
- **Assessment**: ./assessment.md
- **Status**: applied

## Summary

Converted 16 of the issue's 20 Wave 2 targets across 6 libraries from
hand-written classes to Zorphy v3 `@ZorphyValue` archetypes, so recursive
`copyWith`, structural `==`/`hashCode`, patch, lenses and wire codecs are
generated instead of hand-maintained. Helper getters and lookups moved to
extensions on the generated classes. Four targets are recorded deviations.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/core/builder/patterns/i18n_patterns.dart` | modified | `IcuPlural`, `IcuGender`, `I18nMessage`, `I18nSpec` → `@ZorphyValue` |
| `lib/src/core/builder/patterns/form_patterns.dart` | modified | `FormSpec` → `@ZorphyValue` (`Duration` default preserved) |
| `lib/src/core/builder/patterns/skin_patterns.dart` | modified | `UiNode` (recursive `children`), `SkinFont`, `SkinAsset`, `SkinAssetDeclaration` → `@ZorphyValue`; `UiNode` semantics moved to `UiNodeSemantics` |
| `lib/src/core/builder/patterns/vpc_patterns.dart` | modified | `RouteSpec` (recursive `tabs`), `RouterSpec` → `@ZorphyValue`; derived names moved to `RouteSpecShape` |
| `lib/src/dda/models/decorator_ast.dart` | modified | `DecoratorAST`, `DecoratorField`, `DecoratorParameter`, `DecoratorMethod` → `@ZorphyValue`; lookups moved to `DecoratorASTLookup` / `DecoratorMethodLookup` |
| `lib/src/proof/boundary_hygiene_auditor.dart` | modified | `BoundaryViolation` → `@ZorphyValue`; report helpers moved to `BoundaryViolationReport` |
| `lib/src/**/*.zorphy.dart` (6 files) | added | generated parts from `zorphy build` |
| `test/contracts/src/**/*_zorphy_contract_test.dart` (6 files) | added | generated Zorphy contract suites |
| `test/proof/proof_chain_runner_report_test.dart` | modified | imports `boundary_hygiene_auditor.dart` directly (the extension is not re-exported through `proof_chain_runner.dart`) |

## Verification

- `dart analyze --fatal-infos` → clean.
- Sliced suite (`dart test -j 2` over the converted libraries' paired tests,
  the route/skin/i18n/form plugin suites, the DDA scanner/model tests, the
  proof suites, the DI bootstrap factory suite and the generated contract
  suites) → see the PR body for the recorded command and summary.
- Full suite deferred to the merge gate (the merge task is the fleet's only
  whole-suite owner).

## Deviations from Assessment

- `SkinSpec` and `DiBootstrapSpec` stay hand-written: every field is
  defaulted, and the `zorphy:zorphy_contract_test` emitter still writes a
  "rejects a wire missing a required field" row for such a spec, which a
  fully-defaulted archetype correctly satisfies. The generated suite is red
  and generated output cannot be edited, so the conversion waits for the
  emitter to skip that row when no field is required.
- `DecoratorIdentifier` and `DecoratorSymbol` stay hand-written: their
  `toString` re-emits source text (`name`, `#name`), which a generated
  structural `toString` cannot preserve.
- `DecoratorAnnotation` and `DecoratorInvocation` stay hand-written:
  `Map<String, Object?>` argument maps have no generated codec.
- `BoundaryViolation`'s report-line `toString` is replaced by the generated
  structural `toString`; `reportLine` remains available on the
  `BoundaryViolationReport` extension.

## Follow-ups

- Skip the required-field contract row for a spec with no required field in
  `zorphy`, then convert `SkinSpec` and `DiBootstrapSpec`.
