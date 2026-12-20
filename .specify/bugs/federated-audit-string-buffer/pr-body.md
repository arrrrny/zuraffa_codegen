## Summary

Removes the `StringBuffer` introduced by #1309 from `FederatedPluginAudit._code`, restoring the repository-wide zero-`StringBuffer` gate on master.

The scanner now accumulates the same chunks in a `List<String>` and returns `chunks.join()`. Every comment, string-literal, raw/triple-quote, substring-boundary, and `keepStrings` branch is unchanged; no separator is inserted. No public API or generated output changes.

## Root cause

Review-fix commit `4319a26b` in PR #1309 added `_code` with `final out = StringBuffer()` at `lib/src/proof/federated_plugin_audit.dart:381`. The repository's AST gate covers every `lib/` and `bin/` source with no exemptions, so current master `abe3b997` is red independently of PR #1316.

## Verification

- Red on clean master `abe3b997`: `dart test -j 1 test/core/no_string_buffer_codegen_test.dart --plain-name 'no source under lib/ or bin/ instantiates StringBuffer'` failed with `Actual: ['lib/src/proof/federated_plugin_audit.dart']`.
- Green after the fix: the same gate passes 1/1.
- `dart test -j 2 test/proof/federated_plugin_audit_test.dart`: 27/27 passed unchanged, including comments, re-exports, string handling, and unrelated `Platform` types.
- `dart analyze --fatal-infos lib/src/proof/federated_plugin_audit.dart test/proof/federated_plugin_audit_test.dart`: no issues.
- `dart format lib/src/proof/federated_plugin_audit.dart`: 0 changed.

`test-after waiver:` This is an implementation-only repair of an already-red, pre-existing repository gate; it introduces no new observable behavior. The existing gate was run and recorded red before the behavior commit and green afterward, and the complete existing federated-audit behavior suite passes unchanged. The branch auditor reports `EXISTING_TEST` because the paired behavior suite did not need modification.

Closes #1317
