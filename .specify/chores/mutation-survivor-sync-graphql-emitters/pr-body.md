## Summary

Assert the emitted GraphQL pull diagnostic (`syncPull answered a non-list entries`) in the paired test; the survivor mutated the hyphen to `+` inside that message.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/sync_graphql_emitters.dart`.

## Verification

- `#1042`: the mutant applied to the source makes `test/self_host/sync_graphql_emitters_test.dart` fail (killed)

Closes: #1042
