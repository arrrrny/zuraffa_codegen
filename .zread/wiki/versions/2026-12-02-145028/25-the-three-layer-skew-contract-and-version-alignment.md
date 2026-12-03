The Zuraffa v8 stack is not one package but three independently versioned layers that must ship as a coherent whole. This page documents the two mechanical gates that keep those layers from drifting apart — the runtime `SkewContract` that refuses a mismatched major or a below-floor surface, and the release-time version-sync script that enforces exact parity and a legal publish order — together with the intra-package version lock that keeps Layer 2 honest about its own version.

## The Three Layers and Why They Drift
The v8 split divides the framework into three packages with a strict dependency direction: **Layer 1** `zuraffa_core` is the runtime kernel, **Layer 2** `zuraffa_codegen` (this package) is the hand-written generator, and **Layer 3** `zuraffa` / `zuraffa_flutter` are the runtime facades. Because each layer carries its own `version:` line, nothing in the Dart toolchain forces them to move together — a kernel bump can land without the facade catching up, and the generator can end up reading descriptors from a kernel it was never built against. The skew contract exists precisely to convert that silent drift into a loud, actionable refusal.

```mermaid
graph TD
    L1["Layer 1 · zuraffa_core<br/>kernel · publish_to: none"]
    L2["Layer 2 · zuraffa_codegen<br/>this generator"]
    L3["Layer 3 · zuraffa / zuraffa_flutter<br/>runtime facades"]
    L1 -->|descriptor input contract| L2
    L2 -->|emits *.zfa.dart parts| L3
    L1 -.->|parity + floor| SKEW["SkewContract"]
    L3 -.->|parity + floor| SKEW
```

| Layer | Package(s) | Role | Publishable? |
|-------|-----------|------|--------------|
| 1 | `zuraffa_core` | Runtime kernel, descriptor types | No — `publish_to: none`, parity only |
| 2 | `zuraffa_codegen` | The hand-written generator (this repo) | Yes |
| 3 | `zuraffa`, `zuraffa_flutter` | Runtime facades | Yes |

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L10), [AGENTS.md](AGENTS.md#L1-L3)

## Two Gates, One Contract
The architecture enforces alignment with two complementary gates that operate at different moments and with different strictness. The **`SkewContract`** is a *runtime* gate: it resolves Layers 1 and 3 from the resolved package graph and checks each against a **major line** and a declared **surface floor**, tolerating any patch or pre-release that clears those bounds. The **`check_three_layer_version_sync.sh`** script is a *release-time* gate: it asserts that all three layers report one **exact** expected version and that no unpublishable package leaks into the publish chain. The first answers "are these layers compatible?", the second answers "are these layers the same build?".

```mermaid
graph LR
    subgraph Runtime["Runtime gate"]
        PC[".dart_tool/package_config.json"] --> SC["SkewContract.run()"]
        SC -->|major + floor| R1["SkewResult"]
    end
    subgraph Release["Release gate"]
        PS["three pubspec.yaml files"] --> SH["check_three_layer_version_sync.sh"]
        SH -->|exact parity + chain| R2["exit 0 / 1 / 2"]
    end
    R1 -->|proof skew / doctor| EX3["exit 3 · drift"]
```

| Dimension | `SkewContract` (ZCG-013) | Version-sync script (ZCG-016) |
|-----------|--------------------------|-------------------------------|
| When | Runtime / CI, against the resolved graph | Release, against checked-out pubspecs |
| Input | `.dart_tool/package_config.json` | Three `pubspec.yaml` files + `--root` |
| Strictness | Major line + surface floor (a range) | Exact version equality |
| Layers checked | 1 & 3 (resolved) | 1, 2 & 3 (parity) |
| Failure signal | `SkewResult.ok == false`, exit 3 | Exit 1 (mismatch / illegal chain) |
| Extra rule | Semantic pre-release ordering | `publish_to: none` barred from the chain |

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L47-L101), [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L1-L33), [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L5-L16)

## Inside the SkewContract: Resolution, Major Line, Surface Floor
`SkewContract` is a small final class constructed over a package `root` and an `expectedMajor` that defaults to `'8'`. Its `run()` method resolves every package in the config into a name→version map, then walks the three `SkewLayer` enum values (`core`, `zuraffa`, `flutter`), applying three checks in sequence: the layer must **resolve**, its **major** must equal `expectedMajor`, and its version must sit **at or above** the package's declared `surface_floor:`. Any failure accumulates into a `problems` list; an empty list yields an `ok` report, otherwise the report enumerates every problem and closes with a single `--> fix:` line naming the three packages to align.

