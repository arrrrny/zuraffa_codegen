This page documents the single seam through which every v8 emitter learns what an entity *is*: the **`EntityDescriptor`** value object and the analyzer-backed pipeline that produces it. Understanding this contract is the difference between reading the emitter plugins as a family of pure functions and reading them as seven tangled programs — because each one is, in fact, a pure function of its descriptor inputs. We will trace the two-layer resolution from raw Dart source to a resolved descriptor, examine the fields the descriptor carries, and then map exactly how the DI, mock, cache, sync, strategy, sqlite, and state plugins consume it.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L1-L9), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L7)

## The Two-Layer Input Contract

The contract is deliberately split into two layers so that the expensive, analyzer-driven work happens **once** and the cheap, deterministic work happens **per plugin**. The first layer is `EntityIntrospection` — the raw, faithful reading of a parsed archetype declaration and its generated `<Entity>Fields` constants. The second layer is `EntityDescriptor` — the generator-facing value object that the plugins actually hold. The bridge between them is a single guarded factory, `EntityDescriptor.fromIntrospection`, which returns `null` for any archetype that is not `@ZorphyEntity`, letting a caller filter a mixed library of entities, values, unions, states, and intents.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L22-L33), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L38-L81)

```mermaid
flowchart TD
    A["Parsed Dart source<br/>(class + generated part)"] --> B["EntityFieldResolver.resolve / resolveAll"]
    B --> C["EntityIntrospection<br/>(archetype, principalKey, fields)"]
    C --> D{"archetype == entity?"}
    D -- "no" --> E["null (filtered out)"]
    D -- "yes" --> F["EntityDescriptor.fromIntrospection"]
    F --> G["EntityDescriptor<br/>(name, principalKey, fields)"]
    G --> H["DiPlugin / MockPlugin / CachePlugin<br/>SyncPlugin / StrategyPlugin<br/>SqlitePlugin / StatePlugin"]
```

The value of this split is stated in the descriptor's own library doc: the `EntityFieldResolver` turns a parsed archetype into a descriptor *once*, and the plugins build their `code_builder` specs from it, which keeps the input contract in one place (AGENTS.md rule 1) and makes each plugin a pure function of its input.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L1-L9), [AGENTS.md](AGENTS.md#L9-L11)

## Layer One: Reading Archetypes from Source

`EntityFieldResolver` is an `abstract final class` of static readers that introspect Zorphy v3 archetype declarations directly from source text — no legacy v2 `.zorphy.dart` files and no reflection. It recognizes exactly five archetypes through a fixed lookup table (`ZorphyEntity`, `ZorphyValue`, `ZorphyUnion`, `ZorphyState`, `ZorphyIntent`), reading the annotation on a class to name *what the class is*, then reading the generated `abstract final class <Entity>Fields` of `ZorphyField<T, V>` constants to recover each field.

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L1-L17), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L84-L91)

The two public entry points differ only in cardinality. `resolve` returns the first archetype found (or `null` when the library declares none), while `resolveAll` returns every archetype in declaration order. Both accept an optional `generatedSource` — a second compilation unit — so that an entity-only file still resolves its fields when the `<Entity>Fields` class lives in a separate generated part file (the v3 `build_to: source` layout).

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L93-L140)

### Recovering Fields and the `fieldsClassFound` Distinction

The `_fieldsOf` reader searches every supplied compilation unit for a class named `<Entity>Fields`, then walks its static `FieldDeclaration` members in declaration order. For each variable it recovers the field name verbatim, the value type `V` of `ZorphyField<T, V>`, and the RFC 6901 JSON pointer. A subtle but load-bearing detail is the returned `(fields, found)` tuple: `fieldsClassFound` distinguishes *"the generated part was not supplied / not found"* (`false`) from *"an entity that genuinely declares no fields"* (`true` with an empty list). Without that flag, a missing part file would be indistinguishable from a field-less entity.

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L55-L61), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L196-L233)

| `fieldsClassFound` | `fields` | Meaning |
| --- | --- | --- |
| `false` | empty | The `<Entity>Fields` part was not found — the caller must not assume the entity is field-less. |
| `true` | empty | The part was found and the entity genuinely declares no fields. |
| `true` | populated | Normal case: fields recovered in declaration order. |

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L196-L233), [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L199-L227)

