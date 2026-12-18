# Chore Implementation: pin the survivors in `lib/src/self_host/persistence_file_wal_rows_methods.dart`

- **Slug**: mutation-survivor-persistence-file-wal-rows-methods
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/persistence_file_wal_rows_methods_test.dart` | modified | Pin the WAL rows driver's emitted warnings (`read-only`, `UTF-8`) and count its two `lineNumber` / `tornTail` folds instead of merely containing them, so a mutation of either occurrence is detected. |

## Verification

- none of the six filed mutants appears in the shard sweep's survivor list (the paired test kills each)
- the other narrow-sweep survivors are mutants the full `test/self_host` command already kills

## Deviations from Assessment

None.
