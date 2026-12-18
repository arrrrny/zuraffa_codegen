## Summary

Pin the WAL rows driver's emitted warnings (`read-only`, `UTF-8`) and count its two `lineNumber` / `tornTail` folds instead of merely containing them, so a mutation of either occurrence is detected.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/persistence_file_wal_rows_methods.dart`.

## Verification

- none of the six filed mutants appears in the shard sweep's survivor list (the paired test kills each)
- the other narrow-sweep survivors are mutants the full `test/self_host` command already kills

Closes: #1032
Closes: #1033
Closes: #1034
Closes: #1035
Closes: #1036
Closes: #1037