Resolution reads `.dart_tool/package_config.json`, decodes each entry's `rootUri` (handling both `file://` and bare paths relative to the config directory), and reads the `version:` scalar from each package's `pubspec.yaml`. The surface floor is read the same way from a `surface_floor:` line, so a package opts into a floor simply by declaring one — a package with no floor is checked on major only.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L48-L101), [skew_contract.dart](lib/src/skew/skew_contract.dart#L103-L158)

### Semantic Pre-Release Ordering
The floor comparison is not a naive string compare — `_compareVersions` implements semantic pre-release ordering so that a **final release ranks above every one of its own pre-releases**. It parses each version into a numeric release core (the dot-separated run before any `-`) and a list of pre-release numeric identifiers, compares the cores component by component, then breaks ties by treating a pre-release as lower than its release and comparing pre-release identifiers numerically. This is why `8.0.0` clears a `surface_floor: 8.0.0-dev.5`, while `8.0.0-dev.1` is correctly refused below a `8.0.0` floor.

| Version A | Version B | Result | Why |
|-----------|-----------|--------|-----|
| `8.0.0` | `8.0.0-dev.5` | A > B | Final release outranks its pre-release |
| `8.0.0-dev.5` | `8.0.0-dev.1` | A > B | Higher pre-release identifier |
| `8.0.0-dev.1` | `8.0.0` | A < B | Pre-release below its release |
| `7.2.0` | `8.x` (major) | Refused | Major line mismatch |

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L171-L225), [skew_contract_test.dart](test/skew/skew_contract_test.dart#L105-L128)

## The Version-Sync Script: Parity and the Publish Chain
`check_three_layer_version_sync.sh` enforces exact version parity across the three layers, but its defining design choice is that **the expected version is always an argument, never hard-coded**. The header documents the `#48` defect that motivated this: a past release asserted `8.0.0-dev.0`, a downgrade that could never go green because `zuraffa` already published `8.0.0-dev.1`. The script resolves the codegen root from its own location (`scripts/..`) or a `--root` override, and finds the sibling `zuraffa/` monorepo one level above it, keeping the check hermetic and independent of any maintainer's checkout.

After confirming parity across `PARITY_ORDER` (`core → codegen → zuraffa`), the script builds a **publish chain** from the registry packages in dependency order — unless the caller pins an explicit `--publish-chain`. It then applies the hard rule: **a `publish_to: none` package named in the chain is a hard failure**, because a chain that must step through an unpublishable package can never publish. This is the mechanical expression of `zuraffa_core`'s status — it is parity-checked but can never be a publish step. The script exits `0` when in sync, `1` on a mismatch or an illegal chain, and `2` on a usage error.

| Exit | Meaning | Trigger |
|------|---------|---------|
| 0 | All in sync | Every layer reports the expected version; chain is legal |
| 1 | Mismatch / illegal chain | A version differs, a pubspec is missing, or a `none` package is in the chain |
| 2 | Usage error | Missing `<expected-version>`, unknown option, missing option value |

Sources: [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L34-L122), [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L124-L175), [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L72-L160)

## Layer 2 Internal Alignment: version.dart ↔ pubspec.yaml
Skew and parity govern the relationship *between* layers; a third, smaller lock governs Layer 2's relationship *with itself*. `lib/src/version.dart` declares `packageVersion` as a compile-time constant and defines `zfaToolVersion` to equal it, so a single bump moves both the package version and the version the `zfa` tool reports. The `version_test.dart` gate then asserts that this constant matches the `version:` in `pubspec.yaml` — the actual publish source of truth — because `dart pub publish` reads the manifest, and a stale constant would ship a version the tool never reports (issue `#51`).

```mermaid
graph TD
    PV["pubspec.yaml · version: 8.0.0-dev.2"] -->|must equal| CONST["version.dart · packageVersion"]
    CONST -->|alias| TOOL["zfaToolVersion"]
    CONST -->|version_test.dart| GATE["drift guard · #51"]
    PV -->|dart pub publish reads| GATE
```

Sources: [version.dart](lib/src/version.dart#L1-L14), [version_test.dart](test/version_test.dart#L8-L26), [pubspec.yaml](pubspec.yaml#L1-L3)

## Exit Codes and the Operator Surface
Both gates surface through the CLI's shared **exit protocol**, which gives agents one grammar to parse: `0` success, `1` failure (an honest negative verdict), `2` usage, and `3` **drift** — contract, manifest, or traceability drift. The skew contract maps onto drift specifically: `zfa proof skew` runs `SkewContract` and returns `success` when `ok` and `drift` (3) on any refusal, while `zfa doctor` runs the proof chain and the skew contract together, returning `1` on a boundary/receipt failure and `3` on a layer skew. The `tools/run_skew_matrix.sh` wrapper simply invokes `zfa proof skew` over a target project and propagates that exit code, adding only an invocation header.

| Command | Runs | Clean exit | Skew exit |
|---------|------|-----------|-----------|
| `zfa proof skew` | `SkewContract` | 0 | 3 (drift) |
| `zfa doctor` | Proof chain + `SkewContract` | 0 | 3 (drift) |
| `tools/run_skew_matrix.sh` | `zfa proof skew -C <project>` | 0 | 3 (drift) |

Sources: [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L8-L27), [proof_command.dart](lib/src/commands/proof_command.dart#L43-L52), [doctor_command.dart](lib/src/commands/doctor_command.dart#L28-L37), [run_skew_matrix.sh](tools/run_skew_matrix.sh#L1-L17)

## Running the Gates Locally
To verify alignment before a release, run the runtime gate against the current tree with `dart run bin/zfa.dart proof skew` (or `zfa doctor` for the combined health check), and run the release parity gate by passing the intended version explicitly: `bash scripts/check_three_layer_version_sync.sh 8.0.0-dev.2`. The skew matrix wrapper is available for CI-style runs over an arbitrary project root. Both gates are hermetic in their tests — the skew contract is exercised against synthetic `package_config` trees, and the version-sync script against a throwaway `--root` fixture — so they never depend on the real sibling monorepo's checked-out state.

Sources: [run_skew_matrix.sh](tools/run_skew_matrix.sh#L10-L16), [skew_contract_test.dart](test/skew/skew_contract_test.dart#L17-L58), [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L48-L70)

## Where to Go Next
The skew contract is one of three assurance gates in the release story; the mutation and TDD file-pairing gate is documented in [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate), the receipt chain in [The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification), and the byte-determinism check in [Self-Host Byte-Determinism Verification](24-self-host-byte-determinism-verification). For the broader constraint set that the skew gate complements, see [Hard Constraints and Conformance Scans](26-hard-constraints-and-conformance-scans), and for how the CLI dispatches these commands, see [Driving the Generator with the zfa Command-Line Interface](4-driving-the-generator-with-the-zfa-command-line-interface).