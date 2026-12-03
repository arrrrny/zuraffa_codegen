The v8 split turned Zuraffa into **three independently versioned packages** that must nonetheless ship as one coherent whole. This page documents the two mechanical gates that keep them honest: the `SkewContract`, which refuses a runtime whose major line or declared surface floor does not match what the generator expects, and the version-parity publish gate, which asserts the three packages report the same version before any of them ships. Together they convert "did the versions drift?" from a human judgment into a deterministic, exit-code-bearing verdict an agent can parse. This is an explanation page: it focuses on the *why* and the *shape* of the contract, not on the mechanics of any single emitted artifact.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L10), [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L1-L16)

## The Three Independently Versioned Packages

The three-layer architecture is a dependency treaty, not just a folder layout. **Layer 1** is `zuraffa_core`, the runtime kernel the generator reads descriptor types from. **Layer 2** is `zuraffa_codegen` — this package, the hand-written generator. **Layer 3** is `zuraffa` and `zuraffa_flutter`, the runtime facades the generator emits code *for*. The dependency arrow points strictly one way: Layer 3 depends on Layer 2, Layer 2 depends on Layer 1, and never the reverse. Because each package carries its own `version:` line, nothing in the type system stops them from drifting apart — which is precisely the gap the skew contract closes.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L10), [dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L8-L24)

```mermaid
graph TD
    L1["Layer 1 · zuraffa_core<br/>runtime kernel · publish_to: none"]
    L2["Layer 2 · zuraffa_codegen<br/>the generator (this package)"]
    L3a["Layer 3 · zuraffa<br/>runtime facade"]
    L3b["Layer 3 · zuraffa_flutter<br/>Flutter facade"]
    L3a -->|depends on| L2
    L3b -->|depends on| L2
    L2 -->|reads descriptors from| L1
    L1 -.->|parity-checked, never published| P["Version-parity gate"]
    L2 -.->|parity-checked + published| P
    L3a -.->|parity-checked + published| P
```

A subtlety that shapes everything downstream: `zuraffa_core` is marked `publish_to: none` inside the monorepo, so it can be *parity-checked* but can never be a *publish step*. The parity gate must therefore treat "must match the version" and "must be publishable" as two separate concerns — a distinction the #48 defect failed to make when it required a publish chain starting at an unpublishable package.

Sources: [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L5-L16), [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L98-L104)

## The SkewContract: Major-Line and Surface-Floor Gate

`SkewContract` is the runtime compatibility gate. Given a project root, it reads `.dart_tool/package_config.json`, resolves each of the three layers to a concrete version, and applies **two checks per layer**: the resolved major must equal the expected major (`'8'` by default), and the resolved version must sit at or above that package's declared `surface_floor:`. It is a pure function of the tree — no network, no monorepo checkout — which is why the tests can exercise it against synthetic temp package configs. A clean run returns `SkewResult(ok: true)`; any problem accumulates into a refusal that names *every* offending layer and ends with a single actionable `--> fix:` line.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L47-L101), [skew_contract_test.dart](test/skew/skew_contract_test.dart#L7-L16)

```mermaid
flowchart TD
    A["SkewContract.run()"] --> B["_resolvePackages()<br/>read package_config.json"]
    B --> C{"layer resolved?"}
    C -- no --> P["add problem:<br/>not resolved"]
    C -- yes --> D{"major == expectedMajor?"}
    D -- no --> P
    D -- yes --> E["_surfaceFloor(pkg)<br/>read surface_floor:"]
    E --> F{"version >= floor?"}
    F -- no --> P
    F -- yes --> G["layer clears"]
    P --> H{"any problems?"}
    G --> H
    H -- no --> OK["SkewResult ok=true"]
    H -- yes --> R["refusal + --> fix: line"]
```

The three layers are modeled as a `SkewLayer` enum — `core('zuraffa_core')`, `zuraffa('zuraffa')`, and `flutter('zuraffa_flutter')` — so the loop that drives the checks is simply an iteration over `SkewLayer.values`. The resolver walks each package config entry, resolves its `rootUri` against the config directory, and reads the `version:` scalar from the resolved package's `pubspec.yaml`; a layer that never appears in the config is reported as "not resolved" rather than silently skipped.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L17-L33), [skew_contract.dart](lib/src/skew/skew_contract.dart#L103-L139)

## Version Floors and Pre-release Ordering

