The Decorator-Driven Architecture (DDA) compiler turns annotated Dart source into committed `*.g.dart` files through a single, deterministic `BuildPipeline`. This page walks the pipeline end to end — the six stages, the `plan`/`run` split that keeps generation pure until the final commit, and the plugin seam that lets the pipeline run inside the kernel's plugin lifecycle. It is the orchestration view; the scanner internals, the dispatcher contract, and the transaction kernel each have their own pages linked below.

## The Six Stages at a Glance
The pipeline is deliberately small: it owns *when* bytes reach the disk and *in what order* the DDA concerns are resolved, but it delegates every hard problem to a dedicated collaborator. The header comment enumerates the stages directly — scan, discover, dispatch, assemble (stages four and five collapse into one library-per-file step), and commit — and the code mirrors that enumeration one method at a time. The crucial architectural property is that `plan` is **pure**: it stages operations and writes nothing, so a plugin can contribute them to a wider run, while `run` is the only method that commits them through the transaction.

```mermaid
flowchart TD
    A["Stage 1-2: AstScanner.scanDirectory<br/>read sources, emit DecoratorAST nodes"] --> B["Stage 2: PluginDiscovery.discover<br/>fixed, ordered list of DdaPlugins"]
    B --> C["Stage 3: DecoratorDispatcher.dispatch<br/>route each node to claiming plugins"]
    C --> D["Stages 4-5: BuildPipeline._assemble<br/>group Specs into one Library per output file"]
    D --> E["Stage 6: GenerationTransaction.commit<br/>validate, format, write atomically"]
    E --> F["PipelineResult: plan + commit"]
    A -. "plan() stages, writes nothing" .-> D
```

| Stage | Component | Responsibility | Writes to disk? |
|-------|-----------|----------------|-----------------|
| 1 | `AstScanner` | Scan non-generated `.dart` for decorators → `DecoratorAST` | No |
| 2 | `PluginDiscovery` | Resolve the four built-in DDA plugins in fixed order | No |
| 3 | `DecoratorDispatcher` | Route each node's decorators to claiming plugins | No |
| 4–5 | `BuildPipeline._assemble` | Group emitted `Spec`s into one `Library` per file | No |
| 6 | `GenerationTransaction` | Validate, format, and commit the batch atomically | Yes |

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14)

## Stages 1–2: Scan and Discover
The first two stages are pure reads. `AstScanner.scanDirectory` lists the session's output directory recursively, sorts the paths for determinism, and skips any file that is generated (`.g.dart`, `.zfa.dart`, `.zorphy.dart`) or not Dart — which is precisely what makes a re-run idempotent. The scanner reads each compilation unit through the kernel's `FileParser` (never reflection, never a regex) and produces one immutable `DecoratorAST` per annotated class, looking only for the ten decorators in `defaultDdaAnnotations` (`@Repository`, `@Datasource`, `@Service`, `@Provider`, `@ZfaRoute`, `@Cacheable`, `@CacheInvalidate`, `@Auth`, `@Retry`, `@TrackEvent`). Stage 2, `PluginDiscovery.discover`, then returns the four built-in plugins in a fixed, deterministic order — DI, Route, Cache, Middleware — so identical input always yields byte-identical output.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L1-L34), [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L62-L82), [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L1-L24)

## Stage 3: Dispatch
Stage 3 routes the scanned nodes to plugins through `DecoratorDispatcher.dispatch`. Each `DdaPlugin` declares the set of `annotations` it claims and emits one `code_builder` `Spec` per node; the dispatcher walks every node, matches each decorator against every plugin, and records a `DdaEmitResult` for each match. A subtlety worth noting: when a single node carries two decorators the *same* plugin handles (e.g. `@Auth` + `@Retry`, both owned by the middleware plugin), the dispatcher emits one result per matched decorator rather than dropping all but the first. Any decorator no plugin claims is collected into `DispatchResult.undispatched`, turning an unknown annotation into a visible diagnostic instead of a silent drop.

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L1-L28), [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L62-L95)

