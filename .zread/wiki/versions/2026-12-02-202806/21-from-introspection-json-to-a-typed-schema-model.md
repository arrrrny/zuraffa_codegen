A GraphQL server speaks one language about its own shape: an **introspection response** — a deeply nested JSON document of `kind`, `name` and `ofType` triples. Everything the generator does with a schema afterwards (diffing two versions, printing SDL, emitting Dart contracts) depends on that JSON being turned into something with structure, identity and preserved nullability. This page covers that single transformation and nothing downstream of it: the query document that is sent, the transport seam that fetches it, the validation gates that reject malformed responses, the **two-pass parse** that resolves references, the immutable type model that results, and the on-disk cache that keeps the artifacts. Type mapping to Dart, contract emission, diffing and SDL rendering are covered in [Type Mapping, Contract Emission, Schema Diffing, and SDL Printing](22-type-mapping-contract-emission-schema-diffing-and-sdl-printing).

Sources: [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L1-L9), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L1-L9)

## The Shape of the Pipeline

Four modules form a strict one-way chain, and each one has a single responsibility that the next module depends on. `IntrospectionClient` owns the wire format and produces a validated `data` map; `SchemaParser` owns reference resolution and produces a `GraphQLSchema`; `GraphQLSchema` and the type classes in `graphql_type.dart` own the in-memory model; `SchemaCache` owns persistence and rotation. The client performs **no I/O of its own** — the transport is injected — which is what allows the cache, the tests and the CLI to substitute fixtures for the network without any conditional logic in the parsing path.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L1-L12), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L62-L84)

The diagram below follows one document from HTTP response to cached artifact. Read it left to right: the top row is transport and validation, the middle is the two-pass parse, and the bottom is what the resulting model is used for.

```mermaid
flowchart TD
  A["Injected IntrospectionTransport"] --> B["IntrospectionClient.fetch"]
  B --> C{"Status 200, JSON, no errors, data.__schema, query root, known kinds?"}
  C -- "no" --> X["IntrospectionException with status, path or structural reason"]
  C -- "yes" --> D["data map containing __schema"]
  D --> E["SchemaParser.parse"]
  E --> F["Pass 1: named type stubs by kind"]
  F --> G["Pass 2: fields, members, TypeRef wrapper chains"]
  G --> H["GraphQLSchema: types map plus root operation names"]
  H --> I["SchemaCache: JSON and SDL artifacts, prev rotation"]
  H --> J["Diff engine, SDL printer, Dart emitters"]
```

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L180-L268), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L25-L80), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L173-L212)

## The Wire Contract: What Is Actually Asked For

The client ships one constant document, `IntrospectionClient.introspectionQuery`, and the model's fidelity is bounded by it. Three details in that document are load-bearing. First, the `TypeRef` fragment recurses through **seven** nested `ofType` levels, which is what makes a type like `[[Int!]!]!` representable; a reference chain deeper than the document asks for arrives truncated, and the parser rejects the missing link rather than degrading silently. Second, both `fields` and `enumValues` are requested with `includeDeprecated: true`, so deprecation metadata reaches the model instead of being filtered out at the server. Third, `interfaces`, `possibleTypes` and `inputFields` are requested, so the object graph — not just the field list — is complete.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L85-L171), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L213-L219)

It is worth being explicit about what the model **drops**, because the query asks for more than the parser keeps. Directives are requested with their names, locations and arguments, and every type and field carries a `description`, but `GraphQLSchema` has no directive collection and `GraphQLField` has no description slot — the parser reads only `queryType`, `mutationType`, `subscriptionType` and `types`. Descriptions and directive definitions are therefore available in the cached JSON envelope but invisible to the typed model; anything that needs them must read `CachedSchema.data`, not `CachedSchema.schema`.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L95-L101), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L189-L213), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L68-L79)

## Transport Injection and the Failure Taxonomy

