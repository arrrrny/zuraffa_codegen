Every GraphQL schema reaches Dart through a single question asked thousands of times per generation: *what Dart type does this GraphQL type position become?* This page documents the two objects that answer it — **TypeMapper**, which maps a type *position* (including its nullability and list wrappers) to a Dart type string, and **DartTypeNamer**, which maps GraphQL *identifiers* to legal, collision-free Dart names — together with the structural `dartType` getter that lives on the type model itself. The scope is deliberately narrow: schema parsing is covered in [Schema Parsing, Introspection, and SDL Printing](17-schema-parsing-introspection-and-sdl-printing), and the emitters that consume these strings are covered in [GraphQL Code Emission and Schema Diffing](19-graphql-code-emission-and-schema-diffing).

## The Input: A Wrapper-Preserving Type Model

Type mapping is only correct if the input model preserves exactly what introspection reported, so the pipeline normalises every schema into an explicit wrapper chain rather than a flattened string. **Nullability and list-ness are carried by wrapper types** — `GraphQLNonNullType` for `!` and `GraphQLListType` for `[]` — because every downstream decision, including the breaking-change differ, is decided by those wrappers. Each node exposes `isNonNull`, `isList`, and an `innerType` that unwraps recursively to the innermost named type, which is precisely the information the emitters need to decide whether a field is `required` and which generated class a reference points at.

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
    class GraphQLObjectType
    class GraphQLInputObjectType
    class GraphQLUnionType
    class GraphQLEnumType
    class GraphQLInterfaceType
    class GraphQLListType {
      GraphQLType ofType
    }
    class GraphQLNonNullType {
      GraphQLType ofType
    }
    GraphQLType <|-- GraphQLScalarType
    GraphQLType <|-- GraphQLObjectType
    GraphQLType <|-- GraphQLInputObjectType
    GraphQLType <|-- GraphQLUnionType
    GraphQLType <|-- GraphQLEnumType
    GraphQLType <|-- GraphQLInterfaceType
    GraphQLType <|-- GraphQLListType
    GraphQLType <|-- GraphQLNonNullType
    GraphQLListType --> GraphQLType : ofType
    GraphQLNonNullType --> GraphQLType : ofType
```

The schema parser builds this chain directly from the introspection `TypeRef` recursion: a `LIST` or `NON_NULL` ref becomes the corresponding wrapper around a recursively resolved `ofType`, and a named ref resolves against the already-parsed type table. A reference to a type the document never declared is a `SchemaParseError`, never a silent empty stub — the same fail-loud posture the mapper applies to configuration.
Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L24-L47), [schema_parser.dart](lib/src/graphql/schema/schema_parser.dart#L209-L240)

## Mapping a Type Position: `TypeMapper.mapType`

`TypeMapper.mapType` is a three-branch recursion that mirrors the wrapper chain one-for-one. A non-null position delegates to `_mapNonNull`, which strips the `?`; a list position emits `List<${mapType(element)}>?`, recursing through `mapType` so the *element* keeps its own nullability; anything else is a named base plus `?`. The consequence worth internalising is that **list nullability and element nullability are independent**, exactly as in GraphQL: `[String]` is `List<String?>` (non-null list, nullable elements) while `[String!]!` is `List<String>`.

| GraphQL position | Dart type | Rule applied |
| --- | --- | --- |
| `String` | `String?` | named base + `?` |
| `String!` | `String` | non-null strips `?` |
| `[String]` | `List<String?>?` | list + nullable element + nullable list |
| `[String!]!` | `List<String>` | non-null list, non-null element |
| `[String]!` | `List<String?>` | non-null list, nullable element |
| `Product` | `Product?` | composite keeps its declared name |

Sources: [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L60-L78), [type_mapper_test.dart](test/graphql/mapping/type_mapper_test.dart#L48-L102)

## Scalar Resolution and Override Precedence

Named bases resolve through `_namedBase`, which applies a strict precedence order: **`typeOverrides` first, then `customScalars`, then the built-in scalar table, then the declared name for composites**. Because the override check happens before the scalar/composite split, an override can retarget even a built-in scalar — `typeOverrides: {'String': 'Key'}` turns every `String!` into `Key`, a fact the test suite pins explicitly. Unknown scalars without configuration fall back to `String` rather than `dynamic`, keeping generated code conservative and JSON-safe by default.

```mermaid
flowchart TD
    A[Named GraphQL type] --> B{typeOverrides hit?}
    B -- yes --> R[Override string]
    B -- no --> C{Is a scalar?}
    C -- no --> D[Declared type name]
    C -- yes --> E{customScalars hit?}
    E -- yes --> F[Configured Dart type]
    E -- no --> G{Switch on name}
    G -- String / ID --> H[String]
    G -- Int --> I[int]
    G -- Float --> J[double]
    G -- Boolean --> K[bool]
    G -- DateTime --> L[DateTime]
    G -- other --> M[String]
```

| GraphQL scalar | Default Dart type | Notes |
| --- | --- | --- |
| `String`, `ID` | `String` | `ID` is not `int` — IDs are opaque |
| `Int` | `int` | |
| `Float` | `double` | |
| `Boolean` | `bool` | |
| `DateTime` | `DateTime` | non-standard scalar, mapped by convention |
| custom (e.g. `Money`) | `String` | override via `scalarMap` |

Sources: [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L20-L24), [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L73-L91)

## Configuring Scalars from `.zfa.json`

Configuration enters through `TypeMapper.fromZfaConfig`, which reads `graphql.scalarMap` from a parsed `.zfa.json` document. Its defining property is **asymmetric strictness**: a missing `graphql` section or a missing `scalarMap` yields a default mapper, but a `graphql` section that is not an object, a `scalarMap` that is not an object, or any entry whose value is not a string throws a `FormatException` naming the offending key. Silent fallback is reserved for absence, never for malformation — a typo in the config surfaces at generation time instead of producing quietly wrong types.

| `.zfa.json` shape | Result |
| --- | --- |
| no `graphql` key | default mapper |
| `graphql` not an object | `FormatException` |
| no `scalarMap` key | default mapper |
| `scalarMap` not an object | `FormatException` |
| `scalarMap: {"Money": 3}` | `FormatException` mentioning `Money` |
| `scalarMap: {"Money": "int"}` | `Money` → `int` |

Sources: [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L26-L58), [type_mapper_test.dart](test/graphql/mapping/type_mapper_test.dart#L137-L186)

## Identifier Naming: `DartTypeNamer`

Where `TypeMapper` handles types, **DartTypeNamer handles identifiers**, and it exists because GraphQL names are not required to be legal or safe Dart identifiers. Fields become camelCase and class names become PascalCase, both derived from a shared `_split` that replaces every non-alphanumeric run with `_` before segmenting — so `snake_case`, `kebab-case`, `SCREAMING_CASE` and `PascalCase` all normalise identically. Two documented escape conventions keep the output compilable: a field colliding with a Dart keyword or built-in type identifier is prefixed with `_$` (`class` → `_$class`), and a class name colliding with a built-in Dart type is suffixed with `$` (`int` → `Int$`). Both escapes produce valid Dart that cannot collide with language constructs, and both are asserted in the namer's test suite.

| Input | `fieldName` | `className` | Rule |
| --- | --- | --- | --- |
| `order_items` | `orderItems` | `OrderItems` | segment + case |
| `product-url` | `productUrl` | — | non-alphanumeric split |
| `SKU` | `sku` | — | ALL-CAPS lowercases entirely |
| `ORDER_ITEMS` | `orderItems` | `OrderItems` | ALL-CAPS segments normalise |
| `class` | `_$class` | — | keyword escape |
| `string` | — | `String$` | built-in collision escape |

Acronym handling is the subtle part: `_lowerFirst` lowercases an ALL-CAPS segment wholesale rather than only its first character, and `_upperFirst` normalises `ORDER` to `Order`. This is why `SKU` becomes `sku` and not `sKU`, and why `ORDER_ITEMS` becomes `OrderItems` rather than `ORDERITEMS`.
Sources: [dart_type_namer.dart](lib/src/graphql/mapping/dart_type_namer.dart#L1-L13), [dart_type_namer.dart](lib/src/graphql/mapping/dart_type_namer.dart#L114-L169), [dart_type_namer_test.dart](test/graphql/mapping/dart_type_namer_test.dart#L5-L34)

`TypeMapper` re-exports the namer as static members — `TypeMapper.fieldName` and `TypeMapper.className` are thin delegates — so call sites need only one import. Enum values get their own static, `TypeMapper.enumValue`, which lowercases and camel-cases `SCREAMING_SNAKE_CASE` (`SHIPPING_DELAY` → `shippingDelay`) without consulting the reserved-word sets, since enum members are not exposed to the same collision surface as fields.
Sources: [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L93-L114)

## Two Parallel Paths: `dartType` Versus `mapType`

The codebase contains **two independent implementations of GraphQL-to-Dart type mapping**, and knowing which one is in play prevents real bugs. The `dartType` getter on each `GraphQLType` subclass is a self-contained, string-based mapping used by the type model itself; `TypeMapper.mapType` is the configurable, recursion-based mapping used by the emitters. They agree on built-in scalars and wrapper behaviour but diverge in two verifiable ways: an unconfigured custom scalar becomes `dynamic?` under `dartType` and `String?` under `mapType`, and `dartType` has no notion of `typeOverrides` or `customScalars` at all. The non-null wrapper's `dartType` is also implemented by string surgery — stripping a trailing `?` — rather than by structural recursion.

| Aspect | `GraphQLType.dartType` | `TypeMapper.mapType` |
| --- | --- | --- |
| Custom scalar, unconfigured | `dynamic?` | `String?` |
| `typeOverrides` honoured | no | yes |
| `customScalars` honoured | no | yes |
| Non-null handling | strip trailing `?` | structural recursion |
| Primary consumer | the type model / tests | the Zorphy emitters |

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L54-L64), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L182-L187), [graphql_type_test.dart](test/graphql/types/graphql_type_test.dart#L5-L17)

## Where the Mapped Strings Land

The emitters consume both halves of the mapping together: `TypeMapper.className` and `TypeMapper.fieldName` produce the identifiers, while `typeMapper.mapType` produces each field's type string. A final pass, `_zorphyType`, rewrites composite references to the generated symbols — object, input and interface references gain a single `$` prefix, union references gain `$$` — by string replacement on the *inner* type name, which preserves surrounding list and nullability structure untouched. The union emitter applies the same namer to build variant class names (`$<Union>$<Member>`) and redirecting factory names, which is why a member named `product` yields the factory `$$SearchResult.product` returning `$SearchResult$Product`.
Sources: [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L20-L56), [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L98-L111), [graphql_union_emitter.dart](lib/src/graphql/codegen/graphql_union_emitter.dart#L81-L107)

## Where to Go Next

With the mapping layer understood, the natural continuation is [GraphQL Code Emission and Schema Diffing](19-graphql-code-emission-and-schema-diffing), which follows these type strings into the emitted libraries and shows how the same wrapper model drives breaking-change detection. For the upstream half of the pipeline — how an introspection response becomes the wrapper chains mapped here — read [Schema Parsing, Introspection, and SDL Printing](17-schema-parsing-introspection-and-sdl-printing). Readers who want the surrounding generation contract should see [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out), and the discipline that keeps this mapping byte-stable across runs is described in [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline).