Once an introspection response has been normalized into the strongly typed `GraphQLSchema` model, the final half of the GraphQL-to-Dart pipeline transforms that model into four distinct outputs: **Dart type strings and identifier names**, **Zorphy abstract contracts and union hierarchies**, **breaking-change diff reports**, and **canonical GraphQL SDL documents**. Every stage in this layer is strictly deterministic, preserves wrapper structure (`GraphQLListType` and `GraphQLNonNullType`) without lossy flattening, and builds output through `package:code_builder` or `List<String>` joins rather than ad-hoc string mutation.

Sources: [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L1-L47), [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L1-L12)

## Pipeline Architecture and Data Flow

The mapping, emission, diffing, and SDL printing modules share a single canonical type representation (`GraphQLType` and its subtypes) and compose cleanly with schema caching and CLI verification gates. `TypeMapper` acts as the foundational translation layer consumed by both contract emitters (`GraphqlEntityEmitter` and `GraphqlUnionEmitter`), while `SdlPrinter.renderType` is shared between standalone SDL generation and `SchemaDiffer` when rendering field type transition details.

```mermaid
graph TD
    Schema[GraphQLSchema Model] --> TypeMapper[TypeMapper & DartTypeNamer]
    Schema --> EntityEmitter[GraphqlEntityEmitter]
    Schema --> UnionEmitter[GraphqlUnionEmitter]
    Schema --> SdlPrinter[SdlPrinter]
    Schema --> SchemaDiffer[SchemaDiffer]

    Config[.zfa.json Config] -->|graphql.scalarMap| TypeMapper
    Config -->|graphql.errorMapping| ErrorConfig[ErrorMappingConfig]

    TypeMapper -->|Dart Type Strings & Names| EntityEmitter
    TypeMapper -->|Dart Type Strings & Names| UnionEmitter

    EntityEmitter -->|@ZorphyEntity / @ZorphyValue Libraries| CodeBuilder[code_builder Library]
    UnionEmitter -->|@ZorphyUnion / @ZorphyValue Libraries| CodeBuilder
    ErrorConfig -->|AppFailure Expressions| CodeBuilder

    SdlPrinter -->|Static renderType| SchemaDiffer
    SchemaDiffer -->|SchemaDiff Changes & Exit Code 1/0| CLI[CLI / Verification Gate]
    SdlPrinter -->|Deterministic SDL String| Cache[SchemaCache .schema.graphql]
```

