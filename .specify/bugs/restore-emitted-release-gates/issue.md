# Bug Issue: restore emitted lint, module-size and typed-failure gates on master

- **Slug**: restore-emitted-release-gates
- **Fetched**: 2026-12-20T23:57:39Z
- **Issue**: 1324
- **URL**: https://github.com/arrrrny/zuraffa_codegen/issues/1324
- **State**: open
- **Severity**: unknown
- **Author**: arrrrny
- **Labels**: bug

## Body

## Reproduction

Clean `master` at `6e3fed2d91cfe335b74e75e022c20e1ae66b68c5`, `dart test -j 2`.
Full log: `/tmp/zuraffa-codegen-master-6e3fed2-full.log` on the release worker.

## Failure 1: emitted Flutter navigation tests are not lint-clean

`test/self_host/flutter_bridges_compiles_clean_test.dart` fails because the real emitted `test/navigation/zfa_navigation_test.dart` has three `unnecessary_brace_in_string_interps` infos at lines 575, 576 and 579 under the consumer's `flutter_lints` + strict analysis options.

The emitter writes simple property accesses as `'${fast.errorOrNull}'`, `'${pushed.errorOrNull}'`, and `'${popped.errorOrNull}'` in `lib/src/self_host/flutter_navigation_test_delegate_lifecycle.dart`. Equivalent braced simple interpolations occur throughout the emitted navigation suite, so the fix must cover the emitter paths, not only these three golden lines.

## Failure 2: four new modules exceed the 500-line ceiling

`test/release/module_size_ceiling_test.dart` reports:

- `lib/src/plugins/usecase/usecase_plugin.dart`: 648 lines
- `lib/src/proof/federated_plugin_audit.dart`: 589 lines
- `lib/src/self_host/flutter_bridge_test_emitters.dart`: 667 lines
- `lib/src/self_host/flutter_navigation_test_delegate.dart`: 510 lines

The baseline is empty and the gate explicitly requires decomposition rather than adding entries. Introducing changes include #1296, #1307, #1309 and #1310.

## Failure 3: emitted Layer 3 disposal throws a raw exception

`test/release/emitted_layer3_contract_test.dart` reports `lib/src/di/zfa_container.dart: throw StateError`.

`DiBootstrapContainerEmitters._disposeContainerMethod` introduced the aggregate `throw StateError(...)` while fixing retryable disposal in #1303. The retry behavior is intentional, but the repository contract requires a typed `AppFailure` or the kernel's `ZfaMisuseError`, not a raw exception. Preserve retryability, reverse-order draining, failed-adapter requeueing and overlap protection while choosing the contract-compliant failure shape.

## Acceptance

- [ ] The real emitted Flutter navigation suite passes `flutter analyze --fatal-infos` under the consumer lint options, with no simple braced interpolation offenders.
- [ ] Every hand-written source outside the approved baseline is at most 500 lines; the four named modules are decomposed and their behavior/golden tests remain green.
- [ ] No emitted Layer 3 source throws `StateError` or `UnsupportedError`; retryable container disposal still passes its dedicated behavior tests with a typed failure.
- [ ] The complete `dart test -j 2` suite passes on clean master.

## Release impact

`zuraffa_codegen 8.0.0-dev.57` must not publish from this red master. Release PR #1322 is prepared, but publication waits for these gates and the candidate's own full suite.

## Comments

None.
