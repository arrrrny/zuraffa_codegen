Continuous integration for `zuraffa_codegen` is not a monolithic test runner but a **six-workflow GitHub Actions mesh** combined with **AST-based conformance scans** and a **strict `8.0.0-dev.N` prerelease locking regime**. Because Layer 2 is a pure-Dart code generator whose output forms the foundation of every Layer 3 application, a human review of formatting or dependency imports is insufficient to prevent architectural drift; instead, the repository audits its own source tree on every commit and pull request. Together, these workflows enforce lockfile reproducibility, byte-identical deterministic emission, zero runtime dependency leakage, 100% mutation kill rates on scoped targets, and exact version parity across the three-layer stack.

Sources: [ci.yaml](.github/workflows/ci.yaml#L1-L16), [conformance.yml](.github/workflows/conformance.yml#L1-L10), [release.yml](.github/workflows/release.yml#L1-L7)

## Workflow Topology: Six Fail-Closed GitHub Actions Gates
All six workflows in `.github/workflows/` share a pinned Dart SDK environment (`dart_sdk_version: "3.13.3"`) and run on `ubuntu-latest`. Five of the six workflows (`ci.yaml`, `conformance.yml`, `generator-differential.yaml`, `mutation-gate.yaml`, and `provenance.yaml`) trigger on pull requests and pushes to primary branches, while `release.yml` triggers exclusively on version tags (`v*`) or manual `workflow_dispatch`. Workflows that rely on Git history—either for full-history diffing (`fetch-depth: 0`) or for TDD pairing against `origin/master`—explicitly disable shallow checkout so that commit ancestry and diff ranges are available inside the runner.

```mermaid
flowchart TD
    PR["Pull Request / Push (master, main)"] --> CI["ci.yaml · verify<br/>format · analyze · test"]
    PR --> CONF["conformance.yml · boundary<br/>4 architecture scans"]
    PR --> DIFF["generator-differential.yaml · differential<br/>golden diff + core/release"]
    PR --> PROV["provenance.yaml · deterministic<br/>version sync + golden"]
    PR --> MUT["mutation-gate.yaml · mutation-gate<br/>TDD pairing + strict mutation"]
    TAG["Git Tag (v*) / Manual Dispatch"] --> REL["release.yml · gate<br/>enforce-lockfile + dry-run publish"]
```

Each workflow isolates a distinct verification concern so that CI logs pinpoint the exact architectural rule or test dimension that failed without requiring developers to parse a single monolithic job output.

| Workflow File | Trigger | Timeout | Core Purpose | Key Distinction |
| :--- | :--- | :--- | :--- | :--- |
| `ci.yaml` | `pull_request`, `push` (`master`, `main`), `workflow_dispatch` | 20m | Standard full-suite verification | Uses `--enforce-lockfile` and `-j 2` |
| `conformance.yml` | `pull_request`, `push` (`master`, `main`), `workflow_dispatch` | 15m | Mechanical architecture treaty enforcement | Runs 4 targeted AST scan test files |
| `generator-differential.yaml` | `pull_request`, `push` (`master`, `main`), `workflow_dispatch` | 20m | Output drift detection against goldens | Runs `test/tdd_verify_test.dart` + `test/core` & `test/release` |
| `provenance.yaml` | `pull_request`, `push` (`master`, `main`), `workflow_dispatch` | 15m | Determinism & version constant parity | Pins `test/version_test.dart` + `test/tdd_verify_test.dart` |
| `mutation-gate.yaml` | `pull_request`, `push` (`master`), concurrency-cancel | Default | TDD file-pairing & 100% mutation kill | Runs 4 `tool/mutation_gate.dart` commands |
| `release.yml` | `push` (`tags: ["v*"]`), `workflow_dispatch` | 25m | Clean-checkout release readiness | Enforces lockfile + advisory `pub publish --dry-run` |

Sources: [ci.yaml](.github/workflows/ci.yaml#L3-L18), [conformance.yml](.github/workflows/conformance.yml#L13-L27), [generator-differential.yaml](.github/workflows/generator-differential.yaml#L9-L23), [provenance.yaml](.github/workflows/provenance.yaml#L9-L23), [mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L6-L20), [release.yml](.github/workflows/release.yml#L10-L22)

## Continuous Integration and Clean-Checkout Release Gates
The baseline verification pipeline in `ci.yaml` and the pre-publish gate in `release.yml` execute the same four sequential stages: **Resolve**, **Format**, **Analyze**, and **Test**. Dependency resolution uses `dart pub get --enforce-lockfile --no-example` rather than a plain `dart pub get`. This distinction is architecturally significant because `zuraffa_core` and `zorphy` sit on moving `8.0.0-dev.N` / `3.0.0-dev.N` prerelease lines; without `--enforce-lockfile`, `pub get` may re-resolve a transitive dependency if a remote reference shifts, causing local developer runs and CI runs to test different dependency graphs. Formatting is checked non-destructively via `dart format --set-exit-if-changed lib bin test`, static analysis fails on informational lints via `dart analyze lib bin test --fatal-infos`, and the test suite runs with a concurrency cap of `-j 2` to mirror the fleet's host concurrency limit defined in `dart_test.yaml`.

Sources: [ci.yaml](.github/workflows/ci.yaml#L24-L43), [dart_test.yaml](dart_test.yaml#L1-L6), [AGENTS.md](AGENTS.md#L15-L15)

Release verification in `release.yml` enforces the principle that **a release is proven only by a clean CI checkout, never by a maintainer's local workspace**. When a `v*` tag is pushed, the workflow checks out the tagged commit with full history (`fetch-depth: 0`), resolves against the committed lockfile (`--enforce-lockfile`), runs formatter, analyzer (`--fatal-infos`), and the full test suite (`dart test -j 2`), and finally attempts `dart pub publish --dry-run`. Because `zuraffa_core` is intentionally marked `publish_to: none` inside the `arrrrny/zuraffa` monorepo and resolved from Git until a hosted `^8.0.0-dev.N` kernel is published (`arrrrny/zuraffa#2257`), `dart pub publish --dry-run` rejects Git-sourced dependencies; the dry-run step is therefore configured with `continue-on-error: true` as an **advisory check** while the actual `dart pub publish` remains a manual operation gated on a green `release.yml` run.

Sources: [release.yml](.github/workflows/release.yml#L1-L7), [release.yml](.github/workflows/release.yml#L32-L54), [pubspec.yaml](pubspec.yaml#L11-L14)

## Mechanical Conformance Scans
The `conformance.yml` workflow operationalizes the Layer 2 architecture treaty (`ZCG-002` / `arrrrny/zuraffa#2259`) by executing four isolated `dart test` invocations. Every scan operates directly on the **Analyzer AST** (`package:analyzer`) rather than regular expressions over raw file text, ensuring that comments or docstrings explaining a forbidden pattern never trigger false positives, and including a **detector self-test** that verifies both positive detections and allowed exceptions.

```mermaid
flowchart TD
    SRC["lib/ & bin/ Dart Sources + pubspec.yaml"] --> S1["1. Dependency Boundary<br/>test/release/dependency_boundary_test.dart"]
    SRC --> S2["2. Zero StringBuffer<br/>test/core/no_string_buffer_codegen_test.dart"]
    SRC --> S3["3. Role Naming (No *Impl)<br/>test/core/no_impl_naming_scan_test.dart"]
    SRC --> S4["4. AOT Spawning (No JIT zfa)<br/>test/core/no_jit_zfa_spawn_scan_test.dart"]
    S1 --> PASS{"All 4 Scans Clean?"}
    S2 --> PASS
    S3 --> PASS
    S4 --> PASS
    PASS -->|Yes| OK["Conformance Job Passes"]
    PASS -->|No| FAIL["Build Fails with Offending File Path"]
```

The **Dependency Boundary** scan performs two complementary checks: it parses `pubspec.yaml` using `package:yaml` to assert that `zuraffa_core` is present in `dependencies` and that none of the forbidden Layer 3 runtime packages (`flutter`, `flutter_test`, `get_it`, `hive_ce`) appear in either `dependencies` or `dev_dependencies`, and it walks `import` and `export` `NamespaceDirective` nodes (including conditional `if (c) ...` configurations) across `lib/` and `bin/` to verify no source file imports a forbidden package. A companion guard in `test/no_zuraffa_import_test.dart` further enforces unidirectional Layer 2-to-Layer 1 dependency flow by forbidding any `lib/` source from importing `package:zuraffa/`.

Sources: [conformance.yml](.github/workflows/conformance.yml#L38-L39), [dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L8-L50), [dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L136-L167), [no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L5-L15)

The **Zero `StringBuffer`** scan enforces the constitution's mandate of 100% `package:code_builder` emission. It first verifies that `CodeBuilderFactory.emit` produces output free of `StringBuffer`, then traverses the AST of every `.dart` file under `lib/` and `bin/` looking for both explicit constructor invocations (`new StringBuffer()` as an `InstanceCreationExpression`) and bare invocations (`StringBuffer()` without `new`, which the analyzer parses as a `MethodInvocation`). Only one documented exemption exists—`lib/tdd_verify.dart`, the command-line TDD gate runner that tokenizes `argv` and emits no Zuraffa code.

Sources: [conformance.yml](.github/workflows/conformance.yml#L41-L42), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L29), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L170-L208)

The **Role-Descriptive Naming** scan (`arrrrny/zuraffa#2196`) rejects any `ClassDeclaration` whose name ends in `Impl` and any file whose snake_case stem ends in `_impl`, enforcing role-based naming (`FooGenerator`, `FooEmitter`, `BarFactory`). The **AOT Spawning** scan (`arrrrny/zuraffa#531`) walks `MethodInvocation` nodes across `lib/` and `bin/` to reject any `Process.run`, `Process.runSync`, or `Process.start` call (including prefixed `io.Process`) whose first argument launches `dart` (or a path ending in `/dart`) against `bin/zfa.dart` or `p.join('bin', 'zfa.dart')`, ensuring subprocesses always invoke a compiled AOT `ZfaExecutable`.

Sources: [conformance.yml](.github/workflows/conformance.yml#L44-L48), [no_impl_naming_scan_test.dart](test/core/no_impl_naming_scan_test.dart#L7-L12), [no_impl_naming_scan_test.dart](test/core/no_impl_naming_scan_test.dart#L86-L95), [no_jit_zfa_spawn_scan_test.dart](test/core/no_jit_zfa_spawn_scan_test.dart#L7-L12), [no_jit_zfa_spawn_scan_test.dart](test/core/no_jit_zfa_spawn_scan_test.dart#L90-L138)

Complementing `conformance.yml`, `generator-differential.yaml` and `provenance.yaml` guard **deterministic provenance**. `provenance.yaml` runs `test/version_test.dart` to ensure `packageVersion` and `zfaToolVersion` have not drifted from `pubspec.yaml`, alongside `test/tdd_verify_test.dart`. `generator-differential.yaml` runs `test/tdd_verify_test.dart` to regenerate fixtures in an isolated temporary workspace and assert byte-identical output against `test/fixtures/golden-verification.md`, followed by `dart test test/core test/release` to confirm all boundary and release checks stay green.

Sources: [generator-differential.yaml](.github/workflows/generator-differential.yaml#L1-L6), [generator-differential.yaml](.github/workflows/generator-differential.yaml#L36-L43), [provenance.yaml](.github/workflows/provenance.yaml#L1-L6), [provenance.yaml](.github/workflows/provenance.yaml#L36-L42), [tdd_verify_test.dart](test/tdd_verify_test.dart#L7-L10)

## TDD Pairing and Mutation Gates in CI
The `mutation-gate.yaml` workflow (`ZCG-001` / `arrrrny/zuraffa#35`) runs on pull requests and pushes to `master` with `concurrency` cancellation (`group: mutation-gate-${{ github.ref }}`, `cancel-in-progress: true`) so obsolete commits do not consume runner capacity. It invokes `tool/mutation_gate.dart` across four strict steps, requiring full Git history (`fetch-depth: 0`) to compute changed files against `origin/master`.

| Step | Command | Scope & Mechanism | Strict Pass Condition |
| :--- | :--- | :--- | :--- |
| 1. TDD Pairing | `dart run tool/mutation_gate.dart --check-tdd-pairing` | Diffs `origin/master` (fallback `HEAD`) and audits changed `lib/src/**.dart` files via `TddPairingAuditor` | Every changed source has a paired `test/**_test.dart` containing AST assertions |
| 2. Runner Mutation | `dart run tool/mutation_gate.dart --run mutation-test.config.xml --strict` | Runs `mutation_test` on `lib/src/tdd/mutation_gate/*.dart` with a 30m outer timeout | `survivedCount == 0` and `timeoutCount == 0` (100% kill rate) |
| 3. Foundation Scope | `dart run tool/mutation_gate.dart --scope mutation-scope.xml --strict` | Textual mutation of `lib/src/mutation`, `lib/src/core/builder/factories`, `lib/src/plugins` | 0 surviving mutants across targeted directories |
| 4. Plugins Scope | `dart run tool/mutation_gate.dart --scope mutation-scope-plugins.xml --strict` | Textual mutation of `lib/src/plugins` and `lib/src/core/builder/factories` | 0 surviving mutants across presentation-tier emitters |

Sources: [mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L1-L16), [mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L30-L51), [tool/mutation_gate.dart](tool/mutation_gate.dart#L1-L19), [tool/mutation_gate.dart](tool/mutation_gate.dart#L127-L178)

Step 1 (`--check-tdd-pairing`) is deliberately scoped to **changed files** rather than `--all` because pre-existing unpaired files in `lib/src/core` are being backfilled incrementally; once backfilled, the workflow can tighten to `--all`. In `TddPairingAuditor`, generated files matching `.g.dart`, `.zfa.dart`, or `.zorphy.dart` are automatically excluded from pairing requirements, and assertion detection is AST-based (checking for `test`, `group`, `testWidgets`, `expect`, or `AssertStatement` nodes). Step 2 (`--run`) wraps `dart run mutation_test` with a 30-minute process timeout (`_runTimeout`) because a cold runner mutating multiple files could otherwise stall past the job's wall-clock limit, and grades the resulting `.xunit.xml` report such that a timeout is never counted as a kill.

Sources: [mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L33-L37), [tool/mutation_gate.dart](tool/mutation_gate.dart#L64-L100), [tool/mutation_gate.dart](tool/mutation_gate.dart#L129-L178), [tdd_pairing_auditor.dart](lib/src/tdd/mutation_gate/tdd_pairing_auditor.dart#L99-L138)

In addition to the four commands wired directly into `mutation-gate.yaml`, the repository includes dedicated XML scope and rule configurations for the catalog/MCP surface (`mutation-scope-catalog.xml` targeting `lib/src/core/catalog` and `lib/src/mcp`) and the GraphQL subsystem (`mutation-graphql.config.xml` and `mutation-graphql.rules.xml` pinning the canonical `==`↔`!=` and `true`↔`false` operator rules).

Sources: [mutation-scope.xml](mutation-scope.xml#L1-L23), [mutation-scope-plugins.xml](mutation-scope-plugins.xml#L1-L22), [mutation-scope-catalog.xml](mutation-scope-catalog.xml#L1-L20), [mutation-graphql.config.xml](mutation-graphql.config.xml#L1-L33), [mutation-graphql.rules.xml](mutation-graphql.rules.xml#L1-L27)

## Prerelease Version Locking and the `8.0.0-dev.N` Policy
Version locking in `zuraffa_codegen` operates across three concentric layers: **intra-package constant synchronization**, **inter-layer exact version parity**, and **runtime surface-floor compatibility**. The governing policy (`AGENTS.md`) mandates that Zuraffa v8 packages remain strictly on the `8.0.0-dev.N` prerelease line (`zorphy: ^3.0.0-dev.N` and `zuraffa_core: ^8.0.0-dev.N`) and never regress to stable `^2.x` or `^7.x` constraints.

At the innermost level, `pubspec.yaml` declares `version: 8.0.0-dev.2` alongside `zuraffa_core: ^8.0.0-dev.2` (runtime dependency) and `zuraffa: ^8.0.0-dev.1` (`dev_dependencies` fixture for compiles-clean gates). Inside the Dart library, `lib/src/version.dart` defines `const String packageVersion = '8.0.0-dev.2'` and aliases `const String zfaToolVersion = packageVersion`. Because `dart pub publish` reads the manifest version while the CLI reports `zfaToolVersion` at runtime, a mismatch between `pubspec.yaml` and `lib/src/version.dart` would publish a package version that the tool itself never reports (`arrrrny/zuraffa_codegen#51`). The `provenance.yaml` workflow prevents this drift by running `test/version_test.dart`, which asserts both that `packageVersion` starts with `'8.0.0-dev.'` and that `packageVersion == doc['version']` from `pubspec.yaml`.

Sources: [AGENTS.md](AGENTS.md#L17-L18), [pubspec.yaml](pubspec.yaml#L1-L14), [pubspec.yaml](pubspec.yaml#L31-L42), [version.dart](lib/src/version.dart#L1-L14), [version_test.dart](test/version_test.dart#L7-L27), [provenance.yaml](.github/workflows/provenance.yaml#L36-L38)

At the middle level, **three-layer version parity** ensures that packages shipping together across the monorepo share the exact same semantic version. The script `scripts/check_three_layer_version_sync.sh` (`ZCG-016` / `arrrrny/zuraffa_codegen#91`) accepts `<expected-version>` as a mandatory argument (preventing hardcoded past versions like `8.0.0-dev.0` from causing permanent downgrade failures) and verifies that `zuraffa_core`, `zuraffa_codegen`, and `zuraffa` all report `<expected-version>` in their respective `pubspec.yaml` files.

| Package Layer | Package Name | `publish_to` Setting | Parity Check | Default Publish Chain |
| :--- | :--- | :--- | :--- | :--- |
| Layer 1 (Kernel) | `zuraffa_core` | `none` (in monorepo) | Checked against `<expected-version>` | **Excluded** (hard failure if included) |
| Layer 2 (Generator) | `zuraffa_codegen` | Hosted registry (`pub.dev`) | Checked against `<expected-version>` | Included (step 1) |
| Layer 3 (Runtime) | `zuraffa` | Hosted registry (`pub.dev`) | Checked against `<expected-version>` | Included (step 2) |

Sources: [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L3-L33), [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L106-L168)

A critical architectural constraint enforced by `check_three_layer_version_sync.sh` is the separation between **version parity** and **publishability**. While `zuraffa_core` must match the exact release version, it has `publish_to: none` inside the monorepo and therefore can never be a step in the publish sequence. The script builds the default publish chain (`zuraffa_core` → `zuraffa_codegen` → `zuraffa`) by filtering for registry packages (`is_registry`), and if a caller passes `--publish-chain` explicitly naming a `publish_to: none` package, the script exits with code `1` and identifies the offending package and `publish_to` cause. Its test suite (`test/release/version_sync_gate_test.dart`) exercises this logic hermetically inside temporary directory trees (`--root`) without touching the actual sibling monorepo checkout.

Sources: [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L98-L104), [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L145-L174), [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L5-L16), [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L96-L160)

At the outermost level, CI and local developer workflows verify **runtime compatibility** between resolved Layer 1 and Layer 3 packages via `SkewContract` and `tools/run_skew_matrix.sh`, which executes `zfa proof skew` against `.dart_tool/package_config.json` to confirm major version `8.x` alignment and adherence to declared `surface_floor` values. For deeper details on the version comparison algorithm and pre-release ordering rules, see [The Three-Layer Skew Contract and Version Floors](26-the-three-layer-skew-contract-and-version-floors).

Sources: [run_skew_matrix.sh](tools/run_skew_matrix.sh#L1-L17), [skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L10), [skew_contract_test.dart](test/skew/skew_contract_test.dart#L7-L16)

## Reproducing CI Gates Locally
Every blocking check executed in GitHub Actions has an equivalent local command, allowing contributors to verify compliance before pushing a commit. Running these commands locally with the same flags (`--enforce-lockfile`, `--fatal-infos`, `-j 2`, and `--strict`) guarantees parity between local development and CI runners.

| CI Workflow / Job | Local Command(s) | Expected Exit Code on Success |
| :--- | :--- | :--- |
| `ci.yaml` / `release.yml` (Resolve) | `dart pub get --enforce-lockfile --no-example` | `0` |
| `ci.yaml` / `release.yml` (Format) | `dart format --set-exit-if-changed lib bin test` | `0` |
| `ci.yaml` / `release.yml` (Analyze) | `dart analyze lib bin test --fatal-infos` | `0` |
| `ci.yaml` / `release.yml` (Full Suite) | `dart test -j 2` | `0` |
| `conformance.yml` (Boundary + Scans) | `dart test test/release/dependency_boundary_test.dart test/core/no_string_buffer_codegen_test.dart test/core/no_impl_naming_scan_test.dart test/core/no_jit_zfa_spawn_scan_test.dart` | `0` |
| `provenance.yaml` (Version & Golden) | `dart test test/version_test.dart test/tdd_verify_test.dart` | `0` |
| `mutation-gate.yaml` (All Strict Gates) | `dart run tool/mutation_gate.dart --check-tdd-pairing`<br>`dart run tool/mutation_gate.dart --run mutation-test.config.xml --strict`<br>`dart run tool/mutation_gate.dart --scope mutation-scope.xml --strict`<br>`dart run tool/mutation_gate.dart --scope mutation-scope-plugins.xml --strict` | `0` |
| Three-Layer Version Parity | `bash scripts/check_three_layer_version_sync.sh 8.0.0-dev.2` | `0` |
| Release Publish Dry-Run | `dart pub publish --dry-run` | `0` (once hosted kernel lands) |

Sources: [ci.yaml](.github/workflows/ci.yaml#L29-L43), [conformance.yml](.github/workflows/conformance.yml#L35-L48), [mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L30-L51), [release.yml](.github/workflows/release.yml#L32-L54)

## Where to Go Next
To understand the architectural rules that these CI workflows enforce mechanically, read [The Three-Layer Architecture and Its Non-Negotiable Constraints](3-the-three-layer-architecture-and-its-non-negotiable-constraints) and [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes). For a deeper examination of how the golden fixtures and mutation scopes validate generator reliability, continue to [Testing Strategy: Golden Fixtures and Compiles-Clean Gates](29-testing-strategy-golden-fixtures-and-compiles-clean-gates) and [The Mutation Gate and TDD File-Pairing Enforcement](27-the-mutation-gate-and-tdd-file-pairing-enforcement). Finally, to see how exit codes and remediation hints propagate from local gates to CI and agent orchestration, review [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line).