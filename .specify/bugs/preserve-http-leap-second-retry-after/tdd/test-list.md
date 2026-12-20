---
feature: preserve-http-leap-second-retry-after
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 4
planned_at: 163f50d
updated_at: 163f50d
suite_baseline: green
---

# Test List: Preserve HTTP leap-second Retry-After handling

## Outer loop: acceptance behaviors

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| A1 | At `2016-12-31T23:59:59Z`, `Retry-After: Sat, 31 Dec 2016 23:59:60 GMT` yields `Duration(seconds: 1)` through the emitted transport | AC-1 | example | DONE | test/self_host/sync_factory_test.dart |
| A2 | `:60` outside `23:59` yields `null` through the emitted transport | AC-2 | example | BASELINE | test/self_host/sync_factory_test.dart |
| A3 | Existing impossible calendar dates and out-of-range times remain `null` | AC-3 | example | BASELINE | test/self_host/sync_factory_test.dart |
| A4 | The emitted-source contract pins the legal leap-second branch | AC-4 | contract | DONE | test/self_host/sync_http_json_support_emitters_test.dart |

## Inner loop: unit behaviors

### `lib/src/self_host/sync_http_json_support_emitters.dart`

| id | behavior | traces | kind | state | test |
| --- | --- | --- | --- | --- | --- |
| U1 | The emitter validates a legal `23:59:60` using second `59`, then adds one second | AC-1 | contract | DONE | test/self_host/sync_http_json_support_emitters_test.dart |
| U2 | The emitter does not classify `:60` outside `23:59` as a leap second | AC-2 | contract | BASELINE | test/self_host/sync_factory_test.dart |

## Invariants and edge cases still to place

- None.

## Out of scope

- Other `Retry-After` wire forms: delay-seconds and ordinary HTTP-dates already have passing coverage.
- Hand-editing generated facade output: the fix must be regenerated from this emitter.

## Verification commands

- Single test: `dart test <test/path_test.dart>`
- Full suite: `dart test -j 2` (fleet concurrency cap)
- Analyzer: `dart analyze --fatal-infos`
- Pairing gate: `dart run tool/mutation_gate.dart --check-tdd-pairing --all`
- Module-size gate: `dart test test/release/module_size_ceiling_test.dart`
- Mutation inventory: `dart test test/release/mutation_scope_inventory_test.dart`