## Stages 4–5: Assembly Into One Library Per File
Stages four and five are the same operation viewed at two granularities: individual plugin specs are assembled into a single `code_builder` `Library` per output file. `_assemble` first groups every dispatched `Spec` by its `outputFile`, then — iterating plugins in discovery order — emits each non-empty group as one `Library` whose body is the concatenated specs, run through `CodeBuilderFactory.emit`. Because emission is 100% `package:code_builder` and `emit` is the single deterministic choke point (spec → source, then `DartFormatter`), no stage ever assembles source with a `StringBuffer`; the acceptance test asserts exactly this. The result is a `Map<String, String>` from generated filename to emitted source, which becomes the `outputs` field of the `BuildPlan`.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L107-L125), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [build_pipeline_test.dart](test/dda/build_pipeline_test.dart#L117-L129)

The four plugins map cleanly onto four output files, each owning a disjoint slice of the decorator vocabulary:

| Plugin (`id`) | Output file | Decorators claimed |
|---------------|-------------|--------------------|
| `dda.di` | `zfa_di.g.dart` | `@Repository`, `@Datasource`, `@Service`, `@Provider` |
| `dda.route` | `zfa_routes.g.dart` | `@ZfaRoute` |
| `dda.cache` | `zfa_cache.g.dart` | `@Cacheable`, `@CacheInvalidate` |
| `dda.middleware` | `zfa_middleware.g.dart` | `@Auth`, `@Retry`, `@TrackEvent` |

Sources: [di_dda_plugin.dart](lib/src/dda/plugins/di/di_dda_plugin.dart#L14-L27), [middleware_dda_plugin.dart](lib/src/dda/plugins/middleware/middleware_dda_plugin.dart#L15-L30), [route_dda_plugin.dart](lib/src/dda/plugins/route/route_dda_plugin.dart#L15-L21), [cache_dda_plugin.dart](lib/src/dda/plugins/cache/cache_dda_plugin.dart#L16-L22)

## Stage 6: The Atomic Commit
Stage 6 is the only stage that touches the disk. `plan` converts each `outputs` entry into a `FileOperation.create` (path = `outputDir`/filename, honoring `context.force`), and `run` adds them all to a `GenerationTransaction` before a single `commit`. The transaction validates every path against the live tree, formats every `.dart` payload up front so a parse error aborts before the first byte is written, then writes the batch — rolling back already-written files if any write fails. The commit's `TransactionResult` is wrapped with the staged `BuildPlan` into a `PipelineResult`, whose `success` getter simply surfaces `commit.success`.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L71-L104), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L35-L44), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L94-L147)

## `plan` Versus `run`: Purity as an Architectural Seam
The split between `plan` and `run` is not incidental — it is what lets the DDA pipeline compose with the rest of the generator. `ZorphyDecoratorPlugin` wraps a `BuildPipeline` as a `ZuraffaCodegenPlugin`: its `plan` calls `pipeline.plan` and contributes the staged operations to the run's wider atomic transaction (never writing on its own), while its `verify` re-plans and confirms the committed files exist. This means the six-stage pipeline can either run standalone via `run`, or contribute its operations to a larger multi-plugin build without any change to the pipeline itself.

```mermaid
flowchart LR
    subgraph Pipeline["BuildPipeline"]
        P["plan() — pure, stages FileOperations"]
        R["run() — plan() then commit()"]
    end
    Z["ZorphyDecoratorPlugin.plan()"] --> P
    P --> O["GenerationPlan.operations<br/>contributed to wider transaction"]
    R --> T["GenerationTransaction.commit()"]
```

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L27-L54), [zorphy_decorator_plugin.dart](lib/src/dda/compiler/zorphy_decorator_plugin.dart#L15-L57)

## Determinism Guarantees
Every design choice in the pipeline converges on reproducibility. Discovery returns a fixed plugin order; the scanner sorts directory paths and skips generated files so re-runs are idempotent; emission funnels through the single deterministic `CodeBuilderFactory.emit`; and assembly iterates plugins in discovery order. The end-to-end acceptance test confirms the observable contract — one `run` over annotated sources produces all four `*.g.dart` files, each carrying the expected bindings, with no `StringBuffer` anywhere in the output.

Sources: [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L1-L6), [build_pipeline_test.dart](test/dda/build_pipeline_test.dart#L71-L115)

## Where to Go Next
To understand how source text becomes the immutable `DecoratorAST` nodes the pipeline consumes — literal-argument extraction, field reading, generated-file skipping — continue to [The Decorator AST and Source Scanner](15-the-decorator-ast-and-source-scanner). For the full `DdaPlugin` contract, per-plugin emission logic, and how the dispatcher reports undispatched annotations, see [DDA Plugins and the Decorator Dispatcher](16-dda-plugins-and-the-decorator-dispatcher). The atomic commit in stage 6 is one instance of a general mechanism covered in [Atomic Multi-File Generation Transactions](8-atomic-multi-file-generation-transactions), and the deterministic emission in stages 4–5 is detailed in [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting).