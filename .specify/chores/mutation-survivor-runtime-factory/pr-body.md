## Summary

Pin the emitted connectivity guard (`if (!next.isOnline || completer.isCompleted) return;`) and the feature-flag provider's temp write (`jsonEncode(<Object?>[for (final flag in flags) flag.toWire()])`). The survivors were the three boolean rewrites of that guard and the removed write call.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/runtime_factory.dart`.

## Verification

- the shard sweep of `mutation-scope-di-bootstrap.xml` over the file, judged by the paired test, reports none of the four filed mutants

Closes: #1047
Closes: #1048
Closes: #1049
Closes: #1050
