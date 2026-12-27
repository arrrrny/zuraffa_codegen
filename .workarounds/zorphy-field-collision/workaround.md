# Workaround: zorphy_annotation `Field` collides with `code_builder`'s `Field`

- **Slug**: `zorphy-field-collision`
- **Opened**: 2026-12-27
- **Upstream issue**: https://github.com/arrrrny/zuraffa/issues/2618

## Why (the misfire + root cause)

Bumping to the issue-1941 targets (`zorphy`/`zorphy_annotation` ^3.11.6,
`zuraffa_core` ^8.0.0-dev.68) breaks the build of `zuraffa_codegen` itself:

- `zuraffa_core 8.0.0-dev.68` **newly** re-exports `zorphy_annotation` in its
  barrel (`lib/zuraffa_core.dart:21`). The `.67` barrel does not.
- `zorphy_annotation 3.11.6` exports `Field`
  (`lib/src/query/field.dart:3`, `class Field<TEntity, TValue>` — a
  query-builder type).
- The DI-bootstrap / self-host emitters import `code_builder` (for `Field`, the
  code_builder spec builder they actually emit with) **and** the `zuraffa_core`
  barrel, so the newly re-exported `Field` is ambiguous with `code_builder`'s
  `Field` → `ambiguous_import` compile errors in 11 part files
  (`di_bootstrap_*`, `testing_factory_*`, `link_factory`).

The `.67` / `3.11.4` combination compiles clean; the collision is introduced by
the `.68` barrel re-export pulling the clashing name into scope.

## What (the workaround)

In the three library roots that provide the imports (the rest are `part` files
inheriting them), hide the re-exported zorphy `Field` so `code_builder`'s `Field`
remains the one in scope — these emitters build with code_builder's `Field`, not
zorphy's query `Field`:

- `lib/src/core/builder/factories/di_bootstrap_factory.dart`
- `lib/src/self_host/testing_factory.dart`
- `lib/src/self_host/link_factory.dart`

Each carries the inline marker:
`WORKAROUND(zorphy-field-collision): https://github.com/arrrrny/zuraffa/issues/2618 — .workarounds/zorphy-field-collision/workaround.md`
and the import becomes
`import 'package:zuraffa_core/zuraffa_core.dart' hide Field;`.

No usage changes: none of these files reference zorphy's query `Field`.

## Proper implementation plan (upstream)

1. `arrrrny/zuraffa#2618` fixes the export: do not re-export the clashing
   `Field` (or the whole `zorphy_annotation` barrel) from `zuraffa_core`, or
   `zorphy_annotation` stops exporting `Field` unqualified.
2. When a fixed `zuraffa_core` / `zorphy_annotation` ships and the collision is
   gone, remove the three `hide Field` import modifiers and this
   `WORKAROUND(zorphy-field-collision)` comments, then delete this directory.

## Exit criteria

- Upstream issue #2618 resolved with a release that analyzes clean under the
  un-hidden imports, AND
- the three `hide Field` modifiers + comments are removed, AND
- `dart analyze` clean and the slice/suite green with the plain imports.

## Verification of the workaround (this tree)

- `dart analyze` — all `ambiguous_import` (Field) errors gone; the only
  remaining errors are a **separate pre-existing master red**
  (`ambiguous_extension_member_access` in
  `lib/src/self_host/persistence_adapter_emitters.dart`, present on unmodified
  master with the original 3.11.4/.67 lock — proven via `git stash` +
  `dart pub get` + analyze, out of scope for this chore).
- The affected slice (`test/release/*` pin tests) and the regenerated
  `.zorphy.dart` contract suite pass.
