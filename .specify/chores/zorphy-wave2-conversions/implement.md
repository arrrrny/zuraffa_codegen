# Chore Implementation: Convert Wave 2 tree/AST/hygiene specs to Zorphy archetypes

- **Slug**: zorphy-wave2-conversions
- **Implemented**: 2026-12-13
- **Assessment**: ./assessment.md
- **Status**: applied

## Summary

Converted 18 classes across 7 libraries to Zorphy v3 `@ZorphyValue` archetypes:
15 of the 20 Wave 2 targets plus the three DI binding specs that `DiBootstrapSpec`
composes. Derived getters moved to named extensions, and every pre-existing
`part` was left hand-written unless its field shape has a generated codec.

## Changes

| File | Change | Notes |
|------|--------|-------|
| `lib/src/core/builder/patterns/skin_patterns.dart` | modified | `UiNode`, `SkinAssetDeclaration`, `SkinAsset`, `SkinFont`, `SkinSpec` → `@ZorphyValue`; `isInteractive`/`needsSemanticsLabel` → `UiNodeSemantics`; `SkinSpec` fields are now required |
| `lib/src/plugins/skin/pubspec_asset_scanner.dart` | modified | `const SkinSpec()` → explicit empty fields |
| `lib/src/core/builder/patterns/i18n_patterns.dart` | modified | `IcuPlural`, `IcuGender`, `I18nMessage`, `I18nSpec` → `@ZorphyValue` |
| `lib/src/core/builder/patterns/form_patterns.dart` | modified | `FormSpec` → `@ZorphyValue` (`Duration` has a boundary codec) |
| `lib/src/core/builder/patterns/vpc_patterns.dart` | modified | `RouteSpec`, `RouterSpec` → `@ZorphyValue`; recursive `tabs` and derived names → `RouteSpecNames` |
| `lib/src/proof/boundary_hygiene_auditor.dart` | modified | `BoundaryViolation` → `@ZorphyValue`; `code`/`ruleId`/`filePath`/`reportLine`/`toDiagnostic` → `BoundaryViolationReport` |
| `lib/src/dda/models/decorator_ast.dart` | modified | `DecoratorField`, `DecoratorParameter` → `@ZorphyValue` |
| `lib/src/core/builder/factories/di_bootstrap_factory.dart` | modified | `DurableUseCaseBindingSpec`, `SupervisedIntentBindingSpec`, `ReactionBindingSpec` → `@ZorphyValue`; binding names → `DurableUseCaseBindingNames` |
| `lib/src/**/*.zorphy.dart` (7 files) | added | generated parts from `build_runner` |
| `test/contracts/src/**/*_zorphy_contract_test.dart` (6 files) | added | generated Zorphy contract suites |
| `test/proof/proof_chain_runner_report_test.dart` | modified | imports `boundary_hygiene_auditor.dart` for the `BoundaryViolationReport` extension |
| `.specify/chores/zorphy-wave2-conversions/{assessment,issue,implement,pr-body}.md` | added | chore records |

## Verification

- `dart analyze --fatal-infos` → clean.
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all` → every source has a paired test.
- `dart test -j 2` → 3011 passed, 1 skipped, 0 failed.
- `build_runner` generation ran with the `zfa_make` builder temporarily commented out of `build.yaml` (the Wave 1 bootstrap guardrail); `build.yaml` was restored before commit. Unrelated regenerated `.zorphy.dart` parts were reverted after each build.
- No new hand-written `lib/` source was added, so no mutation scope entry changed.

## Deviations from Assessment

- **`DiBootstrapSpec` deferred.** Its generated contract test imports
  `durable_storage_factory.dart` and the kernel policy library but never
  references them, and `dart analyze --fatal-infos` rejects that as unused
  imports. Generated files cannot be hand-edited (AGENTS.md rule 12) and ignore
  comments are `ZFA014`, so the class keeps its hand-written `copyWith`. The
  three binding specs it composes were converted.
- **`DecoratorAST` and `DecoratorMethod` deferred.** Their `DecoratorAnnotation`
  carries `Map<String, Object?> arguments`; `Object?` has no generated wire codec.
- **`DecoratorIdentifier` and `DecoratorSymbol` deferred.** Their `toString()`
  is emitted source text (`#sellerId`); a generated `toString` would change
  emitted output.
- `BoundaryViolation.toString()` is now the generated form; the meaningful
  report line lives on `reportLine` in `BoundaryViolationReport`, which every
  call site already used.

## Follow-ups

- Convert `DiBootstrapSpec` once the contract-test emitter stops importing
  field-type libraries it does not reference (or the spec gains a required field
  whose library is referenced).
- Wave 2 remainder: `DecoratorAST`/`DecoratorMethod` after the DDA argument
  model is split into wire-decodable values.
