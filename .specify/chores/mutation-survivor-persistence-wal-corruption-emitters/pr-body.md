## Summary

Assert the emitted torn-tail doc line (`a crash mid-append leaves a half-written record there`) in the paired test. Both survivors mutated words inside that emitted comment (`mid+append`, `half+written`), which the module test never pinned.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/persistence_wal_corruption_emitters.dart`.

## Verification

- `#1025` and `#1026`: each mutant applied to the source makes `test/self_host/persistence_wal_corruption_emitters_test.dart` fail (killed), verified one by one

Closes: #1025
Closes: #1026
