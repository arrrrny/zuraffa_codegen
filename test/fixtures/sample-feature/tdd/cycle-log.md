# Cycle Log: Sample Feature

Append only. Newest last.

## Baseline

- suite: `dart test` -> 10 passed, 0 failed
- commit: `abc1234`
- recorded: cycle 0, before any change

## Cycle 1: A1 a signed-in user sees only their own orders

- test: `test/fixtures/sample-feature/a1.dart::own only` (new)
- red: `dart test -n "own only"`
  -> `Expected: <2> Actual: <0>` (1 failed)
- green: `lib/orders/repository.dart` added the scoping filter. Suite -> 11 passed
- refactor: none needed
- commit: `d41f8a2`

## Cycle 2: A2 an expired session is rejected with a 401

- test: `test/fixtures/sample-feature/a2.dart::expired` (new)
- red: `dart test -n "expired"`
  -> `Expected: 401 Actual: 200` (1 failed)
- green: `lib/auth/session.dart` added the expiry guard. Suite -> 12 passed
- refactor: extracted `isExpired`
- commit: `e55a9c3`

## Cycle 3: U1 filters orders to the requesting user id

- test: `test/fixtures/sample-feature/u1.dart::scoped` (new)
- red: `dart test -n "scoped"`
  -> `Expected: <1> Actual: <3>` (1 failed)
- green: `lib/orders/repository.dart:42` scoped the query. Suite -> 13 passed
- refactor: none needed
- commit: `f6b0d4e`