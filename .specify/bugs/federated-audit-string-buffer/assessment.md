# Bug Assessment: Remove StringBuffer from the federated platform scanner

- **Slug**: federated-audit-string-buffer
- **Created**: 2026-12-21T02:30:00+03:00
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/1317 (pasted full-suite failure on codegen master `abe3b99761c64e9215d7e0e4fc982c177af6f5f7`)
- **Verdict**: valid; reproduced independently on clean master
- **Severity**: high (master/release-blocking regression introduced by #1309)

## Report

`dart test -j 1 test/core/no_string_buffer_codegen_test.dart --plain-name 'no source under lib/ or bin/ instantiates StringBuffer'` fails:

```text
Expected: empty
Actual: ['lib/src/proof/federated_plugin_audit.dart']
these sources build output with StringBuffer instead of package:code_builder:
lib/src/proof/federated_plugin_audit.dart
```

## Symptom

Current master violates the repository's zero-`StringBuffer` rule and cannot pass its full suite or release gate. The failure is independent of PR #1316.

## Reproduction

1. Check out clean master `abe3b99761c64e9215d7e0e4fc982c177af6f5f7` and resolve the enforced lockfile.
2. Run `dart test -j 1 test/core/no_string_buffer_codegen_test.dart --plain-name 'no source under lib/ or bin/ instantiates StringBuffer'`.
3. Observe the AST gate name `lib/src/proof/federated_plugin_audit.dart`.

Evidence: `/tmp/zuraffa-codegen-stringbuffer-master-red.log` on the release host.

## Suspected Code Paths

- `lib/src/proof/federated_plugin_audit.dart:380-420` — `_code` accumulates scanner output in a `StringBuffer`.
- `test/core/no_string_buffer_codegen_test.dart:61-78` — the repository-wide AST gate that rejects the instantiation.
- `test/proof/federated_plugin_audit_test.dart` — behavioral coverage for platform-contract detection, comments, re-exports, and unrelated SDK `Platform` types.

## Root Cause Hypothesis

High confidence: review-fix commit `4319a26b` from PR #1309 added the `_code` scanner and its `StringBuffer` at line 381. `git blame` attributes the entire scanner to that commit; the parent does not contain the instantiation. The implementation must change without weakening the gate or altering scanner behavior.

## Proposed Remediation

**Preferred**: Replace only the accumulation mechanism in `_code`: collect the same chunks in a `List<String>` and return `chunks.join()`. Preserve every branch, substring boundary, comment removal, raw/triple-quote handling, `keepStrings` behavior, and returned whitespace exactly. Do not exempt the file from the AST gate and do not rewrite the scanner with regexes.

**Alternatives**:
- Exempt this non-emitter file from the zero-`StringBuffer` scan. Rejected: the gate explicitly covers all `lib/` and `bin/`, with no exemptions.
- Replace the scanner with a broad regex. Rejected: that risks changing comment/string behavior and the #1309 contract-detection fixes.

**Files likely to change**:
- `lib/src/proof/federated_plugin_audit.dart`
- `.specify/bugs/federated-audit-string-buffer/**` (workflow evidence)

**Tests to add or update**:
- Use the existing zero-`StringBuffer` gate as the red/green regression test.
- Run the complete federated-plugin audit suite unchanged to prove behavior is preserved.
- Add focused public-behavior cases only if the existing suite leaves a scanner branch uncovered; do not expose private implementation solely for testing.

## Risks & Considerations

- `keepStrings: true` must retain import/export literals for `_platformImport`.
- Default `_code` must blank string contents so messages and unrelated `Platform` names do not create false lifecycle ownership.
- Comment and quote boundaries must remain byte-identical; list joining must not insert separators.
- No generated files or public API shapes should change.

## Open Questions

- Does the full merge-result suite contain any additional failure after this one? The run is still in progress and must be read to its final summary.

## This run (implement task)

Reproduced on a fresh clone of master `abe3b997` after `dart pub get --enforce-lockfile`:

```text
00:03 +0 -1: no source under lib/ or bin/ instantiates StringBuffer [E]
  Expected: empty
    Actual: ['lib/src/proof/federated_plugin_audit.dart']
```

Fix: `_code` accumulates the identical chunks in a `List<String>` and returns
`join()` (no separator), leaving every branch and boundary untouched.
