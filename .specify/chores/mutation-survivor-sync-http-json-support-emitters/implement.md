# Chore Implementation: pin the survivors in `lib/src/self_host/sync_http_json_support_emitters.dart`

- **Slug**: mutation-survivor-sync-http-json-support-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/sync_http_json_support_emitters_test.dart` | modified | Pin the HTTP-JSON support emitters' emitted 401/403 guard, the `retry-after` / `Retry-After` header lookup, and the month table entries. The survivors were the negative-number rewrites of the status and month values and the `+` rewrite of the second header name. |

## Verification

- `#1128`-`#1132`: each mutant applied to the source makes `test/self_host/sync_http_json_support_emitters_test.dart` fail (killed), verified one by one

## Deviations from Assessment

None.
