## Summary

Source-shape fix: `_configureMembers` is only reached for non-barrel artifacts, so its `case TestingArtifact.barrel: break;` arm was dead code and the deleted-`break` mutant was equivalent. The switch became an if/else chain with no barrel arm.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/testing_factory_emit.dart`.

## Verification

- the strong shard sweep (paired test + `testing_factory_test.dart`) over the file reports 0 undetected mutants (quality A)

Closes: #1046
