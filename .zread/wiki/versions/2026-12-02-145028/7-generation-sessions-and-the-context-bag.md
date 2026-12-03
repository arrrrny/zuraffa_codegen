A generator's hardest problem is rarely emission — it is **state**. Which directory is the output root, which filesystem does a read go through, who is listening for progress, and how does one plugin hand a value to the next without a global variable? `zuraffa_codegen` answers all four with a single value object called the **generation session**, and this page dissects it: the `GenerationContext` that carries the session, the `ContextStore` bag inside it, the filesystem and progress seams it composes, and the lifecycle that consumes it. The scope stops at the session boundary — what a plugin does with the session is [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out), and what happens to the operations a session produces is [Atomic Multi-File Generation Transactions](8-atomic-multi-file-generation-transactions).

## One Session, Four Seams

The design premise is stated in the library documentation itself: everything a generator needs lives in the session so that no component reaches for global state, which is precisely what allows one session to run against an in-memory tree in a test and the real tree in the CLI **with no code change**. That single property is the reason the type exists, and every other decision on this page follows from it.

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L1-L6)

`GenerationContext` is deliberately small — four final fields and a set of read-only getters that mirror the options. The generative constructor takes each dependency as a required or optional parameter, while the `create` factory fills in production defaults, which means a caller can inject exactly one seam and let the rest default.

| Member | Type | Role |
|---|---|---|
| `fileSystem` | `FileSystem` | All file I/O for the session goes here |
| `store` | `ContextStore` | Session-scoped state shared by plugins |
| `options` | `GenerationOptions` | What this session was asked to do |
| `progress` | `ProgressReporter` | Where step updates go; defaults to `NullProgressReporter` |
| `outputDir` / `dryRun` / `force` / `verbose` | getters | Option flags surfaced directly on the session |

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L34-L86)

The following diagram shows how the factory assembles a session; the prerequisite is that solid arrows are *injected* dependencies and the dashed arrow is the default the factory chooses when nothing was injected — `verbose` selects a console reporter, otherwise every update is discarded.

```mermaid
graph TD
    create["GenerationContext.create<br/>options, root, seams"] --> ctx["GenerationContext"]
    create -->|"default: FileSystem.create(root)"| fs["FileSystem<br/>DefaultFileSystem"]
    create -->|"default: ContextStore()"| store["ContextStore<br/>the context bag"]
    create -->|"verbose ? Console : Null"| prog["ProgressReporter"]
    injected["Injected in tests<br/>InMemoryFileSystem<br/>RecordingProgressReporter"] -.->|"overrides the default"| ctx
    opts["GenerationOptions<br/>outputDir, dryRun, force, verbose"] --> ctx
    ctx --> fs
    ctx --> store
    ctx --> prog
```

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L36-L61), [generation_context_test.dart](test/core/generation/generation_context_test.dart#L53-L64)

The public barrel exports the session and all three of its seams, and a dedicated test pins that surface so a refactor cannot silently drop one of them — the session is a contract, not an internal detail.

Sources: [zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L24-L28), [zuraffa_codegen_test.dart](test/zuraffa_codegen_test.dart#L39-L45)

## GenerationOptions: The Immutable Brief

Options are a `const` value object with four flags, so a session's brief is fixed at construction and cannot drift mid-run. Each flag has a single default that the tests assert explicitly: a fresh session is non-dry-run, non-forcing, non-verbose, and writes under `lib/src`.

| Flag | Default | Consumed by |
|---|---|---|
| `outputDir` | `'lib/src'` | The DDA pipeline, as the scan root and the prefix for every generated path |
| `force` | `false` | The DDA pipeline, stamped onto each `FileOperation` it stages |
| `dryRun` | `false` | Surfaced on the session; the caller wiring the transaction passes it through |
| `verbose` | `false` | The factory, which then selects `ConsoleProgressReporter(verbose: true)` |

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L12-L32), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L71-L93), [generation_context_test.dart](test/core/generation/generation_context_test.dart#L35-L51)

One asymmetry is worth internalizing before you wire a run: `dryRun` is **not** automatically propagated. `GenerationTransaction` carries its own `dryRun` field and short-circuits its own `commit` on it, and no kernel component reads `context.dryRun` — the code that constructs the transaction owns that decision. `force` is the opposite case: the pipeline reads it off the session and stamps it into the operations it stages.

Sources: [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L29-L44), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L94-L102), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L79-L86)

## The Context Bag: Typed State with Per-Key Listeners

The `ContextStore` is the session's shared state, and its documentation gives the rationale in one line: a plugin gets the store instead of global state, so two sessions — or two tests — never see each other's values, and a listener can react when a later plugin updates a key. It is a plain map behind a typed facade, with two properties that make it safe to share: reads are **strictly typed**, and writes **notify**.

