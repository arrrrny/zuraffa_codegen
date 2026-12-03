The GraphQL toolchain in `zuraffa_codegen` turns a live (or committed) GraphQL endpoint into a normalized, in-memory **schema model** that every downstream consumer — the SDL printer, the breaking-change differ, and the Dart emitters — reads from a single representation. This page covers the three foundational stages of that pipeline: **fetching and validating an introspection result**, **parsing it into the type model**, and **printing the model back to deterministic SDL**. It deliberately stops where type mapping and code emission begin, which are covered separately.

Sources: [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L1-L80), [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L1-L26)

## The Pipeline at a Glance

The subsystem is a linear pipeline with one injectable seam. A **transport** performs the HTTP round-trip; the **introspection client** validates the raw response; the **schema parser** normalizes the JSON into the type model; and the **SDL printer** and **schema cache** render and persist the result. The cache is the orchestration layer that wires all four together and guarantees that nothing is written unless both the fetch and the parse succeed.

```mermaid
flowchart TD
    T[IntrospectionTransport<br/>injectable POST] --> C[IntrospectionClient<br/>fetch + validate]
    C -->|data.__schema JSON| P[SchemaParser<br/>two-pass parse]
    P -->|GraphQLSchema| M[(Type Model<br/>graphql_type.dart)]
    M --> S[SdlPrinter<br/>printSchema / renderType]
    M --> D[Schema Differ / Emitters<br/>see other pages]
    C --> K[SchemaCache<br/>pull / write / read]
    P --> K
    S --> K
    K -->|atomic writes| F[.schema.json + .schema.graphql<br/>+ .prev.json rotation]
```

The modules are internal to the package (they are not re-exported from the public library barrel), so the pipeline is consumed through the cache and the CLI layer rather than imported ad hoc by external callers.

Sources: [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L37-L84), [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L57-L84)

## The Type Model: One Representation to Rule Them All

Everything downstream reads the same normalized model, defined in `graphql_type.dart`. The base `GraphQLType` carries a `name`, a `kind`, and two structural predicates — `isNonNull` and `isList` — plus an `innerType` getter that unwraps nested wrappers down to the innermost named type. The critical design decision is that **nullability and list-ness are carried by explicit wrapper types** (`GraphQLNonNullType`, `GraphQLListType`) exactly as introspection reports them, never dropped, because every difference the differ reports is decided by those wrappers.

| Type class | `kind` | Carries | `dartType` |
|---|---|---|---|
| `GraphQLScalarType` | `scalar` | — | mapped primitive + `?` |
| `GraphQLObjectType` | `object` | `fields`, `interfaces` | `name` |
| `GraphQLInputObjectType` | `inputObject` | `inputFields` | `name` |
| `GraphQLUnionType` | `union` | `possibleTypes` | `name` |
| `GraphQLEnumType` | `enum_` | `values` | `name` |
| `GraphQLInterfaceType` | `interface_` | `fields`, `possibleTypes` | `name` |
| `GraphQLListType` | `list` | `ofType` | `List<…>?` |
| `GraphQLNonNullType` | `nonNull` | `ofType` | inner minus trailing `?` |

The wrapper types compute their `name` in a getter (e.g. `[Product]`, `Product!`) because a `const` constructor cannot derive `name` from `ofType` in its initializer. `GraphQLNonNullType.dartType` strips a single trailing `?` from its inner type, and `isList` on a non-null wrapper delegates to the wrapped type — so `[String!]!` reports both `isList` and `isNonNull` correctly. The `dartType` mapping here is intentionally minimal; the full Dart naming strategy lives in the type-mapping layer.

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L1-L47), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L139-L187)

The `GraphQLSchema` container holds every named type in declaration order (a `Map<String, GraphQLType>`) plus the optional root operation type names. It exposes typed collection accessors — `getObjectTypes()`, `getInputTypes()`, `getUnionTypes()`, `getEnumTypes()` — and root resolvers (`getQueryType()`, `getMutationType()`, `getSubscriptionType()`) that return `null` when the root is absent or not an object type. This is the surface the differ and emitters consume.

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L233-L297)

## Introspection: Fetch and Validate, Never Fail Silently

