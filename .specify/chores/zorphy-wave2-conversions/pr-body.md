## Summary

Convert Wave 2 tree, AST and hygiene specs to Zorphy v3 `@ZorphyValue` archetypes: 18 classes across 7 libraries, including 15 of the 20 Wave 2 targets.

- Presentation & routing trees: `UiNode`, `SkinSpec`, `SkinFont`, `SkinAsset`, `SkinAssetDeclaration`, `I18nSpec`, `I18nMessage`, `IcuPlural`, `IcuGender`, `FormSpec`, `RouteSpec`, `RouterSpec`
- Hygiene & DDA leaves: `BoundaryViolation`, `DecoratorField`, `DecoratorParameter`
- DI bootstrap bindings: `DurableUseCaseBindingSpec`, `SupervisedIntentBindingSpec`, `ReactionBindingSpec`

Derived getters moved to named extensions (`UiNodeSemantics`, `RouteSpecNames`, `BoundaryViolationReport`, `DurableUseCaseBindingNames`). `Duration`, enums, maps, sets, nested entities and self-referencing trees all have Zorphy boundary codecs, so `FormSpec`, `RouteSpec` and `UiNode` are included.

## Changes

- 7 hand-written sources converted, plus 7 generated `.zorphy.dart` parts (`build_runner`).
- 6 generated contract suites under `test/contracts/src/**`.
- `SkinSpec` fields are now required (its empty default moved to the one call site); the generated contract suite rejects a wire missing a field only for required fields.
- One test imports `boundary_hygiene_auditor.dart` directly so the `BoundaryViolationReport` extension is in scope.

## Verification

- `dart analyze --fatal-infos` → clean.
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all` → every source has a paired test.
- `dart test -j 2` → 3011 passed, 1 skipped, 0 failed.
- Generation used the Wave 1 bootstrap guardrail (`zfa_make` temporarily commented out of `build.yaml`), restored before commit; unrelated regenerated parts were reverted.

Assessment: `.specify/chores/zorphy-wave2-conversions/assessment.md`
Implementation record: `.specify/chores/zorphy-wave2-conversions/implement.md`

## Deviations

- `DiBootstrapSpec` stays hand-written: its generated contract test imports field-type libraries it never references, which `dart analyze --fatal-infos` rejects; generated files cannot be hand-edited and ignore comments are `ZFA014`. Its three binding specs were converted instead.
- `DecoratorAST` and `DecoratorMethod` stay hand-written: `Map<String, Object?>` arguments have no generated wire codec.
- `DecoratorIdentifier` and `DecoratorSymbol` stay hand-written: their `toString()` is emitted source text.

Closes #623.
