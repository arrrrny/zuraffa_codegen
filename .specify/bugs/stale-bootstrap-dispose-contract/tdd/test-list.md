---
feature: stale-bootstrap-dispose-contract
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 6
planned_at: b7acae8f
updated_at: b7acae8f
suite_baseline: red (stale disposal assertion)
---

# Test List: Align the bootstrap factory test with retryable disposal

## Outer loop: acceptance behaviors

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| A1 | Disposal assertions are scoped to the emitted ZfaContainer.dispose method | AC-1 | example | DONE | test/core/builder/factories/di_bootstrap_factory_test.dart |
| A2 | Disposed/overlapping calls return before a new drain; accepted adapters drain in reverse registration order | AC-2 | example | DONE | test/core/builder/factories/di_bootstrap_factory_test.dart |
| A3 | Failed adapters and errors are collected, failed adapters are requeued, and the aggregate throw leaves the container retryable | AC-3 | example | DONE | test/core/builder/factories/di_bootstrap_factory_test.dart |
| A4 | Successful completion marks disposed, clears the in-flight guard, and clears owned registries in order | AC-4 | example | DONE | test/core/builder/factories/di_bootstrap_factory_test.dart |
| A5 | Focused and related factory/emitter suites pass without production changes | AC-5 | characterization | BASELINE | test/core/builder/factories/di_bootstrap_factory_test.dart |
| A6 | Format, fatal-infos analysis, and TDD evidence audit pass | AC-6 | characterization | BASELINE | test/core/builder/factories/di_bootstrap_factory_test.dart |

## Inner loop: unit behaviors

No hand-written `lib/` behavior changes. The emitter already implements the intended contract and has dedicated tests; only the stale broad factory assertion changes.

## Invariants and edge cases still to place

- The emitted library also contains `ZuraffaBootstrap.dispose`; the test must not accidentally inspect that method.
- Existing typed service resolution, child-scope parent fallback, adapter registration, and LIFO assertions remain unchanged.
- Dedicated retry/overlap/runtime tests remain unchanged.

## Out of scope

- Changing production emitters or generated output.
- Restoring eager `_disposed = true` or swallowing adapter failures.
- Treating the two wrapper-interrupted compile gates as failures; their independent rerun passed 16/16.

## Verification commands

- Focused: `dart test -j 1 test/core/builder/factories/di_bootstrap_factory_test.dart --plain-name 'the container is a scoped locator: typed services, profile child scopes and an owning dispose'`
- Related: `dart test -j 2 test/core/builder/factories/di_bootstrap_factory_test.dart test/core/builder/factories/di_bootstrap_container_emitters_test.dart test/core/builder/factories/di_bootstrap_runtime_emitters_test.dart`
- Analyzer: `dart analyze --fatal-infos test/core/builder/factories/di_bootstrap_factory_test.dart`
- Format: `dart format --output=none --set-exit-if-changed test/core/builder/factories/di_bootstrap_factory_test.dart`
- TDD evidence: `zfa tdd verify .specify/bugs/stale-bootstrap-dispose-contract quick --no-tasks`
