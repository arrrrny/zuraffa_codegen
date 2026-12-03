This page is the entry point to the Zuraffa v8 code-generation wiki. It answers two questions a newcomer arrives with — *what* `zuraffa_codegen` produces, and *why* the framework insists on generating it rather than writing it by hand — and it gives you a map of the rest of the catalog so you know where to go next. No prior Zuraffa knowledge is assumed; every term is introduced where it first matters.

Sources: [README.md](README.md#L1-L6), [AGENTS.md](AGENTS.md#L1-L6)

## The Three-Layer Split in One Picture

Zuraffa v8 is not one package but three independently versioned layers, and `zuraffa_codegen` is the middle one. Before the diagram, three definitions make it readable: **Layer 1** is `zuraffa_core`, the runtime kernel that defines the descriptor types and the `ZfaContext`/`Result` primitives; **Layer 2** is this package, the generator that reads those descriptors and emits source; **Layer 3** is `zuraffa` and `zuraffa_flutter`, the runtime facades an app actually imports. The arrows show the direction of both dependency and generation: Layer 2 depends on Layer 1's public API at build time and produces Layer 3's source, while Layer 3 never depends on Layer 2 at runtime.

```mermaid
flowchart LR
    subgraph L1["Layer 1 — zuraffa_core (kernel)"]
        K["Descriptor types<br/>ZorphyEntityDescriptor · @ZorphyIntent<br/>ZfaTypeRegistry · ZfaContext · Result"]
    end
    subgraph L2["Layer 2 — zuraffa_codegen (this package)"]
        G["zfa generator<br/>plugins · transactions · verifiers"]
    end
    subgraph L3["Layer 3 — runtime facades"]
        R["zuraffa (pure Dart)"]
        F["zuraffa_flutter (widgets)"]
    end
    K -->|"read via analyzer AST"| G
    G -->|"emit *.zfa.dart / *.zorphy.dart"| R
    G -->|"emit widgets & bridges"| F
    R -.->|"dev-time only, never runtime"| G
```

The critical property the diagram encodes is that Layer 2 is a **dev-time-only dependency**: it never appears in a shipped app's import graph, and the emitted Layer 3 code is committed into consumer repos as ordinary source. The three layers are version-locked on the `8.0.0-dev.N` prerelease line, and a skew contract refuses to run when the resolved layers disagree on the major line or fall below their declared surface floors.

Sources: [skew_contract.dart](lib/src/skew/skew_contract.dart#L1-L10), [pubspec.yaml](pubspec.yaml#L1-L42), [version.dart](lib/src/version.dart#L1-L14)

## What "Layer 2" Actually Does

Concretely, the generator reads `zuraffa_core`'s descriptor types — `ZorphyEntityDescriptor<T>`, `@ZorphyIntent`, and `ZfaTypeRegistry` — resolves them through the analyzer's AST rather than by pattern-matching source text, and emits **100% `package:code_builder` output** for `zuraffa`, `zuraffa_flutter`, and every plugin as `*.zfa.dart` / `*.zorphy.dart` parts. The "no regex over source" rule is not stylistic: a comment that merely *mentions* an export must never be mistaken for one, so every input is parsed with the analyzer. Emission is deterministic — the same input always produces byte-identical output, with no timestamps, no absolute paths, and no hash-order iteration — and golden tests pin those bytes.

The generator is organized as a **plugin system** with a strict contract: a plugin declares the *capabilities* it provides and depends on, then returns a `GenerationPlan` of staged `FileOperation`s; it never writes to disk itself. A `GenerationTransaction` owns the actual write, formatting every `.dart` payload up front, checking for conflicts against the live tree, and committing the whole batch all-or-nothing with rollback on any failure. This split is what makes a generation run atomic and a plugin testable without a temp directory.

Sources: [AGENTS.md](AGENTS.md#L8-L16), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L66), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L1-L10), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L7)

## Why a Generator Instead of Hand-Written Code

The framework's founding constraint is that **there is no hand-written `lib/` in Layer 3**. If a change to a generated package cannot be expressed as a change to the generator, the change is considered wrong — you fix the generator, not the output. This sounds rigid, but it buys three things a hand-written framework cannot offer: byte-for-byte reproducibility (re-running the generator on the same inputs yields the same tree, which the self-host verifier exploits to detect drift), a single source of truth for the input contract (the kernel descriptors, resolved once by `EntityFieldResolver` into an `EntityDescriptor` every emitter consumes), and a trust model where every emitted artifact carries a SHA-256 receipt that a proof chain can re-verify.

The practical consequence for a beginner is a mental flip: you do not "edit generated code," you describe an entity or a decorator and let the pipeline produce the wiring. The `entity` plugin, for example, turns an `EntitySpec` into an abstract `@ZorphyEntity` class plus its `@ZorphyIntent` command types under `lib/src/domain/entities/`, and every other plugin (DI, mock, cache, sync, sqlite, strategy) derives its output from the same resolved descriptor rather than re-parsing the source.

Sources: [AGENTS.md](AGENTS.md#L14-L16), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L12), [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L1-L9), [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L1-L84)

## The Shape of the Tool: the `zfa` Command Surface

Everything the generator does is reachable through one CLI, `zfa`, whose subcommands are wired into a single `CliRunner` that owns argument grammar, one error funnel, and the exit code so no subcommand can invent its own. The table below is the whole surface at a glance; each row is expanded in its own catalog page.

| Command | What it does | Exit behavior |
|---------|--------------|---------------|
| `zfa init <app> [--with-flutter]` | Scaffolds a compiling, `verify`-clean starter app plus a `ZfaProofHarness` test; never clobbers a non-empty directory | `0` success, `2` usage, `4` conflict |
| `zfa entity migrate <Entity> --from <n> --to <m>` | Emits the upcaster chain for a versioned entity to `lib/migrations/<entity>_migrate.dart` | `0` success, `2` usage |
| `zfa verify [-C <project>]` | Runs `dart pub get` + `dart analyze` + `dart test` in the target project | `0` success, `1` failure |
| `zfa catalog [--json]` | Prints the deterministic symbol set (plugins, capabilities, contractIds, entities, routes) | `0` success |
| `zfa proof <check\|boundary\|skew>` | Runs the boundary auditor, receipt verifier, and skew contract | `0`/`1`/`2`/`3`/`4` per proof code |
| `zfa doctor [-C <project>]` | One-shot health check combining the proof chain and the three-layer skew contract | `0` clean, `1` proof failure, `3` skew |
| `zfa self-host <emit\|verify>` | Generates or byte-diffs the Layer 3 `zuraffa` + `zuraffa_flutter` packages | `0` success, `3` drift |

Exit codes are treated as an API: agents parse verdicts, not prose, and every non-zero exit ends with a machine-actionable `--> fix: …` line as its last line. The canonical codes are `0` success, `1` failure (an honest negative verdict), `2` usage (the command could not run as invoked), `3` drift (contract/spec/manifest drift), and `4` conflict (state conflict such as concurrent ownership).

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L1-L8), [zfa.dart](bin/zfa.dart#L1-L31), [init_command.dart](lib/src/cli/init_command.dart#L1-L7), [entity_command.dart](lib/src/cli/entity_command.dart#L1-L9), [verify_command.dart](lib/src/cli/verify_command.dart#L1-L7), [catalog_command.dart](lib/src/cli/catalog_command.dart#L1-L6), [proof_command.dart](lib/src/commands/proof_command.dart#L1-L9), [doctor_command.dart](lib/src/commands/doctor_command.dart#L1-L10), [self_host_command.dart](lib/src/commands/self_host_command.dart#L1-L9), [exit_protocol.dart](lib/src/cli/exit_protocol.dart#L1-L13)

## What Gets Emitted, by Domain

The default registry ships a fixed set of built-in emitters, each registered with empty inputs so the catalog's contractIds and capabilities are stable; the symbol sections of the catalog come from the resolved inputs. The registry enforces one provider per capability, which is why the `ui`-providing skin/TUI plugins are exported but not registered — `ControllerPlugin` already owns `Capability.ui`, and a second `ui` provider would throw by design.

| Domain | Capability(ies) | Representative emitters |
|--------|-----------------|--------------------------|
| Entities & commands | `entity` | `EntityPlugin` (`@ZorphyEntity` + `@ZorphyIntent`) |
| Use cases & contracts | `usecase`, `repository` | `UseCasePlugin`, `RepositoryPlugin` |
| Data layer | — | `DataSourcePlugin`, `SqlitePlugin`, `CachePlugin`, `SyncPlugin` |
| Wiring | `di` | `DiPlugin`, `ProviderPlugin`, `ServicePlugin` |
| State & UI | `state`, `ui`, `route` | `StatePlugin`, `ControllerPlugin`, `ViewPlugin`, `RoutePlugin`, `PresenterPlugin` |
| Design system | `theme`, `assets`, `form`, `i18n` | `ThemePlugin`, `SkinPlugin`, `I18nPlugin` |
| Scaffolding | — | `ModulePlugin`, `PackagePlugin`, `SkeletonPlugin`, `MockPlugin`, `StrategyPlugin` |

Beyond the built-ins, the generator also runs a **decorator-driven compilation (DDA) pipeline** — a six-stage flow that scans sources for decorators, discovers plugins, dispatches each AST node to its plugin, assembles the `code_builder` specs into one library per output file (such as `zfa_di.g.dart` or `zfa_routes.g.dart`), and commits the batch atomically. A separate GraphQL track turns introspection JSON into a typed schema model, maps GraphQL types to Dart, diffs schemas, and prints SDL.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L74), [capability.dart](lib/src/core/plugin_system/capability.dart#L1-L53), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14), [graphql](lib/src/graphql)

## The Trust Model: Verification Is Built In

A generator you cannot verify is a generator you cannot trust, so verification is a first-class part of this package rather than an afterthought. The **boundary hygiene auditor** parses every Dart file under `lib/` with the analyzer and enforces the `ZFA001`–`ZFA007` rule family — CRUD and behavioral axis naming, zero `*Impl` suffixes, domain/presentation purity, dependency inversion, trusted-boundary `Result`/`ZfaContext` signatures, and no lifecycle booleans. The **proof chain runner** layers receipt verification on top: it re-hashes every `.zfa/receipts/*.json` artifact and maps the outcome onto distinct exit codes with a fixed precedence (boundary > missing > skew > drift > clean). The **self-host verifier** re-emits both Layer 3 packages into a temp tree and diffs SHA-256 hashes against the real checkouts, so any manual edit to an emitted path is caught byte-exactly. Finally, the **mutation gate** enforces TDD file-pairing (every `lib/src/**` source has a `test/**_test.dart` mirror) and runs a bounded, deterministic mutation analysis that fails closed.

| Gate | Question it answers | Failure signal |
|------|---------------------|----------------|
| Boundary hygiene (`ZFA001`–`ZFA007`) | Does the tree respect the two architecture axes? | `ZFA0NN` violation + `--> fix:` |
| Proof chain | Do receipts match artifacts, and is the generator major aligned? | exit `1`–`4` per precedence |
| Self-host verify | Is Layer 3 byte-identical to a fresh emission? | exit `3` drift + file list |
| Skew contract | Are Layers 1 & 3 on the expected major and above their floors? | `--> fix:` align line |
| Mutation gate | Is every source paired with a test, and are mutants killed? | unpaired list / survived count |

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L1-L25), [proof_chain_runner.dart](lib/src/proof/proof_chain_runner.dart#L1-L17), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L12), [mutation_gate.dart](lib/src/mutation/mutation_gate.dart#L1-L15)

## Agent Integration and Runtime Introspection

Because the generator is meant to be driven by both humans and AI agents, it exposes two machine-readable surfaces that are guaranteed to agree. `zfa catalog --json` prints a fully ordered, byte-stable JSON inventory of everything a build can emit, and the `zuraffa_catalog` MCP tool — a stdio JSON-RPC 2.0 server — returns the *same* deterministic catalog, so a CLI operator and an MCP client never see different answers. The same server optionally advertises X-Ray tools that query a **running** app over its Dart VM service (`xray_query_store` for live store records, `xray_dispatch_intent` for dispatching a `@ZorphyIntent`), which is the tool-time introspection channel the three-layer split sanctions. External plugins are discovered through a `zfa.yaml` manifest and launched as their own processes speaking the plugin contract over stdio JSON-RPC — the host never imports the plugin's code.

Sources: [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L1-L10), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L1-L24), [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L1-L14)

## Project Structure at a Glance

The repository is a single Dart package whose `lib/src` tree mirrors the concepts above. Read the tree top-down: `cli/` and `commands/` are the user-facing surface, `core/` is the engine (plugins, transactions, builders, catalog, context), `plugins/` holds one folder per emitter, `dda/` and `graphql/` are the two specialized compilation tracks, and `proof/`, `self_host/`, `skew/`, `mutation/`, and `mcp/` are the verification and integration layers.

```
zuraffa_codegen/
├── bin/                    # zfa.dart (CLI entry), zfa_mcp.dart, zuraffa_codegen_mcp_server.dart
├── lib/
│   ├── zuraffa_codegen.dart    # public barrel — the package's API surface
│   └── src/
│       ├── cli/            # cli_runner, exit_protocol, init/entity/verify/catalog commands
│       ├── commands/       # proof, doctor, self-host
│       ├── core/           # plugin_system, transaction, builder, catalog, context, ast, dda
│       ├── plugins/        # one folder per emitter (entity, usecase, repository, state, …)
│       ├── dda/            # decorator-driven compilation: scanner, dispatcher, build_pipeline
│       ├── graphql/        # introspection → schema model → Dart contracts → SDL
│       ├── proof/          # boundary_hygiene_auditor, proof_chain_runner, receipt_verifier
│       ├── self_host/      # layer3_manifest_reader, self_host_verifier, package emitters
│       ├── skew/           # skew_contract (three-layer version floors)
│       ├── mutation/       # mutation_gate (TDD pairing + deterministic mutants)
│       └── mcp/            # zfa_mcp_server, xray bridges
├── test/                   # mirrors lib/src (enforced by the mutation gate's pairing rule)
├── tool/                   # mutation_gate.dart
└── pubspec.yaml            # zuraffa_core ^8.0.0-dev.2, code_builder, analyzer, zorphy
```

Sources: [zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L1-L89), [pubspec.yaml](pubspec.yaml#L1-L42), [test](test)

## How to Read This Wiki

The catalog is ordered so each page depends only on the ones before it. If you are new, follow the **Get Started** track in order: this overview, then install and run the CLI, then the three-layer constraints, then the command surface, then an end-to-end scaffold, then the exit-code protocol, then agent integration. Only after that does the **Deep Dive** track make sense, because it assumes you have already emitted a file and seen a verdict.

| If you want to… | Read next |
|-----------------|-----------|
| Install and emit your first files | [Quick Start: Installing, Running `zfa`, and Emitting Your First Files](2-quick-start-installing-running-zfa-and-emitting-your-first-files) |
| Understand the non-negotiable rules | [The Three-Layer Architecture and Its Non-Negotiable Constraints](3-the-three-layer-architecture-and-its-non-negotiable-constraints) |
| Learn every subcommand | [The `zfa` Command Surface: init, entity, verify, catalog, proof, doctor, self-host](4-the-zfa-command-surface-init-entity-verify-catalog-proof-doctor-self-host) |
| Scaffold and gate a real app | [Scaffolding and Gating a Starter App End to End](5-scaffolding-and-gating-a-starter-app-end-to-end) |
| Parse exit codes and `--> fix:` lines | [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line) |
| Wire an agent or MCP client | [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server) |
| Understand the plugin contract | [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) |