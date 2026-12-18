## Summary

Assert that the shared `_class` helper forwards its modifier (`final class FileFlightRecorderArchive`); the survivor made the helper drop a non-null modifier.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/runtime_spec_helpers.dart`.

## Verification

- `#1045`: the shard sweep of `mutation-scope-di-bootstrap.xml` over the file no longer reports this mutant; the paired test kills it

Closes: #1045