The `IntrospectionClient` performs one job: POST the standard introspection document through an **injected transport** and validate the response, returning the `data` object (which contains `__schema`). The transport is a `typedef` function, so tests and the schema cache serve committed fixtures without any network access; the client itself performs no I/O. The guiding principle is that **introspection failures never surface as a silent `null`** — every failure raises an `IntrospectionException` naming the HTTP status, the GraphQL error message and path, or the structural problem with the response.

The bundled `introspectionQuery` is deliberately complete: it requests `interfaces`, `possibleTypes`, input-field `defaultValue`s, and uses `includeDeprecated: true` on both `fields` and `enumValues`, so the SDL printer and the differ see the full type graph including deprecated members. The `TypeRef` fragment nests `ofType` seven levels deep to accommodate deeply wrapped list/non-null chains.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L1-L63), [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L85-L171)

The `fetch` method validates in a strict cascade, throwing a distinct, actionable message at each stage:

| Failure stage | Detection | Message highlights |
|---|---|---|
| Transport status | `statusCode != 200` | status code + truncated body |
| Body encoding | `jsonDecode` throws `FormatException` | "non-JSON body" + parse error |
| Server errors | `body['errors']` non-empty | first message + formatted path + surplus count |
| Missing data | `body['data']` not a map | "no data object" |
| Introspection disabled | `data['__schema']` not a map | "no `__schema`" |
| Missing query root | `queryType` null or unnamed | "query root type" |
| Bad type entries | `_validateTypes` | names the offending type + kind |

GraphQL error paths are compacted by `_formatPath`, which strips the mechanical `__schema` / `types` prefix so a path like `['__schema','types','Product','fields','ghost']` reads as `Product.fields.ghost` — pointing the developer straight at the field that failed. `_validateTypes` independently re-checks that every entry has a known `kind` and that named kinds carry a non-empty `name`, so a malformed type is caught before it reaches the parser.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L180-L299), [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L301-L319)

## Schema Parsing: A Two-Pass Normalize

`SchemaParser.parse` converts an introspection JSON map (either the full `{'data': {'__schema': …}}` envelope or the bare `__schema`-bearing data map) into a `GraphQLSchema`. It runs in **two passes** precisely because named types reference each other and forward references must resolve. The first pass (`_parseTypeStub`) builds every named type as an empty shell — an object with no fields, a union with no members — and returns `null` for wrapper kinds (`LIST`, `NON_NULL`), which only ever appear inside references. The second pass (`_resolveType`) replaces each shell with a fully populated type, resolving field types, interfaces, enum values, and union members by name against the map built in pass one.

```mermaid
flowchart LR
    A[parse: unwrap envelope] --> B[Pass 1<br/>_parseTypeStub]
    B -->|named shells| C[types map]
    C --> D[Pass 2<br/>_resolveType]
    D -->|fields, members| E[GraphQLSchema<br/>+ root names]
```

Type references are unwrapped recursively by `_resolveTypeRef`: a `LIST` becomes `GraphQLListType`, a `NON_NULL` becomes `GraphQLNonNullType`, and a named kind resolves against the `types` map. The parser is strict about referential integrity — `_requireType` and the named-kind branch of `_resolveTypeRef` throw `SchemaParseError` when a referenced type was never declared, rather than fabricating a silent empty stub. The one deliberate exception is an unknown **custom scalar** reference, which falls back to a fresh `GraphQLScalarType` so custom scalars the document did not declare still render.

Sources: [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L25-L149), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L187-L253)

`SchemaParseError` is the single error type for a malformed document, and the parser raises it for every structural violation: a missing `__schema`, a non-list `types`, an unknown `kind`, a named type with a null or empty name, and any dangling type reference. Deprecation metadata is parsed defensively — a field that omits `isDeprecated` entirely is treated as not deprecated, and `deprecationReason` is preserved only when present.

Sources: [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L30-L66), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L151-L185), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L299-L308)

## SDL Printing: Deterministic, Readable, StringBuffer-Free

`SdlPrinter` renders a `GraphQLSchema` back into a deterministic GraphQL SDL document. It iterates the schema's types in declaration order and emits a schema header (only for roots that are actually declared), then custom scalars, objects (with `implements` clauses and field arguments), interfaces, unions, enums, and input objects. Two categories are skipped: the built-in scalars (`String`, `Boolean`, `Int`, `Float`, `ID`) never render as `scalar` declarations, and any type whose name starts with `__` (introspection meta-types) is omitted entirely.

A defining implementation constraint is that the printer **collects lines into a `List<String>` and joins them — never a `StringBuffer`** — because a repository-wide conformance gate scans all of `lib/` for `StringBuffer` usage in codegen. Output is byte-for-byte deterministic: the same schema always prints identically, which is what makes the persisted `.schema.graphql` artifact a reliable golden file.

Sources: [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L1-L76), [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L78-L107)

Type references are rendered by the static `renderType` function, which recurses through the wrapper chain to produce canonical GraphQL type syntax — `Product`, `Product!`, `[Product!]!`, and arbitrarily nested forms like `[[Int!]!]!`. This is the exact inverse of the parser's `_resolveTypeRef`, so a schema that is parsed and reprinted round-trips its type syntax faithfully. Field members render their arguments inline as `(name: Type, …)` before the `: ReturnType`.

Sources: [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L92-L115)

## The Schema Cache: Orchestration and Safe Persistence

`SchemaCache` is the integration point that composes the whole pipeline and adds crash-safe persistence. A named schema is stored under `<cacheDir>/<name>/` as **both** artifacts — `<name>.schema.json` (the raw introspection envelope) and `<name>.schema.graphql` (the SDL rendering) — plus flat compatibility copies at `<cacheDir>/<name>.schema.*`. The shared `_persist` path normalizes the envelope, extracts the data, and parses it; **if parsing fails, nothing is written**, so a malformed pull never leaves partial artifacts behind.

The cache's most important guarantee is version rotation: before overwriting the current JSON, the existing file is rotated to `<name>.schema.prev.json`. This enables the pull → mutate → re-pull → diff workflow, where `readPrevious` returns the prior version (or `null` before the first rotation) so the differ can compare the two most recent schemas. All writes go through `_atomicWrite`, which writes to a `.tmp` file and renames it into place, so a crash mid-write cannot corrupt the artifact.

Sources: [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L37-L115), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L169-L242)

The cache offers two entry points. `pull` fetches over the network — using an injected transport when supplied (tests, fixtures) or wiring the default `_httpTransport` (a `dart:io` `HttpClient` POST) when only an endpoint is given — and fails loudly if neither is provided. `write` persists an already-fetched result (envelope or bare data map) with no network access. On the read side, `read` throws a `SchemaCacheError` naming the expected path when a schema is missing, corrupt, or lacks `data.__schema`, and `listSchemas` returns the sorted, de-duplicated set of cached names.

Sources: [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L62-L139), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L141-L167), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L244-L277)

## Error Contract Summary

Each stage fails with its own dedicated exception type, and the messages are engineered to be actionable rather than opaque:

| Stage | Exception | Carries | Never does |
|---|---|---|---|
| Transport / validation | `IntrospectionException` | `statusCode`, `graphqlErrors` | return `null` on failure |
| Parse | `SchemaParseError` | `message` | fabricate a missing type stub |
| Cache I/O | `SchemaCacheError` | `message` (names the path) | write partial artifacts |

This separation means a caller can distinguish a network problem from a malformed document from a filesystem problem, and each message tells the developer exactly what to fix — verify the URL, fix the schema, or run `zfa graphql pull` first.

Sources: [introspection_client.dart](lib/src/graphql/introspection/introspection_client.dart#L38-L55), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L299-L308), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L268-L277)

## Where to Go Next

With the normalized model and SDL artifacts in hand, the natural next steps are the consumers of this representation. Continue to [Type Mapping and Dart Type Naming](18-type-mapping-and-dart-type-naming) to see how the model's `dartType` positions are expanded into full Dart type strategies, then to [GraphQL Code Emission and Schema Diffing](19-graphql-code-emission-and-schema-diffing) for how the differ classifies breaking changes and the emitters turn types into Dart source. For the surrounding architecture, see [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out) and [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting).