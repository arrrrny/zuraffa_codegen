# Chore Assessment: Zorphy Wave 2 conversions

- **Slug**: zorphy-wave2-conversions
- **Created**: 2026-12-13
- **Source**: GitHub issue arrrrny/zuraffa_codegen#623
- **Verdict**: in scope
- **Size**: large

## Report (summarized)

Wave 2 of the Zorphy conversion matrix: convert the presentation/routing trees
and the DDA/hygiene specs in `lib/src` to `@ZorphyValue` archetypes so recursive
`copyWith`, structural `==`/`hashCode` and wire codecs are generated.

Targets:

- **Presentation & routing trees**: `RouteSpec`, `RouterSpec`, `UiNode`,
  `SkinSpec`, `SkinFont`, `SkinAsset`, `SkinAssetDeclaration`, `I18nSpec`,
  `I18nMessage`, `IcuPlural`, `IcuGender`, `FormSpec`.
- **DDA & hygiene specs**: `DecoratorAST`, `DecoratorField`,
  `DecoratorParameter`, `DecoratorMethod`, `DecoratorIdentifier`,
  `DecoratorSymbol`, `BoundaryViolation`, `DiBootstrapSpec`.

Classes whose field shape has no generated codec (`Map<String, Object?>`
argument maps) or whose `toString` is emitted source text stay hand-written;
the PR records each deviation.

## Summary

Wave 1 (`.specify/chores/zorphy-wave1-conversions/`, issue #609, PR #614)
converted the boundary-facing wire/manifest/proof contracts. Wave 2 is the
next slice: the recursive descriptor trees the presentation emitters consume
and the DDA AST / proof-hygiene values. They are all pure in-memory
descriptors, so the conversion is a maintenance refactor of internal
representation with no new user-facing capability.

## Constitution Check

No `.specify/constitution.md` exists. The repository `AGENTS.md` is the
governing contract and the chore honors it:

- Rule 7 (wire/persistence types are Zorphy archetypes) motivates the
  boundary-facing group.
- Rule 12: archetypes are scaffolded with the `zorphy` CLI and emitted with
  `zorphy build`; generated parts are never hand-edited.
- Rule 11: every converted source keeps its paired `test/**/<file>_test.dart`,
  plus the generated contract suite from `zorphy:zorphy_contract_test`.
- Rule 3: deterministic output; no timestamps or hash-order iteration.
- Rule 8: no `Impl` suffix; generated names keep their role names.

## Affected Paths

- `lib/src/core/builder/patterns/vpc_patterns.dart` (`RouteSpec`, `RouterSpec`)
- `lib/src/core/builder/patterns/skin_patterns.dart` (`UiNode`, `SkinSpec`,
  `SkinFont`, `SkinAsset`, `SkinAssetDeclaration`)
- `lib/src/core/builder/patterns/i18n_patterns.dart` (`I18nSpec`,
  `I18nMessage`, `IcuPlural`, `IcuGender`)
- `lib/src/core/builder/patterns/form_patterns.dart` (`FormSpec`)
- `lib/src/dda/models/decorator_ast.dart` (`DecoratorAST`, `DecoratorField`,
  `DecoratorParameter`, `DecoratorMethod`)
- `lib/src/proof/boundary_hygiene_auditor.dart` (`BoundaryViolation`)
- `lib/src/core/builder/factories/di_bootstrap_factory.dart`
  (`DiBootstrapSpec`)
- every consumer and paired test of the above.

## Proposed Approach

Convert in two ordered groups, each group landed only when its suites are
green:

1. **Presentation & routing trees** (`vpc_patterns`, `skin_patterns`,
   `i18n_patterns`, `form_patterns`): pure descriptor trees, recursive
   (`RouteSpec.tabs`, `UiNode.children`) and collection-heavy. Helper getters
   move to extensions on the generated class.
2. **DDA & hygiene specs** (`decorator_ast`, `boundary_hygiene_auditor`,
   `di_bootstrap_factory`): the AST nodes and the proof report value; the
   hand-written `DiBootstrapSpec.copyWith` is deleted in favour of the
   generated one, with derived views moved to an extension.

Deviations are decided by shape, per the issue:

- `DecoratorAnnotation` / `DecoratorInvocation` carry
  `Map<String, Object?>` argument maps and stay hand-written.
- `DecoratorIdentifier` / `DecoratorSymbol` re-emit source text from
  `toString`, which a generated value cannot preserve; they stay
  hand-written.
- `SkinSpec` and `DiBootstrapSpec` stay hand-written: every field is
  defaulted, and the `zorphy:zorphy_contract_test` emitter still writes a
  "rejects a wire missing a required field" row for such a spec, which a
  fully-defaulted archetype correctly satisfies — the generated suite is red
  and generated output cannot be edited. They are converted once the emitter
  skips that row for a spec with no required field.
- `BoundaryViolation` converts its data fields; the report helpers move to an
  extension and the generated structural `toString` replaces the report-line
  override (recorded in the PR).

Verification: `dart analyze --fatal-infos` over the touched paths, the paired
tests of every converted source, the consumer plugin and DDA/proof suites, and
the generated Zorphy contract suites. The full suite is deferred to the merge
gate.
