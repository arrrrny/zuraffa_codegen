The decorator-driven compiler is not a single pass over your sources. It is a fixed six-stage pipeline — **Scan → Discover → Dispatch → Assemble → Emit → Commit** — orchestrated by one class, `BuildPipeline`, whose two public methods draw a hard line between *planning* (pure, writes nothing) and *committing* (atomic, all-or-nothing). This page explains how those six stages fit together, what each one consumes and produces, and why the plan/run split is the architectural keystone that makes the whole generator deterministic, testable, and safe to run inside a larger plugin lifecycle. It is the orchestration view; the deep mechanics of AST scanning and dispatch models live in [Analyzer-Based AST Scanning and Decorator Dispatch Models](20-analyzer-based-ast-scanning-and-decorator-dispatch-models), and the transaction internals in [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback).

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14)

## The Shape of the Pipeline: A Pure Planner and an Atomic Committer

Read the header contract first, because it is the whole design in miniature: stages 1–3 *read* the tree and *route* decorators, stages 4–5 *assemble* one `code_builder` library per output file, and stage 6 *commits* the batch through a `GenerationTransaction`. The critical sentence is that `plan` is pure — it stages operations and writes nothing — so a plugin can contribute them to a wider run, while `run` commits them through the transaction. Everything else on this page is a consequence of that single decision.

```mermaid
flowchart TD
    A["GenerationContext<br/>(FileSystem, options, store)"] --> B["1 · SCAN<br/>AstScanner.scanDirectory"]
    B -->|"List&lt;DecoratorAST&gt;"| C["2 · DISCOVER<br/>PluginDiscovery.discover"]
    C -->|"List&lt;DdaPlugin&gt;"| D["3 · DISPATCH<br/>DecoratorDispatcher.dispatch"]
    B --> D
    D -->|"DispatchResult<br/>(results, undispatched)"| E["4 · ASSEMBLE<br/>group specs by outputFile"]
    E --> F["5 · EMIT<br/>CodeBuilderFactory.emit(Library)"]
    F -->|"Map&lt;file, source&gt;"| G["FileOperation.create per file"]
    G --> H["BuildPlan<br/>(scanned, dispatch, operations, outputs)"]

    H --> I{"plan or run?"}
    I -->|"plan()"| J["Return BuildPlan<br/>— nothing written"]
    I -->|"run()"| K["6 · COMMIT<br/>GenerationTransaction.commit"]
    K --> L["PipelineResult<br/>(plan, commit)"]
```

The diagram encodes the two exits from the staged plan. `plan` stops at the `BuildPlan` and returns it; `run` takes the same `BuildPlan`, feeds its operations into a transaction, and commits. Because the first five stages are identical in both paths, a dry-run plan and a real run can never disagree about *what* would be written — only about whether bytes reach the disk.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L70-L104)

## The Six Stages at a Glance

Each stage is a small, single-responsibility component with a typed input and output. The table below is the contract surface an advanced reader needs before diving into any one stage; the prose that follows examines the two stages that carry the most conceptual weight (Scan and Commit) and treats the middle four as a unit.

| # | Stage | Component | Consumes | Produces | Touches disk? |
|---|-------|-----------|----------|----------|---------------|
| 1 | Scan | `AstScanner` | `FileSystem`, `outputDir` | `List<DecoratorAST>` | Reads only |
| 2 | Discover | `PluginDiscovery` | — (constant) | `List<DdaPlugin>` (fixed order) | No |
| 3 | Dispatch | `DecoratorDispatcher` | nodes + plugins | `DispatchResult` (results, undispatched) | No |
| 4 | Assemble | `BuildPipeline._assemble` | `DispatchResult` | `Map<outputFile, List<Spec>>` | No |
| 5 | Emit | `CodeBuilderFactory.emit` | `Library` of specs | `Map<outputFile, String>` | No |
| 6 | Commit | `GenerationTransaction` | `List<FileOperation>` | `TransactionResult` | **Writes** |

