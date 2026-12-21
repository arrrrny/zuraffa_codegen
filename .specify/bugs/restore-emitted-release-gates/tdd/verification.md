# Verification: Restore emitted release gates

- **Slug**: restore-emitted-release-gates
- **Verified**: 2026-12-21
- **Head**: `ef176fe9` (rebased onto `origin/master` = `a79ecc7e`)
- **Engine deviation**: `zfa tdd verify` only (plan/run unavailable in `zfa 8.0.0-dev.56`); manual red-green cycles in `./tdd/cycle-log.md`.

## Deterministic audit

- Command: `zfa tdd verify --branch --base origin/master`
- Verdict: FAIL 0/16 test-first — every changed `lib/src` file pairs with its test in the SAME_COMMIT (or EXISTING_TEST), so the audit's test-first criterion is 0 by construction.
- Disposition: **test-after waiver** per the fleet TDD gate. The wave is (a) emitter fixes whose tests changed in the same commit as the emitter (`453d223c`), and (b) behavior-preserving structural extractions verified by unchanged golden/compiles-clean suites, each carrying an explicit `test-after waiver:` line in the cycle log. The PR body carries the waiver line.

## Acceptance evidence

| criterion | command | result |
| --- | --- | --- |
| AC-1 emitted lint clean | `dart test -j 2 test/self_host/flutter_bridges_compiles_clean_test.dart` (in full suite) | GREEN |
| AC-2 modules under ceiling | `dart test -j 2 test/release/module_size_ceiling_test.dart` | GREEN (zero offenders, baseline empty, budget 0 unchanged) |
| AC-3 typed retryable disposal | `dart test -j 2 test/release/emitted_layer3_contract_test.dart` (in full suite) | GREEN |
| AC-4 complete verification | `dart test -j 2` | **GREEN: +4611 ~3, 0 failures, EXIT=0** (`/tmp/zuraffa-codegen-1324-full-fixed2.log`) |

## Supporting gates

- `dart run tool/mutation_gate.dart --check-tdd-pairing --all` → every source has a paired test
- `dart test -j 2 test/release/mutation_scope_inventory_test.dart` → pass (six new sources declared)
- `dart test -j 2 test/release/mutation_weights_inventory_test.dart` → pass (census: 4563 mutants / 198 files)
- `dart analyze lib test --fatal-infos` → no issues
- `dart format --output=none --set-exit-if-changed lib bin test` → clean
- Real emitted Flutter analysis and self-host durable composition root → pass (in full suite)

## Suite runs

1. Pre-rebase tree (`5b259f98`): `+4489 ~3 -1` — the one failure was `mutation_weights_inventory_test` correctly flagging the two new scoped files as unmeasured; census taken.
2. Rebased tree with browser_rpc splits (`ef176fe9`): `+4611 ~3 -0`, EXIT=0.