`IntrospectionTransport` is a bare function type — endpoint, headers, query text in, status and body out. The client merges caller headers over a `Content-Type`/`Accept` JSON baseline, POSTs, and then classifies the result. The default live transport is *not* in the client: it lives in `SchemaCache._httpTransport` and uses `dart:io`'s `HttpClient`, deliberately returning non-2xx responses instead of throwing so that the client remains the single place where failures are worded. The consequence for callers is that a network failure and a rejected schema surface through different types, and the layer that knows about HTTP is the layer that can be replaced.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L16-L36), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L244-L265)

Every failure mode raises `IntrospectionException` with an actionable message; none of them returns `null`. The path formatter is a small piece of ergonomics worth noticing: a GraphQL error path of `['__schema', 'types', 'Product', 'fields', 'ghost']` is rendered as `Product.fields.ghost`, with the mechanical prefix removed, so the message points at the type and field a human recognises.

| Failure mode | Detected at | Message carries |
| --- | --- | --- |
| Non-200 status | `fetch` | HTTP status plus a 200-character body excerpt |
| Non-JSON body | `fetch` | `non-JSON body` plus the JSON parse error |
| Server-reported errors | `fetch` | First message, formatted path, `(+N more errors)` |
| Missing `data` / missing `__schema` | `fetch` | Structural notice, hints at disabled introspection |
| Missing or unnamed query root | `fetch` | `query root` requirement |
| Unknown kind or empty name | `_validateTypes` | The offending kind and type name |

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L38-L55), [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L195-L299), [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L301-L314)

## Two-Pass Parsing and Reference Integrity

The parser's central design decision is that **named types are created before any reference is resolved**. Pass one walks `__schema.types` and builds a bare stub for each named kind — a `GraphQLObjectType` with an empty field list, a `GraphQLUnionType` with no members — keyed by name in a `Map<String, GraphQLType>`. Wrapper kinds (`LIST`, `NON_NULL`) return `null` in this pass because they never appear as top-level declarations; they exist only inside type references. Pass two revisits the same list and replaces each stub with a fully populated instance, resolving every `TypeRef` chain against the map built in pass one. Without the stub pass, a field on `Query` referring to `Product` declared two entries later would resolve to nothing.

Sources: [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L41-L66), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L82-L103), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L105-L149)

Because Dart's default `Map` preserves insertion order, the `types` map is also the schema's **declaration order**, and both the SDL printer and the differ iterate it directly. Ordering is thus not incidental: it is a property the parse deliberately maintains.

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L242-L243), [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L26-L31)

Reference resolution is where the parser is intentionally unforgiving, with one asymmetry. A named reference to a declared kind that is absent from the map raises `SchemaParseError('Type "$name" referenced but not found in schema')` — used for union members, interface possible types, and object field types alike. A `SCALAR` reference, by contrast, falls back to `types[name] ?? GraphQLScalarType(name: name)`, so an undeclared custom scalar synthesises a fresh scalar instance rather than failing. That synthesised instance is *not* inserted into the map, so the type is reachable through the field that references it while `getType(name)` still returns `null` — a distinction that matters when enumerating a schema's declared types.

Sources: [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L187-L197), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L228-L249), [schema_parser_test.dart](test/graphql/schema/schema_parser_test.dart#L229-L235)

Note also that kind and name validation happens **twice**, in two modules with two independent kind sets: `IntrospectionClient._validateTypes` at fetch time and `SchemaParser.parse` at parse time. This is a defence-in-depth gate, not duplication by accident — the parser is a public static entry point that can be handed any map, including one read from a cache file that never passed through the client.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L65-L83), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L12-L21), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L155-L156)

## The Type Model: Named Types and Wrapper Types

The model is a small class hierarchy under one abstract base, `GraphQLType`, with `GraphQLTypeKind` mirroring the introspection `kind` enum. The conceptual split to hold in your head is between **named types**, which have identity and a place in the schema's type map, and **wrapper types**, which have no name of their own and exist only to carry `[]` and `!`. Nullability is never flattened into a field or a name; it is always a wrapper node, because every breaking change the differ reports is decided by those wrappers.

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L11-L47)

