# AGENTS.md — zuraffa_codegen (Zuraffa v8 Layer 2 — the hand-written generator)

> **Authority:** `arrrrny/zuraffa#2259` (epic) defines the three-layer architecture and its hard constraints. This file restates only the rules a contributor must apply when touching THIS package.

## What this package is
The **only hand-written generator** in the Zuraffa v8 stack. It reads `zuraffa_core`'s descriptor types (`ZorphyEntityDescriptor<T>`, `@ZorphyIntent`, `ZfaTypeRegistry`) and emits **all** of `zuraffa`, `zuraffa_flutter` and every plugin as `*.zfa.dart` / `*.zorphy.dart` parts. It is a **dev-time-only** dependency for every consumer and never ships in a runtime import graph.

## Non-negotiable rules
1. **Input contract = kernel descriptors.** Resolve types through the analyzer **from `zuraffa_core`'s public API**; never regex-over-source, never re-declare a kernel type here.
2. **100% `package:code_builder` emission, zero `StringBuffer`** (inherited from the zorphy constitution). Emitted code must pass `dart analyze --fatal-infos` with no `unnecessary_question_mark`, `unused_import`, `unnecessary_cast`.
3. **Deterministic output.** Same input → byte-identical output. No timestamps, no absolute paths, no hash-order iteration. Golden tests pin the bytes.
4. **Every generator ships two tests:** a golden on a checked-in fixture, and a `compiles-clean` test that runs `dart analyze` on the emitted output (`build_test`).
5. **Output is colocated.** Like zorphy v3, a generator writes `<library>.zfa.dart` beside the input library as a plain `build_to: source` part — never a reserved `_br_/` mirror tree.
6. **No hand-written `lib/` in Layer 3.** If a change to a generated package cannot be expressed as a generator change, the change is wrong — fix the generator.
7. `dart analyze --fatal-infos` clean, `dart test` green, on every commit.
8. **No `Impl` suffix, and no layer numeration in identifiers.** A class is
   named for its ROLE, never for WHAT it is mechanically or WHICH layer it
   happens to sit in. `*Impl` (and a bare `class Impl`, or an `impl` token in a
   file name) describes the mechanism instead of the role — use
   `ProductRepository` / `DataProductRepository` / `UserRepositoryInMemory`.
   `Layer2*` / `Layer3*` prefixes (e.g. the former `Layer3PersistenceFactory`,
   `Layer3ManifestReader`) encode a number the layering already implies and
   churn every rename when the stack grows — use `PersistenceFactory`,
   `ManifestReader`. This applies to hand-written AND generated names in `lib/`,
   `test/`, and emitted output. The word `implementation` is fine; only the
   `Impl` anti-pattern and the layer-number prefix are banned.
9. **Commit identity is pinned, and commits carry no co-author trailer.** GitHub
   credits a commit to an account by its **email**, so the address is part of
   the package's attribution record, not a local preference. Commit as
   `ARRRRNY <ahmettok@gmail.com>` — and, as the review
   bot, as `zuraffa-review[bot] <326983185+zuraffa-review[bot]@users.noreply.github.com>`
   — never under a personal `*@users.noreply.github.com` address. No
   `Co-Authored-By:` trailer: `scripts/git-hooks/commit-msg` rejects one
   (install once with `scripts/install_hooks.sh`). `.mailmap` records the
   addresses that already slipped through, including
   `arcadya@users.noreply.github.com`, which credited the unrelated account
   Arcadya with `5c37db2`.

## Version policy (prerelease-first)
`zorphy: ^3.0.3` (and `zorphy_annotation: ^3.0.3`) and `zuraffa_core: ^8.0.0-dev.N` only. Never `^2.x` / `^7.x`. Publishes on the `8.0.0-dev.N` line through `arrrrny/zuraffa#2257`, version-locked with `zuraffa_core` and `zuraffa`.
