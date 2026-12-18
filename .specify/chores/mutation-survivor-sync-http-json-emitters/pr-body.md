## Summary

Pin the HTTP-JSON transport's 30-second default timeout and its non-list pull diagnostic; the survivors were `seconds: -30` and `non+list`.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/sync_http_json_emitters.dart`.

## Verification

- `#1040` and `#1041`: each mutant applied to the source makes `test/self_host/sync_http_json_emitters_test.dart` fail (killed), verified one by one

Closes: #1040
Closes: #1041
