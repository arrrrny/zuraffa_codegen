The Decorator-Driven Architecture (DDA) compiler turns annotated Dart declarations into generated `*.g.dart` files through a fixed, deterministic sequence of stages. This page isolates **Stage 2 (discovery)** and **Stage 3 (dispatch)** — the seam where scanned decorator nodes are routed to the plugins that claim them. It documents the `DdaPlugin` contract, the routing algorithm inside `DecoratorDispatcher`, the four built-in plugins and their emission responsibilities, and the `ZorphyDecoratorPlugin` bridge that lets the whole pipeline run inside the kernel's plugin lifecycle. It assumes you already understand the typed AST the scanner produces; if not, read [The Decorator AST and Source Scanner](15-the-decorator-ast-and-source-scanner) first.

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L1-L7), [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L1-L6)

## The DdaPlugin Contract: Claim a Slice, Emit a Spec

A DDA plugin is deliberately small. The abstract class `DdaPlugin` defines exactly four members: a stable `id`, the `outputFile` its specs are written into, the `Set<String>` of `annotations` it handles, and an `emit(DecoratorAST node)` method that returns a single `code_builder` `Spec`. The `handles` predicate is a derived convenience — it is simply `annotations.contains(annotation)` — so a plugin's entire identity is "which decorator names do I own, and what file do I write to." This is the DDA analogue of the kernel's capability-based plugin contract, but scoped to one decorator slice rather than a whole generation capability.

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L12-L28)

The following diagram shows the collaboration surface. `DecoratorDispatcher` holds an ordered `List<DdaPlugin>`, walks each `DecoratorAST` node's decorators, and produces `DdaEmitResult` records (one per matched decorator) plus a list of `undispatched` names. Each concrete plugin binds a fixed `id`/`outputFile`/`annotations` triple and turns a node into a class spec via the shared `CodeBuilderFactory`.

```mermaid
classDiagram
    class DdaPlugin {
        <<abstract>>
        +String id
        +String outputFile
        +Set~String~ annotations
        +bool handles(String)
        +Spec emit(DecoratorAST)
    }
    class DecoratorDispatcher {
        +List~DdaPlugin~ plugins
        +DispatchResult dispatch(List~DecoratorAST~)
    }
    class DdaEmitResult {
        +String pluginId
        +String outputFile
        +String annotation
        +Spec spec
    }
    class DispatchResult {
        +List~DdaEmitResult~ results
        +List~String~ undispatched
    }
    class DecoratorAST {
        +String name
        +List~DecoratorAnnotation~ decorators
    }
    class DIDdaPlugin
    class RouteDdaPlugin
    class CacheDdaPlugin
    class MiddlewareDdaPlugin

    DdaPlugin <|-- DIDdaPlugin
    DdaPlugin <|-- RouteDdaPlugin
    DdaPlugin <|-- CacheDdaPlugin
    DdaPlugin <|-- MiddlewareDdaPlugin
    DecoratorDispatcher --> DdaPlugin : routes to
    DecoratorDispatcher --> DispatchResult : returns
    DispatchResult --> DdaEmitResult : contains
    DecoratorDispatcher --> DecoratorAST : consumes
    DdaPlugin ..> DecoratorAST : emit(node)
```

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L30-L60), [decorator_ast.dart](lib/src/dda/models/decorator_ast.dart#L42-L76)

## The Dispatch Algorithm: Node-Then-Plugin, Decorator-in-Source-Order

`DecoratorDispatcher.dispatch` is a nested loop whose ordering is the contract. For each `DecoratorAST` node, it iterates the plugins in list order; for each plugin it collects the node's decorators that the plugin `handles`; if that matched set is non-empty it records the matched names as handled and emits **one `DdaEmitResult` per matched decorator**. After all plugins have visited the node, any decorator name not in the handled set is appended to `undispatched`. The result is that emission order is deterministic — node order, then plugin order, then the source order of decorators within the node — and an unknown annotation surfaces as a visible diagnostic rather than a silent drop.

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L62-L95)

