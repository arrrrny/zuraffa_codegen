## Summary

Pin the emitted `ZfaSyncEntityReport.toString` detail (`failure == null ? '' : ', failure: '`); the survivor inverted the null check.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/sync_report_emitters.dart`.

## Verification

- `#1043`: the mutant applied to the source makes `test/self_host/sync_report_emitters_test.dart` fail (killed)

Closes: #1043
