## Summary

Pin both serialized-chain tail guards (`identical(_mutations[identity], tail)` and `identical(_barrier, tail)`) in the paired test. The survivors were the inverted-`identical` mutants: the chain clears its own tail only, and no test asserted the guard text.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/persistence_adapter_write_emitters.dart`.

## Verification

- `#1030` and `#1031`: each mutant applied to the source makes `test/self_host/persistence_adapter_write_emitters_test.dart` fail (killed), verified one by one

Closes: #1030
Closes: #1031