The class diagram below shows the two families and the two member types that hang off objects and inputs. Wrapper types derive `name` from their operand in a getter, since a `const` constructor cannot compute it in the initializer list.

```mermaid
classDiagram
  class GraphQLType {
    <<abstract>>
    String name
    GraphQLTypeKind kind
    bool isNonNull
    bool isList
    GraphQLType innerType
    String dartType
  }
  class GraphQLScalarType
  class GraphQLObjectType {
    List~GraphQLField~ fields
    List~String~ interfaces
  }
  class GraphQLInputObjectType {
    List~GraphQLInputField~ inputFields
  }
  class GraphQLUnionType {
    List~String~ possibleTypes
  }
  class GraphQLEnumType {
    List~String~ values
  }
  class GraphQLInterfaceType {
    List~GraphQLField~ fields
    List~String~ possibleTypes
  }
  class GraphQLListType {
    GraphQLType ofType
  }
  class GraphQLNonNullType {
    GraphQLType ofType
  }
  class GraphQLField {
    String name
    GraphQLType type
    List~GraphQLInputField~ args
    bool isDeprecated
    String? deprecationReason
  }
  class GraphQLInputField {
    String name
    GraphQLType type
    Object? defaultValue
  }
  GraphQLType <|-- GraphQLScalarType
  GraphQLType <|-- GraphQLObjectType
  GraphQLType <|-- GraphQLInputObjectType
  GraphQLType <|-- GraphQLUnionType
  GraphQLType <|-- GraphQLEnumType
  GraphQLType <|-- GraphQLInterfaceType
  GraphQLType <|-- GraphQLListType
  GraphQLType <|-- GraphQLNonNullType
  GraphQLObjectType --> GraphQLField
  GraphQLInterfaceType --> GraphQLField
  GraphQLField --> GraphQLInputField
  GraphQLInputObjectType --> GraphQLInputField
```

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L49-L137), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L139-L231)

Three behaviours of the base class are used pervasively downstream and are worth internalising. `innerType` unwraps the full wrapper chain to the innermost named type, so `isNonNull`/`isList` answer "what wrappers are present" while `innerType.name` answers "what is this really". `GraphQLNonNullType.isList` delegates to its operand, so a non-null list reports `isList == true`. And `dartType` is computed on the model itself: scalars map to `String?`/`int?`/`double?`/`bool?` with `dynamic?` for custom scalars, a list becomes `List<…>?`, and the non-null wrapper simply strips one trailing `?` from its operand's rendering — which is how `[String!]!` becomes `List<String>` while `[Int]` becomes `List<int?>?`.

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L39-L43), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L54-L64), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L152-L186), [graphql_type_test.dart](test/graphql/types/graphql_type_test.dart#L51-L68)

`GraphQLSchema` itself is the query surface over the type map. It stores the map plus the three root operation type names, and exposes typed accessors so callers never downcast by hand. The root accessors return `null` when the schema declares no such root, and `_rootAsObject` additionally returns `null` if the named root is not an object type — a malformed schema degrades to `null` at this level rather than throwing, since the parse already succeeded.

| Accessor | Returns | Notes |
| --- | --- | --- |
| `getType(name)` | `GraphQLType?` | Raw map lookup, wrappers never appear here |
| `getQueryType()` / `getMutationType()` / `getSubscriptionType()` | `GraphQLObjectType?` | `null` when the root is absent or not an object |
| `getObjectTypes()` / `getInputTypes()` / `getUnionTypes()` / `getEnumTypes()` | Typed lists | Filtered from `types.values`, declaration order preserved |

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L233-L297), [schema_parser_test.dart](test/graphql/schema/schema_parser_test.dart#L237-L249)

## Caching, Envelope Normalisation, and Rotation

`SchemaCache` turns the in-memory result into durable artifacts and is the only module in this chain that touches the filesystem. Both accepted input shapes — the full `{'data': {...}}` envelope and the bare data map — are normalised to envelope form, and the artifact is always written that way, so a cache directory is uniform regardless of how the JSON arrived. The write is gated: `_persist` runs the fetch (or accepts the given JSON) **and** the parse inside a `try`, and a `SchemaParseError` is rethrown as a `SchemaCacheError` stating the schema was *not* written. There are no partial artifacts on failure.

Sources: [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L86-L89), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L169-L186), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L214-L235)

