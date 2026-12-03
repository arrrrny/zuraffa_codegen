The GraphQL toolchain in `zuraffa_codegen` is a **one-way compiler**: a normalized schema model goes in, and two very different artifacts come out — executable Dart contracts annotated for the zorphy code generator, and a classified list of breaking changes. This page documents those two consumers: the **v8 Zorphy emitters** (`GraphqlEntityEmitter`, `GraphqlUnionEmitter`, and the `ErrorMappingConfig` that bridges union error variants to the kernel's `AppFailure` taxonomy) and the **schema differ** (`SchemaDiffer`), which compares two schema versions and decides which changes break consumers. Both read the exact same wrapper-preserving type model introduced upstream, so nullability and list structure survive the trip from introspection JSON to emitted Dart and into every diff verdict.

Sources: [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L7-L13), [graphql_union_emitter.dart](lib/src/graphql/codegen/graphql_union_emitter.dart#L8-L14), [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L1-L13)

## Two Consumers, One Model

Everything on this page hangs off a single architectural fact: the emitters and the differ are **sibling consumers of the same `GraphQLSchema`**, never of each other. The schema parser (covered in [Schema Parsing, Introspection, and SDL Printing](17-schema-parsing-introspection-and-sdl-printing)) normalizes introspection JSON into the type model; the type mapper (covered in [Type Mapping and Dart Type Naming](18-type-mapping-and-dart-type-naming)) turns each type *position* into a Dart type string; and from there the flow forks. The emitters turn types into `package:code_builder` `Library` objects that render to Dart source, while the differ turns a *pair* of schemas into a `SchemaDiff` whose `hasBreaking` flag is the exit-code input for the CLI's diff command.

```mermaid
flowchart TD
    M[(GraphQLSchema<br/>normalized model)] --> TM[TypeMapper<br/>mapType / className / fieldName]
    TM --> EE[GraphqlEntityEmitter<br/>OBJECT + INPUT_OBJECT]
    TM --> UE[GraphqlUnionEmitter<br/>UNION]
    CFG[ErrorMappingConfig<br/>.zfa.json graphql.errorMapping] --> EM[AppFailure expressions<br/>via code_builder]
    EE --> LIB[code_builder Library]
    UE --> LIB
    LIB --> DE[DartEmitter<br/>byte-deterministic source]
    M --> SD[SchemaDiffer.diff<br/>old vs new]
    SD --> DIFF[SchemaDiff<br/>changes + hasBreaking]
    DIFF --> EC[exit code 1 on breaking<br/>0 otherwise]
```

The critical design property is that **no emitter ever writes a string by hand**. Every construct — classes, annotations, constructors, redirecting factories, even the `AppFailure` expressions — is built from `code_builder` builders and rendered through `DartEmitter`, which is the same determinism discipline the rest of the generator follows (see [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting)). The differ is pure computation: it consumes the model and produces data, with the SDL printer's `renderType` reused to render the `was 'X', now 'Y'` detail strings.

Sources: [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L1-L18), [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L114-L155), [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L109-L115)

## The Entity Emitter: OBJECT and INPUT_OBJECT → Zorphy Contracts

`GraphqlEntityEmitter` has exactly two public methods, and the mapping from GraphQL kind to emitted shape is deliberately minimal. A GraphQL **`OBJECT`** becomes an `@ZorphyEntity(principalKey: #id)` abstract contract named `$<Type>`; a GraphQL **`INPUT_OBJECT`** becomes an `@ZorphyValue` DTO with the same `$<Type>` naming. The `$` prefix is the generated-symbol convention: zorphy's own builder generates the concrete classes, `fromJson`/`toJson`, and identity from these annotations, so the emitter's entire job is to declare the *shape* — nothing more.

| GraphQL input | Emitted Dart | Annotation | Notes |
|---|---|---|---|
| `OBJECT` | `abstract class $Product` | `@ZorphyEntity(principalKey: #id)` | deprecated fields skipped |
| `INPUT_OBJECT` | `abstract class $ProductOptions` | `@ZorphyValue()` | all input fields emitted |
| Field type `Product` / `Category` | `$Product?` / `$Category?` | — | composite refs rewritten to generated symbols |
| Field type `OrderResult` (union) | `$$OrderResult?` | — | union refs rewritten to the `$$` root |
| Scalars, enums, lists | unchanged | — | nullability and `List<…>` preserved |

Three implementation details carry the weight. First, **deprecated fields are filtered at emission time** — `emitObject` guards each field with `if (!field.isDeprecated)`, so a `@deprecated` GraphQL field simply never appears in the contract. Second, the constructor is `constant` with **named `toThis` parameters** whose `required` flag mirrors the GraphQL non-null wrapper, and every field is `final` — the emitted class is an immutable descriptor, not a mutable DTO. Third, the static `_zorphyType` pass rewrites composite references *after* `TypeMapper.mapType` has produced the base string: object, input, and interface references get a single `$` prefix, union references get `$$`, and scalars/enums/lists pass through untouched, which is why `List<$Review?>?` survives intact.

Sources: [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L20-L56), [graphql_entity_emitter.dart](lib/src/graphql/codegen/graphql_entity_emitter.dart#L58-L111), [graphql_entity_emitter_test.dart](test/graphql/codegen/graphql_entity_emitter_test.dart#L41-L61)

The test suite pins each of these behaviors independently: the contract shape and requiredness (`required this.id` present, `required this.rating` absent), the deprecation filter (a `legacy` field leaves no trace in the output), the input-object DTO (`@ZorphyValue` and never `@ZorphyEntity`), and the union-reference rewrite (`final $$OrderResult? result;`). The integration test additionally proves the emitter works off a *parsed* schema rather than hand-built model instances, closing the loop from introspection JSON to emitted source.

Sources: [graphql_entity_emitter_test.dart](test/graphql/codegen/graphql_entity_emitter_test.dart#L63-L129), [schema_diff_and_emitter_test.dart](test/graphql/schema_diff_and_emitter_test.dart#L197-L209)

## The Union Emitter: Sealed Hierarchies with `__typename` Dispatch

`GraphqlUnionEmitter` turns a GraphQL **`UNION`** into a three-part sealed hierarchy, all in one `Library`. The root is an `@ZorphyUnion` abstract class named `$$<Union>`; each member type gets a `@ZorphyValue` wrapper variant named `$<Union>$<Member>` that `implements` the root and carries the member entity in a `final` field; and the root is wired to its variants with **redirecting factories** of the exact form `factory $$Result.member($Member m) = $Result$Member;`. The variant naming is computed by stripping the root's leading `$` and appending one generated-symbol `$` plus the member class name, so `$$RenameProductResult` yields variants like `$RenameProductResult$Product`.

```mermaid
flowchart LR
    U[GraphQL UNION<br/>RenameProductResult] --> R["$$RenameProductResult<br/>@ZorphyUnion"]
    R -->|redirecting factory| V1["$RenameProductResult$Product<br/>@ZorphyValue"]
    R -->|redirecting factory| V2["$RenameProductResult$ProductRenamed<br/>@ZorphyValue"]
    V1 -->|implements| R
    V2 -->|implements| R
    R -->|factory fromJson| J{"json['__typename']"}
    J -->|'Product'| V1
    J -->|'ProductRenamed'| V2
    J -->|null| E1[ArgumentError:<br/>Missing __typename]
    J -->|other| E2[ArgumentError:<br/>Unknown __typename]
```

The second constructor on the root is the runtime seam: a `fromJson` factory that reads `json['__typename']`, throws `ArgumentError('Missing __typename in union JSON')` when it is absent, switches over the member names, and delegates to each variant's own `fromJson` — falling through to `ArgumentError('Unknown __typename: …')` for anything unrecognized. Note that the `fromJson` body is emitted as `Code(...)` statements inside a `Block` rather than a hand-assembled string, keeping the whole library within the `code_builder`-only rule. The emitter's tests verify all three layers: the root annotation and `const` constructor, the redirecting factories and `@ZorphyValue` variants with their `final` member fields, and the `__typename` dispatch including both failure modes.

Sources: [graphql_union_emitter.dart](lib/src/graphql/codegen/graphql_union_emitter.dart#L22-L42), [graphql_union_emitter.dart](lib/src/graphql/codegen/graphql_union_emitter.dart#L44-L138), [graphql_union_emitter_test.dart](test/graphql/codegen/graphql_union_emitter_test.dart#L13-L75)

## Error Variant Mapping: The `AppFailure` Bridge

Union-typed mutation results are the GraphQL community's standard error pattern, and `ErrorMappingConfig` is the configuration object that classifies each union variant as either a **success** variant or one of the kernel's failure categories. It parses the `graphql.errorMapping` section of `.zfa.json` into two layers — `global` (error type name → category) and `perOperation` (field name → error type name → category) — and its resolution order in `getCategory` is strict: **per-operation override first, then the global map, then the `*Error` wildcard for `Error`-suffixed names, then `unknown` for error-suffixed names and `success` for everything else**. A variant is an error if and only if its resolved category is not `success`.

| Category | `AppFailure` factory | Semantics |
|---|---|---|
| `business` / `validation` | `AppFailure.boundaryViolation` | caller-fixable domain rule break |
| `session` | `AppFailure.policyDenied` | authentication/authorization failure |
| `network` | `AppFailure.network` | transport-level failure |
| `unknown` (and any other) | `AppFailure.unexpected` | unclassified error |

`toFailureCode` is where the config becomes code: it resolves the category, selects the factory, and emits `AppFailure.<factory>(message: …, code: '<ErrorTypeName>')` — **the GraphQL error type name is preserved as the failure's `code`** so callers can distinguish `InsufficientStockError` from `NegativeQuantityError` at runtime, and the error name doubles as the message when none is supplied. Like everything else in the codegen path, the expression is built with `refer(...).property(...).call(...)` and rendered by `code_builder`, never a hand-built string. The config's 12 tests cover the full resolution ladder, the wildcard fallback, the `isError` predicate, and every category-to-factory mapping.

Sources: [error_mapping_config.dart](lib/src/graphql/codegen/error_mapping_config.dart#L5-L31), [error_mapping_config.dart](lib/src/graphql/codegen/error_mapping_config.dart#L84-L141), [error_mapping_config_test.dart](test/graphql/codegen/error_mapping_config_test.dart#L25-L134)

## The Schema Differ: Classifying Every Change

`SchemaDiffer.diff(oldSchema, newSchema)` is a static, side-effect-free function that returns a `SchemaDiff` — an ordered list of `SchemaChange` objects plus the `hasBreaking` convenience flag. Each change carries a **severity** (`breaking` or `nonBreaking`), a **kind** (one of twelve `ChangeKind` values), the owning `typeName`, an optional `fieldName` for field/enum-value/union-member granularity, and an optional `detail` string rendering the old and new type syntax. The classification table is the differ's entire contract:

| Change | Kind | Severity |
|---|---|---|
| Type removed | `typeRemoved` | **breaking** |
| Type added | `typeAdded` | non-breaking |
| Type changed kind (e.g. object → enum) | `typeKindChanged` | **breaking** |
| Field removed | `fieldRemoved` | **breaking** |
| Required (non-null) field added | `requiredFieldAdded` | **breaking** |
| Optional (nullable) field added | `optionalFieldAdded` | non-breaking |
| Nullability changed (`Int` → `Int!`) | `nullabilityChanged` | **breaking** |
| Field base type changed (`Money` → `Money2`) | `fieldTypeChanged` | **breaking** |
| Enum value removed / added | `enumValueRemoved` / `enumValueAdded` | **breaking** / non-breaking |
| Union member removed / added | `unionMemberRemoved` / `unionMemberAdded` | **breaking** / non-breaking |

The algorithm runs in three sweeps over the old schema's type map: first removals (any old type absent from the new schema is `typeRemoved`), then additions (any new type absent from the old is `typeAdded`), then a per-type `_diffType` for the intersection. `_diffType` handles enums and unions structurally, flags a `runtimeType` mismatch as `typeKindChanged` and **returns early** (a kind change makes field comparison meaningless), and otherwise normalizes both sides through `_fieldsOf` — which maps input-object fields onto the same `GraphQLField` shape as object/interface fields, so **input objects are diffed exactly like object fields**. The library's own doc comment pins the operational contract: `zfa graphql diff` maps `SchemaDiff.hasBreaking` to exit code 1, and 0 otherwise.

Sources: [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L18-L112), [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L114-L194), [schema_diff_test.dart](test/graphql/diff/schema_diff_test.dart#L318-L337)

## Inside `_diffFields`: Nullability Versus Base Type

The subtlest logic in the differ is the field-level comparison, because GraphQL's type syntax overloads one character (`!`) to mean two different things. `_diffFields` first diffs field *presence* by name (removals are breaking), then classifies additions by whether the new field's type `isNonNull` — a required addition breaks, a nullable one does not, with the rendered type stored as `detail`. For fields present on both sides, it renders both types with `SdlPrinter.renderType` and skips equal renderings entirely; when they differ, it calls `_stripNonNull` on both and compares the results. If the stripped forms are **equal**, only the `!` markers moved and the change is `nullabilityChanged`; if they differ, the base type itself changed and the change is `fieldTypeChanged`. `_stripNonNull` recurses through `GraphQLNonNullType` and rebuilds `GraphQLListType` as `[…]`, so `Money!` and `Money` compare equal while `Money` and `Int` do not — and `[String!]` versus `[Int]` correctly reports a base-type change, not a nullability one.

```mermaid
flowchart TD
    A[Field on both sides] --> B{renderType equal?}
    B -- yes --> S[skip — no change]
    B -- no --> C{_stripNonNull equal?}
    C -- yes --> N[nullabilityChanged<br/>breaking]
    C -- no --> T[fieldTypeChanged<br/>breaking]
```

Sources: [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L258-L338), [sdl_printer.dart](lib/src/graphql/sdl/sdl_printer.dart#L109-L115)

## Determinism, `describe()`, and the Diff Workflow

Two properties make the differ safe to wire into automation. The first is **determinism**: the change list is built by iterating `Map` keys in insertion order (the schema's declaration order), and the test suite proves it by diffing the same pair twice and asserting the described lines are identical. The second is `SchemaChange.describe()`, which renders the pinned human-readable line — `[breaking]` or `[non-breaking]` prefix, then a kind-specific message with the `Type.field` locus and the `detail` parenthetical — and the tests pin every one of those strings verbatim, so the CLI's output is a stable contract rather than a formatting accident.

The differ's operational context is the **pull → mutate → re-pull → diff** workflow enabled by the schema cache: each successful pull rotates the previous JSON to `<name>.schema.prev.json`, so `readPrevious` returns the prior version and `SchemaDiffer.diff(previous, current)` compares the two most recent pulls without any manual file juggling (see [Schema Parsing, Introspection, and SDL Printing](17-schema-parsing-introspection-and-sdl-printing) for the cache's persistence model).

Sources: [schema_diff.dart](lib/src/graphql/diff/schema_diff.dart#L61-L103), [schema_diff_test.dart](test/graphql/diff/schema_diff_test.dart#L192-L296), [schema_cache.dart](lib/src/graphql/cache/schema_cache.dart#L37-L48)

## Test Coverage and the Mutation Gate

The GraphQL subsystem is one of the few areas with a **dedicated mutation-testing scope**. `mutation-graphql.config.xml` covers all nine subdirectories of `lib/src/graphql/**` — including `codegen/` and `diff/` — runs `dart test test/graphql/` as the test command, and sets `failure="100"` so the gate exits non-zero unless the kill rate is exactly 100% (a timeout is explicitly not a kill). The companion rules file pins the operator set to the repo's canonical four — `==`↔`!=` and `true`↔`false` with word-boundary regexes — and is passed via `--rules` so the builtin rule set stays off.

| Test file | Under test | Cases |
|---|---|---|
| `graphql_entity_emitter_test.dart` | `GraphqlEntityEmitter` | 4 |
| `graphql_union_emitter_test.dart` | `GraphqlUnionEmitter` | 3 |
| `error_mapping_config_test.dart` | `ErrorMappingConfig` | 12 |
| `schema_diff_test.dart` | `SchemaDiffer` | 9 |
| `schema_diff_and_emitter_test.dart` | parsed-schema integration | 5 |

The integration file is the architectural keystone: it builds one introspection envelope, parses it, and then drives *both* the differ (field removal is breaking, re-adding is not; dropping a union member is a breaking `unionMemberRemoved`) and the emitters (`@ZorphyEntity` contract from the parsed `Product`; `@ZorphyUnion` hierarchy from the parsed union) — proving the two consumers really do read one representation.

Sources: [mutation-graphql.config.xml](mutation-graphql.config.xml#L1-L32), [mutation-graphql.rules.xml](mutation-graphql.rules.xml#L1-L26), [schema_diff_and_emitter_test.dart](test/graphql/schema_diff_and_emitter_test.dart#L139-L195)

## Where to Go Next

With emission and diffing understood, the natural next step is the runtime-facing consumer of the generated contracts: [The MCP Catalog Server and JSON-RPC Tool Surface](20-the-mcp-catalog-server-and-json-rpc-tool-surface) shows how agents discover the generated symbol set, while [The X-Ray VM Service Bridge for Live Introspection](21-the-x-ray-vm-service-bridge-for-live-introspection) inspects the running result. For the assurance machinery behind the GraphQL mutation scope, continue to [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate), and for the byte-determinism discipline the emitters inherit, see [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline). Upstream prerequisites remain [Schema Parsing, Introspection, and SDL Printing](17-schema-parsing-introspection-and-sdl-printing) and [Type Mapping and Dart Type Naming](18-type-mapping-and-dart-type-naming).