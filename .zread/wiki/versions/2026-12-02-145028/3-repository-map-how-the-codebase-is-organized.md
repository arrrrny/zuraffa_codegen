This page is your orientation to the `zuraffa_codegen` repository — a map of which directory holds what, why the code is split the way it is, and how a newcomer should navigate from an entry point down to the engine that emits code. By the end you will understand the **three-layer mental model** that governs the whole project, the four executable entry points, and how `lib/src` is partitioned by responsibility rather than by feature. Treat this as the signpost you return to before diving into any deep-dive page.

Sources: [README.md](README.md#L1-L6), [AGENTS.md](AGENTS.md#L1-L19)

## Start With the Three-Layer Mental Model

Before touching a single file, hold one idea in mind: this package is **Layer 2 of a three-layer stack**, and almost every directory you see exists to serve that role. **Layer 1** is `zuraffa_core`, the runtime kernel that defines the descriptor types the generator reads. **Layer 2** is `zuraffa_codegen` itself — the hand-written generator you are looking at — which consumes Layer 1 descriptors and emits code. **Layer 3** is `zuraffa` and `zuraffa_flutter`, the runtime facades that the emitted code targets. The generator is a **dev-time-only dependency**: it never ships inside a running application's import graph, and its output is committed into consumer repositories as plain source parts.

Sources: [pubspec.yaml](pubspec.yaml#L1-L14), [AGENTS.md](AGENTS.md#L1-L19), [lib/src/skew/skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L10)

This layering is not just documentation — it is enforced mechanically. A dedicated `SkewContract` resolves Layers 1 and 3 from the resolved package configuration and refuses to proceed if any layer drifts off the expected major version line, which is why version alignment is treated as a first-class architectural concern rather than an afterthought.

Sources: [lib/src/skew/skew_contract.dart](lib/src/skew/skew_contract.dart#L47-L101)

## The Top-Level Layout at a Glance

The repository root is deliberately thin: it holds the package manifest, the contributor contract, configuration for the quality gates, and four directories that do the real work — `bin/`, `lib/`, `test/`, and `tool/`. The visual below shows the shape you will navigate most often; the table that follows explains the role of each top-level entry.

```
zuraffa_codegen/
├── bin/                 # Executable entry points (the zfa CLI + MCP servers)
├── lib/                 # The library: public barrel + src/ engine by concern
│   └── src/             # cli, core, plugins, dda, graphql, mcp, proof, ...
├── test/                # Mirrors lib/src/ one-to-one (enforced by a gate)
├── tool/                # Standalone dev tools (mutation_gate runner)
├── scripts/             # Shell helpers (three-layer version sync)
├── tools/               # Shell helpers (proof smoke, skew matrix)
├── .github/workflows/   # CI + conformance + mutation + provenance gates
├── pubspec.yaml         # Package manifest and dependency boundaries
├── AGENTS.md            # The non-negotiable contributor rules
└── mutation-*.xml       # Config for the mutation / TDD gates
```

Sources: [pubspec.yaml](pubspec.yaml#L1-L42), [AGENTS.md](AGENTS.md#L1-L19), [scripts/check_three_layer_version_sync.sh](scripts/check_three_layer_version_sync.sh#L1-L34)

| Top-level entry | Kind | Responsibility |
|---|---|---|
| `bin/` | Executables | Process entry points that wire subcommands and servers |
| `lib/zuraffa_codegen.dart` | Public barrel | Re-exports the stable public API surface |
| `lib/src/` | Engine | All implementation, partitioned by concern |
| `test/` | Tests | One `_test.dart` mirror per `lib/src` source |
| `tool/` | Dev tool | The `mutation_gate` command-line runner |
| `scripts/`, `tools/` | Shell | Version-sync, proof-smoke, and skew-matrix helpers |
| `.github/workflows/` | CI | The automated quality and conformance gates |
| `mutation-*.xml` | Config | Inputs to the mutation and TDD-pairing gates |

Sources: [lib/zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L1-L89), [tool/mutation_gate.dart](tool/mutation_gate.dart#L1-L10), [.github/workflows/ci.yaml](.github/workflows/ci.yaml#L1-L44)

## The Four Entry Points in `bin/`

Everything a user or an agent runs starts in `bin/`, and each file there is a thin launcher that delegates into `lib/src`. The most important is `zfa.dart`, the command-line generator: it constructs a `CliRunner` and registers every subcommand — `catalog`, `self-host`, `entity`, `init`, `verify`, `proof`, and `doctor` — before mapping the run result onto the process exit code.

Sources: [bin/zfa.dart](bin/zfa.dart#L1-L31), [lib/src/cli/cli_runner.dart](lib/src/cli/cli_runner.dart#L64-L164)

The remaining three executables expose the generator to automated callers. `zfa_mcp.dart` starts the **catalog** MCP server (agent discoverability of the symbol set), while `zuraffa_codegen_mcp_server.dart` starts the richer **codegen** MCP server that drives generation, proof verification, and live introspection. `tdd_verify.dart` is the deterministic TDD-evidence auditor used by the quality gates.

Sources: [bin/zfa_mcp.dart](bin/zfa_mcp.dart#L1-L25), [bin/zuraffa_codegen_mcp_server.dart](bin/zuraffa_codegen_mcp_server.dart#L1-L26), [bin/tdd_verify.dart](bin/tdd_verify.dart#L1-L43)

| Entry point | File | Speaks | Primary consumer |
|---|---|---|---|
| `zfa` CLI | `bin/zfa.dart` | Subcommands + exit codes | Human operators, CI |
| Catalog MCP | `bin/zfa_mcp.dart` | JSON-RPC over stdio | AI agents (discovery) |
| Codegen MCP | `bin/zuraffa_codegen_mcp_server.dart` | JSON-RPC stdio + HTTP/SSE | AI agents (driving) |
| TDD verify | `bin/tdd_verify.dart` | CLI verdict + exit code | The mutation/TDD gate |

Sources: [bin/zfa.dart](bin/zfa.dart#L20-L30), [bin/zfa_mcp.dart](bin/zfa_mcp.dart#L18-L24), [bin/tdd_verify.dart](bin/tdd_verify.dart#L11-L27)

## Inside `lib/src`: The Engine Partitioned by Concern

The heart of the repository is `lib/src`, and its organizing principle is **concern, not feature**. Rather than grouping code by the thing it generates, each subdirectory owns one architectural responsibility — parsing, the plugin contract, emission, transactions, and so on. This is what lets a plugin be a pure function of its input and lets the same session run against an in-memory tree in a test and the real filesystem in the CLI with no code change.

Sources: [lib/src/core/generation/generation_context.dart](lib/src/core/generation/generation_context.dart#L1-L61), [lib/src/core/plugin_system/plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L65)

```mermaid
flowchart TD
    BIN["bin/ entry points"] --> CLI["cli/ + commands/"]
    CLI --> CORE["core/ (the kernel)"]
    CORE --> PLUGINS["plugins/ (built-in emitters)"]
    CORE --> DDA["dda/ (decorator pipeline)"]
    CORE --> GQL["graphql/ (schema toolchain)"]
    CLI --> MCP["mcp/ (agent servers)"]
    CORE --> PROOF["proof/ · self_host/ · skew/ · mutation/ · tdd/"]
    PLUGINS --> EMIT["builder/ → code_builder emission"]
    DDA --> EMIT
    GQL --> EMIT
```

The diagram above reads top-down: entry points call the CLI layer, the CLI drives the `core` kernel, and the kernel is what the emitter plugins, the DDA pipeline, and the GraphQL toolchain all build upon. The assurance subsystems (`proof`, `self_host`, `skew`, `mutation`, `tdd`) hang off the kernel as verification gates rather than generation paths.

Sources: [lib/zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L7-L88), [lib/src/core/plugin_system/default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L73)

| Subdirectory under `lib/src` | Responsibility |
|---|---|
| `cli/`, `commands/` | Argument grammar, exit protocol, subcommand bodies |
| `core/` | The engine kernel: plugin contract, generation, transactions, AST, builder |
| `plugins/` | The built-in emitter plugins (entity, route, view, …) |
| `dda/` | The six-stage decorator-driven compilation pipeline |
| `graphql/` | Schema parsing, introspection, type mapping, emission, diffing |
| `mcp/` | The two JSON-RPC servers and the X-Ray VM bridge |
| `proof/`, `self_host/`, `skew/`, `mutation/`, `tdd/` | The assurance and correctness gates |

Sources: [lib/src/core/plugin_system/plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65), [lib/src/dda/compiler/build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14), [lib/src/mcp/zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L1-L24)

## The Core Kernel (`lib/src/core`)

`core/` is where the architectural rules become code, and it is subdivided into the smallest possible responsibilities. The two most important subdirectories are `plugin_system/` — which defines the contract every emitter speaks — and `transaction/` — which owns the atomic, all-or-nothing write. The contract is deliberately narrow: a plugin declares the **capabilities** it provides and needs, then returns a `GenerationPlan` of file operations, but it **never writes to disk**. The `GenerationTransaction` is the only thing that touches the filesystem, which is what makes a run atomic and a plugin testable without a temp directory.

Sources: [lib/src/core/plugin_system/plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L65), [lib/src/core/transaction/generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L1-L10)

The transaction formats every `.dart` payload up front, checks for conflicts against the live tree, and rolls back already-written files if any write fails — so a mid-batch error never leaves a half-written tree. Emission itself is centralized in `core/builder/`, where `CodeBuilderFactory` turns descriptors into `code_builder` specs and is the single place a spec becomes source text, guaranteeing deterministic, byte-identical output.

Sources: [lib/src/core/transaction/generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L87-L147), [lib/src/core/builder/code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L106)

| Subdirectory of `core/` | Responsibility |
|---|---|
| `plugin_system/` | The typed plugin contract, capabilities, registry, external loader |
| `transaction/` | Atomic multi-file commit, conflict detection, source formatting |
| `generation/` | The session bag (config, filesystem, state, progress) |
| `builder/` | `code_builder` factories, shared patterns, and naming |
| `ast/` | Analyzer-based parsing and entity-field resolution |
| `context/`, `catalog/`, `diagnostics/`, `errors/` | Session services, symbol catalog, audits, misuse errors |

Sources: [lib/src/core/generation/generation_context.dart](lib/src/core/generation/generation_context.dart#L34-L86), [lib/src/core/plugin_system/zfa_plugin_contract.dart](lib/src/core/plugin_system/zfa_plugin_contract.dart#L62-L128)

## The Emitter Plugins (`lib/src/plugins`)

The `plugins/` directory holds the built-in emitters, and its breadth is the clearest signal of what the generator produces. Each subdirectory is one emitter — `entity`, `route`, `view`, `controller`, `presenter`, `service`, `repository`, `datasource`, `di`, `mock`, `cache`, `sync`, `sqlite`, `strategy`, `module`, `package`, `skeleton`, `i18n`, `skin`, `theme`, `tui`, `usecase`, `provider`, `state`, `form`, `migrate` — and every one of them implements the same `ZuraffaCodegenPlugin` contract. A single `default_registry.dart` wires them all together so the CLI catalog and the MCP catalog never disagree on the plugin set.

Sources: [lib/src/core/plugin_system/default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L35-L73), [lib/src/plugins/entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L1-L9)

A crucial design choice lives here: plugins do not reach for the analyzer themselves. Instead, the `EntityDescriptor` value object is the **single resolved input contract** — the field resolver turns a parsed archetype into a descriptor once, and every emitter builds its specs from that. This keeps the input contract in one place and makes each plugin a pure function of its input.

Sources: [lib/src/plugins/entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L13-L33), [AGENTS.md](AGENTS.md#L8-L15)

## The Supporting Subsystems: DDA, GraphQL, and MCP

Three subsystems sit beside the plugin engine, each a self-contained toolchain. **DDA** (`dda/`) is the decorator-driven compiler: a six-stage `BuildPipeline` scans sources for decorators, discovers plugins, dispatches each decorator to the plugin that claims it, assembles the emitted specs into one library per output file, and commits the batch atomically. **GraphQL** (`graphql/`) is a full schema toolchain — parsing, introspection, SDL printing, type mapping, code emission, and schema diffing — each a small focused module.

Sources: [lib/src/dda/compiler/build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14), [lib/src/dda/compiler/decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L56-L96)

**MCP** (`mcp/`) exposes the generator to AI agents through two servers. The catalog server (`zfa_mcp_server.dart`) advertises a single `zuraffa_catalog` tool whose output is byte-identical to `zfa catalog --json`; the codegen server (`mcp_codegen_server.dart`) groups its tools into four capabilities — architecture, code, test, and X-Ray. The optional **X-Ray bridge** (`xray_vm_bridge.dart`, `xray_bridge/`) connects to a *running* app over the Dart VM service to query live state.

Sources: [lib/src/mcp/zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L51-L105), [lib/src/mcp/mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L1-L23)

| Subsystem | Directory | Core type | What it does |
|---|---|---|---|
| Decorator compilation | `dda/` | `BuildPipeline` | Scans → dispatches → emits → commits |
| GraphQL | `graphql/` | `SchemaParser`, `TypeMapper` | Parses schemas and maps them to Dart |
| Agent catalog | `mcp/` | `ZfaMcpServer` | Discovers the symbol set over JSON-RPC |
| Agent codegen | `mcp/` | `McpCodegenServer` | Drives generation and verification |

Sources: [lib/src/dda/compiler/build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L56-L104), [lib/src/mcp/mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L51-L69)

## The Assurance Layer

A distinct cluster of subsystems exists purely to **verify** the generator rather than to run it. `mutation/` implements the up-front TDD file-pairing check and a bounded, deterministic mutation runner. `proof/` runs the proof-chain: a boundary-hygiene audit plus SHA-256 receipt verification, mapped onto a small set of exit codes. `self_host/` re-emits both Layer 3 packages into a temp tree and diffs their hashes to prove byte-determinism. `skew/` enforces three-layer version alignment, and `tdd/` houses the pairing auditor and mutation-gate runner.

Sources: [lib/src/mutation/mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L1-L15), [lib/src/proof/proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L1-L17), [lib/src/self_host/self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L12)

| Gate | Directory | Proves |
|---|---|---|
| TDD + mutation | `mutation/`, `tdd/` | Every source has a paired test; no mutant survives |
| Proof chain | `proof/` | Receipts match artifacts; no boundary violations |
| Self-host | `self_host/` | Re-emitted Layer 3 is byte-identical |
| Skew | `skew/` | Layers 1 & 3 sit on the expected major line |

Sources: [lib/src/proof/proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L85-L99), [lib/src/skew/skew_contract.dart](lib/src/skew/skew_contract.dart#L59-L101)

## Tests Mirror `lib/src` One-to-One

The `test/` directory is not organized by feature — it is a **mirror** of `lib/src`. The pairing rule is mechanical: `lib/src/a/b.dart` must have a `test/a/b_test.dart`, and the mutation gate fails the build when any source under `lib/src` lacks its paired asserting test. This is why you can predict where a test lives from its source path, and it is the single most useful navigation heuristic in the repository.

Sources: [lib/src/mutation/mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L56-L98), [.github/workflows/mutation-gate.yaml](.github/workflows/mutation-gate.yaml#L1-L16)

## Configuration and the CI Gates

The root configuration files feed the quality gates. `pubspec.yaml` pins the dependency boundaries (Layer 1 `zuraffa_core` as a real dependency, Layer 3 `zuraffa` as a test-only fixture), while the `mutation-*.xml` files declare the targets and test commands the mutation and TDD gates read. The `.github/workflows/` directory runs these gates automatically: `ci.yaml` does format/analyze/test, `conformance.yml` enforces the architecture treaty, `generator-differential.yaml` pins golden output, `mutation-gate.yaml` runs the TDD and mutation checks, and `provenance.yaml` re-verifies determinism.

Sources: [pubspec.yaml](pubspec.yaml#L8-L42), [lib/src/mutation/mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L29-L54), [.github/workflows/conformance.yml](.github/workflows/conformance.yml#L1-L18)

| File / workflow | Role |
|---|---|
| `pubspec.yaml` | Manifest and the three-layer dependency boundary |
| `analysis_options.yaml`, `dart_test.yaml` | Analyzer and test-runner configuration |
| `mutation-*.xml` | Targets and commands for the mutation/TDD gates |
| `ci.yaml` | Format, analyze, test |
| `conformance.yml` | Architecture-treaty scans |
| `generator-differential.yaml` | Golden-output drift gate |
| `provenance.yaml` | Determinism re-verification |

Sources: [.github/workflows/ci.yaml](.github/workflows/ci.yaml#L12-L44), [.github/workflows/generator-differential.yaml](.github/workflows/generator-differential.yaml#L1-L13), [.github/workflows/provenance.yaml](.github/workflows/provenance.yaml#L1-L13)

## Where to Go Next

Now that you have the map, follow the terrain in the order the code depends on itself. Start by learning to drive the tool through [Driving the Generator with the zfa Command-Line Interface](4-driving-the-generator-with-the-zfa-command-line-interface), then confirm your local setup with [Running the Test Suite and the Quality Gates Locally](5-running-the-test-suite-and-the-quality-gates-locally). From there, descend into the kernel via [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out) and [Generation Sessions and the Context Bag](7-generation-sessions-and-the-context-bag), which together explain the two ideas every other subsystem relies on. If you came here to understand a specific subsystem, jump directly to the deep-dive that matches the directory you are in — the DDA pipeline in [The Six-Stage DDA Build Pipeline](14-the-six-stage-dda-build-pipeline), the agent surface in [The MCP Catalog Server and JSON-RPC Tool Surface](20-the-mcp-catalog-server-and-json-rpc-tool-surface), or the gates in [The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification).