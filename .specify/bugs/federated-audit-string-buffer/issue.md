# Bug Issue: Remove StringBuffer from the federated platform scanner

- **Slug**: federated-audit-string-buffer
- **Filed**: 2026-12-21T02:30:00+03:00
- **Issue**: 1317
- **URL**: https://github.com/arrrrny/zuraffa_codegen/issues/1317
- **State**: open
- **Severity**: high (master/release-blocking regression)
- **Labels**: bug

## Acceptance criteria

- [ ] `_code` no longer instantiates `StringBuffer`; chunks are joined without separators.
- [ ] Scanner output and all comment/string/`keepStrings` behavior remain unchanged.
- [ ] The zero-`StringBuffer` AST gate passes on clean master plus the fix.
- [ ] The complete federated-plugin audit suite remains green.
- [ ] Format and fatal-infos analysis pass; branch TDD audit records the test-first evidence.