Sources: [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L1-L20), [graphql_union_emitter.dart](lib/src/graphql/codegen/graphql_union_emitter.dart#L1-L22), [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L114-L155), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L37-L60)

## Type Mapping and Identifier Transformation

Type mapping bridges GraphQL's type system and Dart's static type system across two orthogonal concerns: **structural type resolution** (mapping named types, scalars, lists, and non-null wrappers to Dart type strings) and **lexical identifier normalization** (converting GraphQL names into valid, collision-free Dart field, class, and enum member identifiers).

### Structural Type Resolution (`TypeMapper`)

`TypeMapper.mapType` recursively translates a `GraphQLType` tree into a Dart type string while preserving exact nullability at every nesting level. When encountering a `GraphQLNonNullType`, `_mapNonNull` unwraps the outer `!` and recurses into `ofType`; when encountering a `GraphQLListType` inside a nullable position, `mapType` emits `List<${mapType(type.ofType)}>?`, preserving both outer list nullability (`?` after `>`) and inner element nullability. Named types are resolved by `_namedBase` and `_mapScalarName` using a strict three-tier precedence hierarchy: `typeOverrides` take highest priority across any named type, followed by `customScalars` (loaded from `graphql.scalarMap` in `.zfa.json` via `TypeMapper.fromZfaConfig`), followed by built-in scalar mappings and composite type names.

| GraphQL Declaration | `TypeMapper.mapType` Output | Rule Applied |
| :--- | :--- | :--- |
| `String` / `ID` | `String?` | Built-in scalar (`String` or `ID` $\rightarrow$ `String`) + nullable suffix |
| `Int!` | `int` | Built-in scalar (`Int` $\rightarrow$ `int`), non-null wrapper strips `?` |
| `Float` | `double?` | Built-in scalar (`Float` $\rightarrow$ `double`) + nullable suffix |
| `Boolean!` | `bool` | Built-in scalar (`Boolean` $\rightarrow$ `bool`), non-null wrapper strips `?` |
| `DateTime` | `DateTime?` | Built-in temporal scalar (`DateTime`) + nullable suffix |
| `Money` (unmapped) | `String?` | Fallback for unknown custom scalars without `scalarMap` entry |
| `Money` (`scalarMap: {"Money": "int"}`) | `int?` | Configured `customScalars` override |
| `[String]` | `List<String?>?` | Nullable list of nullable elements |
| `[String!]!` | `List<String>` | Non-null list of non-null elements |
| `[String]!` | `List<String?>` | Non-null list of nullable elements |
| `Product` | `Product?` | Named composite types (`OBJECT`, `INPUT_OBJECT`, `UNION`, `ENUM_`, `INTERFACE_`) map to `name?` |

Sources: [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L13-L91), [graphql_type.dart](lib/src/graphql/types/graphql_type.dart#L49-L65), [type_mapper_test.dart](test/graphql/mapping/type_mapper_test.dart#L6-L149)

### Configuration Loading and Fail-Loud Validation

`TypeMapper.fromZfaConfig` extracts scalar mappings from the `graphql.scalarMap` object inside `.zfa.json`. Rather than silently ignoring malformed configuration, it throws a descriptive `FormatException` if the `graphql` section is not a JSON object, if `scalarMap` is not a JSON object, or if any key in `scalarMap` maps to a non-string value. This ensures that configuration drift is caught at startup rather than producing unexpected runtime types.

Sources: [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L26-L58), [type_mapper_test.dart](test/graphql/mapping/type_mapper_test.dart#L151-L187)

### Lexical Normalization and Keyword Escaping (`DartTypeNamer`)

`DartTypeNamer` enforces deterministic casing transformations and prevents generated Dart code from colliding with language keywords or built-in type identifiers. `TypeMapper` exposes three static entry points—`fieldName`, `className`, and `enumValue`—that delegate directly to `DartTypeNamer`. Field names convert `snake_case`, `kebab-case`, and `SCREAMING_CASE` into `camelCase` (lowercasing all-uppercase acronym segments such as `SKU` $\rightarrow$ `sku`), and prefix any collision with Dart keywords or lowercase built-in type identifiers (`abstract`, `class`, `int`, `double`, `num`, `bool`, `string`, `list`, `map`, `set`, `void`, etc.) with `_$`. Class names convert delimited or lowercase segments into `PascalCase` and suffix any collision with PascalCase built-in Dart types (`String`, `Int`, `Double`, `Num`, `Bool`, `Dynamic`, `List`, `Map`, `Set`, `Object`, `Null`, `Function`, `Void`) with `$`. Enum values convert `SCREAMING_SNAKE_CASE` into `camelCase`.

| Input GraphQL Name | `fieldName` Output | `className` Output | `enumValue` Output |
| :--- | :--- | :--- | :--- |
| `order_items` | `orderItems` | `OrderItems` | `orderItems` |
| `ORDER_ITEMS` | `orderItems` | `OrderItems` | `orderItems` |
| `product-url` | `productUrl` | `ProductUrl` | `producturl` |
| `SKU` | `sku` | `Sku` | `sku` |
| `class` / `int` / `list` | `_$class` / `_$int` / `_$list` | `Class` / `Int` / `List` | `class` / `int` / `list` |
| `string` / `int` / `function` | `string` / `int` / `function` | `String$` / `Int$` / `Function$` | `string` / `int` / `function` |
| `SHIPPING_DELAY` | `shippingDelay` | `ShippingDelay` | `shippingDelay` |

Sources: [dart_type_namer.dart](lib/src/graphql/mapping/dart_type_namer.dart#L1-L169), [type_mapper.dart](lib/src/graphql/mapping/type_mapper.dart#L93-L115), [dart_type_namer_test.dart](test/graphql/mapping/dart_type_namer_test.dart#L5-L35)

## Contract Emission: Entities, Input DTOs, Unions, and Error Mapping

Contract emission translates `GraphQLObjectType`, `GraphQLInputObjectType`, and `GraphQLUnionType` definitions into abstract Dart classes annotated with Zorphy v8 macros (`@ZorphyEntity`, `@ZorphyValue`, `@ZorphyUnion`). All emitted libraries and expressions are constructed via `package:code_builder` referencing canonical package URIs from `SpecUrls`, leaving concrete class expansion, JSON serialization (`fromJson`/`toJson`), and identity generation to the downstream Layer 3 Zorphy builder.

### Object and Input Object Contracts (`GraphqlEntityEmitter`)

`GraphqlEntityEmitter.emitObject` transforms a GraphQL `OBJECT` into an abstract class named `$<Type>` annotated with `@ZorphyEntity(principalKey: #id)`, while `emitInput` transforms a GraphQL `INPUT_OBJECT` into an abstract class named `$<Type>` annotated with `@ZorphyValue`. Both methods generate a `const` constructor with named parameters (`required this.<field>` when `field.type.isNonNull` is true, optional `this.<field>` otherwise) and corresponding `final` fields. For `OBJECT` types, any field marked `isDeprecated: true` in the schema is omitted from the emitted contract. Composite field types are rewritten by `_zorphyType` so that `GraphQLObjectType`, `GraphQLInputObjectType`, and `GraphQLInterfaceType` references point to `$<Type>`, while `GraphQLUnionType` references point to `$$<Union>`, preserving all surrounding `List<...>?` and nullability markers.

```dart
// Emitted by GraphqlEntityEmitter.emitObject for GraphQL type Product:
@ZorphyEntity(principalKey: #id)
abstract class $Product {
  const $Product({
    required this.id,
    required this.title,
    this.rating,
    this.tags,
    this.category,
  });

  final String id;
  final String title;
  final double? rating;
  final List<String>? tags;
  final $Category? category;
}
```

Sources: [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L7-L112), [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L12-L20), [graphql_entity_emitter_test.dart](test/graphql/codegen/graphql_entity_emitter_test.dart#L40-L130)

### Union Hierarchies (`GraphqlUnionEmitter`)

`GraphqlUnionEmitter.emit` translates a GraphQL `UNION` into a sealed-style abstract root class `$$<Union>` annotated with `@ZorphyUnion()`, accompanied by one `@ZorphyValue` wrapper variant class per member type (`$<Union>$<Member>`). Each variant implements `$$<Union>`, wraps a `final $<Member> <member>;` field via a `const` constructor (`const $<Union>$<Member>(this.<member>);`), and is wired to the root class through a redirecting factory constructor (`factory $$<Union>.<member>($<Member> <member>) = $<Union>$<Member>;`). The root class also emits `factory $$<Union>.fromJson(Map<String, dynamic> json)` that reads `json['__typename'] as String?`, throws `ArgumentError('Missing __typename in union JSON')` when absent, dispatches via a `switch` statement on the GraphQL member name to `$<Member>.fromJson(json)`, and throws `ArgumentError('Unknown __typename: $typename')` on unrecognized variants.

| GraphQL Union Element | Emitted Dart Construct | Annotation / Role |
| :--- | :--- | :--- |
| `union SearchResult = Product \| Order` | `abstract class $$SearchResult` | `@ZorphyUnion()` root with `const`, redirecting, and `fromJson` factories |
| Member `Product` on `$$SearchResult` | `factory $$SearchResult.product($Product product) = $SearchResult$Product;` | Redirecting constructor on `$$SearchResult` |
| Member `Product` wrapper | `abstract class $SearchResult$Product implements $$SearchResult` | `@ZorphyValue()` variant holding `final $Product product;` |
| `fromJson` dispatch | `case 'Product': return $$SearchResult.product($Product.fromJson(json));` | `__typename` polymorphic deserialization |

Sources: [graphql_union_emitter.dart](lib/src/graphql/codegen/graphql_union_emitter.dart#L8-L139), [graphql_union_emitter_test.dart](test/graphql/codegen/graphql_union_emitter_test.dart#L12-L76)

### Operation Error Mapping (`ErrorMappingConfig`)

When a GraphQL mutation returns a union of success payloads and typed error objects (for example, `InsufficientStockError` or `NegativeQuantityError`), `ErrorMappingConfig` classifies each union variant into an `AppFailure` category and emits the corresponding `code_builder` `Expression`. Configured in `.zfa.json` under `graphql.errorMapping.global` and `graphql.errorMapping.perOperation`, category resolution follows a strict precedence chain: per-operation overrides first, then global mappings, then the `*Error` wildcard pattern for unmapped names ending in `Error` (defaulting to `unknown`), and finally `success` for any unmapped variant whose name does not end in `Error`.

| Category / Mapping Match | `isError` Result | Emitted `AppFailure` Factory (`toFailureCode`) |
| :--- | :--- | :--- |
| `perOperation[op][type]` match | `true` (unless `'success'`) | Resolved via matched category |
| `global[type]` match | `true` (unless `'success'`) | Resolved via matched category |
| Unmapped `*Error` with `global['*Error']` | `true` | Resolved via wildcard category |
| `business` or `validation` | `true` | `AppFailure.boundaryViolation(message: ..., code: '<Type>')` |
| `session` | `true` | `AppFailure.policyDenied(message: ..., code: '<Type>')` |
| `network` | `true` | `AppFailure.network(message: ..., code: '<Type>')` |
| `unknown` or `success` passed to `toFailureCode` | `false` for `success` | `AppFailure.unexpected(message: ..., code: '<Type>')` |

Sources: [error_mapping_config.dart](lib/src/graphql/codegen/error_mapping_config.dart#L5-L142), [error_mapping_config_test.dart](test/graphql/codegen/error_mapping_config_test.dart#L24-L135)

## Schema Diffing and Breaking-Change Classification

`SchemaDiffer.diff` compares an `oldSchema` against a `newSchema` and produces a `SchemaDiff` containing an ordered list of `SchemaChange` records. The algorithm executes in three deterministic passes: first scanning `oldSchema.types` in declaration order for removed types, then scanning `newSchema.types` in declaration order for added types, and finally iterating shared types in `oldSchema` declaration order to inspect enum values, union members, type kind changes, and field-level differences.

### Change Taxonomy and Severity Rules

Every `SchemaChange` carries a `ChangeSeverity` (`breaking` or `nonBreaking`), a `ChangeKind`, the `typeName`, an optional `fieldName` (used for fields, enum values, and union members), and an optional `detail` string rendered via `SdlPrinter.renderType`. When a shared type changes its underlying `runtimeType` (for example, an `OBJECT` becoming an `ENUM_`), `typeKindChanged` is recorded as `breaking` and field comparison for that type is skipped. For object, interface, and input object types, `_fieldsOf` normalizes `GraphQLInputField` entries into `GraphQLField` pairs so input objects and output objects undergo identical field diffing.

| `ChangeKind` | `ChangeSeverity` | Trigger Condition | `detail` Content |
| :--- | :--- | :--- | :--- |
| `typeRemoved` | `breaking` | Named type present in `oldSchema`, absent in `newSchema` | `null` |
| `typeAdded` | `nonBreaking` | Named type present in `newSchema`, absent in `oldSchema` | `null` |
| `typeKindChanged` | `breaking` | Same type name changes `runtimeType` (e.g., Object $\rightarrow$ Enum) | `was <oldKind>, now <newKind>` |
| `fieldRemoved` | `breaking` | Field/input field present in `oldType`, absent in `newType` | `null` |
| `requiredFieldAdded` | `breaking` | New field added with `type.isNonNull == true` | Rendered SDL type (e.g., `String!`) |
| `optionalFieldAdded` | `nonBreaking` | New field added with `type.isNonNull == false` | Rendered SDL type (e.g., `String`) |
| `nullabilityChanged` | `breaking` | Existing field's non-null-stripped type is equal, raw type differs | `was '<old>', now '<new>'` |
| `fieldTypeChanged` | `breaking` | Existing field's underlying base/list type differs | `was '<old>', now '<new>'` |
| `enumValueRemoved` | `breaking` | Enum value in `oldType.values` missing from `newType.values` | `null` |
| `enumValueAdded` | `nonBreaking` | Enum value in `newType.values` missing from `oldType.values` | `null` |
| `unionMemberRemoved` | `breaking` | Member in `oldType.possibleTypes` missing from `newType` | `null` |
| `unionMemberAdded` | `nonBreaking` | Member in `newType.possibleTypes` missing from `oldType` | `null` |

Sources: [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L1-L180), [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L196-L339), [schema_diff_test.dart](test/graphql/diff/schema_diff_test.dart#L53-L338)

### CLI Gating and Human-Readable Output

`SchemaDiff.hasBreaking` evaluates to `true` whenever at least one change has `ChangeSeverity.breaking`, which `zfa graphql diff` maps directly to exit code `1` (and `0` when only non-breaking changes or no changes exist). Each `SchemaChange.describe()` formats a deterministic `[breaking]` or `[non-breaking]` diagnostic line—such as `[breaking] Nullability of 'Query.b' changed (was 'Int', now 'Int!')` or `[non-breaking] Optional field 'Query.d' was added (String)`—for direct consumption by CI pipelines and CLI operators.

Sources: [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L12-L13), [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L61-L112), [schema_diff_test.dart](test/graphql/diff/schema_diff_test.dart#L192-L296)

## Deterministic SDL Printing (`SdlPrinter`)

`SdlPrinter` renders a `GraphQLSchema` back into canonical GraphQL Schema Definition Language (SDL) text. To comply with the repository's `no_string_buffer_codegen` conformance rule, `printSchema()` accumulates lines in a `List<String>` and joins them with `\n`. The printer iterates `_schema.types.values` in declaration order, skipping any introspection types whose names start with `__` and omitting `scalar` declarations for the five built-in GraphQL scalars (`String`, `Boolean`, `Int`, `Float`, `ID`).

### SDL Emission Structure

If at least one of `queryTypeName`, `mutationTypeName`, or `subscriptionTypeName` is declared on `GraphQLSchema`, `_printSchemaHeader` emits a `schema { ... }` block containing only the declared root operations. Each type definition is then rendered according to its `GraphQLType` subtype, with 2-space indentation for members and inline argument lists `(arg: Type, ...)`. Type references are rendered recursively by the static method `SdlPrinter.renderType`, which wraps `GraphQLListType` in `[...]` and appends `!` for `GraphQLNonNullType` (producing canonical forms such as `[String!]!`).

```graphql
schema {
  query: Query
}

scalar Money

type Query {
  product: Product
  price: Money!
  orders(first: Int): [Order]
}

type Product implements Node & Priced {
  id: ID!
}

interface Node {
  id: ID!
}

union SearchResult = Product | Order

enum Currency {
  USD
  EUR
}

input ProductInput {
  limit: Int
}
```

Sources: [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L1-L116), [sdl_printer_test.dart](test/graphql/sdl/sdl_printer_test.dart#L67-L148), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L169-L200)

## Cross-References and Next Steps

Having examined how the normalized schema model is mapped to Dart types, emitted into Zorphy contracts and unions, diffed for breaking changes, and printed back to SDL, you can continue through the remaining pages in **Deep Dive → GraphQL to Dart Contracts** and **Verification and Trust**:

- **Previous Page**: [From Introspection JSON to a Typed Schema Model](21-from-introspection-json-to-a-typed-schema-model) — covers how raw JSON introspection payloads are parsed and normalized into `GraphQLSchema`.
- **Next in Deep Dive → Verification and Trust**: [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes) — details how emitted GraphQL contracts and Layer 2 references adhere to architectural boundary constraints.
- **Related Verification Page**: [Self-Host Verification: Re-Emission and Byte-Exact Diffing of Layer 3](25-self-host-verification-re-emission-and-byte-exact-diffing-of-layer-3) — explains how deterministic emission guarantees (including SDL and code_builder output) enable byte-exact verification.