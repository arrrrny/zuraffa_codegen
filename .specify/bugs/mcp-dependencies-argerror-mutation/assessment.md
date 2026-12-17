# Bug Assessment: mutation survivor in the MCP dependencies ArgumentError

- **Slug**: mcp-dependencies-argerror-mutation
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/924 (verbatim body carried by the pool brief)
- **Verdict**: valid
- **Severity**: low

## Report (verbatim or summarized)

> ## Mutation survivor
>
> Manifest: `mutation-scope-catalog.xml`
> File: `lib/src/mcp/mcp_spec_parsers.dart`
> Line: 38
>
> Original:
>
>     throw ArgumentError.value(
>             rawDependencies,
>             'dependencies',
>             '"dependencies" must be an array of dependency objects',
>           );
>
> Mutation (no test killed it):
>
>     throw ArgumentError.value(
>             rawDependencies,
>             '"dependencies" must be an array of dependency objects',
>             'dependencies',
>           );
>
> `mutation_test` reported this mutant as **undetected**: the test command ran and passed with the mutated source in place.
>
> Reproduce: `bash scripts/mutation_secondary.sh --manifest mutation-scope-catalog.xml --file lib/src/mcp/mcp_spec_parsers.dart`

URL trust: `https://github.com/arrrrny/zuraffa_codegen/issues/924` — host `github.com`, allowlisted. The page content was already retrieved verbatim through the pool brief, so no extra fetch was issued.

## Symptom

`ArgumentError.value(rawDependencies, name, message)` has its `name` and `message`
arguments swapped, and the suite stays green: the error still *is* an
`ArgumentError`, so an assertion of `isA<ArgumentError>()` cannot see the swap.
Expected: a mistyped `dependencies` argument reports `name == 'dependencies'`
and the explanatory message. Observed: the mutant passes every existing test.

## Reproduction

1. Check out `master` (`029a0e6`) of `arrrrny/zuraffa_codegen`.
2. Apply the mutant above to `lib/src/mcp/mcp_spec_parsers.dart:38`.
3. Run `dart test -j 2 test/mcp/mcp_spec_parsers_test.dart` → all 8 tests pass (survivor reproduced).

## Suspected Code Paths

- `lib/src/mcp/mcp_spec_parsers.dart:36-43` — the `rawDependencies` type check and its `ArgumentError.value`.
- `test/mcp/mcp_spec_parsers_test.dart` — the paired suite; it exercises valid `dependencies` and mistyped `phases`, but never a mistyped `dependencies`, and asserts nothing about the error's `name`/`message`.

## Root Cause Hypothesis

High confidence: a missing assertion. No test passes a non-list `dependencies`
value, and the existing argument-error tests assert only `isA<ArgumentError>()`,
which the swapped-argument mutant satisfies. `ArgumentError.value` stores its
second and third positional arguments in the `name` and `message` fields, so the
swap is observable only by asserting those fields.

## Proposed Remediation

**Preferred**: add a test in `test/mcp/mcp_spec_parsers_test.dart` that calls
`McpSpecParsers.useCaseSpec` with `'dependencies': 'nope'` and asserts
`throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'dependencies')
.having((e) => e.message, 'message', '"dependencies" must be an array of
dependency objects'))`. The source is correct as written; the test is the fix.

**Files likely to change**:
- `test/mcp/mcp_spec_parsers_test.dart`

**Tests to add or update**:
- `rejects a mistyped dependencies argument, naming it` (kills the mutant: red under the mutant, green on the original).

## Risks & Considerations

- None to the public API: test-only change.
- The same missing-assertion shape may exist for the sibling `phases` and `taskVersion` throws; they are outside this issue's scope.

## Open Questions

- None.
