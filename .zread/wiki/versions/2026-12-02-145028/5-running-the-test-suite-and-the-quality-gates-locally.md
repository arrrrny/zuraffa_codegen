This page is the operational counterpart to the CI configuration: it tells you exactly which commands the automation runs, what each one proves, and how to reproduce the entire gate on your own machine before you push. The zuraffa_codegen package is a **pure-Dart, dev-time generator** with a deliberately layered assurance model — a fast inner loop of format/analyze/test, wrapped by conformance scans, a mutation gate, and a set of determinism and version-parity checks. Every one of these gates is a plain command you can run locally; nothing here requires a hosted runner. The governing rule is stated bluntly in the contributor contract: `dart analyze --fatal-infos` clean and `dart test` green on every commit. Sources: [AGENTS.md](AGENTS.md#L8-L16)

## The Local Gate at a Glance

The whole quality model is a sequence: resolve dependencies reproducibly, enforce formatting and static analysis, run the suite, then layer on the specialized gates that a plain test run cannot express. The diagram below shows the order the CI `verify` job uses, which is the same order you should run locally.

```mermaid
flowchart TD
    A["dart pub get --enforce-lockfile"] --> B["dart format --set-exit-if-changed"]
    B --> C["dart analyze --fatal-infos"]
    C --> D["dart test -j 2"]
    D --> E{"Conformance scans"}
    E --> F["dependency boundary"]
    E --> G["zero StringBuffer"]
    E --> H["no *Impl naming"]
    E --> I["no JIT zfa spawn"]
    D --> J["Mutation gate --strict"]
    D --> K["Determinism + version parity"]
    F & G & H & I --> L["Green: ready to push"]
    J --> L
    K --> L
```

The inner three commands (format, analyze, test) are the commit-time contract; the conformance scans, mutation gate, and determinism checks are the assurance layer that the CI workflows run as separate jobs. Sources: [.github/workflows/ci.yaml](.github/workflows/ci.yaml#L12-L44)

## Step 1 — Resolve, Format, and Analyze

Dependency resolution is the one step with a subtlety worth internalizing. Because `zuraffa_core` is a `publish_to: none` package that resolves from git, a plain `dart pub get` can re-resolve that git dependency whenever the cached `resolved-ref` becomes unreachable. The `--enforce-lockfile` flag is what guarantees your local run and CI resolve to the **identical** dependency graph, so always use it for a gate run. Sources: [.github/workflows/ci.yaml](.github/workflows/ci.yaml#L29-L34)

Formatting and analysis are strict by design. The formatter runs with `--set-exit-if-changed` over `lib bin test`, so any unformatted file fails the gate rather than silently reformatting. The analyzer runs with `--fatal-infos`, which promotes every lint and info-level diagnostic to a hard error — this is enforced by an `analysis_options.yaml` that additionally elevates `unused_import`, `unused_local_variable`, and `dead_code` to errors and enables `prefer_final_locals`, `unnecessary_this`, `avoid_print`, and `prefer_single_quotes`. Sources: [.github/workflows/ci.yaml](.github/workflows/ci.yaml#L36-L40), [analysis_options.yaml](analysis_options.yaml#L1-L13)

| Command | Purpose | Fails when |
|---------|---------|-----------|
| `dart pub get --enforce-lockfile --no-example` | Reproducible resolve | The lockfile and manifest disagree |
| `dart format --set-exit-if-changed lib bin test` | Formatting gate | Any file is not canonically formatted |
| `dart analyze lib bin test --fatal-infos` | Static analysis | Any error, warning, or info is raised |

## Step 2 — Run the Test Suite

The suite runs with `dart test -j 2`. The concurrency cap of two is not arbitrary: `dart_test.yaml` pins `concurrency: 2` to mirror the shared-host fleet cap, and it applies to any `dart test` invocation that does not pass an explicit `-j` flag. The mutation gate's own commands run serially per `<command>` and are therefore unaffected by this value. Running with `-j 2` locally reproduces the CI behavior exactly. Sources: [dart_test.yaml](dart_test.yaml#L1-L6), [.github/workflows/ci.yaml](.github/workflows/ci.yaml#L42-L43)

The suite is organized as a mirror of `lib/src`: every hand-written source under `lib/src/**.dart` is expected to have a paired `test/**_test.dart`. This is not merely a convention — it is mechanically enforced by the TDD file-pairing gate described below, so the directory layout of `test/` is itself part of the contract. Sources: [lib/src/mutation/mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L56-L68)

## The Conformance Scans

Four architectural rules are enforced as individual tests, each runnable in isolation so a violation names the offending path. These are the rules a plain `dart test` cannot express as ordinary unit assertions, because they inspect the source tree itself. The conformance workflow runs exactly these four scans as separate steps. Sources: [.github/workflows/conformance.yml](.github/workflows/conformance.yml#L1-L49)

| Scan | Test file | What it forbids |
|------|-----------|-----------------|
| Dependency boundary | `test/release/dependency_boundary_test.dart` | Any `flutter`/`get_it`/`hive_ce` dependency; requires `zuraffa_core` present |
| 100% code_builder | `test/core/no_string_buffer_codegen_test.dart` | Any `StringBuffer` instantiation under `lib/` or `bin/` (one documented exemption) |
| Role-descriptive naming | `test/core/no_impl_naming_scan_test.dart` | Any `*Impl` class or `_impl` file stem |
| AOT spawning | `test/core/no_jit_zfa_spawn_scan_test.dart` | Any `Process.run/start` that launches `dart bin/zfa.dart` |

The dependency-boundary scan is an **AST directive walk**, not a regex: it reads only real `import`/`export` URIs, so prose in a doc comment that merely names a forbidden import cannot trip it, while `deferred as` and conditional (`if (c) …`) URIs are resolved the way the analyzer resolves them. Sources: [test/release/dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L8-L74)

The code_builder scan is deliberately scoped to **behavior, not class-name suffixes** — a `FooGenerator` is not the only shape an emitter can take — and it walks the AST of every `lib/**.dart` and `bin/**.dart` file. Its single documented exemption is `lib/tdd_verify.dart`, the hand-written gate runner that tokenizes a command line and emits no Zuraffa code. Sources: [test/core/no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L80)

A companion guard, `test/no_zuraffa_import_test.dart`, enforces the inverse dependency direction: no file under `lib/` may import `package:zuraffa/`, because Layer 3 depends on Layer 2 and never the reverse. Sources: [test/no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L5-L41)

## The Mutation Gate and TDD File-Pairing

The mutation gate is the most demanding local check, and it is driven by a single CLI, `tool/mutation_gate.dart`, with four distinct modes. Understanding the modes is the key to running it correctly, because they are frequently confused: `--run` takes a tool **config** and shells out to the real `mutation_test`, while `--config` grades an already-generated **report**. Sources: [tool/mutation_gate.dart](tool/mutation_gate.dart#L1-L60)

| Mode | Input | What it does | Strict behavior |
|------|-------|--------------|-----------------|
| `--check-tdd-pairing [--all]` | changed files (or all) | Pairs every non-generated `lib/src/**.dart` with an asserting `test/**_test.dart` | Exits non-zero on any unpaired source |
| `--run <config.xml> [--strict]` | mutation_test config | Runs `dart run mutation_test … --format xunit`, then grades the report | Propagates the 100% kill-rate verdict |
| `--config <report.xml> [--strict]` | a generated `*.xunit.xml` | Grades an existing report | Returns the evaluation exit code |
| `--scope <scope.xml> [--strict]` | self-contained scope | Applies each textual mutant itself and runs the scope's own `<test-command>` | Fails unless no mutant survived |

The **strict** verdict is defined precisely: a run is `strictOk` only when `survived == 0 && pairing.ok`. A timeout is explicitly **not** a kill, so the strict gate exits non-zero unless `survivedCount == 0` and `timeoutCount == 0`. This is why the CI mutation job passes `--strict` to every invocation — it is fail-closed by construction. Sources: [lib/src/mutation/mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L280-L281), [mutation-test.config.xml](mutation-test.config.xml#L14-L20)

The default pairing mode is scoped to **changed files** against `origin/master` (falling back to `HEAD`), mirroring `git diff --name-only`. A repo-wide `--all` is intentionally not the CI default, because it is red on arrival against pre-existing unpaired `lib/src/core` files that are being backfilled separately. When you run locally, the changed-files default is what matches CI. Sources: [tool/mutation_gate.dart](tool/mutation_gate.dart#L187-L198), [.github/workflows/mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L33-L37)

The mutation gate is configured by XML scopes, each pairing a set of target directories with the test command that must kill every mutant in them. The foundation scope targets `lib/src/mutation`, the shared builder factories, and `lib/src/plugins`; the plugins scope narrows to the presentation-tier emitters. The `mutation_test` tool config additionally sets `failure="100"`, so the tool itself fails any run below a 100% kill rate. Sources: [mutation-scope.xml](mutation-scope.xml#L16-L23), [mutation-scope-plugins.xml](mutation-scope-plugins.xml#L15-L21), [mutation-test.config.xml](mutation-test.config.xml#L22-L33)

To reproduce the full mutation job locally, run the four commands the workflow runs, in order:

```bash
dart run tool/mutation_gate.dart --check-tdd-pairing
dart run tool/mutation_gate.dart --run mutation-test.config.xml --strict
dart run tool/mutation_gate.dart --scope mutation-scope.xml --strict
dart run tool/mutation_gate.dart --scope mutation-scope-plugins.xml --strict
```

Sources: [.github/workflows/mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L36-L51)

## Determinism, Differential, and Version-Parity Gates

Three further workflows pin properties that ordinary tests assert indirectly. The **generator-differential** job regenerates the checked-in fixtures and asserts byte-identical output against golden, then re-runs the conformance scans; a drift between the live generator and the pinned golden surfaces as a golden mismatch. The **provenance** job pins single-sourcing of the version (`packageVersion` must equal `zfaToolVersion` and the `pubspec.yaml` version) and re-runs the determinism golden. Sources: [.github/workflows/generator-differential.yaml](.github/workflows/generator-differential.yaml#L36-L43), [.github/workflows/provenance.yaml](.github/workflows/provenance.yaml#L36-L42)

The determinism golden lives in `test/tdd_verify_test.dart`: it copies the fixtures into a temp workspace with **no `.git`**, so git history is empty and every DONE behavior classifies deterministically, then asserts the emitted `verification.md` is byte-identical to the checked-in golden. The version single-sourcing is asserted in `test/version_test.dart`, which fails if `lib/src/version.dart` drifts from `pubspec.yaml`. Sources: [test/tdd_verify_test.dart](test/tdd_verify_test.dart#L7-L53), [test/version_test.dart](test/version_test.dart#L7-L27)

Version parity across the three Layer packages is enforced by a standalone script, `scripts/check_three_layer_version_sync.sh`, exercised hermetically by `test/release/version_sync_gate_test.dart` against a throwaway fixture tree. The script asserts that `zuraffa_core`, `zuraffa_codegen`, and `zuraffa` all report the same expected version, and that a `publish_to: none` package can never appear in the publish chain. Sources: [scripts/check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L1-L33), [test/release/version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L5-L17)

Two thin wrapper scripts expose the proof and skew gates over any target project, defaulting to the repo root and propagating the underlying exit code:

```bash
tools/proof_smoke.sh        # zfa proof check  — receipt + boundary chain
tools/run_skew_matrix.sh    # zfa proof skew   — three-layer major/surface contract
```

Sources: [tools/proof_smoke.sh](tools/proof_smoke.sh#L1-L15), [tools/run_skew_matrix.sh](tools/run_skew_matrix.sh#L1-L17)

## Reading Exit Codes

Every non-zero exit from the `zfa` toolchain is machine-actionable: it carries a `--> fix: …` line as its last line, and the code itself is an API that agents parse. When a local gate fails, read the code before the prose. Sources: [lib/src/cli/exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L49)

| Code | Name | Meaning |
|------|------|---------|
| 0 | success | The operation ran and everything passed |
| 1 | failure | Honest negative verdict (RED, audit failure, runtime) |
| 2 | usage | The operation could not run as invoked |
| 3 | drift | Contract, spec, or manifest drift |
| 4 | conflict | State conflict (concurrent ownership, stale evidence) |

## Troubleshooting the Local Gate

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `pub get` re-resolves `zuraffa_core` | Plain `pub get` without the lockfile | Use `dart pub get --enforce-lockfile --no-example` |
| Formatter step fails | Unformatted file under `lib`/`bin`/`test` | Run `dart format lib bin test` |
| Analyze fails on an info | `--fatal-infos` promotes infos to errors | Fix the lint; do not suppress it |
| TDD pairing FAIL | A `lib/src/**.dart` has no `test/**_test.dart` mirror | Add the paired asserting test |
| Mutation STRICT FAILED | A mutant survived (or timed out) | Add an assertion that kills it; a timeout is not a kill |
| Version provenance fails | `version.dart` drifted from `pubspec.yaml` | Re-sync the constant to the manifest |

Sources: [.github/workflows/ci.yaml](.github/workflows/ci.yaml#L29-L43), [.github/workflows/mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L36-L46), [test/version_test.dart](test/version_test.dart#L16-L26)

## Where to Go Next

Now that you can run the gate, the natural next step is to understand the machinery each gate protects. Read [Driving the Generator with the zfa Command-Line Interface](4-driving-the-generator-with-the-zfa-command-line-interface) to see the tool whose exit codes you just decoded, then move into the assurance deep dives: [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate) for the gate's internals, [The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification) for the proof gates, [Self-Host Byte-Determinism Verification](24-self-host-byte-determinism-verification) for the golden discipline, and [The Three-Layer Skew Contract and Version Alignment](25-the-three-layer-skew-contract-and-version-alignment) for the parity model. For the rules these gates enforce, see [Hard Constraints and Conformance Scans](26-hard-constraints-and-conformance-scans) and [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline).