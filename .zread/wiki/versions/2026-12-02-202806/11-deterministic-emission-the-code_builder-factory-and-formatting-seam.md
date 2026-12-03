Determinism in this generator is not a policy bolted onto the output; it is an architectural property produced by two narrow, separately testable seams. The first is **spec-to-text**: every byte of generated Dart passes through a single static method, `CodeBuilderFactory.emit`, which turns a `package:code_builder` spec tree into formatted source. The second is **text-to-disk**: no `.dart` payload reaches a file system until a `SourceFormatter` has parsed it, and a payload that fails to parse aborts the entire batch before the first write. This page dissects both seams, the invariants each one encodes, the gates that enforce them, and the two places where the seams are currently bypassed. It is the companion to [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback), which owns the write semantics, and to [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out), which owns what a plugin is allowed to return.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L13), [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L1-L14), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L1-L10)

## Two Seams, Two Different Guarantees

The architecture separates *stable bytes* from *safe bytes*, and each concern gets exactly one implementation point. `CodeBuilderFactory` is a stateless `abstract final class` of static builders plus one `emit`; the transaction holds an injectable `SourceFormatter` whose only kernel implementation is `const DartFormatterSeam`. Because neither seam holds state, neither can introduce run-to-run variation: there is no clock, no counter, no cache, and no ordering that depends on hash iteration.

```mermaid
flowchart TD
    subgraph PURE["Pure — spec construction, no I/O, no clock"]
        A["Plugin plan() or Factory"] --> B["code_builder Spec tree"]
        B --> C["CodeBuilderFactory.emit"]
        C --> D["DartEmitter(useNullSafetySyntax: true)"]
        D --> E["DartFormatter.format"]
        E --> F["String content"]
    end
    subgraph COMMIT["Effectful — the transaction"]
        F --> G["FileOperation (planned, with hash evidence)"]
        G --> H["validate: conflicts and duplicates"]
        H --> I["_formatAll through SourceFormatter"]
        I --> J{"parses as Dart?"}
        J -- "no" --> K["TransactionResult success false<br/>Format failed — zero writes"]
        J -- "yes" --> L["apply each operation in plan order"]
        L --> M["FileSystem"]
        L -- "write throws" --> N["rollback applied operations, reversed"]
    end
```

The practical consequence is that a plugin author can reason about emission as a **pure function** while the kernel retains a **fail-closed gate** on validity. The plugin contract states this split explicitly: plugins plan, the transaction owns the write. The same discipline is echoed in the MCP code capability, which deliberately reuses the plugin emitters rather than standing up a second emitter, so an agent inspecting a plan sees the bytes the CLI would produce.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L12-L13), [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L12-L26), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L29-L34), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L6), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L1-L11)

## The Single Chokepoint: `CodeBuilderFactory`

Every spec the generator emits is built by one of four builders, and every spec becomes text through `emit`. The surface is intentionally small enough that a reviewer can hold all of it in mind: `buildClass`, `buildMethod`, `buildConstField`, `buildLibrary`, `emit`. Emission call sites number 36 across `lib/`, and plugins that produce files route through the `generatedFile` helper, which is a two-line wrapper over `FileOperation.create` plus `CodeBuilderFactory.emit`.

| Builder | Required inputs | Emits | Analyzer constraint it encodes |
| --- | --- | --- | --- |
| `buildClass` | `name` | `Class` spec, optional `abstract`/`modifier` | — |
| `buildMethod` | `name` | `Method` with explicit `returns` and `body` | Positional parameters go to `requiredParameters`, never `[int count]` (`missing_default_value_for_parameter`) |
| `buildConstField` | `name`, `type`, `assignment` | `static const` field | Assignment is mandatory (`const_not_initialized`) |
| `buildLibrary` | optional `name`, `parts`, `directives` | `Library` spec | — |
| `emit` | `spec` | Formatted Dart source string | Falls back to raw text for non-compilation-unit fragments |

