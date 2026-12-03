Four plugins stand between a feature's declared inputs and the code a feature actually compiles against: `usecase`, `repository`, `service`, and `provider`. Together they emit the **orchestration layer** (use cases), the **two contract axes** (repository and service interfaces), and the **two concrete implementation families** (data sources and providers) that satisfy those contracts. This page documents what each plugin emits, how the emitted shapes are derived from a single pattern module rather than hand-rolled per plugin, and how the capability graph and the boundary auditor keep the four from drifting apart. It sits between the entity contracts and the state/UI wiring: read [Entity Contracts and `@ZorphyIntent` Command Types](13-entity-contracts-and-atzorphyintent-command-types) for the intent types a use case consumes, and [State, Controllers, Views, and Module Wiring](15-state-controllers-views-and-module-wiring) for what binds a use case to a screen.

Sources: [usecase_plugin.dart](lib/src/plugins/usecase/usecase_plugin.dart#L1-L2), [repository_plugin.dart](lib/src/plugins/repository/repository_plugin.dart#L1-L3), [service_plugin.dart](lib/src/plugins/service/service_plugin.dart#L1-L2), [provider_plugin.dart](lib/src/plugins/provider/provider_plugin.dart#L1-L3)

## The Two Axes and the Four Plugins

Zuraffa v8 splits every outbound dependency along **two independent axes**, and the plugin set mirrors that split exactly. The **CRUD axis** is persistence: a `Repository` contract in `domain/repositories/` with concrete `DataSource` implementations in `data/datasources/`. The **behavioral axis** is capability: a `Service` contract in `domain/services/` with concrete `Provider` implementations in `data/providers/`. A use case is the only type allowed to depend on both, and only through the interfaces. Because plugins declare dependencies as capability *names* rather than plugin ids, swapping the repository emitter for another implementation of the same capability does not break the plugins that plan after it.

```mermaid
graph LR
  E["Capability.entity<br/>EntityPlugin"] --> UC["Capability.usecase<br/>UseCasePlugin"]
  E --> RP["Capability.repository<br/>RepositoryPlugin"]
  RP --> DS["datasource<br/>DataSourcePlugin"]
  E --> ST["Capability.state<br/>StatePlugin"]
  UC --> ST
  SP["service<br/>ServicePlugin<br/>provides: none"] --> PP["provider<br/>ProviderPlugin<br/>provides: none"]
  UC -. "depends on *Repository / *Service interfaces only" .-> RP
  UC -.-> SP
```

The `service` and `provider` plugins deliberately declare **no capability at all**. That is not an omission: the registry rejects a second plugin claiming a capability it already has a provider for, so modelling "provider" as a capability would make a second driver for the same capability a registration-time conflict — precisely the case the behavioral axis exists to allow.

Sources: [capability.dart](lib/src/core/plugin_system/capability.dart#L4-L20), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L69-L84), [service_plugin.dart](lib/src/plugins/service/service_plugin.dart#L41-L41), [provider_plugin.dart](lib/src/plugins/provider/provider_plugin.dart#L48-L48)

| Plugin | `id` | `provides` | `dependsOn` | Output root | Emitted shape |
| --- | --- | --- | --- | --- | --- |
| `UseCasePlugin` | `usecase` | `Capability.usecase` | `Capability.entity` | `lib/src/domain/usecases/` | `final class <Name> extends <UseCase\|SyncUseCase\|WatchUseCase>` |
| `RepositoryPlugin` | `repository` | `Capability.repository` | `Capability.entity` | `lib/src/domain/repositories/` | `abstract interface class <Entity>Repository` |
| `ServicePlugin` | `service` | ∅ | ∅ | `lib/src/domain/services/` | `abstract interface class <Capability>Service` |
| `ProviderPlugin` | `provider` | ∅ | ∅ | `lib/src/data/providers/` | `final class <Driver><Capability>Provider implements <Capability>Service` |

Sources: [usecase_plugin.dart](lib/src/plugins/usecase/usecase_plugin.dart#L49-L79), [repository_plugin.dart](lib/src/plugins/repository/repository_plugin.dart#L21-L47), [service_plugin.dart](lib/src/plugins/service/service_plugin.dart#L34-L57), [provider_plugin.dart](lib/src/plugins/provider/provider_plugin.dart#L41-L64)

## Use Cases: One Class per Orchestration Spec

A `UseCaseSpec` is the plugin's entire input surface: a class `name`, the success `outputType`, the `intentType` that carries the command, a `kind` selecting one of three kernel archetypes, and the `dependencies` — the `*Repository` / `*Service` interface names injected through the constructor. The plugin is a pure function of that list to a `GenerationPlan`: one `FileOperation.create` per spec, with the path derived from `snakeCase(spec.name)` and the content emitted through `CodeBuilderFactory.emit`. An empty list plans zero operations, which is what lets the default registry register the plugin with no inputs.

Sources: [usecase_plugin.dart](lib/src/plugins/usecase/usecase_plugin.dart#L14-L47), [usecase_plugin.dart](lib/src/plugins/usecase/usecase_plugin.dart#L62-L79)

The three archetypes are the v8 answer to "how does this use case hand back its value", and each maps to a different kernel base class and return type. `UseCaseFactory` builds the class once — `final` modifier, `extend` from `UseCasePatterns.baseType`, one private `final` field per dependency, a constructor of `this.` field-formals — so dependency inversion is **structural** rather than a convention a hand-written class can violate.

| `UseCaseKind` | Kernel base | `execute` returns | Method modifier |
| --- | --- | --- | --- |
| `use` | `UseCase<I, O>` | `Future<Result<O, AppFailure>>` | `async` |
| `sync` | `SyncUseCase<I, O>` | `Result<O, AppFailure>` | none |
| `watch` | `WatchUseCase<I, O>` | `ZfaReadonlySignal<O>` | none |

Sources: [usecase_patterns.dart](lib/src/core/builder/patterns/usecase_patterns.dart#L16-L38), [usecase_patterns.dart](lib/src/core/builder/patterns/usecase_patterns.dart#L41-L57), [usecase_factory.dart](lib/src/core/builder/factories/usecase_factory.dart#L21-L62)

Every archetype emits the same `execute(Intent intent, ZfaContext ctx)` signature — context always trailing — and the same placeholder body, `ctx.throwIfCancelled();` followed by `throw UnimplementedError('wire the use case body');`. Cancellation is checked before any work, and the body is a deliberate stub: the generator emits the contract and the seam, never invented business logic. The `watch` archetype additionally emits a `read(Intent intent, ZfaContext ctx)` override returning `Result<O, AppFailure>`, so a reactive use case exposes both a one-shot read and a signal.

Sources: [usecase_patterns.dart](lib/src/core/builder/patterns/usecase_patterns.dart#L60-L79), [usecase_factory.dart](lib/src/core/builder/factories/usecase_factory.dart#L64-L86), [usecase_factory.dart](lib/src/core/builder/factories/usecase_factory.dart#L88-L111)

One asymmetry is worth stating plainly, because it is verifiable on both sides. The boundary auditor's `ZFA006` check requires a `UseCase`-suffixed class's methods to return a type containing `Result<` and to take `ZfaContext` last; the `watch` archetype's `execute` returns `ZfaReadonlySignal<O>`, which contains no `Result<`. The `read` method emitted alongside it satisfies the rule, `execute` as written does not. This is a property of the two code paths as they stand, not a runtime failure — the emitted code compiles — but it means a tree containing a generated watch use case is not automatically `ZFA006`-clean.

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L358-L383), [usecase_patterns.dart](lib/src/core/builder/patterns/usecase_patterns.dart#L31-L38)

## Repositories: The Six-Method Persistence Contract

`RepositoryPlugin` takes plain entity type names and emits one `abstract interface class <Entity>Repository` per entity. The body is not assembled per plugin: all six context-last CRUD and reactive-query methods come from `RepositoryPatterns.crudMethods`, built once so no emitter can hand-roll a signature and drift. Every method returns a `Result` over the kernel's `AppFailure` — or a `Stream` of one — and every method takes `ZfaContext` as its final parameter, which is exactly the shape the `ZFA006` auditor later looks for.

| Method | Signature shape |
| --- | --- |
| `getById` | `Future<Result<E, AppFailure>> getById(String id, ZfaContext ctx)` |
| `query` | `Future<Result<List<E>, AppFailure>> query(ZfaQuery<E> query, ZfaContext ctx)` |
| `watch` | `Stream<Result<List<E>, AppFailure>> watch(ZfaQuery<E> query, ZfaContext ctx)` |
| `save` | `Future<Result<E, AppFailure>> save(E entity, ZfaContext ctx)` |
| `patch` | `Future<Result<E, AppFailure>> patch(String id, ZorphyPatch<E> delta, ZfaContext ctx)` |
| `delete` | `Future<Result<void, AppFailure>> delete(String id, ZfaContext ctx)` |

Sources: [repository_patterns.dart](lib/src/core/builder/patterns/repository_patterns.dart#L1-L16), [repository_patterns.dart](lib/src/core/builder/patterns/repository_patterns.dart#L130-L138)

The contract carries no implementation and no import of anything under `data/`, which is what keeps `domain/` pure under `ZFA004`. The same factory module also builds the concrete side — `RepositoryFactory.dataSource` produces a `final class <Mechanism><Entity>DataSource implements <Entity>Repository` that decodes with `<Entity>.fromWire(raw)` at the ingress boundary and funnels every SDK error onto `Result.failure(AppFailure.from(...))` — but that emission is the `datasource` plugin's job, documented in [Data Layer Plugins: Datasources, SQLite, Cache, Migrations, and Sync](17-data-layer-plugins-datasources-sqlite-cache-migrations-and-sync). The pairing matters here only because `DataSourcePlugin` declares `dependsOn: {Capability.repository}`, so the contract is always planned before its implementations.

Sources: [repository_factory.dart](lib/src/core/builder/factories/repository_factory.dart#L1-L26), [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L40-L43)

## Services and Providers: The Behavioral Axis

`ServicePlugin` emits the capability contract from a `ServiceSpec` — a capability name plus a list of `ServiceMethodSpec`. Each method spec carries a `name`, ordered `inputs` (the trailing context is appended by the pattern, never declared by the caller), the success `outputType`, and a `ServiceReturnKind` of `future` or `stream`. The service is an `abstract interface class` with **zero** Flutter or vendor imports; the plugin's own test asserts the absence of `package:flutter/` in the emitted text, because a service that imported Flutter would no longer be a pure contract.

Sources: [service_plugin.dart](lib/src/plugins/service/service_plugin.dart#L14-L32), [service_patterns.dart](lib/src/core/builder/patterns/service_patterns.dart#L15-L40), [service_plugin_test.dart](test/plugins/service/service_plugin_test.dart#L28-L36)

`ProviderPlugin` emits one `final class <Driver><Capability>Provider implements <Capability>Service` per driver/capability pair. The class isolates the vendor SDK behind an injected `<Driver>Backend` seam (`final` field, required field-formal constructor parameter), checks `ctx.throwIfCancelled()` before doing work, and funnels every SDK exception onto the `Result.failure` channel through a private `_failure(Object error, StackTrace stackTrace)` mapper. The stream kind returns `Stream.error(_failure(...))` rather than a failed `Result`, so the error channel matches the return shape.

Sources: [provider_plugin.dart](lib/src/plugins/provider/provider_plugin.dart#L14-L39), [service_factory.dart](lib/src/core/builder/factories/service_factory.dart#L30-L68), [service_factory.dart](lib/src/core/builder/factories/service_factory.dart#L70-L126)

```mermaid
classDiagram
  class Repository {
    <<abstract interface>>
    +getById(id, ctx) Future~Result~E~
    +query(q, ctx) Future~Result~List~E~~ ~
    +watch(q, ctx) Stream~Result~List~E~~
    +save(e, ctx) Future~Result~E~
    +patch(id, d, ctx) Future~Result~E~
    +delete(id, ctx) Future~Result~void~
  }
  class Service {
    <<abstract interface>>
    +method(inputs, ctx) Future~Result~O~
  }
  class DataSource {
    <<final>>
    -backend MechanismBackend
  }
  class Provider {
    <<final>>
    -backend DriverBackend
    -failure(error, st) AppFailure
  }
  class UseCase {
    <<final>>
    -_cartRepository CartRepository
    +execute(intent, ctx) Future~Result~O~
  }
  Repository <|.. DataSource
  Service <|.. Provider
  UseCase ..> Repository : depends on
  UseCase ..> Service : depends on
```

| | CRUD axis | Behavioral axis |
| --- | --- | --- |
| Domain contract | `<Entity>Repository` | `<Capability>Service` |
| Contract directory | `lib/src/domain/repositories/` | `lib/src/domain/services/` |
| Concrete class | `<Mechanism><Entity>DataSource` | `<Driver><Capability>Provider` |
| Concrete directory | `lib/src/data/datasources/` | `lib/src/data/providers/` |
| Backend seam | `<Mechanism>Backend` | `<Driver>Backend` |
| Error funnel | `AppFailure.from(error, stackTrace)` | `_failure(error, stackTrace)` |
| Auditor rule | `ZFA001` | `ZFA002` |

Sources: [repository_factory.dart](lib/src/core/builder/factories/repository_factory.dart#L28-L94), [service_factory.dart](lib/src/core/builder/factories/service_factory.dart#L18-L68), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L8-L13)

## Naming, Paths, and Determinism

Every path the four plugins plan is derived, never configured. `snakeCase` is a total, deterministic two-pass conversion — a lowercase-or-digit followed by an uppercase starts a new word, then an acronym run keeps its trailing capital when a new word follows — so `InMemoryUserDataSource` becomes `in_memory_user_data_source` with no locale or hash-order dependence. The provider path concatenates driver and capability *before* conversion, which is why `AvFoundation` + `Camera` lands in `av_foundation_camera_provider.dart`.

| Input | Planned path |
| --- | --- |
| `UseCaseSpec(name: 'AddToCart')` | `lib/src/domain/usecases/add_to_cart.dart` |
| `RepositoryPlugin(entities: ['User'])` | `lib/src/domain/repositories/user_repository.dart` |
| `ServiceSpec(capability: 'Camera')` | `lib/src/domain/services/camera_service.dart` |
| `ProviderSpec(driver: 'AvFoundation', capability: 'Camera')` | `lib/src/data/providers/av_foundation_camera_provider.dart` |
| `ProviderSpec(driver: 'CameraX', capability: 'Camera')` | `lib/src/data/providers/camera_x_camera_provider.dart` |

Sources: [naming.dart](lib/src/core/builder/shared/naming.dart#L1-L25), [usecase_plugin.dart](lib/src/plugins/usecase/usecase_plugin.dart#L65-L66), [provider_plugin.dart](lib/src/plugins/provider/provider_plugin.dart#L54-L57), [provider_plugin_test.dart](test/plugins/provider/provider_plugin_test.dart#L31-L42)

Determinism is enforced at the emission seam, not by convention. All four plugins call `CodeBuilderFactory.emit`, which runs the spec through a single `DartEmitter` and then `DartFormatter`, returning the unformatted source only when the fragment is not a whole compilation unit. Because a plugin only ever returns `FileOperation.create` records — content plus path, with no disk access — the same inputs always produce byte-identical operations, and the transaction owns the write.

Sources: [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L34-L44), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L7)

## Registration, Ordering, and Agent Discovery

All four plugins are registered in the default registry with empty inputs, in the order `entity → usecase → repository → datasource → service → provider`. That registry is the single source both discoverability surfaces read, so `zfa catalog --json` and the `zuraffa_catalog` MCP tool can never disagree about the plugin set. Execution order is a depth-first topological sort of the `dependsOn` graph; an unprovided dependency fails before any plugin runs, and a cycle reports the actual cycle rather than overflowing the stack.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L9), [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L36-L45), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L104-L147)

The catalog derives its symbol sections from the resolved inputs rather than restating them: repositories are `<Entity>Repository` per entity, services are capability names, providers are `(driver, capability)` pairs sorted by driver then capability. Agents can also plan a single artifact without running a build — `zfa_service_create` and `zfa_provider_create` construct the plugin from a JSON argument object, run the pure `plan()`, and report the paths that would be written, which makes the call a safe dry inspection.

Sources: [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L98-L123), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L195-L223), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L42-L64), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L106-L121)

## What the Auditor Checks After Emission

The generator's guarantees are structural, and they are re-checked against the committed tree by an analyzer-based auditor rather than a regex. The rules that bear directly on this page's four artifact families form a closed loop with the factories: the factory emits the shape, the auditor asserts the shape.

| Rule | Assertion | Satisfied by construction because |
| --- | --- | --- |
| `ZFA001` | `domain/repositories/` interfaces end in `Repository`; concrete implementers live in `data/datasources/` and end in `DataSource` | `RepositoryFactory.repositoryInterface` / `.dataSource` |
| `ZFA002` | `domain/services/` interfaces end in `Service`; concrete implementers live in `data/providers/` and end in `Provider` | `ServiceFactory.serviceInterface` / `.provider` |
| `ZFA003` | zero `*Impl` suffixes on any class, mixin, typedef or file stem | role-descriptive names throughout |
| `ZFA004` | no `package:flutter`, no `data/datasources` / `data/providers` import, no `.fromWire(...)` in `domain/` or `presentation/` | contracts are pure `abstract interface class` |
| `ZFA005` | a `*UseCase` / `*Controller` field never names a `*DataSource` / `*Provider` | constructor accepts only `*Repository` / `*Service` |
| `ZFA006` | `Repository` / `Service` / `UseCase` methods take `ZfaContext` last and return `Result` | `RepositoryPatterns` / `ServicePatterns` / `UseCasePatterns` |

Sources: [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L1-L26), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L280-L336), [boundary_hygiene_auditor.dart](lib/src/proof/boundary_hygiene_auditor.dart#L341-L400)

## How These Plugins Are Verified

Each plugin ships a focused suite asserting its capability declaration, its planned path, its emitted class shape, and the empty-input case — the `provider` suite goes further and asserts that adding a second driver touches nothing under `domain/services` or `domain/usecases`, which is the behavioral axis's whole point expressed as a test. Above the per-plugin suites sits a compile-validity gate that parses the emitted text of `usecase` and `service` (both `use` and `watch` kinds, both `future` and `stream` methods) and asserts the structural invariants whose violation makes Dart uncompilable: no member emitted at library scope, no `final` field left uninitialized by a constructor, no index target naming an undeclared symbol. The gate is structural rather than a live `dart analyze` run because the emitted files reference app-level types that only exist in the consumer's Layer 3 package.

Sources: [usecase_plugin_test.dart](test/plugins/usecase/usecase_plugin_test.dart#L24-L46), [repository_plugin_test.dart](test/plugins/repository/repository_plugin_test.dart#L13-L28), [provider_plugin_test.dart](test/plugins/provider/provider_plugin_test.dart#L55-L65), [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L21-L35), [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L87-L125)

## Where to Go Next

The DI plugin is the natural continuation: it binds `<Entity>Repository` to its remote/local/mock data sources and `<Capability>Service` to `<Driver><Capability>Provider`, which is the moment the contracts emitted here become a resolvable graph — see [State, Controllers, Views, and Module Wiring](15-state-controllers-views-and-module-wiring). For the concrete implementations of the CRUD axis and the surrounding data concerns, continue to [Data Layer Plugins: Datasources, SQLite, Cache, Migrations, and Sync](17-data-layer-plugins-datasources-sqlite-cache-migrations-and-sync). To understand why the capability graph is the only ordering mechanism, read [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry); for the rule set that polices the emitted tree, read [Boundary Hygiene Rules ZFA001–ZFA007 and the Two Architecture Axes](23-boundary-hygiene-rules-zfa001-zfa007-and-the-two-architecture-axes).