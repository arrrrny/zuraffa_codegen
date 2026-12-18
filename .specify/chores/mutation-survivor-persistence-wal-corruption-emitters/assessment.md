# Chore Assessment: Mutation survivors in `lib/src/self_host/persistence_wal_corruption_emitters.dart`

- **Slug**: mutation-survivor-persistence-wal-corruption-emitters
- **Created**: 2026-12-18
- **Source**: GitHub mutation-survivor issues #1025, #1026
- **Verdict**: in scope
- **Size**: small

## Summary

The nightly secondary sweep of `mutation-scope-di-bootstrap.xml` filed one
record per surviving mutant in `lib/src/self_host/persistence_wal_corruption_emitters.dart`. They are grouped here because the
fix is per file: the missing assertions live in the file's paired test, and
one PR closes the whole group.

## Constitution Check

- AGENTS.md rule 14: a survivor is a missing assertion or a source shape that
  hides the change; the fix is in the test or the source, never the scope.
- AGENTS.md rule 11: the paired test already exists; this strengthens it.
- No new source file, so no mutation scope entry changes.
