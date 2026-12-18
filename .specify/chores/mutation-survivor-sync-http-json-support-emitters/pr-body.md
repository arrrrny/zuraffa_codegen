## Summary

Pin the HTTP-JSON support emitters' emitted 401/403 guard, the `retry-after` / `Retry-After` header lookup, and the month table entries. The survivors were the negative-number rewrites of the status and month values and the `+` rewrite of the second header name.

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/sync_http_json_support_emitters.dart`.

## Verification

- `#1128`-`#1132`: each mutant applied to the source makes `test/self_host/sync_http_json_support_emitters_test.dart` fail (killed), verified one by one

Closes: #1128
Closes: #1129
Closes: #1130
Closes: #1131
Closes: #1132
