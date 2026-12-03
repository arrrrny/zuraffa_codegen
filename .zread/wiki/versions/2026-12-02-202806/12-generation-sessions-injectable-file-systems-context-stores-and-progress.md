A **generation session** is the unit of work the Layer 2 generator operates on: one invocation, one output directory, one set of options, and one bag of dependencies. Rather than letting plugins reach for `dart:io`, print to `stdout`, or stash values in global variables, the kernel hands every plugin a single `GenerationContext` that bundles the filesystem, a session-scoped key/value store, the immutable options, and a progress seam. Because all four are injected, the same plugin code runs unchanged against an in-memory tree in a unit test, a real temp directory in the CLI, and a throwing wrapper that proves rollback works — with no conditional compilation and no global state. This page explains the four moving parts of a session, how they are wired together by `GenerationContext.create`, and how plugins, the DDA build pipeline, and the MCP capabilities consume them.

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L1-L10)

## The Session Bag: GenerationContext and GenerationOptions

The central type is deliberately small. `GenerationContext` holds exactly four fields — `fileSystem`, `store`, `options`, and `progress` — and exposes the option flags (`outputDir`, `dryRun`, `force`, `verbose`) as read-only getters so call sites never reach into `options` directly. `GenerationOptions` itself is a `const` value object with sensible defaults: output under `lib/src`, no dry run, no force, no verbose. The constructor defaults `progress` to a `NullProgressReporter`, so a session is always safe to run even when nobody is listening. The named factory `GenerationContext.create` is the canonical entry point: it fills in a `DefaultFileSystem` rooted at an optional directory, a fresh `ContextStore`, and — based on `options.verbose` — either a `ConsoleProgressReporter` or the null reporter, while still allowing a test to inject any of the three.

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L12-L86)

```mermaid
flowchart TD
    A["GenerationContext.create(options, root, fileSystem?, store?, progress?)"] --> B["GenerationOptions<br/>outputDir / dryRun / force / verbose"]
    A --> C["FileSystem<br/>DefaultFileSystem(root) or injected"]
    A --> D["ContextStore<br/>fresh or injected"]
    A --> E["ProgressReporter<br/>Console if verbose, else Null, or injected"]
    C --> F["Plugins: plan / generate / verify"]
    D --> F
    E --> F
    B --> F
    F --> G["GenerationTransaction.commit(fileSystem)"]
```

The table below summarizes what each slot is for and what the default is when the caller does not supply one.

| Slot | Type | Purpose | Default from `create` |
|---|---|---|---|
| `fileSystem` | `FileSystem` | All file I/O for the session | `DefaultFileSystem(root: root)` |
| `store` | `ContextStore` | Session-scoped typed state shared by plugins | `ContextStore()` |
| `options` | `GenerationOptions` | Immutable per-run configuration | `const GenerationOptions()` |
| `progress` | `ProgressReporter` | Where step updates go | `ConsoleProgressReporter` if `verbose`, else `NullProgressReporter` |

