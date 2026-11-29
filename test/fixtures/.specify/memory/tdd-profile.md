---
detected_at: abc1234
ecosystems: [dart]
default: dart
stacks:
  dart:
    cwd: .
    runner: package:test
    single: 'dart test -n "{name}"'
    file: 'dart test {file}'
    suite: 'dart test'
    coverage: 'dart test --coverage'
    mutation: 'dart run mutation_test --mutate "{files}"'
    test_glob: "test/**/*_test.dart"
---

# Conventions to match

- Use `package:test` with `expect(...)`.
- One behavior per `test(...)` block.