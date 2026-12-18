## Summary

Pin the in-memory remote's stale-cursor diagnostic (`the in-memory remote no longer holds $cursor`); the survivor mutated `in-memory` to `in+memory`.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/sync_in_memory_emitters.dart`.

## Verification

- `#1052`: the mutant applied to the source makes `test/self_host/sync_in_memory_emitters_test.dart` fail (killed)

Closes: #1052
