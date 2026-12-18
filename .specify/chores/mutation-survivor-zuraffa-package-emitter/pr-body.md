## Summary

Source-shape fix: the barrel is emitted after the smoke test, so its module filter receives a non-`lib/` `.dart` path and the `&&`→`||` mutant is no longer equivalent. The filter still drops it, the module list is sorted, and the paired test stays green.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/zuraffa_package_emitter.dart`.

## Verification

- the shard sweep of `mutation-scope-di-bootstrap.xml` over the file, judged by the paired test, reports 0 undetected mutants (quality A)
- `test/self_host/zuraffa_package_emitter_test.dart` green

Closes: #1057