The per-decorator emission loop is a subtle but load-bearing design decision. A naïve implementation would emit once per plugin per node and drop all but the first matched decorator; the code explicitly guards against this so a node carrying two decorators the **same** plugin handles (for example `@Auth` + `@Retry`, both owned by `MiddlewareDdaPlugin`) records both. The test suite pins this behavior directly, asserting two results with annotations `['Auth', 'Retry']` and an empty `undispatched` list.

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L72-L87), [decorator_dispatcher_test.dart](test/dda/compiler/decorator_dispatcher_test.dart#L72-L87)

| Scenario | Node decorators | Plugins consulted | Emitted results | `undispatched` |
| --- | --- | --- | --- | --- |
| Single match | `@Repository` | DI, Route | 1 (`dda.di`) | empty |
| Unknown annotation | `@Unknown` | DI, Route | 0 | `['Unknown']` |
| Cross-plugin | `@Repository`, `@ZfaRoute` | DI, Route | 2 | empty |
| Same-plugin pair | `@Auth`, `@Retry` | Middleware | 2 | empty |

Sources: [decorator_dispatcher_test.dart](test/dda/compiler/decorator_dispatcher_test.dart#L12-L87)

## The Four Built-in Plugins and Their Emission Responsibilities

Discovery returns a fixed quartet, and each plugin owns a disjoint slice of the ten default DDA annotations. The table below is the authoritative map from annotation to plugin to output file to emitted shape; every plugin builds its spec exclusively through `CodeBuilderFactory`, so no plugin ever assembles source text by hand.

| Plugin `id` | Output file | Annotations owned | Emitted shape |
| --- | --- | --- | --- |
| `dda.di` | `zfa_di.g.dart` | `Repository`, `Datasource`, `Service`, `Provider` | `<Name>DiBinding` class with static `register` returning `<Name>()` |
| `dda.route` | `zfa_routes.g.dart` | `ZfaRoute` | `<Name>Route` class with `static const String path` |
| `dda.cache` | `zfa_cache.g.dart` | `Cacheable`, `CacheInvalidate` | `<Name>Cache` class with `static const int ttl` |
| `dda.middleware` | `zfa_middleware.g.dart` | `Auth`, `Retry`, `TrackEvent` | `<Name>Middleware` class with static `pipeline` returning a stage |

Sources: [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L19-L24), [di_dda_plugin.dart](lib/src/dda/plugins/di/di_dda_plugin.dart#L14-L41), [route_dda_plugin.dart](lib/src/dda/plugins/route/route_dda_plugin.dart#L13-L38), [cache_dda_plugin.dart](lib/src/dda/plugins/cache/cache_dda_plugin.dart#L14-L39), [middleware_dda_plugin.dart](lib/src/dda/plugins/middleware/middleware_dda_plugin.dart#L15-L54)

The **DI plugin** is the simplest: it ignores decorator arguments entirely and emits a binding class whose `register` method returns a fresh instance of the node. The **Route plugin** reads the `path` named argument, falling back to `'/'` when the argument is absent or non-literal, and emits it as a `static const String`. The **Cache plugin** mirrors this pattern for an integer `ttl`, defaulting to `0`. The **Middleware plugin** is the only one that maps annotation identity to a distinct runtime stage — `Auth` → `PolicyGateMiddleware`, `Retry` → `TimeoutAndRetryMiddleware`, `TrackEvent` → `TelemetryCostMiddleware` — selected by the first handled decorator it finds on the node.

Sources: [di_dda_plugin.dart](lib/src/dda/plugins/di/di_dda_plugin.dart#L29-L40), [route_dda_plugin.dart](lib/src/dda/plugins/route/route_dda_plugin.dart#L24-L37), [cache_dda_plugin.dart](lib/src/dda/plugins/cache/cache_dda_plugin.dart#L24-L38), [middleware_dda_plugin.dart](lib/src/dda/plugins/middleware/middleware_dda_plugin.dart#L25-L53)

The non-literal fallback deserves emphasis because it is a correctness guard, not a convenience. The scanner deliberately yields `null` for a non-literal argument (e.g. `@ZfaRoute(path: someConst)`) so the consuming plugin falls back to its documented default instead of stringifying an expression's source into malformed output. The route and cache tests both pin this: a `null` path emits `'/'`, and a non-literal `ttl` emits `0`.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L111-L122), [route_dda_plugin_test.dart](test/dda/plugins/route/route_dda_plugin_test.dart#L46-L57), [cache_dda_plugin_test.dart](test/dda/plugins/cache/cache_dda_plugin_test.dart#L51-L66)

## Discovery: A Pure, Ordered Quartet

`PluginDiscovery.discover` is a `const` constructor returning a hard-coded list in a fixed order: DI, Route, Cache, Middleware. There is no filesystem scanning, no reflection, and no registry mutation — the same four plugin instances in the same order every run. This determinism is a precondition for byte-identical output: because dispatch iterates plugins in list order and the pipeline assembles files in plugin order, any reordering of discovery would reorder the emitted members. The discovery test enforces both the membership and the order-stability of this list.

Sources: [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L14-L25), [plugin_discovery_test.dart](test/dda/compiler/plugin_discovery_test.dart#L30-L35)

Discovery also guarantees coverage: the union of all four plugins' `annotations` sets equals the scanner's `defaultDdaAnnotations` set of ten names. This is asserted directly, so adding a scanner annotation without a corresponding plugin (or vice versa) fails a test rather than silently producing an `undispatched` diagnostic at runtime.

Sources: [plugin_discovery_test.dart](test/dda/compiler/plugin_discovery_test.dart#L37-L58), [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L22-L34)

## From Dispatch to Files: Assembly and the Zorphy Bridge

Dispatch produces a flat `List<DdaEmitResult>`; turning that into files is the pipeline's job, but the boundary matters here because it explains why `outputFile` is part of the plugin contract. The pipeline groups results by `outputFile`, wraps each group in a single `code_builder` `Library`, and emits one formatted source string per file — so a plugin's `outputFile` getter is the routing key that decides which generated file its specs land in. The end-to-end acceptance test confirms all four files are written and each carries the bindings for its annotations.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L106-L125), [build_pipeline_test.dart](test/dda/build_pipeline_test.dart#L71-L115)

The `ZorphyDecoratorPlugin` is the seam that runs this pipeline inside the kernel's `ZuraffaCodegenPlugin` lifecycle. It wraps a `BuildPipeline`, exposes the stable id `dda.zorphy.decorator`, and declares that it provides the `Capability.di` capability. Its `plan` delegates to `pipeline.plan` and translates the dispatch outcome into diagnostics — one summary line plus one `undispatched DDA annotation` line per unplaced name — while never writing to disk. Its `verify` re-plans and asserts every intended output path exists on the committed tree, returning a failure `ValidationResult` listing any missing files.

Sources: [zorphy_decorator_plugin.dart](lib/src/dda/compiler/zorphy_decorator_plugin.dart#L16-L57), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65), [capability.dart](lib/src/core/plugin_system/capability.dart#L19-L20)

```mermaid
sequenceDiagram
    participant Kernel
    participant Zorphy as ZorphyDecoratorPlugin
    participant Pipe as BuildPipeline
    participant Disc as PluginDiscovery
    participant Disp as DecoratorDispatcher
    participant Plugin as DdaPlugin

    Kernel->>Zorphy: plan(context)
    Zorphy->>Pipe: plan(context)
    Pipe->>Pipe: AstScanner.scanDirectory()
    Pipe->>Disc: discover()
    Disc-->>Pipe: [DI, Route, Cache, Middleware]
    Pipe->>Disp: dispatch(scanned)
    loop each node, each plugin
        Disp->>Plugin: handles(name)?
        Plugin-->>Disp: match / no match
        Disp->>Plugin: emit(node)
        Plugin-->>Disp: Spec
    end
    Disp-->>Pipe: DispatchResult(results, undispatched)
    Pipe-->>Zorphy: BuildPlan(operations, outputs)
    Zorphy-->>Kernel: GenerationPlan(operations, diagnostics)
    Kernel->>Kernel: GenerationTransaction.commit()
    Kernel->>Zorphy: verify(context)
    Zorphy->>Pipe: plan(context)
    Zorphy-->>Kernel: ValidationResult
```

Sources: [zorphy_decorator_plugin.dart](lib/src/dda/compiler/zorphy_decorator_plugin.dart#L31-L56), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L70-L104)

## Design Invariants to Preserve When Extending

Two invariants govern any change to this subsystem. First, **plugins never write** — they return specs and the transaction owns the write, which is what makes a plugin testable against an in-memory filesystem and keeps the run atomic. Second, **emission must be deterministic** — the same node must always produce byte-identical source, a property the DI plugin test asserts by emitting twice and comparing. When you add a fifth plugin, extend `PluginDiscovery.discover` in a fixed position, add its annotations to the scanner's default set, and add a coverage assertion; the dispatcher itself needs no change because routing is entirely data-driven off the `annotations` set.

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L12-L28), [di_dda_plugin_test.dart](test/dda/plugins/di/di_dda_plugin_test.dart#L30-L42), [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L18-L24)

## Where to Go Next

To understand the stages that feed and follow dispatch, read [The Six-Stage DDA Build Pipeline](14-the-six-stage-dda-build-pipeline) for the full `plan`/`run` flow and [The Decorator AST and Source Scanner](15-the-decorator-ast-and-source-scanner) for how nodes are produced. For the shared emission layer every plugin builds on, see [Builder Factories and the Shared Pattern Library](12-builder-factories-and-the-shared-pattern-library), and for the kernel contract the Zorphy bridge plugs into, see [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out). The atomicity guarantee that the transaction provides is covered in [Atomic Multi-File Generation Transactions](8-atomic-multi-file-generation-transactions), and the determinism discipline these tests enforce is expanded in [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline).