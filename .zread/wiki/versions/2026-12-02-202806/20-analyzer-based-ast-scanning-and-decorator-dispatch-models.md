This page dissects the two load-bearing models of the Decorator-Driven Architecture (DDA) compiler: an **analyzer-backed AST scanner** that turns Dart source into an immutable typed model, and a **decorator dispatch model** that routes each scanned annotation to the plugin that claims it. The scope is deliberately narrow — the mechanics of *scanning* and *dispatching* — while the surrounding six-stage orchestration, the plugin contract, and the atomic commit are covered on their own pages and cross-referenced here. The central thesis is that everything downstream of the scan consumes a single frozen data structure and never re-parses source, never reflects, and never string-scrapes; that discipline is what makes the generated output deterministic and byte-identical across runs.

## First Principles: Why an Analyzer, Never a Regex

The DDA compiler's foundational decision is that source text is parsed exactly once, by `package:analyzer`, and thereafter treated as a typed tree. The single entry point for that parse is `FileParser.parseString`, which every AST utility in the kernel calls instead of `parseString` directly, so the feature set (the latest language version) and parse options stay consistent across the whole package. Parsing is lossless with respect to the original text: every node carries the offsets it was parsed from, which is what lets the offset-based helpers recover exact source slices for non-destructive editing. This is a hard architectural constraint, not a convenience — the scanner's own documentation states it reads a compilation unit through the analyzer "never reflection, never a regex over source," and skips generated parts so a re-run is idempotent.

