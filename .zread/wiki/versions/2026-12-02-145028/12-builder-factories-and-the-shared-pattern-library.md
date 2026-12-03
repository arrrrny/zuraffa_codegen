The generator emits every artifact it produces as `package:code_builder` specs, never as hand-assembled text. This page documents the three-tier construction layer that makes that possible: a single **emission primitive** (`CodeBuilderFactory`), a **shared reference and naming layer** that pins every package URI and file stem to one definition, and a **pattern library** of reusable spec fragments that the axis-specific **factories** assemble into whole classes and libraries. Understanding this layer is the key to reading any emitter plugin, because every plugin is a thin, pure function that maps a descriptor to one of these factories and then calls `emit`.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L13), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L8)

## The Three-Tier Construction Model

The builder layer is deliberately stratified so that each concern has exactly one home. The **emission primitive** turns a spec into bytes; the **shared layer** owns the vocabulary (package URIs, type references, file stems); the **pattern library** owns the recurring method and descriptor shapes; and the **factories** own the fixed skeleton of each generated class or library. Plugins sit above all of this and contribute only the *decision* of what to build.

```mermaid
flowchart TD
    Plugin["Emitter Plugin<br/>(pure function of a descriptor)"]
    Factory["Factories<br/>repository · service · usecase · route · vpc"]
    Patterns["Pattern Library<br/>common · repository · service · usecase · vpc · form · i18n · skin · theme"]
    Shared["Shared Layer<br/>SpecLibrary · ZfaReferences · naming"]
    Primitive["CodeBuilderFactory<br/>buildClass · buildMethod · emit"]
    Spec["code_builder Spec"]
    Text["Deterministic Dart source"]

    Plugin --> Factory
    Plugin --> Patterns
    Factory --> Patterns
    Factory --> Shared
    Patterns --> Shared
    Patterns --> Primitive
    Factory --> Primitive
    Shared --> Primitive
    Primitive --> Spec
    Primitive --> Text
```

The dependency arrows all point downward, which is what keeps the system auditable: a factory may depend on patterns and the shared layer, a pattern may depend on the shared layer and the primitive, but nothing depends back upward on a plugin. This is the structural expression of the constitution's rule that emission is 100% `code_builder` with zero `StringBuffer`.

