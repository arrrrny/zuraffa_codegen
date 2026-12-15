# Bug Assessment: zorphy emitted as a runtime dependency and stale constraint literals

- **Slug**: zorphy-runtime-dep-constraints
- **Created**: 2026-12-15
- **Source**: https://github.com/arrrrny/zuraffa_codegen/issues/733 (host `github.com` — allowlisted URL branch)
- **Verdict**: valid
- **Severity**: medium

## Report (verbatim or summarized)

Issue #733, "bug(scaffold,cli): move zorphy from dependencies to dev_dependencies in scaffolded apps and fix stale version/SDK constraints":

1. **Runtime dependency leak:** `lib/src/cli/scaffold.dart:160,178` and `lib/src/app/app_composition_factory.dart:205` emit `zorphy: ^3.3.3` under `dependencies:` instead of `dev_dependencies:` in generated app `pubspec.yaml` files, pulling compiler tooling into app runtime graphs.
2. **Hardcoded stale constraint literals:**
   - `scaffoldZorphyConstraint = '^3.3.3'` (`scaffold.dart:160`) is below `zuraffa_core`'s `^3.9.0` floor.
   - `manifest_reader.dart:236` carries a `^3.0.2` fallback.
   - `version.dart:23` emits `emittedSdkConstraint = '^3.13.0'` while `zuraffa_codegen/pubspec.yaml:10` requires `^3.14.0`.
3. **Tooling & docs drift:** `pubspec.yaml:77` pins `zuraffa_mutation_gate: ^0.11.0` (vs `^0.11.1` in `zuraffa_core`), and `AGENTS.md:155` documents stale `^3.0.3` version policy.

## Symptom

A scaffolded app (`zfa init`) or composed app (`zfa app`) declares `zorphy` in its
runtime `dependencies:`, so the compiler/build tooling (and its
`analyzer`/`code_builder`/`source_gen` graph) ships in the app's runtime
dependency graph. Its constraints are also stale: the emitted `zorphy` line is
older than the kernel's own floor, and the emitted SDK floor is lower than the
floor the generator itself requires.

## Reproduction

1. `dart run bin/zfa.dart init demo_app` in an empty directory (or call
   `scaffoldFiles('demo_app')` directly).
2. Read `demo_app/pubspec.yaml`: `zorphy: ^3.3.3` sits under `dependencies:`
   beside `zorphy_annotation: ^3.3.3`, and `environment.sdk` is `^3.13.0`.
3. `dart run bin/zfa.dart app` over a manifest produces the same shape from
   `AppCompositionFactory`.
4. Compare the emitted values with this package's own `pubspec.yaml`
   (`environment.sdk: ^3.14.0`, `zorphy: ^3.9.1`) and with the kernel's declared
   zorphy floor.

## Suspected Code Paths

- `lib/src/cli/scaffold.dart:160` — `scaffoldZorphyConstraint = '^3.3.3'`, the stale literal.
- `lib/src/cli/scaffold.dart:174-179` — `_pubspec` emits `sdk: $emittedSdkConstraint` and both zorphy packages under `dependencies:`.
- `lib/src/app/app_composition_factory.dart:200-206` — `_pubspec` repeats the same emission for composed apps.
- `lib/src/self_host/manifest_reader.dart:236` — `defaultZorphyAnnotationConstraint = '^3.0.2'`, the kernel-era fallback.
- `lib/src/version.dart:23` — `emittedSdkConstraint = '^3.13.0'`.
- `pubspec.yaml:77` and `AGENTS.md:155` (version policy) — tooling/docs drift.

## Root Cause Hypothesis

**Confidence: high.** The emitted constraints are hand-maintained literals
copied into more than one emitter, and nothing ties them to the metadata they
describe. `layerLine` already shows the repo's answer to the same class of
drift: a single constant pinned to the resolved state by a release test
(`test/release/layer_line_test.dart`). The zorphy/SDK values never got that
treatment, so they froze at the versions current when the scaffold was written.
The placement of `zorphy` under `dependencies:` is the same copy-paste shape:
`zorphy_annotation` is genuinely runtime (generated parts reference its
annotations), while `zorphy` is the dev-time builder.

## Proposed Remediation

**Preferred**: make `lib/src/version.dart` the one metadata source
(`packageSdkConstraint`, `packageZorphyConstraint`), derive
`emittedSdkConstraint` and the scaffold zorphy constraint from it, move
`zorphy` to `dev_dependencies:` in both emitters (keeping
`zorphy_annotation` in `dependencies:`), point the `manifest_reader` fallback at
the same declared line, and add `test/release/package_metadata_test.dart`
pinning every value to `pubspec.yaml`. Update the consumer fixture gate to
resolve the fixture's `zorphy` from `dev_dependencies:` and assert the
scaffolded/composed pubspecs keep it out of `dependencies:`. Bump
`zuraffa_mutation_gate` to `^0.11.1` and refresh `AGENTS.md`'s version policy.

**Alternatives** (rejected):
- Reading this package's own `pubspec.yaml` at runtime via
  `Isolate.resolvePackageUri`: async, unavailable in AOT binaries, and makes
  scaffold output host-dependent — a direct violation of AGENTS.md rule 3
  (deterministic output).

**Files likely to change**:
- `lib/src/version.dart`
- `lib/src/cli/scaffold.dart`
- `lib/src/app/app_composition_factory.dart`
- `lib/src/self_host/manifest_reader.dart`
- `pubspec.yaml` (+ `pubspec.lock`)
- `AGENTS.md`
- `scripts/verify_consumer_fixtures.sh`
- `test/cli/scaffold_test.dart`, `test/app/app_composition_factory_test.dart`,
  `test/app/pubspec_merge_test.dart`, `test/self_host/manifest_reader_test.dart`
- new `test/release/package_metadata_test.dart`

**Tests to add or update**:
- Scaffold and composed pubspecs: `zorphy` only under `dev_dependencies:`,
  `zorphy_annotation` under `dependencies:`.
- Metadata pin test: every constraint constant equals its `pubspec.yaml` value.
- Consumer fixture gate: the fixture resolves `zorphy` as a dev dependency and
  still analyzes/tests green.

## Risks & Considerations

- `mergeAppPubspec` keeps an existing entry where it is (an operator pin is
  never replaced), so an app that already declares `zorphy` in `dependencies:`
  keeps it; only new emissions move.
- Generated `.zorphy.dart` parts are `part of` their parent library and carry
  no imports; the runtime need is `zorphy_annotation`. The move must be proven
  by a compiles-clean/consumer run, not assumed.
- Bumping `zuraffa_mutation_gate` changes `pubspec.lock`; the gate's own tests
  must stay green.

## Open Questions

- None blocking. The issue's `^3.9.0` kernel floor is satisfied by the resolved
  `^3.9.1` line this package declares.
