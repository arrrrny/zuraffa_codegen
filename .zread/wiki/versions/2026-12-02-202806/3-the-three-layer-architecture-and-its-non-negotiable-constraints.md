The Zuraffa v8 framework is not a single package — it is **three independently versioned packages** that ship together under one architectural contract. This page explains what those three layers are, why the dependency between them can only flow in one direction, and the six non-negotiable rules plus the automated gates that keep the whole stack honest. If you are new to this generator, read this page before touching code: almost every "weird" rule in the repository traces back to a constraint defined here.

Sources: [AGENTS.md](AGENTS.md#L1-L6), [README.md](README.md#L1-L5)

## The Three Layers at a Glance

The split is defined by epic `arrrrny/zuraffa#2259` and is intentionally strict. **Layer 1** is the runtime kernel (`zuraffa_core`) — the descriptor types and public API that describe *what* to build. **Layer 2** is this package, `zuraffa_codegen` — the only hand-written generator, which reads Layer 1's descriptors and emits code. **Layer 3** is the generated runtime: `zuraffa` (the core facade) and `zuraffa_flutter` (the Flutter facade), plus every plugin. The generator never runs at app runtime; it is a **dev-time-only** dependency.

```mermaid
graph TD
    L1["Layer 1 — zuraffa_core<br/>kernel descriptors & public API"]
    L2["Layer 2 — zuraffa_codegen<br/>the hand-written generator (THIS package)"]
    L3a["Layer 3 — zuraffa<br/>core runtime facade"]
    L3b["Layer 3 — zuraffa_flutter<br/>Flutter runtime facade"]

    L1 -->|"input contract: reads descriptors"| L2
    L2 -->|"emits *.zfa.dart / *.zorphy.dart"| L3a
    L2 -->|"emits widgets & bridges"| L3b

    classDef kernel fill:#e8f0fe,stroke:#4285f4;
    classDef gen fill:#fce8e6,stroke:#ea4335;
    classDef runtime fill:#e6f4ea,stroke:#34a853;
    class L1 kernel; class L2 gen; class L3a,L3b runtime;
```

The critical property of this diagram is its **arrow direction**. Layer 3 depends on Layer 2, and Layer 2 depends on Layer 1 — never the reverse. A generator source file that reaches back into `package:zuraffa/` inverts the forbidden direction and fails the build immediately.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L10), [no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L5-L11)

## Layer Responsibilities

Each layer has a single, non-overlapping job. The table below is the mental model to carry into every task.

| Layer | Package(s) | Role | Publishes? | May depend on |
|-------|-----------|------|-----------|---------------|
| **Layer 1** | `zuraffa_core` | Kernel descriptors (`ZorphyEntityDescriptor<T>`, `@ZorphyIntent`, `ZfaTypeRegistry`) and the public API | No — `publish_to: none`, parity-checked only | nothing in the stack |
| **Layer 2** | `zuraffa_codegen` (this) | The hand-written generator; reads Layer 1, emits 100% `code_builder` output | Yes — `8.0.0-dev.N` line | `zuraffa_core` + tool-time packages |
| **Layer 3** | `zuraffa`, `zuraffa_flutter` + plugins | The generated runtime the app actually ships | Yes — `8.0.0-dev.N` line | Layer 2 output (generated), never hand-written |

Layer 1 is special: it is **parity-checked but never a publish step**, because a `publish_to: none` package cannot be published. This is why the version-sync script treats it differently from the other two.

Sources: [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L5-L16), [pubspec.yaml](pubspec.yaml#L8-L14)

## The One-Way Dependency Rule

The single most important constraint is that **dependencies flow downward only** (Layer 3 → Layer 2 → Layer 1). Two automated gates enforce this from opposite ends.

The first gate forbids any `lib/` source from importing `package:zuraffa/` — the generator must depend only on `zorphy`, `zuraffa_core`, and tool packages. The second gate is broader: it forbids the generator's `pubspec.yaml` and all `lib/`/`bin/` sources from depending on the Layer 3 *runtime* packages (`flutter`, `flutter_test`, `get_it`, `hive_ce`), while requiring `zuraffa_core` to be present as the input contract. Both scans walk the analyzer AST rather than regexing raw text, so a forbidden import named inside a doc comment cannot produce a false positive.

Sources: [no_zuraffa_import_test.dart](test/no_zuraffa_import_test.dart#L12-L41), [dependency_boundary_test.dart](test/release/dependency_boundary_test.dart#L8-L50)

## The Six Non-Negotiable Rules

`AGENTS.md` restates the rules a contributor must apply when touching this package. They are non-negotiable because each one protects a downstream guarantee — determinism, clean analysis, or the one-way dependency.

| # | Rule | Why it exists |
|---|------|---------------|
| 1 | **Input contract = kernel descriptors.** Resolve types through the analyzer from `zuraffa_core`'s public API; never regex-over-source, never re-declare a kernel type. | Keeps Layer 2 a pure consumer of Layer 1. |
| 2 | **100% `package:code_builder` emission, zero `StringBuffer`.** Emitted code must pass `dart analyze --fatal-infos`. | Inherited from the zorphy constitution; guarantees clean output. |
| 3 | **Deterministic output.** Same input → byte-identical output. No timestamps, absolute paths, or hash-order iteration. | Golden tests pin the bytes; self-host diffing depends on it. |
| 4 | **Every generator ships two tests:** a golden on a checked-in fixture, and a `compiles-clean` test running `dart analyze`. | Proves output is both stable and valid. |
| 5 | **Output is colocated.** Write `<library>.zfa.dart` beside the input as a `build_to: source` part — never a reserved mirror tree. | Matches zorphy v3 layout. |
| 6 | **No hand-written `lib/` in Layer 3.** If a change can't be a generator change, the change is wrong — fix the generator. | Guarantees Layer 3 is fully reproducible. |

A seventh operational rule closes the loop: `dart analyze --fatal-infos` clean and `dart test` green on every commit. There is also a **prerelease-first version policy** — `zorphy: ^3.0.0-dev.N` and `zuraffa_core: ^8.0.0-dev.N` only, never `^2.x`/`^7.x`.

Sources: [AGENTS.md](AGENTS.md#L8-L18)

## How the Constraints Are Enforced

Rules on paper are worthless without gates. The stack ships four independent enforcement mechanisms, each targeting a different failure mode. Understanding which gate catches which mistake is the practical payoff of this page.

```mermaid
flowchart LR
    A["Change to Layer 2"] --> B{"Which gate?"}
    B -->|"wrong version / bad publish chain"| C["Version-Sync Gate<br/>check_three_layer_version_sync.sh"]
    B -->|"Layer 1/3 on wrong major or below floor"| D["Skew Contract<br/>SkewContract.run()"]
    B -->|"Layer 3 hand-edited or drifted"| E["Self-Host Verifier<br/>SHA-256 byte diff"]
    B -->|"domain/presentation rule broken"| F["Boundary Hygiene Auditor<br/>ZFA001–ZFA007"]
```

**The Version-Sync Gate** asserts that `zuraffa_core`, `zuraffa_codegen`, and `zuraffa` all report the same expected version (e.g. `8.0.0-dev.1`), that the publish chain lists only registry packages in dependency order (core → codegen → zuraffa), and that a `publish_to: none` package can never appear in that chain. The expected version is always passed as an argument, never hard-coded, so the gate can never lock the repo to a past release.

Sources: [check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L121-L166), [version_sync_gate_test.dart](test/release/version_sync_gate_test.dart#L5-L16)

**The Skew Contract** resolves Layers 1 and 3 from `.dart_tool/package_config.json`, verifies each sits on the expected major line (`8.x` by default), and checks each against its declared `surface_floor`. A major mismatch, a below-floor surface, or a missing layer is a refusal that lists every problem and ends with an actionable `--> fix:` line. It uses semantic pre-release ordering, so a final `8.0.0` correctly clears a floor pinned to `8.0.0-dev.5`.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L59-L101), [skew_contract_test.dart](test/skew/skew_contract_test.dart#L7-L16)

**The Self-Host Verifier** re-emits both Layer 3 packages into a private temp tree, hashes every emitted file with SHA-256, and diffs those hashes against the target `zuraffa`/`zuraffa_flutter` checkouts. Any missing file or manual drift in an *emitted* path makes the result fail and names the offender — this is what `zfa self-host verify --strict` turns into a non-zero exit. Hashing is over raw bytes, so the gate is byte-exact and never normalizes whitespace.

Sources: [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L11), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L57-L89)

**The Boundary Hygiene Auditor** parses each Dart file with the analyzer AST and enforces the `ZFA001`–`ZFA007` family across two architecture axes — the CRUD axis (Repository → DataSource) and the behavioral axis (Service → Provider) — plus purity, dependency inversion, trusted-boundary/context-last, and no-lifecycle-booleans rules. Violations are sorted by `(path, code, message)` so the same tree always yields the same report. (The full rule family is documented in [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes).)

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L1-L25), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L132-L155)

## Where This Lives in the Repository

The constraints are not abstract — each has a concrete home. Use this map to find the code behind any rule.

```
lib/src/
├── skew/
│   └── skew_contract.dart          # Three-layer major/surface gate (ZCG-013)
├── self_host/
│   ├── self_host_verifier.dart     # SHA-256 byte-exact Layer 3 diff (ZCG-011)
│   ├── layer3_manifest_reader.dart # reads core allowlist → Layer3Manifest
│   ├── zuraffa_package_emitter.dart
│   └── zuraffa_flutter_package_emitter.dart
├── proof/
│   └── boundary_hygiene_auditor.dart  # ZFA001–ZFA007 auditor
└── version.dart                    # packageVersion, kept in lockstep

scripts/check_three_layer_version_sync.sh   # version-parity gate (ZCG-016)
test/release/dependency_boundary_test.dart  # one-way dependency gate (ZCG-002)
test/no_zuraffa_import_test.dart            # no package:zuraffa/ import guard
test/skew/skew_contract_test.dart           # skew gate tests
```

Sources: [version.dart](lib/src/version.dart#L1-L13), [layer3_manifest_reader.dart](lib/src/self_host/layer3_manifest_reader.dart#L1-L9)

## Where to Go Next

Now that the layers and their constraints are clear, follow this progression through the Get Started catalog:

1. [The `zfa` Command Surface: init, entity, verify, catalog, proof, doctor, self-host](4-the-zfa-command-surface-init-entity-verify-catalog-proof-doctor-self-host) — see how these gates surface as CLI commands.
2. [Scaffolding and Gating a Starter App End to End](5-scaffolding-and-gating-a-starter-app-end-to-end) — watch the constraints run in practice.
3. [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line) — decode the `--> fix:` refusals these gates emit.

For the deeper mechanics behind each gate, jump to [The Three-Layer Skew Contract and Version Floors](26-the-three-layer-skew-contract-and-version-floors), [Self-Host Verification: Re-Emission and Byte-Exact Diffing of Layer 3](25-self-host-verification-re-emission-and-byte-exact-diffing-of-layer-3), and [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes).