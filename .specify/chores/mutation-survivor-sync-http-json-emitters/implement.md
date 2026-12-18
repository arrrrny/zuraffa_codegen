# Chore Implementation: pin the survivors in `lib/src/self_host/sync_http_json_emitters.dart`

- **Slug**: mutation-survivor-sync-http-json-emitters
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/sync_http_json_emitters_test.dart` | modified | Pin the HTTP-JSON transport's 30-second default timeout and its non-list pull diagnostic; the survivors were `seconds: -30` and `non+list`. |

## Verification

- `#1040` and `#1041`: each mutant applied to the source makes `test/self_host/sync_http_json_emitters_test.dart` fail (killed), verified one by one

## Deviations from Assessment

None.
