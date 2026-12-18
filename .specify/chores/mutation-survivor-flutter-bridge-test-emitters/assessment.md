# Chore Assessment: Mutation survivors in `lib/src/self_host/flutter_bridge_test_emitters.dart`

- **Slug**: mutation-survivor-flutter-bridge-test-emitters
- **Created**: 2026-12-18
- **Source**: GitHub mutation-survivor issues #1086, #1085, #1084, #1099, #1100, #1087, #1088, #1083, #1082, #1101, #1098, #1102, #1097, #1096, #1079, #1103, #1091, #1090, #1089, #1104, #1105, #1092, #1106, #1107, #1093, #1108, #1094, #1109, #1095, #1110, #1080, #1111, #1081, #1112, #1113
- **Verdict**: in scope
- **Size**: small

## Summary

The nightly secondary sweep of `mutation-scope-di-bootstrap.xml` filed one
record per surviving mutant in `lib/src/self_host/flutter_bridge_test_emitters.dart`. They are grouped here because the
fix is per file: the missing assertions live in the file's paired test, and
one PR closes the whole group.

## Constitution Check

- AGENTS.md rule 14: a survivor is a missing assertion or a source shape that
  hides the change; the fix is in the test or the source, never the scope.
- AGENTS.md rule 11: the paired test already exists; this strengthens it.
- No new source file, so no mutation scope entry changes.
