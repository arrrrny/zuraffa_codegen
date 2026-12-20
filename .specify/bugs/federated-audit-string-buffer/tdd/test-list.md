---
feature: federated-audit-string-buffer
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 4
planned_at: abe3b997
updated_at: abe3b997
suite_baseline: red (zero-StringBuffer gate)
---

# Test List: Remove StringBuffer from the federated platform scanner

## Outer loop: acceptance behaviors

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| A1 | No source under lib/ or bin/ instantiates StringBuffer | AC-1 | example | DONE | test/core/no_string_buffer_codegen_test.dart |
| A2 | Scanner chunks join without separators and preserve all existing branches and boundaries | AC-2 | example | DONE | test/proof/federated_plugin_audit_test.dart |
| A3 | Federated platform-contract detection remains behaviorally unchanged | AC-3 | characterization | BASELINE | test/proof/federated_plugin_audit_test.dart |
| A4 | Format, fatal-infos analysis, and branch TDD verification pass | AC-4 | characterization | BASELINE | test/proof/federated_plugin_audit_test.dart |

## Inner loop: unit behaviors

No new public behavior. The implementation-only accumulation change is graded by the existing repository-wide AST gate and the established public federated-audit behavior suite.

## Out of scope

- Exempting the file from the zero-StringBuffer gate.
- Rewriting the scanner with broad regular expressions.
- Changing public API or generated output.

## Verification commands

- Red/green gate: `dart test -j 1 test/core/no_string_buffer_codegen_test.dart --plain-name 'no source under lib/ or bin/ instantiates StringBuffer'`
- Behavior: `dart test -j 2 test/proof/federated_plugin_audit_test.dart`
- Static: `dart format --output=none --set-exit-if-changed lib/src/proof/federated_plugin_audit.dart && dart analyze --fatal-infos lib/src/proof/federated_plugin_audit.dart`
- Evidence: `zfa tdd verify --branch --base origin/master`