Only stage 6 writes, and it writes through the injected `FileSystem` seam rather than `dart:io` directly — which is precisely why the entire pipeline can be exercised against an in-memory tree in a test and against the real filesystem in the CLI with no code change. The `GenerationContext` that threads through every stage is documented in [Generation Sessions: Injectable File Systems, Context Stores, and Progress](12-generation-sessions-injectable-file-systems-context-stores-and-progress).

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L106-L125), [generation_context.dart](lib/src/core/generation/generation_context.dart#L34-L86)

## Stage 1 — Scan: Analyzer-Based, Idempotent, Literal-Only

The scanner is the pipeline's only reader of source text, and it is deliberately conservative. It reads each compilation unit through `package:analyzer` via the kernel's `FileParser` — never reflection, never a regex over source — and returns one `DecoratorAST` per annotated class. Generated parts (`*.g.dart`, `*.zfa.dart`, `*.zorphy.dart`) and non-Dart files are skipped so a re-run is idempotent: the pipeline can never ingest its own output.

Two design choices inside Scan deserve emphasis because they propagate forward. First, the set of recognized decorators is a fixed, closed set — `Repository`, `Datasource`, `Service`, `Provider`, `ZfaRoute`, `Cacheable`, `CacheInvalidate`, `Auth`, `Retry`, `TrackEvent` — so an unrecognized annotation is simply not scanned into a node. Second, argument extraction is *literal-only*: a non-literal argument such as `@ZfaRoute(path: someConst)` yields `null`, and the consuming plugin falls back to its documented default rather than stringifying the expression source into malformed output. This is the upstream half of the "no malformed emission" guarantee; the downstream half is the dispatcher's `undispatched` report.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L1-L53), [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L79-L122)

## Stage 2 — Discover: A Deterministic, Ordered Plugin List

Discovery is intentionally trivial, and that triviality is the point. `PluginDiscovery.discover()` returns a fixed list — `DIDdaPlugin`, `RouteDdaPlugin`, `CacheDdaPlugin`, `MiddlewareDdaPlugin`, in that order every run — so the generated output is byte-identical for the same input. There is no filesystem scan, no reflection, no ordering heuristic; the determinism that later stages rely on is established here, before any decorator is dispatched.

This is a different mechanism from the capability-based ordering used by the descriptor-driven plugin registry. The DDA pipeline fixes its own order because its four plugins are a closed, built-in set; the broader registry negotiates order through declared capabilities. The capability model is covered in [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry), and the plugin contract that both share in [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out).

Sources: [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L1-L25)

## Stage 3 — Dispatch: Routing and the Visible Unknown

Dispatch is where the scanned nodes meet the discovered plugins. A `DdaPlugin` claims a set of decorator names and emits one `code_builder` `Spec` per node; the `DecoratorDispatcher` routes each decorator to the plugin that claims it and reports any it could not place, so an unknown annotation is a visible diagnostic rather than a silent drop. The `DispatchResult` therefore carries two lists: `results` (every successful emission, in node-then-decorator order) and `undispatched` (decorator names no plugin handled).

One subtlety is worth calling out because it is a correctness fix, not an accident: the dispatcher emits *one result per matched decorator*, so a node carrying two decorators the same plugin handles (for example `@Auth` + `@Retry`, both owned by the middleware plugin) records both instead of silently dropping all but the first. The four plugins and the files they own form a clean partition, which is what lets Assemble group by file without collision.

| Plugin (`id`) | Owns annotations | Output file |
|---------------|------------------|-------------|
| `DIDdaPlugin` (`dda.di`) | `Repository`, `Datasource`, `Service`, `Provider` | `zfa_di.g.dart` |
| `RouteDdaPlugin` (`dda.route`) | `ZfaRoute` | `zfa_routes.g.dart` |
| `CacheDdaPlugin` (`dda.cache`) | `Cacheable`, `CacheInvalidate` | `zfa_cache.g.dart` |
| `MiddlewareDdaPlugin` (`dda.middleware`) | `Auth`, `Retry`, `TrackEvent` | `zfa_middleware.g.dart` |

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L1-L95), [di_dda_plugin.dart](lib/src/dda/plugins/di/di_dda_plugin.dart#L14-L27)

## Stages 4 & 5 — Assemble and Emit: One Library per File, 100% `code_builder`

Assemble and Emit are a single conceptual move split across two lines of code. `_assemble` groups the dispatched specs by their `outputFile`, wraps each group in a `Library`, and calls `CodeBuilderFactory.emit` to turn that library into source text. The result is a `Map<String, String>` from generated file name (for example `zfa_di.g.dart`) to its emitted source. If a plugin produced no specs for its file, that file is simply absent from the map — which is why a source tree with no DDA annotations writes nothing at all.

Emission is 100% `package:code_builder` with no manual string assembly: `emit` is the single place a spec becomes source text, and it is deterministic — the same spec always produces byte-identical output, run through `DartFormatter` so the committed code is readable and diff-friendly. This is enforced, not merely intended: a conformance gate walks the AST of every `lib/**.dart` and `bin/**.dart` file and fails the moment a `StringBuffer` is instantiated in an emission path, with the gate runner itself as the one documented exemption. The factory and formatting seam are detailed in [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam).

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L106-L125), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L29)

## Stage 6 — Commit: The Atomic Boundary

Commit is the only stage that writes, and it is where the pipeline's safety guarantees are cashed out. `run` constructs a `GenerationTransaction` (or uses an injected factory), adds every staged `FileOperation`, and calls `commit`. The transaction validates the batch, formats every `.dart` payload *before* the first byte is written, and then writes all-or-nothing — rolling back the already-written files if any write fails. A format failure aborts before any write, so there is nothing to roll back; a write failure rolls back every applied operation in reverse and returns the failure in `errors`.

The `FileOperation` is the unit of that atomicity. It is *planned* — it records the content it wants to write plus enough evidence (`expectedHash`, `previousContent`, `existedAtPlan`) to detect a conflict — and only later *applied*. `apply` writes through the `FileSystem`; `rollback` restores the pre-plan state (deleting a freshly created file, or rewriting `previousContent`). Because the plan evidence is preserved across formatting, conflict detection and rollback still line up with what was read from disk. The full conflict-policy and rollback semantics are in [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback).

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L95-L104), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L87-L147), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L1-L9)

## `plan` versus `run`: The Purity Seam

The single most important thing to internalize about this pipeline is that `plan` and `run` share stages 1–5 verbatim and diverge only at stage 6. `plan` returns a `BuildPlan` and writes nothing; `run` calls `plan`, then commits. This is not a convenience — it is what lets the pipeline participate in a larger atomic run, and what makes it testable without a temp directory.

| Dimension | `BuildPipeline.plan` | `BuildPipeline.run` |
|-----------|----------------------|---------------------|
| Stages executed | 1–5 (Scan → Emit) | 1–6 (Scan → Commit) |
| Writes to disk | Never | Yes, via `GenerationTransaction` |
| Returns | `BuildPlan` | `PipelineResult` (plan + commit) |
| Used by | `ZorphyDecoratorPlugin.plan` | End-to-end acceptance tests |
| Failure mode | Cannot fail on I/O (no writes) | `commit.success == false` with `conflicts`/`errors` |

