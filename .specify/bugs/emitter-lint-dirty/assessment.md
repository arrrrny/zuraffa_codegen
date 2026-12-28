# Bug Assessment: emitCoreDi emits lint-dirty zfa_container.dart / ProcessIdempotencyOwnerProvider

- **Slug**: emitter-lint-dirty
- **Created**: 2026-12-28
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/2009 (bug label)
- **Verdict**: valid — reproduced on the current default branch (master @ 92bd915c)
- **Severity**: medium — blocks any consumer regenerating the core DI set on the
  `dart analyze --fatal-infos` gate (zuraffa_core 8.0.0-dev.69 manifest-check
  kernel profile), but does not break runtime behaviour.

## Report (verbatim summary)

Issue #2009: `zuraffa_core` 8.0.0-dev.69's `manifest-check --profile kernel`
gate requires every generated file's `proof.v2` header to match the package
version. Regenerating the core DI set with `zuraffa_codegen 8.0.0-dev.69` via
`const DiBootstrapFactory().emitCoreDi(coreVersion: '8.0.0-dev.69')` writes
`lib/src/di/zfa_container.dart` and `lib/src/di/process_idempotency_owner_provider.dart`
that fail zuraffa_core's required `dart analyze --fatal-infos` gate (lint base
`package:lints/recommended.yaml`) with 7 infos: 5× `prefer_initializing_formals`,
1× `avoid_return_types_on_setters`, 1× `annotate_overrides`.

## Symptom

The emitter sources still emit forms that trip the analyzer infos: plain named
constructor parameters bound in the initializer list instead of initializing
formals, a setter emitted with an explicit `void` return type, and an
overriding field emitted without `@override`.

## Reproduction

1. `dart pub get`, then generate the core DI set with the current emitter and
   write `zfa_container.dart` + `process_idempotency_owner_provider.dart`.
2. Analyze them against the resolved `zuraffa_core 8.0.0-dev.69` in a scratch
   package with `dart analyze --fatal-infos` under the three rules.

Measured on the unfixed tree (scratch package, path-overridden to the resolved
`zuraffa_core-8.0.0-dev.69`):

```
info - process_idempotency_owner_provider.dart:9:16 - The member 'ownerId' overrides an
       inherited member but isn't annotated with '@override'. - annotate_overrides
info - zfa_container.dart:14:8 - Use an initializing formal ... ('this.registry') ... - prefer_initializing_formals
info - zfa_container.dart:16:8 - ... ('this.outboxStorage') ... - prefer_initializing_formals
info - zfa_container.dart:17:8 - ... ('this.reactionBus') ... - prefer_initializing_formals
info - zfa_container.dart:18:8 - ... ('this.parent') ... - prefer_initializing_formals
info - zfa_container.dart:67:3 - Unnecessary return type on a setter. - avoid_return_types_on_setters
```

6 infos on the current analyzer (Dart toolchain here); the issue's 7th
(`_store = store`) is analyzer-version-dependent — the fix matches the
proven-clean ground truth (zuraffa_core master regenerated shape) and moves
`_store = store` into the constructor body so it cannot fire in any version.

## Suspected Code Paths

- `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart`
  - `_configureContainer` (lines ~84-108): `_namedParam` produces plain required
    named params bound via the initializer list (`registry = registry`,
    `_store = store`, …) — 4× `prefer_initializing_formals` (the public fields).
  - `_storeSetterMethod` (lines ~160-167): sets `..returns = refer('void')` on a
    setter — `avoid_return_types_on_setters`.
- `lib/src/core/builder/factories/di_bootstrap_core_target.dart`
  - `_coreOwnerProvider` (lines ~131-173): emits `final String ownerId;` on a
    class implementing `IdempotencyOwnerService` without `@override` —
    `annotate_overrides`.

## Root Cause Hypothesis

High confidence. The emitter still emits the pre-fix forms; zuraffa_core PR #563
(de1ed99) fixed these nits in a local patched emitter build and the #592
regeneration (7af210c) notes the upstream emitter fix never landed in dev.69,
so a stock dev.69 regeneration re-introduces all three nits. Ground truth:
zuraffa_core master's regenerated `zfa_container.dart` uses initializing formals
for the four public fields, a plain `required ZfaStore? store` for the private
`_store` (a named parameter cannot start with `_`), and `_store = store` in the
constructor body; `ProcessIdempotencyOwnerProvider.ownerId` carries `@override`.

## Proposed Remediation

**Preferred** (smallest diff, fixes at the source):
1. `di_bootstrap_container_emitters.dart` `_configureContainer`: use
   `toThis` initializing formals for the four public fields (`registry`,
   `outboxStorage`, `reactionBus`, `parent`), keep `store` as a plain required
   named parameter (private `_store` field), and move `_store = store;` into
   the constructor body.
2. `di_bootstrap_container_emitters.dart` `_storeSetterMethod`: drop
   `..returns = refer('void')` so the setter omits its return type.
3. `di_bootstrap_core_target.dart` `_coreOwnerProvider`: add
   `..annotations.add(refer('override'))` to the `ownerId` field.
4. Add an emitter regression test (golden on the emitted shapes + a
   compiles-clean `dart analyze --fatal-infos` over the regenerated core set),
   per AGENTS.md rules 3/4/15.

**Alternatives**: none needed — the ground-truth regenerated shape is proven
clean; any other shape is a larger diff with no benefit.

**Files likely to change**:
- `lib/src/core/builder/factories/di_bootstrap_container_emitters.dart`
- `lib/src/core/builder/factories/di_bootstrap_core_target.dart`
- a paired emitter regression test under `test/core/builder/factories/`

**Tests to add or update**: a regression test that (a) pins the emitted
`ZfaContainer` constructor shape (initializing formals + body `_store = store`)
and the `ownerId` `@override`, and (b) runs the regenerated core set through
`dart analyze --fatal-infos` expecting zero infos.

## Risks & Considerations

- The generated `ZfaContainer` constructor's public parameter names are unchanged
  (`registry`, `store`, `outboxStorage`, `reactionBus`, `parent`); only the
  syntactic form changes (initializing formals + body), so no consumer API
  break. Deterministic output (rule 3) — golden test pins the bytes.
- The compiles-clean fixture must resolve `zuraffa_core` at the pinned dev.69
  (path override) so the analysis reflects the issue's version.

## Open Questions

- None blocking. The 7th info (`_store = store` in the initializer list) does
  not fire on the local analyzer; the body-form fix covers it in all versions.