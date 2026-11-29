# Test List: Sample Feature

## Outer loop: acceptance behaviors

| id  | behavior                                    | traces | kind    | state | test                                          |
| --- | ------------------------------------------- | ------ | ------- | ----- | --------------------------------------------- |
| A1  | A signed-in user sees only their own orders | AC-1   | example | DONE  | `test/fixtures/sample-feature/a1.dart`   |
| A2  | An expired session is rejected with a 401   | AC-2   | example | DONE  | `test/fixtures/sample-feature/a2.dart`   |

## Inner loop: unit behaviors

### `lib/orders/repository.dart`

| id  | behavior                                 | traces | kind    | state | test                                        |
| --- | ---------------------------------------- | ------ | ------- | ----- | ------------------------------------------- |
| U1  | Filters orders to the requesting user id | AC-1   | example | DONE  | `test/fixtures/sample-feature/u1.dart` |