Sources: [AGENTS.md](AGENTS.md#L8-L15), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L1-L13)

## The Emission Primitive: CodeBuilderFactory

`CodeBuilderFactory` is an `abstract final class` of static builders — the single place a `code_builder` spec is constructed and the single place it becomes source text. It exposes four spec builders (`buildClass`, `buildMethod`, `buildConstField`, `buildLibrary`) and one `emit` method, and each builder exists to encode a compile-correctness invariant that a naive `code_builder` call would get wrong.

The invariants are the interesting part. `buildMethod` routes a positional parameter to `requiredParameters` rather than `optionalParameters`, because a bare positional emitted as `[int count]` fails `dart analyze` with `missing_default_value_for_parameter`. `buildConstField` requires an `assignment`, because a `static const` field with no initializer does not compile (`const_not_initialized`). These are not conveniences; they are guardrails that make the downstream `compiles-clean` gate pass by construction.

| Builder | Purpose | Compile invariant it enforces |
|---|---|---|
| `buildClass` | Class spec with optional `abstract`/`modifier` | — |
| `buildMethod` | Method with explicit return + body | Positional params → required, not optional |
| `buildConstField` | `static const` field | Initializer is mandatory |
| `buildLibrary` | Library with name, `part`s, directives | — |
| `emit` | Spec → formatted Dart source | Deterministic, `dart_style`-formatted |

`emit` is the heart of the determinism guarantee. It runs the spec through a `DartEmitter` with null-safety syntax, then pipes the result through `DartFormatter` so the committed output is readable and diff-friendly. Fragments that are not a whole compilation unit (a bare method or field) are returned unformatted, because the formatter only accepts whole libraries — a `FormatterException` is caught and the raw source returned.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L18-L105), [code_builder_factory_test.dart](test/core/builder/code_builder_factory_test.dart#L64-L92)

## The Shared Layer: One Home for Every Symbol and Stem

The shared layer is where the three-layer architecture becomes concrete. `SpecLibrary` and its companion `SpecUrls` declare the canonical `package:` URIs — Layer 1 (`zuraffa_core` plus the zorphy annotations) and Layer 3 (`zuraffa` / `zuraffa_flutter`) — so the package a symbol comes from is written in exactly one place. The generator (Layer 2) never names a Layer 3 import in its own `lib/`; it only builds references that the *emitted* code carries.

`ZfaReferences` builds the parameterized shapes the domain and data layers repeat, so the type arguments and their originating URI are declared once. `Result<[inner], AppFailure>`, `Future<T>`, `Stream<T>`, `List<T>`, `ZfaQuery<T>`, `ZorphyPatch<T>` and `ZfaReadonlySignal<T>` all live here, each a `TypeReference` builder that closes over the correct `SpecUrls` entry.

| Helper | Shape it builds | Origin |
|---|---|---|
| `SpecLibrary.zuraffaCore` | A single Layer 1 symbol | `package:zuraffa_core` |
| `SpecLibrary.zorphyAnnotation` | A zorphy annotation symbol | `package:zorphy_annotation` |
| `ZfaReferences.result` | `Result<T, AppFailure>` | Layer 1 |
| `ZfaReferences.zfaQuery` | `ZfaQuery<T>` | Layer 1 |
| `ZfaReferences.zorphyPatch` | `ZorphyPatch<T>` | zorphy annotations |
| `ZfaReferences.zfaReadonlySignal` | `ZfaReadonlySignal<T>` | Layer 1 |

The third shared concern is **naming**. `snakeCase` converts a PascalCase type name to the framework's `snake_case` file stem (`RemoteUserDataSource` → `remote_user_data_source`), and it is total and deterministic: an uppercase letter after a lowercase letter or digit starts a new word, while an acronym run keeps its trailing capital when a new word follows. Every plugin names the file it writes after the type it emits, so this one function is the single source of truth for output paths.

Sources: [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L1-L54), [zfa_references.dart](lib/src/core/builder/shared/zfa_references.dart#L1-L72), [naming.dart](lib/src/core/builder/shared/naming.dart#L9-L25)

## The Pattern Library: Reusable Fragments and Descriptors

The pattern library splits into two kinds of members. **Fragment patterns** build `code_builder` method and field specs, and **descriptor patterns** are plain Dart value classes that carry a generator's configuration. The `common_patterns.dart` file is the canonical fragment module: `CommonPatterns.fieldsClass` builds the `abstract final class <Entity>Fields` of `ZorphyField<T, V>` constants (each with its own value type `V` and a required initializer), and `CommonPatterns.copyWithMethod` builds a `copyWith` that forwards every field as a typed nullable named parameter. Its `PatternField` value class — name, type symbol, optional initializer — is the shared currency that the service and theme patterns also consume.

The axis patterns each own one layer's recurring signatures. `RepositoryPatterns` builds the six context-last CRUD & reactive-query methods (`getById`, `query`, `watch`, `save`, `patch`, `delete`), each returning a `Result` or a `Stream` of `Result` over `AppFailure`, with `ZfaContext` always trailing. `ServicePatterns` builds pure-Dart capability methods parameterised by a `ServiceReturnKind` (future or stream). `UseCasePatterns` builds the `execute` override and base-type reference for the three archetypes (`UseCase`, `SyncUseCase`, `WatchUseCase`). The `vpc_patterns.dart` module carries the presentation descriptors — `VpcFeature`, `VpcIntent`, `RouteSpec`, `RouterSpec` — that the controller, presenter, view, state and route emitters all read from.

| Module | Kind | Key exports |
|---|---|---|
| `common_patterns` | Fragments | `PatternField`, `fieldsClass`, `copyWithMethod` |
| `repository_patterns` | Fragments | Six CRUD methods, `crudMethods` |
| `service_patterns` | Fragments + descriptor | `ServiceMethodSpec`, `ServiceReturnKind`, `method` |
| `usecase_patterns` | Fragments + enum | `UseCaseKind`, `baseType`, `executeMethod` |
| `vpc_patterns` | Descriptors | `VpcFeature`, `VpcIntent`, `RouteSpec`, `RouterSpec` |
| `form_patterns` | Descriptor | `FormSpec` |
| `i18n_patterns` | Descriptors | `I18nSpec`, `I18nMessage`, `IcuPlural`, `IcuGender` |
| `skin_patterns` | Descriptors + helpers | `UiNode`, `SkinSpec`, `skinAssetConstantName` |
| `theme_patterns` | Descriptor | `ThemeSpec` |

The descriptor-only modules (form, i18n, skin, theme) are the generator-facing shapes for the vocabulary system; they are documented in depth on the [The Skin, Theme, and i18n Vocabulary System](13-the-skin-theme-and-i18n-vocabulary-system) page. What matters here is the structural role they play: each is a plain value class so that the corresponding plugin is a **pure function** of that value, with the configuration living in exactly one place.

Sources: [common_patterns.dart](lib/src/core/builder/patterns/common_patterns.dart#L15-L98), [repository_patterns.dart](lib/src/core/builder/patterns/repository_patterns.dart#L16-L139), [service_patterns.dart](lib/src/core/builder/patterns/service_patterns.dart#L16-L75), [usecase_patterns.dart](lib/src/core/builder/patterns/usecase_patterns.dart#L17-L80), [vpc_patterns.dart](lib/src/core/builder/patterns/vpc_patterns.dart#L10-L151)

## The Factories: Fixed Skeletons per Axis

The factories assemble patterns and shared references into a whole class or library. Each factory owns the *shape* of its artifact so the corresponding plugin decides only *what* to register, never *how* a class is assembled. `RepositoryFactory` produces the `abstract interface class <Entity>Repository` contract and the concrete `final class <Mechanism><Entity>DataSource` (zero `*Impl` suffix) that decodes with `<Entity>.fromWire(raw)` at ingress and funnels every SDK error onto `Result.failure` as an `AppFailure`. `ServiceFactory` produces the pure `<Capability>Service` contract and the `<Driver><Capability>Provider` that isolates the vendor SDK behind an injected `<Driver>Backend` seam and checks cooperative cancellation before doing work.

`UseCaseFactory` produces a `final class` extending the matching kernel archetype, with dependency inversion enforced structurally: the constructor accepts only `*Repository` / `*Service` interfaces, never a `*DataSource` or `*Provider`. `RouteFactory` owns the router's fixed shape — one `GoRouter` whose `routes` list is built from typed route definitions, with a per-route `redirect` that decodes deep-link args and consults guards. `VpcFactory` owns the minimal presentation-class shells — the `ZfaController<D, U>` base, and the presenter/view field shapes — so every presentation emitter derives from one definition.

```mermaid
flowchart LR
    subgraph Persistence
        RF["RepositoryFactory"]
        RI["abstract interface class<br/>EntityRepository"]
        DS["final class<br/>MechanismEntityDataSource"]
        RF --> RI
        RF --> DS
    end
    subgraph Capability
        SF["ServiceFactory"]
        SI["abstract interface class<br/>CapabilityService"]
        PV["final class<br/>DriverCapabilityProvider"]
        SF --> SI
        SF --> PV
    end
    subgraph Orchestration
        UF["UseCaseFactory"]
        UC["final class<br/>Name extends UseCase"]
        UF --> UC
    end
    subgraph Presentation
        VF["VpcFactory"]
        VB["ZfaController base"]
        VF --> VB
    end
```

| Factory | Artifacts it owns | Primary consumer plugin |
|---|---|---|
| `RepositoryFactory` | Repository contract + data sources | `RepositoryPlugin`, `DataSourcePlugin` |
| `ServiceFactory` | Service contract + providers | `ServicePlugin` |
| `UseCaseFactory` | Use-case class | `UseCasePlugin` |
| `RouteFactory` | `GoRouter` library | `RoutePlugin` |
| `VpcFactory` | Controller/presenter/view shells | `ControllerPlugin` (+ presenter/view) |

Sources: [repository_factory.dart](lib/src/core/builder/factories/repository_factory.dart#L18-L120), [service_factory.dart](lib/src/core/builder/factories/service_factory.dart#L18-L127), [usecase_factory.dart](lib/src/core/builder/factories/usecase_factory.dart#L16-L115), [route_factory.dart](lib/src/core/builder/factories/route_factory.dart#L15-L149), [vpc_factory.dart](lib/src/core/builder/factories/vpc_factory.dart#L12-L69)

## How Plugins Consume the Layer

A plugin's `plan` method is where the whole system meets. It iterates its input specs, calls the appropriate factory to obtain a `Spec`, and wraps the result in a `FileOperation` whose content is `CodeBuilderFactory.emit(spec)`. The `RepositoryPlugin` is the archetype: for each entity it emits `RepositoryFactory.repositoryInterface(entity)` to a path built with `snakeCase`, and the `DataSourcePlugin` does the same with `RepositoryFactory.dataSource`. Neither plugin contains a single line of hand-written Dart — the factory owns the shape and the primitive owns the bytes.

The `emitter_support.dart` module provides a second, lighter-weight path for plugins that build bespoke classes rather than a whole axis artifact. Its `finalClass`, `finalField`, `method`, and `generatedFile` helpers assemble `Spec` fragments directly, and its `zfa` / `core` shorthands delegate to `SpecLibrary`. This keeps even the bespoke emitters inside the `code_builder` discipline — the header comment states explicitly that the actual Dart text is produced exclusively through `CodeBuilderFactory.emit`, with zero `StringBuffer`.

The presentation plugins illustrate the division of labour precisely. `ControllerPlugin` extends `VpcFactory().controllerBase(...)` for its base reference and then adds the dispatch loop; `PresenterPlugin` and `ViewPlugin` build richer classes on the same `VpcFeature` descriptor, with `VpcFactory`'s minimal shells serving as the canonical, tested shape. The descriptor is the contract, the factory is the skeleton, and the plugin is the pure function that binds them.

Sources: [repository_plugin.dart](lib/src/plugins/repository/repository_plugin.dart#L34-L47), [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L46-L59), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L16-L70), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L40-L58)

## Determinism and the Conformance Gate

Two properties are non-negotiable across this entire layer, and both are enforced by tests rather than by convention. The first is **determinism**: the same spec always produces byte-identical output. `CodeBuilderFactory.emit` has no clock, no absolute path, and no hash-order iteration, and a dedicated test asserts that two identical specs emit equal strings. The `snakeCase` function carries the same guarantee, with a test pinning `AvFoundationCameraProvider` → `av_foundation_camera_provider` across repeated calls.

The second is **100% `code_builder` conformance** (ZCG-002). The `no_string_buffer_codegen_test` walks the AST of every `lib/**.dart` and `bin/**.dart` file and fails the moment a `StringBuffer` is instantiated — matching on behaviour, not on a class-name suffix, so a `FooGenerator` is not the only shape caught. Because the walk reads the AST, prose that merely documents the rule is never mistaken for a usage. The one documented exemption is `lib/tdd_verify.dart`, the hand-written gate runner that emits no Zuraffa code.

Correctness of the emitted bodies is pinned by **golden tests**. The per-factory tests only `contains(...)`-match fragments, so a body referencing non-existent members or an `async` modifier on a non-`Future` return once passed green; the `emitted_factory_golden_test` pins the exact emitted bytes for the use-case and service emitters, so any regression in body shape fails. This is the local expression of the constitution's rule that every generator ships a golden on a checked-in fixture plus a `compiles-clean` test.

Sources: [AGENTS.md](AGENTS.md#L8-L15), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L30-L80), [emitted_factory_golden_test.dart](test/core/builder/factories/emitted_factory_golden_test.dart#L10-L48), [code_builder_factory_test.dart](test/core/builder/code_builder_factory_test.dart#L64-L71)

## Where to Go Next

With the construction layer understood, the natural next step is the vocabulary system that supplies the descriptors many of these patterns consume — see [The Skin, Theme, and i18n Vocabulary System](13-the-skin-theme-and-i18n-vocabulary-system). To see the full set of artifacts the factories feed, read [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities), and for the input contract those plugins resolve against, read [Entity Descriptors and the Kernel Input Contract](11-entity-descriptors-and-the-kernel-input-contract). The determinism discipline documented here is expanded in [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline), and the emission primitive's role in the wider pipeline is covered in [Deterministic code_builder Emission and Formatting](9-deterministic-code_builder-emission-and-formatting).