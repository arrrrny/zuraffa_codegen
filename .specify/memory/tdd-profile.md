# TDD stack profile — zuraffa_codegen (Dart)

Verified on this host (`dart 3.14.0`):

| Purpose | Command |
| --- | --- |
| single test | `dart test <test/path_test.dart>` |
| full suite | `dart test -j 2` (fleet concurrency cap) |
| analyzer | `dart analyze --fatal-infos` |
| pairing gate | `dart run tool/mutation_gate.dart --check-tdd-pairing --all` |
| module-size gate | `dart test test/release/module_size_ceiling_test.dart` |
| mutation inventory | `dart test test/release/mutation_scope_inventory_test.dart` |

Generation (`build_runner`) is not part of the loop: generated parts are
builder output and exempt from pairing and the module ceiling.