The acceptance tests make both halves concrete: one group asserts `plan` stages the four output operations and leaves the tree untouched, and another asserts `run` commits every generated file and that a second run is byte-identical. A separate end-to-end test seeds nine annotated classes and confirms all four `*.g.dart` files appear with the expected bindings, and that no stage ever emits a `StringBuffer`.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L27-L54), [compiler/build_pipeline_test.dart](test/dda/compiler/build_pipeline_test.dart#L14-L105), [build_pipeline_test.dart](test/dda/build_pipeline_test.dart#L71-L129)

## The Data Model That Carries the Plan

Two value types move between the pipeline and its callers, and both are immutable records of *what happened* rather than *what to do next*. `BuildPlan` bundles the scanned nodes, the dispatch outcome, the staged operations, and the emitted source map; `PipelineResult` bundles the plan with the transaction's `TransactionResult` and exposes `success` as a convenience over `commit.success`. Because these are plain data, a caller can inspect, log, or re-drive them without re-running the pipeline.

```mermaid
classDiagram
    class BuildPipeline {
        +plan(context) BuildPlan
        +run(context) PipelineResult
        -_assemble(dispatch, plugins) Map
    }
    class BuildPlan {
        +List~DecoratorAST~ scanned
        +DispatchResult dispatch
        +List~FileOperation~ operations
        +Map~String,String~ outputs
    }
    class PipelineResult {
        +BuildPlan plan
        +TransactionResult commit
        +bool success
    }
    class DispatchResult {
        +List~DdaEmitResult~ results
        +List~String~ undispatched
    }
    BuildPipeline ..> BuildPlan : plan()
    BuildPipeline ..> PipelineResult : run()
    PipelineResult *-- BuildPlan
    BuildPlan *-- DispatchResult
```

The `TransactionResult` half of `PipelineResult` is itself a report: `success` false always carries at least one entry in `conflicts` or `errors`, so a caller can print why without re-deriving it. That property is what makes the `PipelineResult.success` shortcut trustworthy — a green result means the batch was (or, in a dry run, would be) applied cleanly.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L29-L54), [transaction_result.dart](lib/src/core/transaction/transaction_result.dart#L6-L34)

## The Plugin Seam: `ZorphyDecoratorPlugin`

The pipeline does not run in isolation; it is wrapped as a `ZuraffaCodegenPlugin` so it can sit inside the kernel's `validate → plan → generate → verify` lifecycle. `ZorphyDecoratorPlugin.plan` calls `BuildPipeline.plan` and contributes the resulting operations to the run's wider atomic transaction — it never writes — while surfacing diagnostics that include the scanned-declaration count, the emitted-file count, and one line per `undispatched` annotation. Its `verify` re-plans and asserts every generated path exists on the committed tree, returning a failure (a red run) when any file is missing.

This seam is the concrete answer to "how does a pure planner join an atomic multi-plugin run": the plugin contributes `FileOperation`s to a `GenerationPlan`, and the surrounding transaction owns the single commit. The `GenerationPlan`/`ValidationResult` contract is defined in [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out).

Sources: [zorphy_decorator_plugin.dart](lib/src/dda/compiler/zorphy_decorator_plugin.dart#L1-L57), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L65)

## Determinism and Idempotency as Emergent Properties

None of the six stages individually *declares* determinism; it emerges from four deliberate constraints working together. Discovery returns a fixed plugin order; the scanner skips generated files so a re-run never ingests its own output; emission goes through a single deterministic `emit` that formats via `DartFormatter`; and the transaction formats every payload before writing so a parse error aborts the batch cleanly. The test suite pins each of these: a second run is byte-identical, a source with no DDA annotations writes nothing, and the dispatcher test confirms every annotation reaches a plugin with an empty `undispatched` list.

The practical consequence for an advanced user is that the pipeline is safe to run repeatedly in CI and in an agent loop: the same annotated input always yields the same four files with the same bytes, and a partially generated tree cannot be silently corrupted because the commit is all-or-nothing.

Sources: [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L14-L24), [compiler/build_pipeline_test.dart](test/dda/compiler/build_pipeline_test.dart#L76-L104), [decorator_dispatcher_test.dart](test/dda/decorator_dispatcher_test.dart#L60-L73)

## Where to Go Next

The orchestration view here is the spine; each stage has a dedicated deep dive. For the internals of how the scanner turns a compilation unit into `DecoratorAST` nodes and how the dispatcher's models are shaped, continue to [Analyzer-Based AST Scanning and Decorator Dispatch Models](20-analyzer-based-ast-scanning-and-decorator-dispatch-models). For the transaction's conflict policies, formatting seam, and rollback mechanics that stage 6 delegates to, read [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback). For why emission is byte-deterministic, see [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam), and for the injectable context that every stage threads through, see [Generation Sessions: Injectable File Systems, Context Stores, and Progress](12-generation-sessions-injectable-file-systems-context-stores-and-progress). To understand the plugin contract the `ZorphyDecoratorPlugin` seam implements, return to [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out).