## Summary

Assert the emitted bridge-test path `test/bridges/clean_view_test.dart`; both survivors rewrote a `/` in that path to `*`.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/zuraffa_flutter_package_emitter.dart`.

## Verification

- `#1053` and `#1054`: each mutant applied to the source makes `test/self_host/zuraffa_flutter_package_emitter_test.dart` fail (killed), verified one by one

Closes: #1053
Closes: #1054
