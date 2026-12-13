# Chore Assessment: Zorphy Wave 2 conversions

- **Slug**: zorphy-wave2-conversions
- **Created**: 2026-12-13
- **Source**: pasted text (session report + Wave 2 matrix)
- **Verdict**: in scope
- **Size**: large

## Summary

Convert the Wave 2 tree/AST/hygiene specs in `zuraffa_codegen/lib/src` to Zorphy v3
`@ZorphyValue` archetypes, so recursive `copyWith`, structural `==`/`hashCode` and
wire codecs are generated instead of hand-maintained. Wave 2 targets:

- **Presentation & routing trees**: `RouteSpec`, `RouterSpec`, `UiNode`, `SkinSpec`,
  `SkinFont`, `SkinAsset`, `SkinAssetDeclaration`, `I18nSpec`, `I18nMessage`,
  `IcuPlural`, `IcuGender`, `FormSpec`.
- **DDA & hygiene specs**: `DecoratorAST`, `DecoratorField`, `DecoratorParameter`,
  `DecoratorMethod`, `DecoratorIdentifier`, `DecoratorSymbol`, `BoundaryViolation`,
  `DiBootstrapSpec`.

## Constitution Check

The repository `AGENTS.md` governs:

- Rule 7: boundary-facing types are Zorphy archetypes; grep-able helpers and
  behaviour-only types stay hand-written.
- Rule 12: archetypes are scaffolded with the `zorphy` CLI and emitted with
  `build_runner`; generated parts are never hand-edited.
- Rule 11: every converted source keeps its paired `test/**/<file>_test.dart`,
  plus the generated contract suite.
- Rule 3: deterministic output; no timestamps or hash-order iteration.
- Mutation gate: converted sources already in a scope manifest stay there; new
  hand-written sources are declared in a manifest or `mutation-scope-exempt.txt`.

## Affected Paths

- `lib/src/core/builder/patterns/skin_patterns.dart` (UiNode, SkinSpec, SkinFont, SkinAsset, SkinAssetDeclaration)
- `lib/src/core/builder/patterns/i18n_patterns.dart` (I18nSpec, I18nMessage, IcuPlural, IcuGender)
- `lib/src/core/builder/patterns/form_patterns.dart` (FormSpec)
- `lib/src/core/builder/patterns/vpc_patterns.dart` (RouteSpec, RouterSpec)
- `lib/src/proof/boundary_hygiene_auditor.dart` (BoundaryViolation)
- `lib/src/dda/models/decorator_ast.dart` (DecoratorField, DecoratorParameter; DecoratorAST/DecoratorMethod blocked by `Map<String, Object?>`)
- `lib/src/core/builder/factories/di_bootstrap_factory.dart` (DiBootstrapSpec + its three binding specs, attempted last)
- every consumer and paired test of the above

## Proposed Approach

Convert in four ordered groups, each group landed only when its suites are green:

1. **No-getter value groups**: skin family, i18n family, `FormSpec`.
2. **Recursive / getter-bearing trees**: `UiNode`, `RouteSpec`, `RouterSpec`.
3. **Hygiene + AST leaves**: `BoundaryViolation`, `DecoratorField`, `DecoratorParameter`.
4. **DI bootstrap cascade** (attempt): `DiBootstrapSpec` plus
   `DurableUseCaseBindingSpec`, `SupervisedIntentBindingSpec`, `ReactionBindingSpec`.

Getters that Zorphy does not mirror move to named extensions
(`UiNodeSemantics`, `RouteSpecNames`, `BoundaryViolationDiagnostic`, …). Every
converted class becomes `@ZorphyValue() class $X { ... }` with a colocated
`part '<library>.zorphy.dart';`, and call sites use the generated `X(...)`
constructor.

**Representability is a capability check**: a class is converted only when every
field type has a generated codec. `DecoratorAST` and `DecoratorMethod` hold
`Map<String, Object?>` argument maps (`DecoratorAnnotation`), which cannot be
validated by a generated codec, so they stay hand-written. `DecoratorIdentifier`
and `DecoratorSymbol` are one-field wrappers whose `toString()` is the emitted
source text (`#sellerId`); a generated `toString` would change emitted output, so
they stay hand-written.

## Verification to run

- `dart analyze --fatal-infos`
- `dart run tool/mutation_gate.dart --check-tdd-pairing --all`
- `dart test -j 2` (compare any failures against master, as in Wave 1)

## Risks & Considerations

- Recursive types (`UiNode.children`, `RouteSpec.tabs`) rely on Zorphy's
  self-referencing tree support; the build is the gate.
- `DiBootstrapSpec` embeds kernel Zorphy types (`ZfaSingletonPolicy`,
  `ZfaRecoveryPolicy`); if the cascade does not build it is reverted and recorded
  as a deviation.
- `build.yaml` may need the `zfa_make` builder temporarily disabled while Zorphy
  emits parts (the Wave 1 bootstrap guardrail), restored before committing.
