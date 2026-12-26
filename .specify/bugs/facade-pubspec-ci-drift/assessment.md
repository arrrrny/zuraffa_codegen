# Bug Assessment: zuraffa facade pubspec emitter omits zuraffa_ci

- **Slug**: facade-pubspec-ci-drift
- **Created**: 2026-12-26T00:00:00Z
- **Source**: arrrrny/zuraffa_codegen#1880 (pasted issue body)
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

`zaffa self-host emit` regenerates the zuraffa facade pubspec.yaml with
dev_dependencies containing only lints+test — it omits zuraffa_ci. Adding
`zuraffa_ci: ^1.5.7` to zuraffa/pubspec.yaml by hand, then running zuraffa CI
(`.github/workflows/ci.yaml`: `zfa self-host emit` + `verify --strict`,
lines 101-104), re-emits the pubspec and byte-diffs it: the hand-added
zuraffa_ci line is dropped -> drift -> verify --strict exit 3 -> red CI.
zuraffa is public, so a red verify job blocks the merge gate.

## Symptom

The zuraffa facade (Layer 3 package `zuraffa`) emitter does not declare
`zuraffa_ci` in the emitted pubspec's dev_dependencies, so a consumer that
adds `zuraffa_ci: ^1.5.7` by hand sees its committed pubspec drift on the next
self-host emit, turning CI red.

## Reproduction

1. Clone arrrrny/zuraffa; add `zuraffa_ci: ^1.5.7` to pubspec.yaml
   dev_dependencies.
2. Run `zfa self-host emit` (pinned zuraffa_codegen 8.0.0-dev.65) against it.
3. Diff the emitted pubspec.yaml against the committed one: the only diff is
   the missing `zuraffa_ci` line (emitter dropped it).

## Suspected Code Paths

- `lib/src/self_host/zuraffa_package_pubspec.dart` — `ZuraffaPackageEmitter._pubspec` builds the facade pubspec; its `dev_dependencies` literal (lines ~58-66) lists only `lints` and `test`.
- `lib/src/self_host/zuraffa_package_emitter.dart` — caller of `_pubspec` (lines 185), comment states the dep set "is exactly what the emitted files import (plus the `test` and `lints` dev-dependencies)".
- Consumer: arrrrny/zuraffa `pubspec.yaml` (dev_dependencies lacks zuraffa_ci today) and `tool/zfa_self_host_gate/pubspec.yaml` (pins zuraffa_codegen for the CI emit).

## Root Cause Hypothesis

High confidence. The facade pubspec emitter owns the emitted dev_dependencies
and enumerates only `lints`/`test`; the `zuraffa_ci` CI tool is a dev
dependency of the generated facade but is not in the emitter's list, so any
consumer commit that adds it is reverted by the next emit. The fix belongs in
the emitter (per the issue remediation), not the consumer.

## Proposed Remediation

**Preferred**: add `zuraffa_ci: ^1.5.7` to the facade pubspec's
`dev_dependencies` in `ZuraffaPackageEmitter._pubspec`, with a named constant
or inline entry, and update the full-emission golden + a regression test
(failing on the unfixed tree, passing after). No path override; a caret range
so a consumer's newer zuraffa_ci still resolves.

**Files likely to change**:
- `lib/src/self_host/zuraffa_package_pubspec.dart` (emitter + doc comment)
- `test/self_host/zuraffa_package_emitter_test.dart` (regression test)
- `test/self_host/fixtures/full_emission.pubspec.txt` (golden)

**Tests to add or update**:
- regression: emitted facade dev_dependencies contains `zuraffa_ci: ^1.5.7`
- golden `full_emission.pubspec.txt` gains the line (byte-equality test)

## Risks & Considerations

- The emitted dev dependency is a caret range, not an exact pin, so consumers
  can resolve a newer zuraffa_ci; the zuuraffa committed line `^1.5.7` must
  equal the emitted text for zero drift.
- The facade's zero-tool-time invariant is about runtime `dependencies`;
  zuraffa_ci is dev-only and matches what the zuuraffa consumer carries.
- Downstream: the zuuraffa consumer must re-pin zuraffa_codegen to a version
  containing this fix and re-emit (criteria 2/3) — that PR is downstream of
  this codegen release.

## Open Questions

- [NEEDS CLARIFICATION: none blocking — the issue names the exact constraint
  `^1.5.7` and the remediation target.]