| Operation | Behavior |
|---|---|
| `get<T>(key, {defaultValue})` | Returns the value; throws `StateError` when the key is absent without a default, or holds a different type |
| `getOrNull<T>(key)` | Returns the value or `null` for both absence and type mismatch |
| `set<T>(key, value)` | Stores the value and notifies that key's listeners |
| `remove(key)` | Removes the key and notifies its listeners |
| `has(key)` / `clear()` | Presence check; `clear` drops every value **and** every listener |
| `addListener` / `removeListener` | Per-key callbacks, held in a set so one callback registers once per key |
| `toJson()` | An unmodifiable snapshot, documented for reports and receipts |

Sources: [context_store.dart](lib/src/core/context/context_store.dart#L1-L75)

The strictness is a considered choice rather than an accident of generics: the doc comment on `get` explains that a silent cast would push the failure into the consumer, so a type mismatch fails at the read with the key named. The test suite pins both failure modes and the tolerant alternative side by side, and also pins that a listener registered for one key does not fire for another.

Sources: [context_store.dart](lib/src/core/context/context_store.dart#L16-L34), [context_store_test.dart](test/core/context/context_store_test.dart#L14-L28), [context_store_test.dart](test/core/context/context_store_test.dart#L52-L58)

The notification path is the mechanism that makes the bag more than a global map. The sequence below assumes one listener registered on key `entities`; the prerequisite is that `set` and `remove` are the only two mutators that notify, and `clear` notifies nobody because it discards the listener set itself.

```mermaid
sequenceDiagram
    participant P as Plugin A
    participant S as ContextStore
    participant L as Listener
    P->>S: addListener("entities", cb)
    P->>S: set("entities", value)
    S->>S: _data["entities"] = value
    S->>L: cb()
    Note over S: remove("entities") notifies too
    S->>L: cb()
    P->>S: clear()
    Note over S: values and listeners dropped, no callback
```

Sources: [context_store.dart](lib/src/core/context/context_store.dart#L36-L71), [context_store_test.dart](test/core/context/context_store_test.dart#L30-L40), [context_store_test.dart](test/core/context/context_store_test.dart#L70-L80)

A candid observation for anyone reading the emitters: the built-in plugins do **not** currently pass data through the bag. A repository-wide search finds no `context.store` read or write in `lib/`; the emitters that need input take it from the tree through the session's `FileSystem`, and inter-plugin data flow is expressed by capability ordering plus the files earlier plugins planned. The bag is therefore an available seam — session-isolated, observable, snapshot-able — rather than a mechanism the shipped catalog depends on.

Sources: [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L97-L105), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L190-L198), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L1-L7)

## The Filesystem Seam

Generation code never calls `dart:io` directly. It takes a `FileSystem`, which is what lets a test substitute an in-memory tree and lets an atomic transaction roll a batch back without touching the disk. The abstraction is eleven methods wide, each offered in both async and sync form so a planner can stay synchronous where it needs to.

| Implementation | Rooted | Purpose |
|---|---|---|
| `DefaultFileSystem` | Optional `root`; relative paths resolve under it, absolute paths pass through | The production `dart:io` implementation |
| `InMemoryFileSystem` | Flat map of path to content | Tests and dry runs; `seed` places content in one line, `files` is an unmodifiable snapshot |

Sources: [file_system.dart](lib/src/core/context/file_system.dart#L1-L47), [file_system.dart](lib/src/core/context/file_system.dart#L49-L61), [file_system.dart](lib/src/core/context/file_system.dart#L121-L131)

Root confinement is the security-relevant detail: `resolve` canonicalizes the root once, joins relative paths under it, and returns absolute paths untouched — a test asserts both branches, writing `rel.dart` inside a temporary root and resolving `/abs/x.dart` unchanged. The in-memory implementation is honest about being flat: `createDir` is a no-op and `isDirectorySync` always returns `false`, with `list` doing prefix matching and one-level filtering instead.

Sources: [file_system.dart](lib/src/core/context/file_system.dart#L56-L61), [file_system_test.dart](test/core/context/file_system_test.dart#L69-L78), [file_system_test.dart](test/core/context/file_system_test.dart#L48-L52)

The payoff is measurable in the suite: `InMemoryFileSystem` appears in well over a hundred test references and `GenerationContext.create` in more than fifty, which is the concrete form of "the same code runs against a fake tree and the real one." A representative pattern is the skin plugin's determinism test, which plans twice against two freshly seeded in-memory trees and asserts byte-identical content.

Sources: [skin_plugin_test.dart](test/plugins/skin/skin_plugin_test.dart#L89-L98), [file_system_test.dart](test/core/context/file_system_test.dart#L7-L14), [in_memory_file_system.dart](test/support/in_memory_file_system.dart#L1-L3)

## Progress as a Seam

The third seam exists so that a generator reports rather than prints. The documentation is explicit about the three consumers: the CLI can render a bar, a test can assert the sequence, and a library consumer can drop every update. `ProgressReport` is an immutable value with named constructors for each event kind, and `nextStep` is the only arithmetic in the type — it advances the completed count and recomputes the percentage, guarding division by zero.

| Reporter | Behavior |
|---|---|
| `NullProgressReporter` | Discards every call; the session default |
| `ConsoleProgressReporter` | Writes `[*]`, `->`, `[ok]`, `[x]`, `[!]` lines to an injectable sink, defaulting to `stdout` |
| Verbose gate | `update` and `info` print **only** when `verbose` is true |

Sources: [progress_reporter.dart](lib/src/core/context/progress_reporter.dart#L1-L6), [progress_reporter.dart](lib/src/core/context/progress_reporter.dart#L109-L168)

The step math and the verbosity gate are both pinned: a four-step report advanced once reports `25` percent with `completedSteps: 1`, a zero-step report keeps percent at zero, and a non-verbose console reporter produces an empty string for both `update` and `info`.

Sources: [progress_reporter.dart](lib/src/core/context/progress_reporter.dart#L95-L106), [progress_reporter_test.dart](test/core/context/progress_reporter_test.dart#L14-L27), [progress_reporter_test.dart](test/core/context/progress_reporter_test.dart#L72-L92)

## How a Session Is Driven

The session is the argument every lifecycle hook receives, so the lifecycle *is* the session's usage pattern. Validation receives a `PluginContext` that decorates the session with the run's resolved capability set; planning, post-commit generation and verification receive the session itself.

```mermaid
flowchart LR
    subgraph V["validate"]
        reg["PluginRegistry.validateAll(session)"] --> pc["PluginContext<br/>session + capabilities"]
        pc --> v1["plugin.validate"]
    end
    subgraph P["plan — pure"]
        p1["plugin.plan(session)"] --> gp["GenerationPlan<br/>operations + diagnostics"]
    end
    subgraph T["commit"]
        tx["GenerationTransaction.commit(session.fileSystem)"]
    end
    subgraph G["generate — after commit"]
        g1["plugin.generate(session)"]
    end
    subgraph R["verify"]
        r1["plugin.verify(session)"] --> vr["ValidationResult"]
    end
    v1 --> p1 --> gp --> tx --> g1 --> r1
```

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65), [plugin_context.dart](lib/src/core/plugin_system/plugin_context.dart#L9-L25), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L149-L160)

Two facts about the wiring matter when you compose a run yourself. First, `validateAll` is the only lifecycle driver in the kernel: it builds one `PluginContext` from the session, walks the plugins in `ordered()` sequence, and **merges** every failure so one run reports all problems. Second, there is no single end-to-end "run every plugin" entry point — `BuildPipeline.run` is the one place where plan and commit are wired together, and it commits through `session.fileSystem`; the built-in emitters leave `generate` at its no-op default, and only `skin`, `i18n` and the DDA bridge override `verify`.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L149-L160), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L95-L104), [zorphy_decorator_plugin.dart](lib/src/dda/compiler/zorphy_decorator_plugin.dart#L45-L56), [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L107-L133)

Agent-facing surfaces build the cheapest possible session. The MCP code capability calls `GenerationContext.create()` with no arguments — rooted at the working directory, discarding progress — plans one plugin, and reports only the operation paths, which is safe precisely because `plan` never writes. The proof capability does the same and folds the verdict across several plugins against one shared session.

Sources: [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L123-L135), [test_capability.dart](lib/src/mcp/capabilities/test_capability.dart#L88-L117)

## Three Things Called "Context"

Intermediate readers hit a naming collision worth resolving once. Only the middle row is the subject of this page.

| Type | Carries | Lifetime |
|---|---|---|
| `CliRunContext` | `stdout`, `stderr`, and the `-C <dir>` working directory | One CLI invocation |
| `GenerationContext` | Filesystem, context bag, options, progress | One generation session |
| `PluginContext` | A `GenerationContext` plus the run's capability set | One `validate` call |

Sources: [cli_runner.dart](lib/src/cli/cli_runner.dart#L54-L62), [generation_context.dart](lib/src/core/generation/generation_context.dart#L34-L41), [plugin_context.dart](lib/src/core/plugin_system/plugin_context.dart#L14-L24)

## Choosing a Session Configuration

| Scenario | Construction |
|---|---|
| Real run against the working tree | `GenerationContext.create()` — default filesystem, null progress |
| Real run, chatty | `GenerationContext.create(options: const GenerationOptions(verbose: true))` |
| Confined to a directory | `GenerationContext.create(root: ...)` or inject `DefaultFileSystem(root: ...)` |
| Test or dry inspection | `GenerationContext.create(fileSystem: InMemoryFileSystem()..seed(...))` |
| Asserting the report sequence | Inject a recording `ProgressReporter` and the same in-memory tree |
| Validating a plugin set | `registry.validateAll(session)`, then inspect the merged `ValidationResult` |

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L43-L61), [generation_context_test.dart](test/core/generation/generation_context_test.dart#L7-L32), [plugin_registry_test.dart](test/core/plugin_system/plugin_registry_test.dart#L221-L222)

## Where to Go Next

The session is the input side of the engine. [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out) covers what plugins do with it, and [Atomic Multi-File Generation Transactions](8-atomic-multi-file-generation-transactions) follows the operations the session stages all the way to an all-or-nothing commit. For how bytes are produced deterministically from those operations, continue to [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting); for the emitters that read the session's tree, see [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities) and [The Six-Stage DDA Build Pipeline](14-the-six-stage-dda-build-pipeline).