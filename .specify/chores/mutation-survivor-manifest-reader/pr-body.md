## Summary

Pin the reader's pin fallbacks (an empty or non-string `version` / `zorphy_annotation` must fall back to the defaults), the `A`/`Z` case boundaries of the PascalCase-to-snake converter, and the default core prerelease pin (`8.0.0-dev.6`, not a `+` build).

Grouped per file: one PR closes every survivor record the sweep filed for
`lib/src/self_host/manifest_reader.dart`.

## Verification

- `#1142`-`#1146`: each mutant applied to the source makes `test/self_host/manifest_reader_test.dart` fail (killed), verified one by one
- `dart format --set-exit-if-changed` clean on the changed file

Closes: #1142
Closes: #1143
Closes: #1144
Closes: #1145
Closes: #1146
