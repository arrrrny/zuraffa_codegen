# Bug Assessment: the X-Ray node name message is unasserted (mutation survivor)

- **Slug**: xray-diff-name-message
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/941 (host `github.com` — allowlisted URL branch)
- **Verdict**: valid
- **Severity**: low

## Report (summarized)

Issue #941, filed by `github-actions[bot]` with labels `bug`, `mutation-survivor`:
`mutation_test` reports an undetected mutant at `lib/src/mcp/xray_bridge/xray_diff.dart:53`.
The original throw is

```dart
throw FormatException('X-Ray node "$id" needs a string "name"');
```

and the mutant changes the product spelling:

```dart
throw FormatException('X+Ray node "$id" needs a string "name"');
```

Reproduce: `bash scripts/mutation_secondary.sh --manifest mutation-scope-catalog.xml --file lib/src/mcp/xray_bridge/xray_diff.dart`.

## Symptom

The test command runs and passes with the mutated source in place: no test
asserts the message of the `"name"` branch, so the spelling change is invisible.

## Reproduction

1. `dart test -j 2 test/mcp/xray_bridge/xray_diff_test.dart` is green on the current tree.
2. Change `X-Ray` to `X+Ray` in the line-53 message.
3. Re-run the same command: it is still green — the mutant survives.

## Suspected Code Paths

- `lib/src/mcp/xray_bridge/xray_diff.dart:53` — `xrayTreeNodeFromJson`'s `name is! String` throw.
- `test/mcp/xray_bridge/xray_diff_test.dart:34` — `fromJson rejects a node without an id`
  asserts only `throwsA(isA<FormatException>())`, and nothing exercises a node without a name.
- `test/mcp/xray_bridge/xray_bridge_handlers_test.dart:47` — pins the `"id"` message exactly
  through the handler, but no handler test drives a node whose `name` is missing.

## Root Cause Hypothesis

A missing assertion, per `AGENTS.md` rule 14: the `"name"` branch's
`FormatException` payload is asserted nowhere, so a text change inside the throw
is unobservable. The sibling `"id"` message is pinned exactly by the handlers
test, which is why its mutant dies. Confidence: high.

## Proposed Remediation

**Preferred**: add a test to the paired suite that asserts the exact
`FormatException.message` for a node with an id but no name. No source change is
needed — the source is already correct; the mutation is killed by the assertion
alone.

**Files likely to change**:
- `test/mcp/xray_bridge/xray_diff_test.dart`

**Tests to add or update**:
- `xrayTreeNodeFromJson({'id': 'n1'})` asserts
  `message == 'X-Ray node "n1" needs a string "name"'` (and the id appears in it).

## Risks & Considerations

- None: a test-only change; the gate is the mutation sweep on the file.

## Open Questions

- None.