Sources: [generation_context.dart](lib/src/core/generation/generation_context.dart#L34-L61), [generation_context_test.dart](test/core/generation/generation_context_test.dart#L34-L64)

## The FileSystem Seam: Production, In-Memory, and Throwing

The `FileSystem` abstract class is the only I/O surface the kernel exposes. It declares async and sync variants of `read`, `write`, `delete`, `exists`, `createDir`, `isDirectorySync`, and `list`, plus a static `create` factory. Two implementations ship in the core: `DefaultFileSystem` wraps `dart:io` and, when given a `root`, canonicalizes every relative path against that root while letting absolute paths through — the mechanism that confines a session to one subtree. `InMemoryFileSystem` stores everything in a `Map<String, String>`, exposes an unmodifiable `files` snapshot for assertions, and offers a synchronous `seed` helper so a test's arrange step stays one line. A third implementation lives in the test support layer: `ThrowingFileSystem` wraps an in-memory tree and raises on a chosen write path, which is how the transaction tests prove that a mid-batch failure rolls back every already-applied operation. Generation code never imports `dart:io` directly; it only ever touches the injected seam.

Sources: [file_system.dart](lib/src/core/context/file_system.dart#L13-L47), [file_system.dart](lib/src/core/context/file_system.dart#L49-L119), [file_system.dart](lib/src/core/context/file_system.dart#L121-L181), [throwing_file_system.dart](test/support/throwing_file_system.dart#L1-L55)

| Implementation | Backing store | Sync + async | Notable extra |
|---|---|---|---|
| `DefaultFileSystem` | `dart:io`, optionally rooted | Yes | `resolve` canonicalizes against `root` |
| `InMemoryFileSystem` | `Map<String, String>` | Yes | `seed` and unmodifiable `files` |
| `ThrowingFileSystem` (test) | Wraps `InMemoryFileSystem` | Yes | `throwOnWrite` and recorded `writes` |

Sources: [file_system.dart](lib/src/core/context/file_system.dart#L49-L181), [throwing_file_system.dart](test/support/throwing_file_system.dart#L5-L55)

## The ContextStore: Typed State with Per-Key Listeners

`ContextStore` is the session's shared scratchpad. It is a typed key/value map: `get<T>` returns the stored value or a lazy `defaultValue`, and throws a `StateError` when the key is missing without a default or holds a different type — the design choice is explicit, since a silent cast would push the failure into the consumer. `getOrNull<T>` is the tolerant variant that returns null on absence or mismatch. Every `set` and `remove` notifies the callbacks registered for that key via `addListener`, and listeners are scoped per key so a change to `a` never fires a listener on `b`. `has`, `clear` (which drops both values and listeners), and an unmodifiable `toJson` snapshot round out the surface — the snapshot is what reports and receipts read. Two sessions, or two tests, never see each other's values because each gets its own store instance.

Sources: [context_store.dart](lib/src/core/context/context_store.dart#L11-L75), [context_store_test.dart](test/core/context/context_store_test.dart#L4-L81)

```mermaid
classDiagram
    class ContextStore {
        +get~T~(key, defaultValue) T
        +getOrNull~T~(key) T?
        +set~T~(key, value) void
        +remove(key) void
        +has(key) bool
        +clear() void
        +addListener(key, cb) void
        +removeListener(key, cb) void
        +toJson() Map
    }
    class GenerationContext {
        +FileSystem fileSystem
        +ContextStore store
        +GenerationOptions options
        +ProgressReporter progress
    }
    GenerationContext --> ContextStore : session-scoped
```

## The ProgressReporter Seam: Null, Console, and Recording

Progress is reported through an abstract `ProgressReporter` with a small verb set — `started`, `update`, `completed`, `failed`, `warning`, `info` — plus a raw `report` for a pre-built `ProgressReport`. A `ProgressReport` is a value object carrying a message, a 0–100 percent, the current step label, total and completed step counts, and a `ProgressEvent` enum (`started`, `completed`, `failed`, `warning`, `info`). Named constructors (`started`, `completed`, `failed`, `warning`, `info`) build the common cases, and `nextStep` returns a copy advanced by one step with the percentage recomputed. Three reporters ship: `NullProgressReporter` discards everything and is the no-op default; `ConsoleProgressReporter` writes human-readable lines (`[*]`, `->`, `[ok]`, `[x]`, `[!]`) to an injectable `StringSink` defaulting to `stdout`, and stays quiet about per-step `info` unless `verbose` is set; and tests define their own `RecordingProgressReporter` that simply appends every report to a list so the sequence can be asserted.

Sources: [progress_reporter.dart](lib/src/core/context/progress_reporter.dart#L10-L131), [progress_reporter.dart](lib/src/core/context/progress_reporter.dart#L133-L208), [generation_context_test.dart](test/core/generation/generation_context_test.dart#L7-L32)

| Reporter | Output | When it is used |
|---|---|---|
| `NullProgressReporter` | None | Default when `verbose` is false |
| `ConsoleProgressReporter` | `[*]` / `->` / `[ok]` / `[x]` / `[!]` lines | `create` when `verbose` is true |
| `RecordingProgressReporter` (test) | In-memory list | Tests asserting the event sequence |

Sources: [progress_reporter.dart](lib/src/core/context/progress_reporter.dart#L133-L208), [generation_context_test.dart](test/core/generation/generation_context_test.dart#L7-L32)

## Consuming the Session: Plugins, the Build Pipeline, and MCP

Every plugin's lifecycle methods take a `GenerationContext`. `plan` reads the tree through `context.fileSystem` and returns a `GenerationPlan` of `FileOperation`s but never writes; `generate` runs after the atomic commit to observe the committed tree; `verify` re-reads through the same seam and returns a `ValidationResult`. The `PluginContext` passed to `validate` simply wraps the `GenerationContext` together with the resolved capability set. The DDA `BuildPipeline` shows the pattern end to end: `plan` scans `context.fileSystem` under `context.outputDir`, stages `FileOperation`s carrying `context.force`, and `run` commits them through a `GenerationTransaction` against `context.fileSystem`. The MCP capabilities use `GenerationContext.create()` with no arguments to get a default real-filesystem session for planning proofs. Because the session is the only dependency surface, a plugin is testable without a temp directory and a run is atomic without any plugin knowing about transactions.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65), [plugin_context.dart](lib/src/core/plugin_system/plugin_context.dart#L9-L25), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L70-L104), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L123-L135)

```mermaid
sequenceDiagram
    participant Plugin
    participant Ctx as GenerationContext
    participant FS as FileSystem
    participant Tx as GenerationTransaction
    Plugin->>Ctx: plan(context)
    Ctx-->>Plugin: fileSystem, store, options, progress
    Plugin->>FS: read / exists / list (no writes)
    Plugin-->>Ctx: GenerationPlan(operations)
    Note over Ctx,Tx: run() stages operations, then commits
    Ctx->>Tx: commit(context.fileSystem)
    Tx->>FS: apply / rollback atomically
    Plugin->>Ctx: verify(context) re-reads committed tree
```

## Testing a Session Without Touching Disk

The test suite exercises each seam in isolation. `file_system_test` drives both `InMemoryFileSystem` (seed, read, delete, prefix listing, unmodifiable snapshot, no-op `createDir`) and `DefaultFileSystem` against a real temp directory (parent creation, root confinement, file-vs-directory `exists`, recursive delete, recursive `list`, recursive `createDir`). `context_store_test` covers the typed get/default/throw matrix, listener firing and detachment, per-key isolation, and `clear` dropping listeners. `progress_reporter_test` asserts the `ProgressReport` math (`started` at 0%, `nextStep` advancing to 25% on a 4-step run, zero-step safety), the null reporter's silence, and the console reporter's exact line prefixes and verbose gating. `generation_context_test` ties it together: defaults, verbose wiring, injected reporter and store retention, option surfacing, and the default filesystem fallback. The `test/support` shims re-export `InMemoryFileSystem` and provide `ThrowingFileSystem` so transaction tests can force a mid-batch write failure and observe rollback.

Sources: [file_system_test.dart](test/core/context/file_system_test.dart#L6-L133), [context_store_test.dart](test/core/context/context_store_test.dart#L4-L81), [progress_reporter_test.dart](test/core/context/progress_reporter_test.dart#L4-L94), [generation_context_test.dart](test/core/generation/generation_context_test.dart#L34-L97), [in_memory_file_system.dart](test/support/in_memory_file_system.dart#L1-L3)

## Where to Go Next

The session is the substrate that the plugin contract and the transaction layer build on. To see how plugins turn capabilities into staged `FileOperation`s, read [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry). To see how the staged operations become an all-or-nothing disk commit with rollback, continue to [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback). For how emitted bytes are made deterministic, follow with [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam).