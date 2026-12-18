# Chore Assessment: Mutation survivor in flutter_bridges.dart

- **Slug**: mutation-survivor-flutter-bridges
- **Created**: 2026-12-18
- **Source**: GitHub issue #1044 (mutation-survivor record)
- **Verdict**: in scope
- **Size**: small

## Summary

The nightly secondary sweep of `mutation-scope-di-bootstrap.xml` filed one
survivor for `lib/src/self_host/flutter_bridges.dart`: the pass-through emitter
builds its `builder` field through `_field(...)`, and the mutant that empties
`fields: [...]` survived because `test/self_host/flutter_bridges_test.dart`
asserted the constructor and the body but never the field declaration.

## Constitution Check

- AGENTS.md rule 14: a survivor is a missing assertion or a source shape that
  hides the change. Here it is a missing assertion in the paired test.
- AGENTS.md rule 11: the paired test already exists; the fix strengthens it.
- No new source file, so no mutation scope entry changes.

## Affected Paths

- `test/self_host/flutter_bridges_test.dart` (the pass-through case).
