# Chore Implementation: pin the survivors in `lib/src/self_host/manifest_reader.dart`

- **Slug**: mutation-survivor-manifest-reader
- **Implemented**: 2026-12-18
- **Assessment**: ./assessment.md
- **Status**: applied

## Changes

| File | Change | Notes |
|------|--------|-------|
| `test/self_host/manifest_reader_test.dart` | modified | Pin the reader's pin fallbacks (an empty or non-string `version` / `zorphy_annotation` must fall back to the defaults), the `A`/`Z` case boundaries of the PascalCase-to-snake converter, and the default core prerelease pin (`8.0.0-dev.6`, not a `+` build). |

## Verification

- `#1142`-`#1146`: each mutant applied to the source makes `test/self_host/manifest_reader_test.dart` fail (killed), verified one by one
- `dart format --set-exit-if-changed` clean on the changed file

## Deviations from Assessment

None.
