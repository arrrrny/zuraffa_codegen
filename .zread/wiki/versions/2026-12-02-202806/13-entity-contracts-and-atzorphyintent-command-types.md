Entity contracts and `@ZorphyIntent` command types form the foundational domain vocabulary of the Zuraffa v8 architecture. Within the three-layer system, Layer 2 (`zuraffa_codegen`) does not execute domain logic or generate reflection-bound `.zorphy.dart` part files; instead, it deterministically emits clean, abstract Dart classes annotated with `@ZorphyEntity` and `@ZorphyIntent` from `package:zorphy_annotation`, while providing analyzer-based AST introspection to read those archetypes and their generated `<Entity>Fields` descriptors back into the code generation pipeline.

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L1-L7), [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L1-L8), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L1-L10)

## The V8 Contract Emission Model: Annotations In, Source Out

In Zuraffa v8, an entity contract is a plain annotated Dart library emitted under `lib/src/domain/entities/<snake_case>/<snake_case>.dart`. Rather than emitting legacy v2 `@Zorphy()` annotations or writing a `.zorphy.dart` part file directly, `EntityPlugin` produces abstract classes carrying v3 archetype annotations so that Zorphy's downstream build step generates the part file and field descriptors. Every entity is represented by an `EntitySpec` containing its class `name`, its `principalKey` symbol, a list of `PatternField` definitions, and an optional list of `IntentSpec` command declarations. Each `IntentSpec` defines a command class `name` and its own list of `PatternField` payload attributes, which `EntityPlugin` emits into the exact same library file alongside the entity class.

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L1-L53), [common_patterns.dart](lib/src/core/builder/patterns/common_patterns.dart#L12-L28)

When `EntityPlugin.plan(GenerationContext context)` executes, it remains strictly pure: it maps each `EntitySpec` to a `FileOperation.create` targeting the snake-cased path derived by `snakeCase(entity.name)` and formats the resulting `code_builder` `Library` via `CodeBuilderFactory.emit`. Because `snakeCase` handles both lowercase-to-uppercase word boundaries and trailing capitals in acronym runs deterministically, and `CodeBuilderFactory.emit` pipes output through `DartFormatter`, repeated invocations over the same `EntitySpec` list always produce byte-identical Dart source without locale or hash-order variance.

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L55-L85), [naming.dart](lib/src/core/builder/shared/naming.dart#L9-L25), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [entity_plugin_test.dart](test/plugins/entity/entity_plugin_test.dart#L36-L71)

The following diagram illustrates the flow from typed plugin specifications through `EntityPlugin`'s pure planning phase to the emitted annotated Dart contract and its downstream consumers:

```mermaid
graph TD
    subgraph SpecInputs["Typed Plugin Inputs"]
        ES["EntitySpec (name, principalKey, fields, intents)"]
        IS["IntentSpec (name, fields)"]
        PF["PatternField (name, type, assignment?)"]
    end

    EP["EntityPlugin.plan(context)"]
    NORM["snakeCase(entity.name)"]
    EMIT["CodeBuilderFactory.emit(Library)"]
    OUT["Emitted Contract File\nlib/src/domain/entities/&lt;entity&gt;/&lt;entity&gt;.dart"]

    subgraph EmittedClasses["Emitted Dart Source"]
        ZE["@ZorphyEntity(principalKey: #id)\nabstract class User"]
        ZI["@ZorphyIntent\nabstract class CreateUser"]
    end

    RSL["EntityFieldResolver.resolveAll()"]
    ED["EntityDescriptor.fromIntrospection()"]
    VPC["VpcFeature / VpcIntent"]
    XRAY["XrayVmBridge.dispatchIntent()"]

    ES --> EP
    IS --> ES
    PF --> ES
    PF --> IS
    EP --> NORM
    NORM --> EMIT
    EMIT --> OUT
    OUT --> ZE
    OUT --> ZI
    ZE --> RSL
    ZI --> RSL
    RSL --> ED
    ZI --> VPC
    ZI --> XRAY
```

## Structural Anatomy of Emitted Contracts and Command Types

`EntityPlugin._library(EntitySpec entity)` constructs a `code_builder` `Library` whose body contains the abstract entity class followed by each declared intent class in sequence. Both class shapes share an identical structural discipline: every field in `fields` becomes a `final` instance variable of its declared Dart `type` (`refer(field.type)` with `FieldModifier.final$`), and a generative constructor is attached whose required positional parameters use initializing formals (`toThis = true`). This guarantees that emitted contracts and commands are immutable value carriers with straightforward positional instantiation.

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L86-L137), [entity_plugin_test.dart](test/plugins/entity/entity_plugin_test.dart#L36-L60)

All annotation symbols emitted into the contract file resolve through `SpecUrls.zorphyAnnotation` (`package:zorphy_annotation/zorphy_annotation.dart`). Specifically, `@ZorphyEntity` receives a named argument `principalKey` bound to a Dart symbol literal `#<principalKey>` (for example, `@ZorphyEntity(principalKey: #id)`), whereas `@ZorphyIntent` is invoked without arguments by `EntityPlugin`. Centralizing the annotation URI in `SpecUrls` ensures that Layer 2 never hardcodes package paths across individual plugins and never references Layer 3 (`zuraffa` or `zuraffa_flutter`) inside the domain entity contract.

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L88-L112), [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L12-L33)

The table below summarizes the structural properties of `@ZorphyEntity` contracts versus `@ZorphyIntent` command types as produced by `EntityPlugin`:

| Property | `@ZorphyEntity` Contract | `@ZorphyIntent` Command Type |
| :--- | :--- | :--- |
| **Input Spec Class** | `EntitySpec` | `IntentSpec` (nested under `EntitySpec.intents`) |
| **Class Declaration** | `abstract class <EntityName>` | `abstract class <IntentName>` |
| **Annotation Emitted** | `@ZorphyEntity(principalKey: #<principalKey>)` | `@ZorphyIntent` |
| **Output File Location** | `lib/src/domain/entities/<snake>/<snake>.dart` | Same file as its parent `@ZorphyEntity` |
| **Fields & Constructor** | `final <Type> <field>;` + positional `this.<field>` | `final <Type> <field>;` + positional `this.<field>` |
| **Legacy v2 / Part Files** | Neither `@Zorphy(` nor `.zorphy.dart` is emitted | Neither `@Zorphy(` nor `.zorphy.dart` is emitted |

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L20-L53), [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L86-L126), [entity_plugin_test.dart](test/plugins/entity/entity_plugin_test.dart#L51-L59)

## Reverse Introspection: `EntityFieldResolver` and the Five V3 Archetypes

While `EntityPlugin` synthesizes entity and intent classes from configuration specs, downstream code generators and verification tools frequently need to inspect existing Zorphy v3 source files without reflection and without relying on legacy v2 `.zorphy.dart` files. `EntityFieldResolver` fulfills this role by parsing Dart source text (and an optional `generatedSource` second compilation unit containing `<Entity>Fields`) with `package:analyzer`'s `FileParser`. It recognizes five v3 archetypes mapped to `ZorphyArchetype` enum values: `ZorphyEntity` (`entity`), `ZorphyValue` (`value`), `ZorphyUnion` (`union`), `ZorphyState` (`state`), and `ZorphyIntent` (`intent`).

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L1-L17), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L84-L151), [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L60-L88)

When `EntityFieldResolver.resolveAll(source, generatedSource: ...)` traverses class declarations in a compilation unit, it strips any leading `$` prefix from the declared class name via `_cleanName` and extracts archetype-specific metadata using `_namedArg`. For `@ZorphyEntity`, it reads the `SymbolLiteral` bound to `principalKey` (removing the leading `#`). For `@ZorphyIntent`, it reads the `BooleanLiteral` bound to `replaySafe`, capturing whether the command is safe for event replay. For `@ZorphyUnion`, it reads the string `discriminator`, defaulting to `'kind'` when omitted. Both single-result (`resolve`) and multi-declaration (`resolveAll`) entry points return an immutable `EntityIntrospection` record populated with these values.

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L38-L81), [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L107-L189), [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L42-L49), [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L70-L76)

To recover field definitions, `_fieldsOf` searches the primary and optional generated compilation units for an `abstract final class <EntityName>Fields`. It iterates over static field declarations and resolves each field's value type `V` from the second type argument of `ZorphyField<T, V>`—handling both explicit `const` constructor calls (`InstanceCreationExpression`) and idiomatic const-less invocations (`MethodInvocation`) while preserving generics and nullability via `AstNode.toSource`. It also extracts RFC 6901 JSON pointers from the `pointer:` named argument (falling back to `/<fieldName>`), and tracks `fieldsClassFound` as a boolean so callers can distinguish between a missing generated part file and an entity that genuinely declares zero fields.

Sources: [entity_field_resolver.dart](lib/src/core/ast/entity_field_resolver.dart#L194-L285), [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L116-L180), [entity_field_resolver_v3_test.dart](test/core/ast/entity_field_resolver_v3_test.dart#L183-L228)

The following sequence diagram depicts how `EntityFieldResolver` inspects both an archetype declaration and its generated `<Entity>Fields` companion to produce typed `EntityIntrospection` objects:

```mermaid
sequenceDiagram
    participant Caller as Generator / Plugin
    participant Resolver as EntityFieldResolver
    participant Parser as FileParser (analyzer)
    participant Desc as EntityDescriptor

    Caller->>Resolver: resolveAll(source, generatedSource: part)
    Resolver->>Parser: parseString(source)
    Resolver->>Parser: parseString(generatedSource)
    loop Each ClassDeclaration
        Resolver->>Resolver: _archetypeOf(decl)
        alt Matches ZorphyEntity / ZorphyIntent / etc.
            Resolver->>Resolver: _cleanName(decl.name)
            Resolver->>Resolver: _principalKeyOf / _replaySafeOf / _discriminatorOf
            Resolver->>Resolver: _fieldsOf(units, entityName)
            Resolver-->>Caller: EntityIntrospection
        end
    end
    Caller->>Desc: fromIntrospection(info)
    alt info.archetype == ZorphyArchetype.entity
        Desc-->>Caller: EntityDescriptor
    else Non-entity archetype (e.g. Intent)
        Desc-->>Caller: null
    end
```

## Bridging Introspection to Downstream Plugins via `EntityDescriptor`

While `EntityIntrospection` represents any of the five v3 archetypes, downstream wiring plugins (`DiPlugin`, `MockPlugin`, `CachePlugin`, `SyncPlugin`, `StrategyPlugin`, `SqlitePlugin`) operate exclusively on domain entities. `EntityDescriptor.fromIntrospection(EntityIntrospection info)` acts as a type-filtering boundary: it returns `null` whenever `info.archetype != ZorphyArchetype.entity` (filtering out `@ZorphyIntent`, `@ZorphyValue`, `@ZorphyUnion`, and `@ZorphyState` declarations in a mixed library) and otherwise packages `entityName`, `principalKey` (defaulting to `'id'` if omitted), and `List<ResolvedField>` into a generator-facing value object.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L1-L43), [entity_descriptor_test.dart](test/plugins/entity_descriptor_test.dart#L22-L47)

From those core attributes, `EntityDescriptor` deterministically derives the canonical symbol names required across the v8 stack—such as `<Entity>Repository`, `<Entity>.descriptor`, `Remote<Entity>DataSource`, `Local<Entity>DataSource`, `Mock<Entity>DataSource`, `<Entity>MockData`, and the `snakeName` module stem. By funneling all archetype parsing through `EntityFieldResolver` and `EntityDescriptor`, every plugin consumes a single, uniform input contract and remains a pure function of its descriptor.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L44-L76), [entity_descriptor_test.dart](test/plugins/entity_descriptor_test.dart#L24-L53)

## Command Dispatch and Live X-Ray Intent Execution

Once emitted, `@ZorphyIntent` command types serve as the sole input messages to the presentation and runtime layers. In the presentation tier, `VpcIntent` describes a clean command name (such as `'LoadProduct'`) and `ControllerPlugin` emits a `dispatchIntent(ZorphyIntentBase intent, ZfaContext ctx)` method on `<Entity>Controller` that pattern-matches `<IntentName>Intent()` and routes it to its corresponding `_run<IntentName>` handler and `UseCase`. Note that while `EntityPlugin` uses the exact `IntentSpec.name` as the class name, `VpcIntent` appends the `Intent` suffix required by the controller's switch expression.

Sources: [vpc_patterns.dart](lib/src/core/builder/patterns/vpc_patterns.dart#L9-L34), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L111-L174)

For agent-driven tooling and runtime verification, `zuraffa_codegen` exposes `@ZorphyIntent` commands across two complementary MCP surfaces. First, `CodeCapability` (`zfa_entity_create`) translates JSON arguments into an `EntityPlugin` instance and executes its pure `plan()` method to preview the exact file paths that would be written without touching disk. Second, `XrayCapability` (`xray_dispatch_intent`) and `XrayVmBridge.dispatchIntent` send a JSON payload `{"intent": "<IntentName>", "arguments": {...}}` to a live application's `zfa_xray.dart` probe (`zfaXrayDispatchIntentJson`), returning an `XrayIntentOutcome` that distinguishes between a successful application verdict (`accepted: true` with `data`) and a payload rejection from the app's `fromWire` decoder (`accepted: false` with `rejection`).

Sources: [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L29-L41), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L73-L104), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L46-L56), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L326-L351), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L429-L471)

To explore how the generated `<Entity>Fields` descriptors and `@ZorphyIntent` commands drive application services and state management, continue to [Use Cases, Repositories, Services, and Providers](14-use-cases-repositories-services-and-providers) and [State, Controllers, Views, and Module Wiring](15-state-controllers-views-and-module-wiring). For deeper details on the underlying AST scanning and plugin lifecycle mechanics, see [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Analyzer-Based AST Scanning and Decorator Dispatch Models](20-analyzer-based-ast-scanning-and-decorator-dispatch-models).