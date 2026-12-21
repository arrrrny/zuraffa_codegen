# Remove StringBuffer from the federated platform scanner

## Behavior

`FederatedPluginAudit._code` must produce exactly the same sanitized source as before without instantiating `StringBuffer`. It accumulates output chunks in a list and joins them with no separator. Comment removal, string blanking/preservation, raw and triple-quoted literal handling, and platform-contract detection remain unchanged.

## Acceptance

- [ ] AC-1: `lib/src/proof/federated_plugin_audit.dart` contains no `StringBuffer` instantiation and the repository-wide AST gate passes.
- [ ] AC-2: `_code` returns `chunks.join()` with no inserted separator and preserves every existing scanner branch and boundary.
- [ ] AC-3: The complete `test/proof/federated_plugin_audit_test.dart` suite passes unchanged, including comment, re-export, string-literal, and unrelated-`Platform` cases.
- [ ] AC-4: Format, fatal-infos analysis, and branch TDD verification pass on the fix commit.

## Reproduction

On clean master `abe3b997`, run:

```sh
dart test -j 1 test/core/no_string_buffer_codegen_test.dart --plain-name 'no source under lib/ or bin/ instantiates StringBuffer'
```

The gate fails with `Actual: ['lib/src/proof/federated_plugin_audit.dart']`. Evidence: `/tmp/zuraffa-codegen-stringbuffer-master-red.log`.
