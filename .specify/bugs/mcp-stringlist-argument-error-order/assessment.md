# Bug Assessment: stringList's ArgumentError argument order is unasserted (mutation survivor)

- **Slug**: mcp-stringlist-argument-error-order
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/931 (host `github.com` — allowlisted URL branch)
- **Verdict**: valid
- **Severity**: low

## Report (summarized)

Issue #931, filed by `github-actions[bot]` with labels `bug`, `mutation-survivor`:
`mutation_test` reports an undetected mutant at `lib/src/mcp/mcp_tool_support.dart:93`.
The original throw is

```dart
throw ArgumentError.value(
  value,
  key,
  '"$key" must be an array of strings',
);
```

and the mutant swaps the last two positional arguments:

```dart
throw ArgumentError.value(
  value,
  '"$key" must be an array of strings',
  key,
);
```

Reproduce: `bash scripts/mutation_secondary.sh --manifest mutation-scope-catalog.xml --file lib/src/mcp/mcp_tool_support.dart`.

## Symptom

The test command runs and passes with the mutated source in place: no test asserts
which of `ArgumentError.name` / `ArgumentError.message` carries the key and which
carries the human-readable message, so the swap is invisible.

## Reproduction

1. `dart test -j 2 test/mcp/mcp_tool_support_test.dart` is green on the current tree.
2. Swap the two arguments in `stringList`'s `ArgumentError.value` call.
3. Re-run the same command: it is still green — the mutant survives.

## Suspected Code Paths

- `lib/src/mcp/mcp_tool_support.dart:stringList` — the throwing branch when `value` is not a `List`.
- `test/mcp/mcp_tool_support_test.dart:38` (`optional readers reject a mistyped value`) — asserts only `throwsA(isA<ArgumentError>())`, which both the original and the mutant satisfy.

## Root Cause Hypothesis

A missing assertion, per `AGENTS.md` rule 14: the test pins the exception type but
not its payload, so an argument-order change inside the throw is unobservable.
Confidence: high.

## Proposed Remediation

**Preferred**: strengthen the paired test to assert the thrown `ArgumentError`'s
`name`, `message` and `invalidValue`, so the argument order is pinned. No source
change is needed — the source is already correct; the mutation is killed by the
assertion alone.

**Files likely to change**:
- `test/mcp/mcp_tool_support_test.dart`

**Tests to add or update**:
- `stringList` on a non-list value asserts `name == 'x'`,
  `message == '"x" must be an array of strings'`, `invalidValue == the value`.

## Risks & Considerations

- None: a test-only change; the gate is the mutation sweep on the file.

## Open Questions

- None.
