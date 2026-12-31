# Bug Assessment: _CoreBarrelAllocator does not prefix colliding symbols

- **Slug**: core-barrel-allocator-collision
- **Created**: 2026-12-30T15:30:00Z
- **Source**: GitHub issue arrrrny/zuraffa_codegen#2284 (requeue; #2055 fixed the fresh-probe half, the comment narrows this remainder to collision prefixing)
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

Issue #2284 ([G07]): `_dropRedundantImports(working, allocator: allocator)` mutates the same `allocator` instance later passed to the final `DartEmitter`, pinning probed URIs permanently. Independently, `_CoreBarrelAllocator.allocate` always returns `reference.symbol!` without prefixing colliding symbol names from distinct URIs, causing `ambiguous_import`.

Prescribed implementation: use a fresh throwaway probe allocator in `_dropRedundantImports` (and extract `_copyLibraryWithDirectives` to deduplicate the two duplicated rebuild blocks), and implement symbol-collision prefixing in `_CoreBarrelAllocator`.

## Scope note from the issue author (2026-12-30 comment)

> covered there was the fresh probe allocator in `_dropRedundantImports` + `reference.symbol` null guard; the remainder filed here is `_CoreBarrelAllocator` collision prefixing (the current code performs no prefixing; #2055's plan only guards null symbol).

Verified against `origin/master` (57dc0121): the fresh probe allocator IS landed (`emit` builds `probeAllocator` as a separate `_CoreBarrelAllocator` and passes it to `_dropRedundantImports`), and the null-symbol guard is present (`if (symbol == null) return ''`). So acceptance item 1 is already satisfied; this assessment covers the remaining work (item 2/3).

## Symptom

When a spec references two symbols with the same name from distinct URIs, `_CoreBarrelAllocator.allocate` returns the same unqualified symbol for both, so the emitted library imports both URIs and references one unqualified name — Dart reports `ambiguous_import` (the name is defined in both imported libraries).

## Reproduction

1. Build a `Library` with two imports, each exporting a symbol named `Foo` (e.g. `package:a/foo.dart` and `package:b/foo.dart`), and a class referencing `Foo`.
2. Emit with `CodeBuilderFactory.emit(lib, coreVersion: ...)` (takes the `_CoreBarrelAllocator` path).
3. Observe: both imports emitted, `Foo` referenced unqualified → `ambiguous_import` when analyzed. Expected: one `Foo` reference carries a deterministic alias prefix.

(Same reproducer as the RED regression test to be added in `test/core/builder/code_builder_factory_test.dart`.)

## Suspected Code Paths

- `lib/src/core/builder/code_builder_factory.dart:252-285` (`_CoreBarrelAllocator.allocate` / `imports`) — returns `reference.symbol!` unconditionally; no collision tracking, no prefixes, imports emitted unprefixed.
- `lib/src/core/builder/code_builder_factory.dart:134-149` (`emit`) — constructs the allocator + fresh probe; the real allocator is the one that emits.
- `lib/src/core/builder/code_builder_factory.dart:209-242` (`_dropRedundantImports`) — already uses the fresh probe (#2055); the duplicated rebuild block `:161-172`/`:213-224` is cosmetic dedup the issue mentions but is not the functional defect.

## Root Cause Hypothesis

`_CoreBarrelAllocator` delegates no collision logic: it maps every reference to its bare symbol and emits every URI as a plain import. code_builder's prefixing allocator (`_PrefixedAllocator`) prefixes per-URI from first use, but this class bypasses it. Because `DartEmitter` calls `allocate` streaming (immediate string output, `emitter.dart:824`), a prefix for a URI must be decided before that URI's first reference is emitted — a purely reactive "prefix on collision" would break earlier unqualified references from the same URI. The fix therefore precomputes a deterministic uri→alias map before emission.

## Proposed Remediation

**Preferred**: Add collision prefixing to `_CoreBarrelAllocator`, computed deterministically before emission:
1. Record every `(effectiveUri, symbol)` reference in allocation order (reuse the existing probe allocation pass, which already runs the library through a fresh `_CoreBarrelAllocator`).
2. Build a deterministic `uri → alias` map: for each symbol referenced from >1 URI, keep one URI unprefixed and alias the rest with stable `_i<n>` aliases. When `coreImportHide` is non-empty and the core barrel collides, keep the barrel unprefixed (an import cannot carry both a prefix and `hide`) and alias the other URI.
3. Apply the map in `allocate` (`alias.symbol` when the URI is aliased) and emit `Directive.import(uri, as: alias)` for aliased URIs.

Safety property: when no symbol collides, the map is empty → `allocate`/output are byte-identical to today (no golden drift). Prefixes come from the deterministic reference order, so the same input yields byte-identical output (repo rule 3).

**Alternatives**:
- Prefix every non-`dart:core` URI (`Allocator.simplePrefixing` style): correct but rewrites all output and risks goldens — rejected, out of scope and high-risk.
- Reactive per-symbol prefixing only: breaks earlier unqualified references from an aliased URI — incorrect, rejected.

**Files likely to change**:
- `lib/src/core/builder/code_builder_factory.dart` (`_CoreBarrelAllocator` + `emit` map computation)
- `test/core/builder/code_builder_factory_test.dart` (RED regression test for collision prefixing + a test locking the no-collision byte-identity)

**Tests to add or update**:
- Two symbols with identical names from distinct URIs → deterministic prefixes, compiles clean, unambiguous when re-analyzed.
- No-collision spec → output byte-identical to current behavior (anti-mask / negative control).
- Existing `test/core/builder/code_builder_factory_test.dart` stays green.

## Risks & Considerations

- Streaming allocator constraint (see root cause) — must precompute, not react.
- `_coreImportHide` cannot combine with a prefix on the same import → keep the barrel unprefixed when hiding.
- Determinism (rule 3) — aliases from a stable order, no hash-order iteration in output.
- Scope: only `_CoreBarrelAllocator` (the issue's scope); the default non-remap `Allocator()` path is unchanged.

## Open Questions

- [NEEDS CLARIFICATION: none blocking; the issue author's comment fixes the scope to collision prefixing only.]
