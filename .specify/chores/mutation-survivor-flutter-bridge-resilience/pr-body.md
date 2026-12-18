## Summary

Pin the raw emitted build body of the app-version gate. The survivor was a whitespace-only shuffle of the closing parens: it formats away, so no assertion on the formatted output can see it. The test walks the emitted library to the gate state's `build` method and asserts the exact raw source fragment.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/flutter_bridge_resilience.dart`.

## Verification

- `#1078`: the mutant applied to the source makes `test/self_host/flutter_bridge_resilience_test.dart` fail (killed)
- `dart analyze --fatal-infos` and `dart format --set-exit-if-changed` clean on the changed files

Closes: #1078
