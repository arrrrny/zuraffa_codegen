The Decorator-Driven Compilation (DDA) subsystem never reflects over your running code and never re-parses source text with regular expressions. Instead, its first two stages — the **Source Scanner** and the **Decorator AST** — convert raw Dart source into a small, immutable, fully-typed model that every downstream stage consumes. This page dissects that model and the scanner that produces it: what a `DecoratorAST` node holds, how `AstScanner` reads a compilation unit through `package:analyzer`, and the deliberate design choices (literal-only arguments, generated-file skipping, deterministic ordering) that keep the whole pipeline reproducible.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L1-L8), [decorator_ast.dart](lib/src/dda/models/decorator_ast.dart#L1-L6)

## Where the Scanner Sits in the Pipeline

Stages 1 and 2 of the six-stage DDA build pipeline belong to this layer. The scanner reads a session's sources for decorator usage, and the typed nodes it returns are the *only* currency the later stages — discovery, dispatch, emission, commit — are allowed to trade in. Because the model is immutable and self-contained, no stage after the scan ever needs to touch the original text again.

```mermaid
flowchart LR
    A[Dart source text] --> B[FileParser.parseString]
    B --> C[analyzer CompilationUnit]
    C --> D[AstScanner.scan]
    D --> E[List of DecoratorAST]
    E --> F[Stage 3: DecoratorDispatcher]
    E -. consumed only as .-> G[Stages 4-6: emit + commit]
```

The scanner's own documentation states the contract explicitly: it "turns a Dart compilation unit into these immutable nodes, and every later stage (dispatch, emission, commit) consumes only this model." That single sentence is the architectural boundary this page documents.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L1-L8), [decorator_ast.dart](lib/src/dda/models/decorator_ast.dart#L1-L6), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L1-L14)

## The Decorator AST Model

The model lives in one file and is composed of four declarations: an enum and three immutable classes. Everything is `const`-constructible and every field is `final`, so a node is a value object — safe to share, cache, and compare.

```mermaid
classDiagram
    class DecoratorKind {
        <<enumeration>>
        classDeclaration
        function
        method
    }
    class DecoratorAnnotation {
        +String name
        +Map arguments
        +Object positional
        +positionalKey
    }
    class DecoratorField {
        +String name
        +String type
    }
    class DecoratorAST {
        +String name
        +List decorators
        +List fields
        +DecoratorKind kind
        +annotationNames()
        +hasAnnotation()
        +annotation()
    }
    DecoratorAST --> DecoratorKind
    DecoratorAST "1" *-- "many" DecoratorAnnotation
    DecoratorAST "1" *-- "many" DecoratorField
```

**`DecoratorKind`** enumerates what a node can describe — `classDeclaration`, `function`, or `method` — although the scanner currently only emits class nodes, so the default is always `classDeclaration`.

**`DecoratorField`** is the scanner's read of one field of an annotated class: a `name` and a `type` held as *source text* (for example `String` or `List<int>`), not as a resolved analyzer type. This keeps the model free of any dependency on type resolution.

**`DecoratorAnnotation`** is one decorator such as `@Repository` or `@ZfaRoute(path: …)`. Its `name` is the simple name without the leading `@`, and its `arguments` map holds named arguments by source name. A single positional argument, when present, is stored under the reserved key `positionalKey` (the literal string `'positional'`), and the `positional` getter is a convenience accessor for it.

**`DecoratorAST`** is the node itself: the declaration's `name`, its `decorators` in source order, its `fields` in source order (empty for non-classes), and its `kind`. It exposes three read helpers — `annotationNames`, `hasAnnotation(name)`, and `annotation(name)` — so consumers query the node without re-walking the raw list.

| Member | Kind | Purpose |
| --- | --- | --- |
| `name` | `String` | The annotated declaration's source name |
| `decorators` | `List<DecoratorAnnotation>` | Every decorator, in source order |
| `fields` | `List<DecoratorField>` | Fields in source order (empty for non-classes) |
| `kind` | `DecoratorKind` | What kind of declaration this is |
| `annotationNames` | `Iterable<String>` | Every decorator name, in source order |
| `hasAnnotation(name)` | `bool` | Whether `name` decorates this declaration |
| `annotation(name)` | `DecoratorAnnotation?` | The named decorator, or `null` |

Sources: [decorator_ast.dart](lib/src/dda/models/decorator_ast.dart#L8-L76), [decorator_ast_test.dart](test/dda/models/decorator_ast_test.dart#L5-L60)

## The Source Scanner

`AstScanner` is a `const` class with a single configurable field: `annotations`, the set of decorator names a scan looks for, defaulting to `defaultDdaAnnotations`. It exposes three scan entry points — `scan` (from a string), `scanFile` (one path), and `scanDirectory` (a recursive walk) — all built on the same `scan` core.

| Method | Input | Returns | Notes |
| --- | --- | --- | --- |
| `scan(source)` | Dart source text | `List<DecoratorAST>` | Pure, synchronous; one node per annotated class |
| `scanFile(fs, path)` | `FileSystem` + path | `Future<List<DecoratorAST>>` | Reads through the filesystem seam, then `scan` |
| `scanDirectory(fs, dir)` | `FileSystem` + dir | `Future<List<DecoratorAST>>` | Recursive, sorted, skips generated files |

The default annotation set is the closed vocabulary the DDA compiler understands — ten decorator names spanning dependency injection, routing, caching, and middleware. Because the set is a `const` `Set<String>`, the recognized vocabulary is fixed at compile time and identical on every run.

| Decorator | Concern |
| --- | --- |
| `Repository`, `Datasource`, `Service`, `Provider` | Dependency injection |
| `ZfaRoute` | Routing |
| `Cacheable`, `CacheInvalidate` | Caching |
| `Auth`, `Retry`, `TrackEvent` | Middleware |

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L15-L34), [ast_scanner_test.dart](test/dda/compiler/ast_scanner_test.dart#L78-L94)

### The `scan` Core

`scan` parses the source into a compilation unit via `FileParser.parseString`, then iterates the unit's top-level declarations. It keeps only `ClassDeclaration` nodes, extracts their decorators, and discards any class whose decorator list is empty — so a plain, un-annotated class produces no node at all. For each surviving class it builds a `DecoratorAST` from the declaration's name, its decorators, and its fields.

```mermaid
flowchart TD
    S[scan source] --> P[FileParser.parseString]
    P --> U[CompilationUnit]
    U --> L{declaration is ClassDeclaration?}
    L -- no --> X[skip]
    L -- yes --> D[_decoratorsOf]
    D --> E{decorators empty?}
    E -- yes --> X
    E -- no --> N[build DecoratorAST]
    N --> R[return nodes]
```

Two private helpers do the structural work. `_decoratorsOf` walks the class's `metadata`, reads each annotation's simple name, keeps only names present in the `annotations` set, and captures their arguments. `_fieldsOf` walks the class body's members, keeps `FieldDeclaration`s, reads each variable's declared type as source text (defaulting to `dynamic` when absent), and records one `DecoratorField` per variable.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L36-L53), [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L84-L134), [ast_scanner_test.dart](test/dda/compiler/ast_scanner_test.dart#L9-L62)

### Argument Extraction and the Literal-Only Rule

`_argumentsOf` reads an annotation's argument list and folds it into a `Map<String, Object?>`. Named arguments are stored under their source name; a positional argument is stored under `DecoratorAnnotation.positionalKey`. The value of each argument comes from `_literalValue`, which recognizes exactly four literal kinds and returns `null` for everything else.

| Expression kind | Extracted value |
| --- | --- |
| `BooleanLiteral` | the boolean |
| `StringLiteral` | the string value |
| `IntegerLiteral` | the integer |
| `DoubleLiteral` | the double |
| anything else | `null` |

This is a **deliberate safety rule**. A non-literal argument such as `@ZfaRoute(path: someConst)` yields `null` rather than stringifying the expression source, so the consuming plugin falls back to its documented default instead of emitting malformed output. The literal-only contract is what lets plugins trust the `arguments` map without re-parsing expressions.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L96-L122), [ast_scanner_test.dart](test/dda/compiler/ast_scanner_test.dart#L64-L76)

### Directory Walking, Generated-File Skipping, and Determinism

`scanDirectory` lists every path under the directory recursively, **sorts the paths**, and scans each scannable one. A path is scannable when it ends in `.dart` and is *not* generated — where generated means ending in `.g.dart`, `.zfa.dart`, or `.zorphy.dart`. Skipping generated parts is what makes a re-run idempotent: the scanner never re-ingests its own output. Sorting the paths is what makes the member order deterministic, so the same input tree always yields nodes in the same sequence — a prerequisite for the byte-identical output the pipeline guarantees downstream.

```mermaid
flowchart LR
    DIR[scanDirectory] --> LST[list recursive]
    LST --> SRT[sort paths]
    SRT --> CHK{ends .dart and not generated?}
    CHK -- no --> SKIP[skip]
    CHK -- yes --> RD[scanFile]
    RD --> ADD[append nodes]
```

The tests pin each of these behaviors: a single annotated class is found with its fields and types; an un-annotated class yields nothing; multiple annotated classes are collected in order; named arguments are read; the default set covers all ten decorators; `scanFile` reads through the `FileSystem` seam; `scanDirectory` skips `.g.dart` and non-Dart files; and `scanDirectory` returns nodes in sorted (`A`, `B`, `C`) order regardless of seed order.

Sources: [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L55-L82), [ast_scanner_test.dart](test/dda/compiler/ast_scanner_test.dart#L97-L152)

## The Parse Entry Point: FileParser

The scanner never calls `package:analyzer`'s `parseString` directly. It goes through `FileParser.parseString`, the single entry point every AST utility in the kernel uses to turn text into a `CompilationUnit`. Centralizing the call keeps the feature set and parse options consistent across the codebase — here, the latest language version with diagnostics suppressed. Parsing is lossless with respect to the original text: every node carries the offsets it was parsed from, so offset-based helpers can recover exact source slices for non-destructive editing elsewhere in the kernel.

Sources: [file_parser.dart](lib/src/core/ast/file_parser.dart#L1-L28), [ast_helper.dart](lib/src/core/ast/ast_helper.dart#L1-L28)

## How the Nodes Are Consumed

The scanner hands its `List<DecoratorAST>` straight to the dispatcher, which routes each decorator to the plugin that claims it and reports any it could not place as a visible diagnostic rather than a silent drop. This is the seam that makes an unknown annotation observable: the scanner recognizes only the ten default names, and the dispatcher's `undispatched` list surfaces anything a plugin did not handle. The full dispatch mechanics belong to [DDA Plugins and the Decorator Dispatcher](16-dda-plugins-and-the-decorator-dispatcher), and the surrounding six-stage flow to [The Six-Stage DDA Build Pipeline](14-the-six-stage-dda-build-pipeline).

Sources: [decorator_dispatcher.dart](lib/src/dda/compiler/decorator_dispatcher.dart#L56-L96), [build_pipeline.dart](lib/src/dda/compiler/build_pipeline.dart#L70-L93)

## Design Summary

The Decorator AST and Source Scanner together form the **read-only front of the DDA pipeline**. Their guarantees are what make everything after them trustworthy: the model is immutable and analyzer-free, the scan is literal-only and idempotent, and the traversal is sorted and deterministic. A plugin receiving a `DecoratorAST` therefore never worries about reflection, malformed expression text, or non-reproducible ordering — those concerns were resolved before the node ever existed.

Sources: [decorator_ast.dart](lib/src/dda/models/decorator_ast.dart#L1-L6), [ast_scanner.dart](lib/src/dda/compiler/ast_scanner.dart#L1-L8)

## Where to Go Next

Continue to [DDA Plugins and the Decorator Dispatcher](16-dda-plugins-and-the-decorator-dispatcher) to see how scanned nodes are routed to emitters, or step back to [The Six-Stage DDA Build Pipeline](14-the-six-stage-dda-build-pipeline) for the full stage-by-stage flow. For the deterministic emission these nodes ultimately feed, see [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting).