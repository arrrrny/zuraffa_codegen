# Chore Assessment: Mutation survivors in `lib/src/self_host/runtime_provider_emitters.dart`

- **Slug**: mutation-survivor-runtime-provider-emitters
- **Created**: 2026-12-18
- **Source**: GitHub mutation-survivor issues #1072, #1065, #1073, #1066, #1061, #1060, #1058, #1059, #1074, #1062, #1064, #1063, #1068, #1075, #1069, #1067, #1070, #1076, #1071, #1077
- **Verdict**: in scope
- **Size**: small

## Summary

The nightly secondary sweep of `mutation-scope-di-bootstrap.xml` filed one
record per surviving mutant in `lib/src/self_host/runtime_provider_emitters.dart`. They are grouped here because the
fix is per file: the missing assertions live in the file's paired test, and
one PR closes the whole group.

## Constitution Check

- AGENTS.md rule 14: a survivor is a missing assertion or a source shape that
  hides the change; the fix is in the test or the source, never the scope.
- AGENTS.md rule 11: the paired test already exists; this strengthens it.
- No new source file, so no mutation scope entry changes.
