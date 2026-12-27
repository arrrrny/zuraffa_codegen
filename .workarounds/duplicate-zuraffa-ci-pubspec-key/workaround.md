# Workaround: duplicate-zuraffa-ci-pubspec-key

- **Issue**: https://github.com/arrrrny/zuraffa_codegen/issues/1961
- **Source**: `EXAMPLE_PLAN.md` (`REQ-13: Self-Host Manifest, Verifier & Layer 3 Emitters`), `zuraffa_codegen@8.0.0-dev.68` (`d6493ad5`)
- **Status**: active

## Why
`ZuraffaPackagePubspecEmitter._pubspec` (`lib/src/self_host/zuraffa_package_pubspec.dart:68` and `:75`) emits `zuraffa_ci` twice in `dev_dependencies:` (`^1.5.7` and `$_facadeZuraffaCiConstraint` = `^1.5.9`), causing strict YAML parsing (`loadYaml`) to throw `YamlException: Duplicate mapping key.`.

## What
- `example/bin/scenarios/req_11_15.dart`: In `verifyReq13SelfHost()`, catches `YamlException` when strictly parsing the emitted `zuraffa/pubspec.yaml`, records the workaround against `arrrrny/zuraffa_codegen#1961`, and continues verifying determinism and `SelfHostVerifier` pass/drift detection.
- `EXAMPLE_PLAN.md`: Marks `REQ-13` as `WORKAROUND(#1961)` and logs the row in Section 6.

## Proper implementation plan
1. Remove the stale `'  zuraffa_ci: ^1.5.7',` line from `lib/src/self_host/zuraffa_package_pubspec.dart`.
2. Add a strict `loadYaml()` assertion to the self-host pubspec emitter test verifying unique mapping keys and `dev_dependencies['zuraffa_ci'] == '^1.5.9'`.

## Exit criteria
- `loadYaml(emittedPubspec)` succeeds cleanly in `verifyReq13SelfHost()` with zero workaround comment.
- Issue `#1961` is closed.