Those two constraints are the quiet half of determinism. A generator that emits *stable but uncompilable* text is not deterministic in any useful sense, so the factory makes the two most common code_builder footguns unrepresentable: a `static const` without an initializer and a bare positional parameter cannot be constructed through the factory at all. The parameter-routing behaviour is pinned by a dedicated test that asserts the output contains `int count` and does **not** contain `[int count]`.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L18-L85), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L22-L25), [code_builder_factory_test.dart](test/core/builder/code_builder_factory_test.dart#L72-L92)

## Anatomy of `emit`: Emitter, Formatter, Fragment Fallback

`emit` is five statements with one deliberate escape hatch. It constructs a `DartEmitter` with null-safety syntax, accepts the spec into a `StringSink`, materializes the source, and formats it with `DartFormatter` at `latestLanguageVersion`. If formatting throws `FormatterException`, the **unformatted** source is returned. That fallback exists because a bare method or field spec is not a whole compilation unit, and `dart_style` only accepts whole libraries — the factory's own doc comment names this as the reason.

| Input shape | Formatter behaviour | Resulting text |
| --- | --- | --- |
| Whole `Library` spec | Formats successfully | Multi-line, trailing newline, diff-friendly |
| Bare `Method` / `Field` fragment | `FormatterException` | Raw emitter output, unformatted |
| Malformed library spec | `FormatterException` | Raw emitter output, **silently** unformatted |

The third row is the seam's known soft spot, and it is why the commit-time formatter is not redundant. `emit` optimizes for readability of fragments; the transaction optimizes for validity of files. A malformed library that slips past `emit` is still caught by `DartFormatterSeam` at commit, where the failure is a hard batch abort rather than a silent pass-through. Note also a small asymmetry between the two call sites: `emit` formats without a `uri`, while the seam passes `uri: path` so diagnostics name the offending file.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L20-L25), [source_formatter_test.dart](test/core/transaction/source_formatter_test.dart#L20-L34)

## Typed References: Determinism of the Import Surface

Byte-identical output requires that the *import surface* be decided in one place, not re-derived per plugin. `SpecUrls` declares the six canonical `package:` URIs; `SpecLibrary` builds single-symbol references per layer; `ZfaReferences` builds the parameterized shapes the domain and data layers repeat (`Result<T, AppFailure>`, `Future<T>`, `Stream<T>`, `ZfaQuery<T>`, `ZorphyPatch<T>`, `ZfaReadonlySignal<T>`). A plugin that needs `Result` calls `ZfaReferences.result('Cart')` and gets the same symbol, the same URI, and the same type-argument order every time.

File stems follow the same total-function discipline. `snakeCase` applies two ordered regex passes — a lowercase-or-digit-to-uppercase boundary, then an acronym-run boundary — and lowercases the result, so `RemoteUser` becomes `remote_user` and `InMemory` becomes `in_memory` with no locale or hash-order dependence. The naming test pins the property directly: same input, same stem.

Sources: [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L12-L54), [zfa_references.dart](lib/src/core/builder/shared/zfa_references.dart#L15-L72), [naming.dart](lib/src/core/builder/shared/naming.dart#L9-L25), [naming_test.dart](test/core/builder/shared/naming_test.dart#L32-L36)

## The Formatting Seam at Commit Time

`SourceFormatter` is a one-method interface — `formatDart(source, {path})` — and `DartFormatterSeam` is the only implementation the kernel ships. It is `const`, holds no configuration, and delegates to `dart_style` at `latestLanguageVersion`. `GenerationTransaction` accepts one through its constructor and defaults to `const DartFormatterSeam()`, which is precisely the substitution point tests use: a `FakeFormatter` records the paths it was asked to format and can be told to throw on a chosen path, so the suite never pays for real formatting and can still exercise the abort path.

```mermaid
flowchart LR
    S["Spec tree"] -->|CodeBuilderFactory.emit| F1["DartFormatter — emit time"]
    F1 --> OP["FileOperation.content"]
    OP --> TX["GenerationTransaction"]
    TX -->|DartFormatterSeam| F2["DartFormatter — commit time, uri: path"]
    F2 --> W["FileSystem.write"]
    TX -.->|"tests substitute"| FK["FakeFormatter — no dart_style"]
```

Inside `commit`, the ordering is the guarantee: dry-run short-circuit, then `validate`, then `_formatAll`, then apply, then rollback on failure. Because `_formatAll` completes before the first `apply`, a format failure returns `success: false` with `Format failed: …` and an untouched tree — there is nothing to roll back. Formatting is also **idempotent by construction**, which the seam test pins by formatting already-formatted source and asserting the string is returned unchanged; that property is what makes the double pass (emit, then commit) safe rather than merely redundant.

Two payload classes are exempt. `delete` operations carry no content, and non-`.dart` paths are passed through verbatim — a test asserts `notes.txt` reaches disk as `plain` while `a.dart` arrives prefixed with the fake formatter's marker. The subtle case is `append`: its payload is a fragment, so the transaction resolves it against the file's current content, formats the *resolved* text, and carries the result as an `update` operation that preserves the original plan evidence. A lone `}` closing a class body therefore formats correctly, while a fragment that never parses still aborts the batch and leaves the original file intact.

Sources: [source_formatter.dart](lib/src/core/transaction/source_formatter.dart#L11-L26), [generation_transaction.dart](lib/src/core/transaction/generation_transaction.dart#L94-L194), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L114-L133), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L9-L24), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L126-L156), [generation_transaction_test.dart](test/core/transaction/generation_transaction_test.dart#L232-L272)

## Determinism Is Enforced, Not Assumed

The repository does not trust the seams; it measures them. The constitution's rule 3 states the contract — same input, byte-identical output, no timestamps, no absolute paths, no hash-order iteration, goldens pin the bytes — and rule 2 forbids hand-rolled string emission outright. Each clause has a corresponding automated gate.

| Gate | Location | What it pins |
| --- | --- | --- |
| Zero-`StringBuffer` AST scan | `test/core/no_string_buffer_codegen_test.dart` | Walks the AST of every `lib/**.dart` and `bin/**.dart`; matches behaviour, not class-name suffixes; exempts only `lib/tdd_verify.dart` |
| Emit determinism | `test/core/builder/code_builder_factory_test.dart` | Same spec emits equal strings; class output is multi-line and formatter-shaped |
| Golden byte pins | `test/core/builder/factories/emitted_factory_golden_test.dart` | Exact emitted bytes for use-case and provider bodies, closing the gap `contains(...)` matching left open |
| Per-plugin determinism | `test/plugins/di/di_plugin_test.dart`, `test/plugins/entity/entity_plugin_test.dart` | Two independent `plan()` runs produce identical `path:content` streams |
| Structural compile validity | `test/plugins/emitted_dart_validity_test.dart` | Parses every emitted file; rejects library-scope `return this;`, uninitialized `final` fields, undeclared index targets |
| Formatter seam behaviour | `test/core/transaction/source_formatter_test.dart` | Formats valid Dart, is a no-op on formatted input, throws on unparsable input |
| Byte-exact self-host diff | `lib/src/self_host/self_host_verifier.dart` | SHA-256 over raw bytes, never whitespace-normalized |

The self-host verifier is the strongest consumer of emission determinism: it re-emits both Layer 3 packages into a temp tree and compares hashes, so any nondeterminism introduced anywhere upstream surfaces as drift. Its details belong to [Self-Host Verification: Re-Emission and Byte-Exact Diffing of Layer 3](25-self-host-verification-re-emission-and-byte-exact-diffing-of-layer-3); the relevant point here is that the emission seams are load-bearing for a cryptographic gate, not just for cosmetics.

Sources: [AGENTS.md](AGENTS.md#L8-L15), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L29), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L62-L80), [emitted_factory_golden_test.dart](test/core/builder/factories/emitted_factory_golden_test.dart#L10-L18), [di_plugin_test.dart](test/plugins/di/di_plugin_test.dart#L94-L100), [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L21-L35), [self_host_verifier.dart](lib/src/self_host/self_host_verifier.dart#L1-L11)

## Writing a New Emitter Against These Seams

The contract for a new emitter is short and mechanically checkable. Build `Spec` fragments — never strings — and convert them with `CodeBuilderFactory.emit` or the `generatedFile` helper. Order every collection you iterate by an explicit key rather than relying on map iteration order; the Layer 3 package emitter is the reference implementation, sorting paths and dependency names before rendering. Never introduce a timestamp, an absolute path, or a random identifier. Keep fragments whole where the formatter is concerned, and let the transaction do the final format rather than pre-formatting by hand.

```mermaid
flowchart TD
    A["Capability inputs / EntityDescriptor"] --> B["Build Spec fragments<br/>finalClass, finalField, method, patterns"]
    B --> C["generatedFile(path, spec)<br/>= FileOperation.create + emit"]
    C --> D["GenerationPlan.operations"]
    D --> E["GenerationTransaction.add"]
    E --> F["commit: validate then format then apply"]
    F --> G["Formatted .dart on disk"]
```

The shared helpers exist so this path stays uniform: `finalClass` produces the `final class` shape every emitted adapter shares, `finalField` the `final` field, and `method` a method with an explicit return type plus optional `async`. The DDA pipeline assembles per-file libraries and calls `emit` once per output file, which is why `zfa_di.g.dart` and its siblings are byte-stable across runs.

Sources: [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L70), [zuraffa_package_emitter.dart](lib/src/self_host/zuraffa_package_emitter.dart#L32-L65), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L106-L125), [AGENTS.md](AGENTS.md#L11-L12)

## Known Seam Leaks

Two bypasses exist, and both are worth knowing before you assume a file was formatted. The `zfa entity migrate` command builds a `Library` through `buildUpcasterLibrary` and then renders it with a bare `library.accept(DartEmitter()).toString()`, writing the result with `writeAsStringSync`. That path is still deterministic — `DartEmitter` is a pure renderer — but it skips both the emit-time formatter and the transaction's format-or-abort gate, so the migration file lands unformatted and unvalidated. Its CLI test only `contains('migrateProduct(')`, so nothing pins the bytes. The GraphQL emitter tests likewise render with a local `DartEmitter` helper rather than the factory, which means GraphQL contract output is not golden-pinned at the formatted-byte level; that emitter's semantics are covered in [Type Mapping, Contract Emission, Schema Diffing, and SDL Printing](22-type-mapping-contract-emission-schema-diffing-and-sdl-printing).

| Site | Renders via | Formatted | Transaction-gated | Byte-pinned |
| --- | --- | --- | --- | --- |
| Plugin emitters | `CodeBuilderFactory.emit` | Yes (libraries) | Yes | Yes (goldens) |
| DDA pipeline | `CodeBuilderFactory.emit` | Yes | Yes | Structural gate |
| `zfa entity migrate` | `DartEmitter` directly | No | No | No |
| GraphQL tests | `DartEmitter` directly | No | n/a | No |

One further caveat is external to the code: `dart_style` is declared as `dart_style: ^3.1.13`, a caret range, while both formatters pin `DartFormatter.latestLanguageVersion`. A minor formatter upgrade can therefore change the bytes of already-committed output, and the golden tests are the tripwire that will catch it. That is the intended failure mode — a loud golden diff rather than silent drift — and it is the reason rule 3 pairs "deterministic output" with "golden tests pin the bytes".

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L138-L150), [entity_command_test.dart](test/cli/entity_command_test.dart#L49-L54), [graphql_entity_emitter_test.dart](test/graphql/codegen/graphql_entity_emitter_test.dart#L38-L40), [pubspec.yaml](pubspec.yaml#L16-L18), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L99-L101)

## Where to Go Next

The write semantics behind the second seam — conflict policies, plan evidence, rollback ordering, and dry runs — are the subject of [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback). The injectable file system, context store, and progress reporter that surround emission are covered in [Generation Sessions: Injectable File Systems, Context Stores, and Progress](12-generation-sessions-injectable-file-systems-context-stores-and-progress). For the rules an emitter must satisfy before it reaches these seams, read [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry); for where `emit` sits in the six-stage flow, see [The Six-Stage Build Pipeline: Scan, Discover, Dispatch, Assemble, Emit, Commit](19-the-six-stage-build-pipeline-scan-discover-dispatch-assemble-emit-commit). The gates that consume these bytes are detailed in [Testing Strategy: Golden Fixtures and Compiles-Clean Gates](29-testing-strategy-golden-fixtures-and-compiles-clean-gates), and the non-negotiable constraints that make determinism mandatory in the first place are in [The Three-Layer Architecture and Its Non-Negotiable Constraints](3-the-three-layer-architecture-and-its-non-negotiable-constraints).