Type recovery is intentionally tolerant of both idiomatic generated forms. The idiomatic output has no `const`/`new` keyword, so the initializer parses as a `MethodInvocation` rather than an `InstanceCreationExpression`; `_typeArgumentsOf` handles both. The second type argument is preserved through `AstNode.toSource`, so generics and nullability (`List<String>`, `String?`) survive intact rather than being flattened to `Object`.

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L235-L267), [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L116-L181)

### Annotation Readers

Three named arguments are read off the archetype annotation through a shared `_namedArg` helper: `principalKey` (a `SymbolLiteral` such as `#id`, stripped of its `#`), `replaySafe` (a `BooleanLiteral`, meaningful for intents), and `discriminator` (a `StringLiteral` defaulting to `'kind'` for unions). The clean entity name is recovered by stripping a leading `$` from the declared class name, matching zorphy's `$`-prefixed abstract-class convention.

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L142-L192)

## Layer Two: The `EntityDescriptor` Value Object

`EntityDescriptor` is a `const`-constructible value object with three stored fields — `name`, `principalKey`, and an unmodifiable `List<ResolvedField> fields` — plus a family of **derived getters** that centralize every name the emitters need. Rather than each plugin recomputing `"${name}Repository"` or snake-casing the name, the descriptor exposes `repositoryName`, `descriptorName`, `remoteDataSourceName`, `localDataSourceName`, `mockDataSourceName`, `mockDataName`, and `snakeName` as pure derivations. This is the concrete mechanism by which the input contract lives "in one place."

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L13-L63)

| Getter | Derivation | Example (`name == 'Product'`) |
| --- | --- | --- |
| `repositoryName` | `'${name}Repository'` | `ProductRepository` |
| `descriptorName` | `'$name.descriptor'` | `Product.descriptor` |
| `remoteDataSourceName` | `'Remote${name}DataSource'` | `RemoteProductDataSource` |
| `localDataSourceName` | `'Local${name}DataSource'` | `LocalProductDataSource` |
| `mockDataSourceName` | `'Mock${name}DataSource'` | `MockProductDataSource` |
| `mockDataName` | `'${name}MockData'` | `ProductMockData` |
| `snakeName` | snake_case of `name` | `product` |

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L44-L75), [entity_descriptor_test.dart](test/plugins/entity_descriptor_test.dart#L24-L40)

The `snakeName` derivation is a hand-rolled PascalCase-to-snake_case conversion that inserts an underscore before every interior uppercase code unit, so a multi-word entity like `OrderItem` becomes `order_item` — the file/module stem every emitter uses.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L62-L75), [entity_descriptor_test.dart](test/plugins/entity_descriptor_test.dart#L49-L53)

## The Kernel Input Contract in Practice

The "kernel input contract" is the discipline that a plugin's `plan` method is a **pure function** of its `List<EntityDescriptor>` inputs to a `GenerationPlan` of `FileOperation`s. The plugin never touches the analyzer and never writes to disk; it reads descriptors, assembles `code_builder` `Spec` fragments through the shared `emitter_support` helpers, and returns planned operations for the transaction to commit atomically. `emitter_support` states this contract explicitly: each plugin is a pure function of its `EntityDescriptor` inputs, and the actual Dart text is produced exclusively through `CodeBuilderFactory.emit` with zero `StringBuffer` (AGENTS.md rule 2).

Sources: [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L8), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L57), [AGENTS.md](AGENTS.md#L12-L12)

Every consumer declares `dependsOn => {Capability.entity}`, so the capability graph guarantees the entity layer is planned before any descriptor consumer runs. `DiPlugin` is the canonical example: for each descriptor it plans an `<entity>_module.dart` that registers `<Entity>.descriptor` in a `ZfaTypeRegistry` and binds `<Entity>Repository` to its data sources — all names drawn from the descriptor's getters, never recomputed.

Sources: [di_plugin.dart](lib/src/plugins/di/di_plugin.dart#L1-L14), [di_plugin.dart](lib/src/plugins/di/di_plugin.dart#L88-L128), [capability.dart](lib/src/core/plugin_system/capability.dart#L10-L11)

```mermaid
flowchart LR
    subgraph Producers
        R["EntityFieldResolver"]
        D["EntityDescriptor"]
    end
    subgraph Consumers["Descriptor consumers (dependsOn: entity)"]
        DI["DiPlugin"]
        MK["MockPlugin"]
        CA["CachePlugin"]
        SY["SyncPlugin"]
        ST["StrategyPlugin"]
        SQ["SqlitePlugin"]
        SP["StatePlugin"]
    end
    R --> D
    D --> DI
    D --> MK
    D --> CA
    D --> SY
    D --> ST
    D --> SQ
    D --> SP
```

The table below summarizes what each consumer extracts from the descriptor and the file it plans. Note that the plugins fall into two groups: those that read only the derived *names* (DI, mock, cache, sync, strategy) and those that also read the *fields* (sqlite, which emits one typed column accessor per `ResolvedField`).

| Plugin | Reads from descriptor | Plans |
| --- | --- | --- |
| `DiPlugin` | `name`, `descriptorName`, `repositoryName`, data-source names, `snakeName` | `lib/src/di/<entity>_module.dart` |
| `MockPlugin` | `name`, `mockDataSourceName`, `mockDataName`, `snakeName` | `data/datasources/mock_<entity>_data_source.dart` |
| `CachePlugin` | `name`, `snakeName` | `<entity>_cache_policy.dart` |
| `SyncPlugin` | `name`, `snakeName`, `<Entity>.descriptor.conflictingPaths` | `<entity>_sync_adapter.dart` |
| `StrategyPlugin` | `name`, `snakeName`, `<Entity>.descriptor.conflictingPaths` | `<entity>_sync_strategy.dart` |
| `SqlitePlugin` | `name`, `fields` (name + valueType), `snakeName` | `data/datasources/sqlite_<entity>_data_source.dart` |
| `StatePlugin` | entity type + `<Entity>.descriptor.principalKeyOf` (AOT-safe seam) | `@ZorphyState` domain/UI state roots |

Sources: [di_plugin.dart](lib/src/plugins/di/di_plugin.dart#L92-L106), [mock_plugin.dart](lib/src/plugins/mock/mock_plugin.dart#L48-L65), [sqlite_plugin.dart](lib/src/plugins/sqlite/sqlite_plugin.dart#L48-L60), [sync_plugin.dart](lib/src/plugins/sync/sync_plugin.dart#L1-L8), [strategy_plugin.dart](lib/src/plugins/strategy/strategy_plugin.dart#L1-L8), [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L44-L81)

The `StatePlugin` deserves a special note because it is where the descriptor's *runtime* counterpart appears. Its `bindEntity` reads the principal key through the generated `ZorphyEntityDescriptor` — the AOT-safe seam — rather than a `runtimeType` switch, so the same descriptor contract that names the module also drives state binding without reflection.

Sources: [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L44-L81)

## Determinism and the Evidence Standard

Because the descriptor is a `const` value object built from an ordered field list, and because every derived name is a pure string function, the contract is trivially deterministic: the same parsed source yields a byte-identical descriptor, and a byte-identical descriptor yields byte-identical emission. This is what lets the golden and `compiles-clean` tests pin the output — the descriptor is the fixed point that makes AGENTS.md rule 3 (deterministic output) achievable across seven independent plugins.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L13-L20), [AGENTS.md](AGENTS.md#L13-L14)

The contract is verified from both ends. `entity_field_resolver_v3_test.dart` pins the analyzer layer — archetype detection, field recovery, const-less initializers, rich generic/nullable types, and the `fieldsClassFound` distinction — while `entity_descriptor_test.dart` pins the value-object layer, asserting every derived name and the `null`-on-non-entity guard. Each consumer plugin then carries its own test that feeds a hand-built descriptor through `plan` and asserts on the emitted content.

Sources: [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L60-L114), [entity_descriptor_test.dart](test/plugins/entity_descriptor_test.dart#L22-L54), [di_plugin_test.dart](test/plugins/di/di_plugin_test.dart#L31-L56)

## Where to Go Next

The descriptor is the *input* half of the emitter story; the *output* half — how a `Spec` becomes formatted bytes — is covered separately. To see how the shared `code_builder` helpers and factories assemble the specs the plugins build on, continue to [Builder Factories and the Shared Pattern Library](12-builder-factories-and-the-shared-pattern-library). For the broader family of consumers and their individual responsibilities, read [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities). To understand the plugin/capability mechanics that make `dependsOn => {Capability.entity}` order the run, see [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out). Finally, the `entity` CLI subcommand that emits upcaster chains for a versioned entity is documented in [Driving the Generator with the zfa Command-Line Interface](4-driving-the-generator-with-the-zfa-command-line-interface).