A **surface floor** is a package's own declaration of the minimum version whose public surface it is compatible with, written as `surface_floor:` in its `pubspec.yaml`. The floor is what lets a package on `8.0.0-dev.5` refuse a peer that has regressed to `8.0.0-dev.2` even though both share the same major. The comparison that enforces this is a small semantic-versioning comparator: it parses a version into a dot-separated numeric release core plus the numeric identifiers of any `-` pre-release suffix, compares the cores component by component, and — crucially — ranks a **final release above every one of its own pre-releases**. That last rule is what prevents a false refusal when a package ships `8.0.0` against a floor pinned to `8.0.0-dev.5`.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L141-L154), [skew_contract.dart](lib/src/skew/skew_contract.dart#L171-L225)

| Scenario | Version | Floor | Verdict | Why |
|----------|---------|-------|---------|-----|
| At or above floor | `8.0.0-dev.1` | `8.0.0-dev.0` | pass | same major, above floor |
| Major mismatch | `7.2.0` | `7.0.0` | refuse | major `7` ≠ expected `8` |
| Below floor | `8.0.0-dev.1` | `9.0.0` | refuse | version sorts below floor |
| Final clears pre-release floor | `8.0.0` | `8.0.0-dev.5` | pass | release ranks above its pre-releases |
| Pre-release below release floor | `8.0.0-dev.1` | `8.0.0` | refuse | pre-release sorts below its release |
| Missing layer | — | — | refuse | `zuraffa_flutter` not resolved |

Sources: [skew_contract_test.dart](test/skew/skew_contract_test.dart#L60-L128)

## Two Distinct Skew Checks: Layer Skew vs Receipt Skew

A common point of confusion is that "skew" names two different gates operating at two different altitudes. The **`SkewContract`** checks *layer* skew: are the resolved runtime packages on the right major and above their floors? The **`ProofChainRunner`**, by contrast, checks *receipt* skew: does every generated artifact's recorded generator version match the expected major? These are complementary — one guards the packages you depend on, the other guards the artifacts you emitted — and they even use different exit codes internally, which the command layer then reconciles onto the public protocol.

Sources: [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L74-L98), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L136-L157)

| Dimension | Layer skew (`SkewContract`) | Receipt skew (`ProofChainRunner`) |
|-----------|-----------------------------|-----------------------------------|
| Question answered | Are Layers 1 & 3 compatible? | Were artifacts emitted by the right generator? |
| Input | `.dart_tool/package_config.json` + pubspecs | `.zfa/receipts` + `*.zfa.dart` artifacts |
| Failure condition | major mismatch or below surface floor | receipt version major ≠ expected major |
| Internal exit code | mapped to `3` (drift) by the command | `exitVersionSkew = 4` |
| Fix line | align layers on `8.x` at/above floors | regenerate with matching `8.x` generator |

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L59-L101), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L143-L157)

## The Version-Parity Publish Gate

Where the `SkewContract` guards *compatibility*, the version-parity script guards *identity*: it asserts that `zuraffa_core`, `zuraffa_codegen`, and `zuraffa` all report the **exact same version** on the real release line before publishing. Its defining design choice is that the expected version is **always an argument, never hard-coded** — the #48 defect hard-coded `8.0.0-dev.0`, a downgrade that could never go green because `zuraffa` already published `8.0.0-dev.1`. The script resolves the sibling monorepo one level above the codegen checkout (`<root>/../zuraffa`), parity-checks all three packages in dependency order, and then builds a publish chain from only the registry packages — hard-failing if any `publish_to: none` package leaks into that chain.

Sources: [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L3-L33), [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L121-L168)

```mermaid
flowchart LR
    A["expected-version arg"] --> B["parity loop<br/>core → codegen → zuraffa"]
    B --> C{"all == expected?"}
    C -- no --> F["exit 1 · MISMATCH"]
    C -- yes --> D["build publish chain<br/>registry packages only"]
    D --> E{"none package in chain?"}
    E -- yes --> F
    E -- no --> G["exit 0 · OK"]
```

The gate is hermetic: its test seeds a throwaway fixture tree via `--root` and never clones the real sibling repos, so it verifies the script's logic without depending on any checked-out monorepo state. It also confirms the negative cases that matter — a wrong version names *every* mismatching package and surfaces both expected and found values, a `publish_to: none` package named in `--publish-chain` fails loudly, and a missing expected-version argument is a usage error.

Sources: [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L5-L16), [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L72-L160)

## Where the Gates Run: Commands, Tools, and CI