Sources: [file_parser.dart](lib/src/core/ast/file_parser.dart#L1-L27), [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L1-L8)

The "analyzer, not regex" stance is enforced by a conformance gate rather than left to convention. A dedicated test walks the AST of every `lib/**.dart` and `bin/**.dart` file and fails the moment a `StringBuffer` is instantiated in an emission path, matching on *behaviour* (an `InstanceCreationExpression` or bare `MethodInvocation` of `StringBuffer`) rather than a class-name suffix, so a `FooGenerator` is not the only shape caught. Because the walk reads the AST, prose that merely documents the rule in comments is never mistaken for a usage. The one documented exemption is the hand-written `tdd_verify.dart` gate runner, which emits no Zuraffa code and is out of scope by construction. This gate is the enforcement arm of the same principle the scanner follows: structure is read from the tree, output is built from specs.

Sources: [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L80)

## The Typed Scan Model: `DecoratorAST` as the Frozen Contract

The pivotal design artifact is `DecoratorAST` — one immutable node per annotated declaration — and its supporting value types. The model's documentation is explicit about its role: the compiler "never reflects and never re-parses source text downstream," so the scanner turns a compilation unit into these nodes and every later stage (dispatch, emission, commit) consumes only this model. `DecoratorAST` carries the declaration's `name`, its `decorators` in source order, its `fields` in source order, and a `kind` drawn from the `DecoratorKind` enum (`classDeclaration`, `function`, `method`). Each `DecoratorAnnotation` holds the decorator's simple name (without the leading `@`) and an `arguments` map keyed by source name, with the single positional argument stored under the reserved key `'positional'` and exposed through a `positional` getter. Each `DecoratorField` records a field's `name` and its declared `type` as source text (for example `String` or `List<int>`).

Sources: [decorator_ast.dart](lib/src/dda/models/decorator_ast.dart#L1-L40)

The model also carries its own query surface, which keeps consumers from re-deriving structure by hand. `annotationNames` projects the decorator names in order, `hasAnnotation(name)` tests membership, and `annotation(name)` returns the first matching `DecoratorAnnotation` or `null`. These accessors matter because the dispatch and emission stages are written entirely against them: a plugin asks the node for its `@ZfaRoute` argument through `node.annotation('ZfaRoute')?.arguments['path']` rather than re-reading the file. The following diagram places this frozen model at the center of the data flow, showing that the scanner is the *only* stage that touches the analyzer tree.

```mermaid
flowchart LR
    A["Dart source<br/>(*.dart files)"] --> B["FileParser.parseString"]
    B --> C["analyzer<br/>CompilationUnit"]
    C --> D["AstScanner<br/>(Stages 1-2)"]
    D --> E["DecoratorAST<br/>immutable typed model"]
    E --> F["DecoratorDispatcher<br/>(Stage 3)"]
    F --> G["DdaPlugin.emit<br/>code_builder Spec"]
    G --> H["_assemble<br/>(Stages 4-5)"]
    H --> I["CodeBuilderFactory.emit<br/>formatted source"]
    I --> J["GenerationTransaction<br/>(Stage 6 commit)"]
```

Sources: [decorator_ast.dart](lib/src/dda/models/decorator_ast.dart#L42-L76), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14)

## Stage 1–2: The `AstScanner` and Its Extraction Rules

`AstScanner` is a `const` class whose only state is the set of annotation names it looks for, defaulting to `defaultDdaAnnotations`. That default set enumerates every decorator the DDA compiler understands — `Repository`, `Datasource`, `Service`, `Provider`, `ZfaRoute`, `Cacheable`, `CacheInvalidate`, `Auth`, `Retry`, and `TrackEvent` — and a test pins the set so a new decorator cannot be added without the test noticing. The `scan` method parses the source through `FileParser`, iterates top-level declarations, keeps only `ClassDeclaration`s that carry at least one recognized decorator, and emits one `DecoratorAST` per surviving class. The `scanFile` and `scanDirectory` variants read through the injected `FileSystem`; `scanDirectory` sorts the recursive path listing before scanning so member order is deterministic regardless of filesystem enumeration order.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L16-L74), [ast_scanner_test.dart](test/dda/compiler/ast_scanner_test.dart#L78-L94)

Argument extraction is where the scanner's precision shows. `_argumentsOf` walks the annotation's argument list, resolves each argument expression to a *literal* value, and files named arguments under their label and a lone positional argument under `'positional'`. The literal resolver recognizes only `BooleanLiteral`, `StringLiteral`, `StringLiteral` with a value, `IntegerLiteral`, and `DoubleLiteral`; anything else — a reference to a constant such as `@ZfaRoute(path: someConst)` — yields `null`. That `null` is intentional and documented: it lets the consuming plugin fall back to its documented default instead of stringifying the expression source into malformed output. Field extraction (`_fieldsOf`) reads each `FieldDeclaration`, takes the declared type as source text (defaulting to `'dynamic'` when absent), and records one `DecoratorField` per variable.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L84-L134)

Idempotency is a first-class property of the scan. `_isScannable` accepts only `.dart` files, and `_isGenerated` rejects any path ending in `.g.dart`, `.zfa.dart`, or `.zorphy.dart`, so a second run over a tree that already contains generated output produces the same node set rather than re-ingesting its own products. The `scanDirectory` test confirms this by seeding a `.g.dart` file and a non-Dart file alongside a real source and asserting only the real source's class is returned.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L76-L82), [ast_scanner_test.dart](test/dda/compiler/ast_scanner_test.dart#L111-L128)

## Stage 3: The Decorator Dispatch Model

Dispatch is modeled as a small, closed algebra of three types plus a routing class. `DdaPlugin` is the emitter contract: it declares a stable `id`, the single `outputFile` its specs are written into, the set of `annotations` it handles, a `handles(annotation)` predicate, and an `emit(node)` that returns one `code_builder` `Spec`. `DdaEmitResult` is one plugin's emission for one decorator on one node (carrying `pluginId`, `outputFile`, `annotation`, and `spec`), and `DispatchResult` is the outcome of a pass: every successful emission in node-then-decorator order, plus the list of `undispatched` decorator names no plugin claimed. `DecoratorDispatcher` holds the plugin list and routes each node's decorators to the plugins that handle them.

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L12-L60)

The routing loop has one subtle but load-bearing rule: it emits **one result per matched decorator**, not one per plugin. The code comment is explicit that a node carrying two decorators the *same* plugin handles (for example `@Auth` + `@Retry`, both owned by the middleware plugin) must record both instead of silently dropping all but the first. After all plugins have run against a node, any decorator name not in the `handled` set is appended to `undispatched`, so an unknown annotation becomes a visible diagnostic rather than a silent drop. The class interaction below shows how the scanner, the model, the plugins, and the dispatcher fit together, with the four built-in plugins as concrete `DdaPlugin` implementations.

```mermaid
classDiagram
    class AstScanner {
        +Set~String~ annotations
        +scan(source) List~DecoratorAST~
        +scanDirectory(fs, dir) Future
    }
    class DecoratorAST {
        +String name
        +List~DecoratorAnnotation~ decorators
        +List~DecoratorField~ fields
        +hasAnnotation(name) bool
        +annotation(name) DecoratorAnnotation
    }
    class DdaPlugin {
        <<abstract>>
        +String id
        +String outputFile
        +Set~String~ annotations
        +handles(annotation) bool
        +emit(node) Spec
    }
    class DecoratorDispatcher {
        +List~DdaPlugin~ plugins
        +dispatch(nodes) DispatchResult
    }
    class DispatchResult {
        +List~DdaEmitResult~ results
        +List~String~ undispatched
    }
    AstScanner --> DecoratorAST : produces
    DecoratorDispatcher --> DecoratorAST : consumes
    DecoratorDispatcher --> DdaPlugin : routes to
    DecoratorDispatcher --> DispatchResult : returns
    DdaPlugin <|-- DIDdaPlugin
    DdaPlugin <|-- RouteDdaPlugin
    DdaPlugin <|-- CacheDdaPlugin
    DdaPlugin <|-- MiddlewareDdaPlugin
```

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L62-L96), [decorator_dispatcher_test.dart](test/dda/compiler/decorator_dispatcher_test.dart#L58-L87)

## The Four Built-in Plugins and Their Claimed Slices

Plugin discovery is a pure, deterministic function: `PluginDiscovery.discover` returns the same four plugins in the same fixed order every run — `DIDdaPlugin`, `RouteDdaPlugin`, `CacheDdaPlugin`, `MiddlewareDdaPlugin` — which the documentation ties directly to byte-identical output. A discovery test asserts both the exact id set and that the union of the plugins' `annotations` covers every default DDA annotation, so the scanner's default set and the plugins' claimed slices cannot drift apart. The table below maps each plugin to its id, the decorators it claims, its output file, and the shape it emits.

Sources: [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L14-L25), [plugin_discovery_test.dart](test/dda/compiler/plugin_discovery_test.dart#L37-L58)

| Plugin | `id` | Claims (annotations) | `outputFile` | Emitted shape |
|---|---|---|---|---|
| `DIDdaPlugin` | `dda.di` | `Repository`, `Datasource`, `Service`, `Provider` | `zfa_di.g.dart` | `<Name>DiBinding` class with static `register` |
| `RouteDdaPlugin` | `dda.route` | `ZfaRoute` | `zfa_routes.g.dart` | `<Name>Route` class with `static const String path` |
| `CacheDdaPlugin` | `dda.cache` | `Cacheable`, `CacheInvalidate` | `zfa_cache.g.dart` | `<Name>Cache` class with `static const int ttl` |
| `MiddlewareDdaPlugin` | `dda.middleware` | `Auth`, `Retry`, `TrackEvent` | `zfa_middleware.g.dart` | `<Name>Middleware` class with static `pipeline` |

Sources: [di_dda_plugin.dart](lib/src/dda/plugins/di/di_dda_plugin.dart#L13-L41), [route_dda_plugin.dart](lib/src/dda/plugins/route/route_dda_plugin.dart#L12-L38), [cache_dda_plugin.dart](lib/src/dda/plugins/cache/cache_dda_plugin.dart#L13-L39), [middleware_dda_plugin.dart](lib/src/dda/plugins/middleware/middleware_dda_plugin.dart#L14-L54)

Each plugin reads its arguments defensively from the frozen model and falls back to a documented default when the literal was absent. `RouteDdaPlugin` reads `arguments['path']` and uses `'/'` when the value is not a `String`; `CacheDdaPlugin` reads `arguments['ttl']` and uses `0` when it is not an `int`. `MiddlewareDdaPlugin` goes further with an explicit `stages` map (`Auth → PolicyGateMiddleware`, `Retry → TimeoutAndRetryMiddleware`, `TrackEvent → TelemetryCostMiddleware`) and a `_handledAnnotation` helper that returns the first decorator the plugin recognizes, defaulting to the map's first entry. This is the payoff of the scanner's literal-only rule: because a non-literal argument arrives as `null`, every plugin's fallback is well-defined rather than a stringified expression.

Sources: [route_dda_plugin.dart](lib/src/dda/plugins/route/route_dda_plugin.dart#L24-L37), [cache_dda_plugin.dart](lib/src/dda/plugins/cache/cache_dda_plugin.dart#L25-L38), [middleware_dda_plugin.dart](lib/src/dda/plugins/middleware/middleware_dda_plugin.dart#L26-L53)

## Stages 4–6: Assembly, Emission, and the Atomic Commit

Once dispatch returns a `DispatchResult`, `BuildPipeline` performs the remaining stages without any further parsing. `_assemble` groups the dispatched specs by their `outputFile` into one `code_builder` `Library` per file, then runs each library through `CodeBuilderFactory.emit` to produce formatted source — so four output files become four libraries, and a file with no specs is simply skipped. `plan` wraps those outputs into `FileOperation.create` operations (honoring `context.force`) and returns a `BuildPlan` that records what was scanned, how it dispatched, the operations, and the emitted sources; crucially, `plan` writes nothing. `run` then feeds those operations into a `GenerationTransaction` and commits them atomically, returning a `PipelineResult` whose `success` mirrors the commit.

Sources: [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L70-L125)

Emission determinism is anchored in `CodeBuilderFactory.emit`, the single place a spec becomes source text. It runs the spec through a null-safety `DartEmitter` and then a `DartFormatter`, returning the unformatted source only when the fragment is not a whole compilation unit (a bare method or field the formatter would reject). Because the same spec always yields byte-identical output, and because discovery order and directory scanning are both sorted, a second `run` over identical input is byte-identical — a property the pipeline test asserts directly by running twice into two in-memory trees and comparing the `zfa_di.g.dart` contents. The end-to-end acceptance test drives all six stages over a source carrying one of every annotation and asserts the four `*.g.dart` files appear with their expected bindings and no `StringBuffer` anywhere.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [build_pipeline_test.dart](test/dda/compiler/build_pipeline_test.dart#L76-L90), [build_pipeline_test.dart](test/dda/build_pipeline_test.dart#L71-L129)

The commit itself is delegated to the transaction layer rather than performed inline. `FileOperation.create` records the path, the content, and the `force` flag; the transaction validates every path, formats every payload, and either commits the whole batch or rolls back the ones already written. This page stops at the DDA boundary — the conflict-detection and rollback mechanics are the subject of [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback), and the emission seam is detailed in [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam).

Sources: [file_operation.dart](lib/src/core/transaction/file_operation.dart#L1-L44), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L95-L104)

## The Plugin-System Seam: `ZorphyDecoratorPlugin`

The DDA pipeline is not a standalone executable; it is bridged into the kernel's plugin lifecycle by `ZorphyDecoratorPlugin`, which extends `ZuraffaCodegenPlugin`. The bridge is thin and honest about the contract: its `plan` calls the pipeline's `plan` and returns a `GenerationPlan` whose operations are the generated-file operations (it never writes), and whose diagnostics include a scanned/emitted summary plus one line per `undispatched` annotation. Its `verify` re-plans and asserts every generated path exists on the committed tree, returning a `ValidationResult.failure` listing any missing file. The plugin declares a stable id (`dda.zorphy.decorator`) and provides `Capability.di`, which is the unit of ordering in the wider registry.

Sources: [zorphy_decorator_plugin.dart](lib/src/dda/compiler/zorphy_decorator_plugin.dart#L15-L57), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L65)

This seam is what lets the six-stage pipeline run inside a normal generation session: the plugin contributes operations to the run's atomic transaction and confirms the committed tree is present, exactly as the `ZuraffaCodegenPlugin` contract prescribes. The plugin's tests pin both halves of that behaviour — `plan` returns the pipeline operations without writing to disk, `verify` passes on a committed tree and fails when a generated file is missing. The broader contract, capability ordering, and the default registry that this plugin plugs into are covered in [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry); the high-level stage sequence is in [The Six-Stage Build Pipeline: Scan, Discover, Dispatch, Assemble, Emit, Commit](19-the-six-stage-build-pipeline-scan-discover-dispatch-assemble-emit-commit).

Sources: [zorphy_decorator_plugin_test.dart](test/dda/compiler/zorphy_decorator_plugin_test.dart#L16-L72), [capability.dart](lib/src/core/plugin_system/capability.dart#L9-L20)

## The Wider Analyzer Toolkit: One Foundation, Many Readers

The DDA scanner is the most visible consumer of the analyzer, but it sits on a shared kernel toolkit that applies the same "parse once, read the tree" discipline to other jobs. `AstHelper` provides read-only, offset-based queries: `sourceOf` recovers the exact slice a node was parsed from (byte-identical, comments and whitespace included), while `classes` and `classNamed` enumerate or find top-level classes. `NodeFinder` answers structural lookups — `findClass`, `findMethod`, `findField`, `hasImport`, `hasExport` — which the modifier and executor use to decide whether an insertion is still needed (the idempotency check) and where it belongs. These two are strictly read-only; they never mutate the tree.

Sources: [ast_helper.dart](lib/src/core/ast/ast_helper.dart#L10-L44), [node_finder.dart](lib/src/core/ast/node_finder.dart#L10-L63)

`AstModifier` builds on those reads to perform non-destructive, offset-based edits: `addImport`, `addExport`, and `addMethod` each parse the current source, check idempotency by member identity or directive URI, compute an exact analyzer insertion offset, and splice the new text in — leaving every user-written method, comment, and blank line byte-identical because nothing round-trips through a printer. `AppendExecutor` folds a list of `AppendStrategy` transformations over a source, and because each strategy is idempotent, executing the same executor twice over its own output is a no-op the second time. `EntityFieldResolver` is the most specialized reader: it introspects the five Zorphy v3 archetypes (`ZorphyEntity`, `ZorphyValue`, `ZorphyUnion`, `ZorphyState`, `ZorphyIntent`) and the generated `<Entity>Fields` constants to recover each field's name, value type, and RFC 6901 JSON pointer — without reflection and without legacy `.zorphy.dart` files.

Sources: [ast_modifier.dart](lib/src/core/ast/ast_modifier.dart#L1-L61), [append_executor.dart](lib/src/core/ast/append_executor.dart#L10-L28), [append_strategy.dart](lib/src/core/ast/strategies/append_strategy.dart#L7-L15), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L1-L17)

The table below contrasts the toolkit members by role and mutation posture, underscoring that the analyzer foundation is a kernel-wide pattern rather than a DDA-only one.

| Utility | Role | Mutates source? | Key guarantee |
|---|---|---|---|
| `FileParser` | Parse text → `CompilationUnit` | No | Single, consistent parse entry point |
| `AstHelper` | Offset slicing & class lookup | No | Byte-exact source recovery |
| `NodeFinder` | Structural lookups | No | Idempotency & placement queries |
| `AstModifier` | Offset-splice inserts | Yes (surgical) | Non-destructive, idempotent |
| `AppendExecutor` / `AppendStrategy` | Fold idempotent appends | Yes (surgical) | Re-run is a no-op |
| `EntityFieldResolver` | Archetype & field introspection | No | Reflection-free v3 metadata |

Sources: [file_parser.dart](lib/src/core/ast/file_parser.dart#L12-L27), [ast_modifier.dart](lib/src/core/ast/ast_modifier.dart#L15-L61), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L83-L140)

## Determinism and Idempotency Invariants

The models on this page are engineered around a compact set of invariants, each pinned by a test. The scanner never re-ingests generated parts; discovery order is fixed; directory scans are sorted; dispatch records one result per decorator; emission is a pure function of the spec; and the commit is atomic. Together these guarantee that the same input tree yields byte-identical output on every run — the property the pipeline's own test asserts by diffing two independent runs.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L76-L82), [plugin_discovery.dart](lib/src/dda/compiler/plugin_discovery.dart#L18-L24), [build_pipeline_test.dart](test/dda/compiler/build_pipeline_test.dart#L76-L90)

| Invariant | Mechanism | Verifying test |
|---|---|---|
| No self-reingestion | `_isGenerated` skips `.g.dart` / `.zfa.dart` / `.zorphy.dart` | `scanDirectory skips generated parts` |
| Deterministic order | Fixed plugin list + sorted directory walk | `discovery is deterministic in order` |
| No dropped decorators | One `DdaEmitResult` per matched decorator | `two decorators the SAME plugin handles each yield a result` |
| Visible unknowns | `undispatched` list surfaces unclaimed names | `records an annotation no plugin handles as undispatched` |
| Byte-identical emission | `CodeBuilderFactory.emit` is pure + formatted | `a second run is byte-identical` |
| Atomic commit | `GenerationTransaction` over staged `FileOperation`s | `commits every generated file through the transaction` |

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L74-L92), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L94-L105), [build_pipeline_test.dart](test/dda/build_pipeline_test.dart#L117-L129)

## Where to Go Next

Having established how source becomes a frozen `DecoratorAST` and how that model is dispatched to plugins, the natural next reads are the orchestration that sequences these stages end to end in [The Six-Stage Build Pipeline: Scan, Discover, Dispatch, Assemble, Emit, Commit](19-the-six-stage-build-pipeline-scan-discover-dispatch-assemble-emit-commit), the plugin and capability contracts the dispatcher plugs into in [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out), and the commit and emission seams in [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback) and [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam). For how the archetype metadata recovered by `EntityFieldResolver` becomes emitted contracts, see [Entity Contracts and `@ZorphyIntent` Command Types](13-entity-contracts-and-atzorphyintent-command-types); for the gates that keep this discipline honest, see [Testing Strategy: Golden Fixtures and Compiles-Clean Gates](29-testing-strategy-golden-fixtures-and-compiles-clean-gates).