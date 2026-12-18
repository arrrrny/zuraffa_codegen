# Bug Assessment: mutation survivor in the MCP requiredString ArgumentError

- **Slug**: mcp-required-string-argerror-mutation
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/930 (verbatim body carried by the pool brief)
- **Verdict**: valid
- **Severity**: low

## Report (verbatim or summarized)

> ## Mutation survivor
>
> Manifest: `mutation-scope-catalog.xml`
> File: `lib/src/mcp/mcp_tool_support.dart`
> Line: 59
>
> Original:
>
>     throw ArgumentError.value(
>             value,
>             key,
>             '"$key" must be a non-empty string',
>           );
>
> Mutation (no test killed it):
>
>     throw ArgumentError.value(
>             value,
>             '"$key" must be a non-empty string',
>             key,
>           );
>
> `mutation_test` reported this mutant as **undetected**: the test command ran and passed with the mutated source in place. Per `AGENTS.md` rule 14 that is a missing assertion or a source shape that hides the change.
>
> Reproduce: `bash scripts/mutation_secondary.sh --manifest mutation-scope-catalog.xml --file lib/src/mcp/mcp_tool_support.dart`

URL trust: `https://github.com/arrrrny/zuraffa_codegen/issues/930` — host `github.com`, allowlisted. The content was already retrieved verbatim through the pool brief, so no extra fetch was issued.

## Symptom

`ArgumentError.value(value, name, message)` has its `name` and `message`
arguments swapped, and the suite stays green: the thrown object still *is* an
`ArgumentError`, so an assertion of `isA<ArgumentError>()` cannot see the swap.
Expected: a missing, blank or non-string `requiredString` value reports
`name == 'name'` and the explanatory message. Observed: the mutant passes every
existing test.

## Reproduction

1. Check out `master` (`6af9331`) of `arrrrny/zuraffa_codegen`.
2. Apply the mutant above to `lib/src/mcp/mcp_tool_support.dart:59-63`.
3. Run `dart test -j 2 test/mcp/mcp_tool_support_test.dart` → all 12 tests pass (survivor reproduced).

## Suspected Code Paths

- `lib/src/mcp/mcp_tool_support.dart:56-66` — `McpToolArguments.requiredString` and its `ArgumentError.value`.
- `test/mcp/mcp_tool_support_test.dart:18-37` — the paired suite; it covers the three rejected shapes but asserts only `isA<ArgumentError>()`, never the error's `name`/`message`.

## Root Cause Hypothesis

High confidence: a missing assertion. `ArgumentError.value` stores its second
and third positional arguments in the `name` and `message` fields, so the swap
is observable only by asserting those fields; the existing test asserts the
type alone, which the mutant satisfies.

## Proposed Remediation

**Preferred**: strengthen the existing test in
`test/mcp/mcp_tool_support_test.dart` so each rejected value asserts
`throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'name')
.having((e) => e.message, 'message', '"name" must be a non-empty string'))`.
The source is correct as written; the test is the fix.

**Files likely to change**:
- `test/mcp/mcp_tool_support_test.dart`

**Tests to add or update**:
- `requiredString rejects a missing, blank or non-string value` (kills the mutant: red under the mutant, green on the original).

## Risks & Considerations

- None to the public API: test-only change.
- The same missing-assertion shape may exist for the sibling `optionalString`,
  `optionalBool` and `stringList` throws; they are outside this issue's scope.

## Open Questions

- None.