The contract is exposed to operators and agents through a small, consistent surface. `zfa proof skew` runs the `SkewContract` alone and returns `0` or `3` (drift); `zfa doctor` runs the proof chain *and* the skew contract together, returning `0` only when both are clean, `1` on a boundary/receipt failure, and `3` on a layer skew. The `tools/run_skew_matrix.sh` wrapper simply invokes `zfa proof skew` and propagates its exit code. All of these lean on the ratified exit protocol, where `3` is the canonical **drift** code and every non-zero exit ends with a machine-actionable `--> fix:` line.

Sources: [proof_command.dart](lib/src/commands/proof_command.dart#L18-L54), [doctor_command.dart](lib/src/commands/doctor_command.dart#L17-L39), [run_skew_matrix.sh](tools/run_skew_matrix.sh#L1-L17)

| Entry point | Runs | Clean exit | Drift exit |
|-------------|------|-----------|------------|
| `zfa proof skew` | `SkewContract` | `0` | `3` |
| `zfa doctor` | `ProofChainRunner` + `SkewContract` | `0` | `3` (skew) / `1` (boundary) |
| `tools/run_skew_matrix.sh` | `zfa proof skew` | `0` | `3` |
| `check_three_layer_version_sync.sh` | version parity | `0` | `1` (mismatch) / `2` (usage) |

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L48), [proof_command_test.dart](test/commands/proof_command_test.dart#L76-L78)

In CI the gates are layered. The main `ci.yaml` runs the full resolve/format/analyze/test gate on every PR and push, and the conformance job runs the dependency-boundary scan that keeps `zuraffa_core` present and the forbidden runtime packages out. The `release.yml` gate re-runs the whole suite against a tagged clean checkout before any publish, keeping the release honest to the same version line the parity script enforces.

Sources: [ci.yaml](.github/workflows/ci.yaml#L12-L44), [conformance.yml](.github/workflows/conformance.yml#L23-L49), [release.yml](.github/workflows/release.yml#L18-L54)

## Version Constants and the Lockstep Rule

The version the tooling reports is centralized so a single bump moves everything. `lib/src/version.dart` defines `packageVersion = '8.0.0-dev.2'` and aliases `zfaToolVersion` to it, and the doc comment states the invariant explicitly: it is kept in lockstep with the `pubspec.yaml` `version:` and the `zuraffa_core` kernel line. The `pubspec.yaml` mirrors this — its own `version: 8.0.0-dev.2`, a hosted `zuraffa_core: ^8.0.0-dev.2` dependency (the Layer 2 input contract), and `zuraffa: ^8.0.0-dev.1` as a dev-only fixture for the compiles-clean gates. AGENTS.md codifies the policy as prerelease-first: `^8.0.0-dev.N` only, never `^2.x` / `^7.x`, version-locked with `zuraffa_core` and `zuraffa`.

Sources: [version.dart](lib/src/version.dart#L1-L14), [pubspec.yaml](pubspec.yaml#L1-L42), [AGENTS.md](AGENTS.md#L18-L18)

| Location | Value | Role |
|----------|-------|------|
| `lib/src/version.dart` | `8.0.0-dev.2` | generator + tool version constant |
| `pubspec.yaml` `version:` | `8.0.0-dev.2` | package version |
| `pubspec.yaml` `zuraffa_core` | `^8.0.0-dev.2` | Layer 2 input contract |
| `pubspec.yaml` `zuraffa` (dev) | `^8.0.0-dev.1` | Layer 3 test fixture |
| `Layer3ManifestReader.defaultCoreVersion` | `8.0.0-dev.1` | self-host emitter's default kernel line |

Sources: [version.dart](lib/src/version.dart#L7-L13), [pubspec.yaml](pubspec.yaml#L3-L37), [layer3_manifest_reader_test.dart](test/self_host/layer3_manifest_reader_test.dart#L102-L105)

## Where to Go Next

The skew contract is one of three trust gates; the other two operate on different evidence. To understand the receipt and boundary machinery that `zfa doctor` also runs, read [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence). To see how the emitted Layer 3 packages are re-emitted and byte-diffed against the kernel's public surface — the same `zuraffa_core` barrel the manifest reader consumes — continue to [Self-Host Verification: Re-Emission and Byte-Exact Diffing of Layer 3](25-self-host-verification-re-emission-and-byte-exact-diffing-of-layer-3). For the full exit-code vocabulary that turns these refusals into an agent-parseable API, see [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line), and for the broader architecture these gates protect, return to [The Three-Layer Architecture and Its Non-Negotiable Constraints](3-the-three-layer-architecture-and-its-non-negotiable-constraints).