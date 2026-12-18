# Chore Assessment: Mutation survivors in `lib/src/self_host/zuraffa_flutter_package_emitter.dart`

- **Slug**: mutation-survivor-zuraffa-flutter-package-emitter
- **Created**: 2026-12-18
- **Source**: GitHub mutation-survivor issues #1053, #1054
- **Verdict**: in scope
- **Size**: small

## Summary

The nightly secondary sweep of `mutation-scope-di-bootstrap.xml` filed one
record per surviving mutant in `lib/src/self_host/zuraffa_flutter_package_emitter.dart`. They are grouped here because the
fix is per file: the missing assertions live in the file's paired test, and
one PR closes the whole group.

## Constitution Check

- AGENTS.md rule 14: a survivor is a missing assertion or a source shape that
  hides the change; the fix is in the test or the source, never the scope.
- AGENTS.md rule 11: the paired test already exists; this strengthens it.
- No new source file, so no mutation scope entry changes.