Each successful write produces four files and rotates one. The per-name directory holds the canonical pair, flat copies sit at the cache root for compatibility, and the previous JSON is rotated **before** the current one is overwritten — which is what makes a pull, mutate, re-pull, diff workflow possible across two runs. Writes are atomic via a `.tmp` sibling followed by a rename.

| Artifact | Purpose |
| --- | --- |
| `<cacheDir>/<name>/<name>.schema.json` | Canonical introspection envelope |
| `<cacheDir>/<name>/<name>.schema.graphql` | SDL rendering, written from the parsed model |
| `<cacheDir>/<name>/<name>.schema.prev.json` | Previous version, for two-version diffing |
| `<cacheDir>/<name>.schema.json` / `.schema.graphql` | Flat compatibility copies |

Sources: [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L37-L60), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L188-L203), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L237-L242)

Reading is equally strict about naming what went wrong. `read` prefers the per-name file, falls back to the flat copy, and otherwise throws a `SchemaCacheError` that quotes both expected paths; a corrupt file throws `corrupted (invalid JSON)`; JSON that is valid but has no `data.__schema` is refused rather than cached. `readPrevious` returns `null` before the first rotation, and `listSchemas` merges directory names and flat filenames into a sorted, de-duplicated list.

Sources: [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L91-L139), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L141-L167), [schema_cache_test.dart](test/graphql/cache/schema_cache_test.dart#L129-L199)

## Three Errors, Three Layers

The chain uses one dedicated exception per layer, and knowing which one you are holding tells you which layer rejected the document. This is the single most useful debugging heuristic for schema failures.

| Exception | Layer | Typical trigger |
| --- | --- | --- |
| `IntrospectionException` | Transport and wire validation | HTTP status, non-JSON body, GraphQL `errors`, missing root, unknown kind |
| `SchemaParseError` | Model construction | Missing `__schema`, unknown kind, empty name, unresolvable named reference, truncated `TypeRef` |
| `SchemaCacheError` | Persistence | No cached schema, corrupt JSON, no `data.__schema`, malformed pulled schema |

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L41-L55), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L299-L308), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L268-L277)

## Current Integration Status

One factual caveat for anyone trying to call this from application code today: `lib/src/graphql/**` is **not** re-exported from the public barrel `lib/zuraffa_codegen.dart`, and no command in `lib/src/cli` or `lib/src/commands` references it. The subsystem is exercised through direct `package:zuraffa_codegen/src/graphql/...` imports in tests, and the `zfa graphql pull` / `zfa graphql diff` invocations that appear in the doc comments describe the intended command surface rather than an implemented one. Treat the parse-and-cache chain as a working library with a pending CLI seam.

Sources: [zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L7-L88), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L46-L48), [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L12-L12), [schema_parser_test.dart](test/graphql/schema/schema_parser_test.dart#L1-L3)

## Where to Go Next

With a `GraphQLSchema` in hand, the next concern is turning it into Dart: scalar and enum mapping, contract emission, breaking-change classification and SDL rendering all consume this model unchanged — see [Type Mapping, Contract Emission, Schema Diffing, and SDL Printing](22-type-mapping-contract-emission-schema-diffing-and-sdl-printing). For how these modules are kept honest, the fixture-driven and compiles-clean gates are described in [Testing Strategy: Golden Fixtures and Compiles-Clean Gates](29-testing-strategy-golden-fixtures-and-compiles-clean-gates), and the command surface that will eventually expose `graphql pull` and `graphql diff` is surveyed in [The `zfa` Command Surface: init, entity, verify, catalog, proof, doctor, self-host](4-the-zfa-command-surface-init-entity-verify-catalog-proof-doctor-self-host).