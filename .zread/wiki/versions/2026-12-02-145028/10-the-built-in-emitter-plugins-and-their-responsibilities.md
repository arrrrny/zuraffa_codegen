The generator ships **27 built-in emitter classes** under `lib/src/plugins/`, and every line of Dart it produces for an application traces back to one of them. This page is the map: which emitter owns which capability, which layer of the emitted application it writes into, what shape its contribution takes, and — the part that surprises most readers — why only 21 of the 27 appear in the default registry that `zfa catalog` and the MCP server report. The page assumes you already know how the plugin contract turns capabilities into a `GenerationPlan`; if not, read [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out) first.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L74), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65)

## One Contract, Two Emitter Shapes

Every built-in emitter extends the same `ZuraffaCodegenPlugin` base class and declares a stable `id`, a human-readable `name`, the capabilities it `provides`, and the capabilities it `dependsOn`. Where they diverge is in **how they expose their output**, and the split is not cosmetic: 19 of the 27 override `plan(GenerationContext)` and return staged `FileOperation`s the transaction owns, while the remaining 8 expose `code_builder` `Spec` builders and `emit…()` string methods that a caller — a test, the MCP code capability, or the DDA pipeline — assembles into files itself. The base class makes both legal by giving `plan`, `generate`, and `verify` default no-op implementations, so a plugin participates only in the lifecycle stages it actually implements.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L38-L65), [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L1-L38)

| Emitter shape | Overrides `plan` | Public surface | Count | Examples |
| --- | --- | --- | --- | --- |
| **Plan emitter** | Yes | `plan()` → `GenerationPlan` of `FileOperation`s | 19 | `entity`, `usecase`, `repository`, `di`, `mock`, `i18n`, `skin` |
| **Spec emitter** | No | `Class`/`Library` builders plus `emit…()` | 8 | `state`, `controller`, `view`, `presenter`, `route`, `tui` |

The practical consequence is that a plan emitter is a transaction participant you can exercise end-to-end by handing it a `GenerationContext`, whereas a spec emitter is a **deterministic pattern library entry point** whose output is only as real as the caller that writes it. `StatePlugin` is the clearest example of the second kind: it exposes `domainStateClass`, `uiStateClass`, `emitDomainState`, `emitUiState`, and a `buildFiles(feature, directory: …)` helper that returns the colocated `.zfa.dart` part paths as a map, but it never stages an operation of its own.

Sources: [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L103-L132), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L40-L67), [view_plugin.dart](lib/src/plugins/view/view_plugin.dart#L92-L99)

## The Capability Spine and the Execution Order

Ordering is never hand-maintained. `PluginRegistry.register` rejects a duplicate id and any second provider of an already-claimed capability, and `ordered()` performs a depth-first topological sort over `dependsOn`, throwing `MissingCapabilityException` for an unprovided dependency and `PluginCycleException` naming the actual cycle members rather than overflowing the stack. Because plugins depend on **capability names** rather than plugin ids, swapping an implementation leaves the graph intact — which is exactly why the `ui` conflict between `ControllerPlugin` and `TuiPlugin` is a designed error rather than an oversight.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L63-L147), [capability.dart](lib/src/core/plugin_system/capability.dart#L4-L53)

```mermaid
graph TD
    subgraph DomainLayer
      ENTITY["entity · EntityPlugin"]
      USECASE["usecase · UseCasePlugin"]
      REPO["repository · RepositoryPlugin"]
      DS["datasource · DataSourcePlugin"]
      SVC["service · ServicePlugin"]
      PROV["provider · ProviderPlugin"]
    end
    subgraph PresentationLayer
      STATE["state · StatePlugin"]
      CTRL["ui · ControllerPlugin"]
      VIEW["view · ViewPlugin"]
      PRES["presenter · PresenterPlugin"]
      ROUTE["route · RoutePlugin"]
    end
    subgraph PlatformLayer
      DI["di · DiPlugin"]
      MOCK["mock · MockPlugin"]
      CACHE["cache · CachePlugin"]
      SQLITE["sqlite · SqlitePlugin"]
      SYNC["sync · SyncPlugin"]
      STRAT["strategy · StrategyPlugin"]
    end
    subgraph EcosystemLayer
      I18N["i18n · I18nPlugin"]
      MOD["module · ModulePlugin"]
      PKG["package · PackagePlugin"]
      SKEL["skeleton · SkeletonPlugin"]
    end

    USECASE --> ENTITY
    REPO --> ENTITY
    DS --> REPO
    STATE --> ENTITY
    STATE --> USECASE
    CTRL --> STATE
    VIEW --> CTRL
    PRES --> CTRL
    ROUTE --> STATE
    DI --> ENTITY
    MOCK --> ENTITY
    CACHE --> ENTITY
    SQLITE --> ENTITY
    SYNC --> ENTITY
    STRAT --> ENTITY
```

Read the arrows as "depends on": the tail must be planned before the head runs. The graph has one root (`entity`, with `service`, `provider`, `i18n`, `module`, `package`, `skeleton` also dependency-free) and one deep chain — `entity → usecase → state → controller → view` — that fixes the order of the entire presentation tier.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L36-L73), [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L35-L42), [route_plugin.dart](lib/src/plugins/route/route_plugin.dart#L32-L39)

| Capability | Registered provider | Consumed by (`dependsOn`) |
| --- | --- | --- |
| `entity` | `EntityPlugin` | `usecase`, `repository`, `state`, `di`, `mock`, `cache`, `sqlite`, `sync`, `strategy`, `form` |
| `usecase` | `UseCasePlugin` | `state` |
| `repository` | `RepositoryPlugin` | `datasource` |
| `state` | `StatePlugin` | `controller`, `route` |
| `ui` | `ControllerPlugin` | `view`, `presenter` |
| `route` | `RoutePlugin` | — |
| `di` | `DiPlugin` | — |
| `i18n` | `I18nPlugin` | — |
| `theme` | `ThemePlugin` *(not registered)* | — |
| `assets` | `SkinPlugin` *(not registered)* | — |
| `form` | `FormPlugin` *(not registered)* | — |

Sources: [capability.dart](lib/src/core/plugin_system/capability.dart#L9-L53), [default_registry_test.dart](test/core/plugin_system/default_registry_test.dart#L41-L57)

## The Domain Layer: Contracts Before Implementations

Six emitters write into `lib/src/domain/` and `lib/src/data/`, and they are deliberately **contract-first**. `EntityPlugin` emits an `abstract class` annotated `@ZorphyEntity(principalKey: #id)` plus one `@ZorphyIntent` command class per declared intent, with no `.zorphy.dart` part and no legacy v2 `@Zorphy()` — zorphy's own build generates the part from those annotations. `UseCasePlugin` emits one concrete use case per `UseCaseSpec`, extending the kernel archetype its `UseCaseKind` names and taking its `*Repository` / `*Service` dependencies through the constructor. `RepositoryPlugin` emits the abstract `<Entity>Repository` contract, and `DataSourcePlugin` emits the concrete `<Mechanism><Entity>DataSource` that satisfies it.

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L1-L84), [usecase_plugin.dart](lib/src/plugins/usecase/usecase_plugin.dart#L41-L79), [repository_plugin.dart](lib/src/plugins/repository/repository_plugin.dart#L13-L47), [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L25-L59)

The capability-service pair follows the same split. `ServicePlugin` emits a pure-Dart `<Capability>Service` interface with no Flutter or `nocterm` import, and `ProviderPlugin` emits the `<Driver><Capability>Provider` that implements it. Neither declares a capability of its own: they are the *inputs* the DI layer later binds, not rungs on the capability spine.

Sources: [service_plugin.dart](lib/src/plugins/service/service_plugin.dart#L26-L57), [provider_plugin.dart](lib/src/plugins/provider/provider_plugin.dart#L33-L64)

## The Presentation Layer: One Dispatch Loop, Two State Axes

The v8 presentation tier is where the generator most aggressively retires older ceremony, and four emitters share the work. `StatePlugin` emits the two-axis state pair in the zorphy v3 archetype idiom: `$<Entity>DomainState extends ZfaFeatureState` with ID-keyed `AsyncSlice<T>` storage read through `sliceFor` and written through `bindEntity` (keyed off the generated `ZorphyEntityDescriptor`, never a `runtimeType` switch), and `$<Entity>UiState` whose form draft is a single `ZorphyPatch<Entity>?` rather than one nullable field per entity field. `ControllerPlugin` then emits one `<Entity>Controller extends ZfaController<D, U>` whose single `dispatchIntent` switch routes each intent to its use case, patching the named slice to `loading` before the call and `ready`/`failed` after it.

Sources: [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L1-L101), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L1-L58), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L111-L174)

`ViewPlugin` and `PresenterPlugin` are both **consumers**, not providers, of `ui` — each declares `provides => const {}` and documents why. The view is a pure render surface holding a single `ZfaReadonlySignal<UiState>` and one `AsyncSlice` getter per intent slice; the presenter is a mechanical compatibility surface with one typed forwarder per intent that calls `controller.dispatchIntent(...)` and repeats no loading/ready/failed logic. `RoutePlugin` owns the separate `route` capability precisely because a route is a navigation edge rather than a widget: it emits `<View>RouteParams extends RouteParams` with typed path/query fields and a `fromState` factory that converts wire strings to `int`/`double`/`bool` or a `fromWire` call, plus the `@ZfaRoute` definition and the `GoRouter` factory.

Sources: [view_plugin.dart](lib/src/plugins/view/view_plugin.dart#L1-L90), [presenter_plugin.dart](lib/src/plugins/presenter/presenter_plugin.dart#L1-L106), [route_plugin.dart](lib/src/plugins/route/route_plugin.dart#L1-L59), [route_plugin.dart](lib/src/plugins/route/route_plugin.dart#L379-L389)

## The Platform Layer: Six Emitters Over One Descriptor

`DiPlugin`, `MockPlugin`, `CachePlugin`, `SqlitePlugin`, `SyncPlugin`, and `StrategyPlugin` all take the same input — a `List<EntityDescriptor>` — and all declare `dependsOn: {Capability.entity}` while providing nothing. They are the widest fan-out in the graph, and they share the `emitter_support.dart` helper vocabulary (`zfa`, `core`, `generatedFile`, `finalClass`, `finalField`, `method`) so an emitted adapter always has the same `final class` shape with no implicit constructor.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L1-L63), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L70), [mock_plugin.dart](lib/src/plugins/mock/mock_plugin.dart#L36-L65)

`DiPlugin` is the only two-axis emitter: per entity it plans a `<entity>_module.dart` that registers `<Entity>.descriptor` in a `ZfaTypeRegistry` and binds `<Entity>Repository` either to a `Remote`/`Local` data-source pair or — when `mockFirst` is set — to the single `Mock<Entity>DataSource`, and per configured `CapabilityBinding` a `<capability>_module` binding `<Capability>Service` to `<Driver><Capability>Provider` plus a `ZfaReactionBus` rule. `MockPlugin` emits `Mock<Entity>DataSource` over `ZfaStore.backend<Entity>()` seeded from `<Entity>MockData` and `Mock<Capability>Provider` with `VirtualClock` latency and `AppFailure` injection — no standalone entity map, no `mockito`. `CachePlugin` wraps the kernel's closed `ZfaCachePolicy` union per entity; `SqlitePlugin` emits a typed column accessor per field over a `ZfaStore`-shaped backend; `SyncPlugin` and `StrategyPlugin` both resolve three-way merge conflicts through `<Entity>.descriptor.conflictingPaths(local, remote)`, the first wrapping a `ZfaSyncOutbox<Entity>` and the second naming the deterministic resolution.

Sources: [di_plugin.dart](lib/src/plugins/di/di_plugin.dart#L1-L106), [mock_plugin.dart](lib/src/plugins/mock/mock_plugin.dart#L1-L65), [cache_plugin.dart](lib/src/plugins/cache/cache_plugin.dart#L1-L49), [sqlite_plugin.dart](lib/src/plugins/sqlite/sqlite_plugin.dart#L1-L50), [sync_plugin.dart](lib/src/plugins/sync/sync_plugin.dart#L1-L50), [strategy_plugin.dart](lib/src/plugins/strategy/strategy_plugin.dart#L1-L49)

## The Ecosystem Layer (ZCG-010): Design System, Packaging, Vocabulary

The ZCG-010 wave added nine emitters that are **exported from the barrel but mostly absent from the default registry**. `ThemePlugin` emits `lib/src/theme/zfa_theme_spec.dart` (a `@ZorphyValue` abstract root with one `final` field per design token) and `theme_service.dart` (an `abstract interface class ThemeService` plus `SystemThemeProvider` and `OverrideThemeProvider`). `SkinPlugin` scans the app's `pubspec.yaml` through the session `FileSystem` and emits `abstract final class AppAssets` with one `static const String` per asset and per font family. `FormPlugin` emits the generic `final class ZfaFormSlice<T>` carrying value, per-field error, touched and dirty signals keyed by JSON pointer, plus debounced async validation and violation mapping.

Sources: [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L1-L47), [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L1-L57), [form_plugin.dart](lib/src/plugins/form/form_plugin.dart#L1-L47), [pubspec_asset_scanner.dart](lib/src/plugins/skin/pubspec_asset_scanner.dart#L1-L58)

The remaining five are small, single-class emitters with no dependencies. `I18nPlugin` is the largest of them at 400 lines; `ModulePlugin`, `PackagePlugin`, `SkeletonPlugin`, `TuiPlugin`, `CompositeScaffolder`, and `VocabularySchemaExporter` each emit one `final class` carrying a `const` list of contract ids. `TuiPlugin` is the notable constraint case: it emits a `package:zuraffa_tui` screen **by reference only**, and both the plugin and its test assert the output contains neither `nocterm` nor `package:flutter`.

Sources: [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L39-L62), [module_plugin.dart](lib/src/plugins/module/module_plugin.dart#L26-L68), [package_plugin.dart](lib/src/plugins/package/package_plugin.dart#L29-L77), [skeleton_plugin.dart](lib/src/plugins/skeleton/skeleton_plugin.dart#L30-L84), [tui_plugin.dart](lib/src/plugins/tui/tui_plugin.dart#L1-L79), [ecosystem_plugins_test.dart](test/plugins/ecosystem_plugins_test.dart#L11-L53)

## The Two Emitters That Can Fail a Run

Most emitters are one-directional: plan, commit, done. Two implement `verify` and turn a generation run red. `SkinPlugin.verify` re-scans the pubspec declaration and returns `ValidationResult.failure` with one reason per declared asset or asset directory that is not in the tree — the broken-image miss a generator should catch before the app ships. `I18nPlugin` contributes the identical-keys gate: it requires `assets/i18n/<defaultLocale>.json` to exist, decodes every locale file, and reports sorted missing and unknown key sets per offending locale, converting malformed JSON or a non-string value into a named reason instead of a thrown `FormatException`. `I18nPlugin` is also the only built-in that overrides `validate`, rejecting a message that sets none or more than one of `value` / `plural` / `gender` and any plural or gender case key outside the fixed `intl` 0.20.x parameter sets.

Sources: [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L107-L133), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L77-L118), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L190-L234), [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L7-L37)

Because `ValidationResult` collects reasons rather than short-circuiting, and `PluginRegistry.validateAll` merges every plugin's verdict in execution order, one run reports every problem instead of making an operator fix them one at a time.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L149-L160), [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L31-L37)

## Output Path Map

Every path below is repo-relative and deterministic — no timestamps, no absolute paths, no hash-order iteration. Entity-scoped emitters derive their stem from `EntityDescriptor.snakeName` or the shared `snakeCase` helper, so the same input always yields the same tree.

| Emitter | id | Planned / emitted path(s) |
| --- | --- | --- |
| `EntityPlugin` | `entity` | `lib/src/domain/entities/<snake>/<snake>.dart` |
| `UseCasePlugin` | `usecase` | `lib/src/domain/usecases/<snake>.dart` |
| `RepositoryPlugin` | `repository` | `lib/src/domain/repositories/<snake>_repository.dart` |
| `DataSourcePlugin` | `datasource` | `lib/src/data/datasources/<mechanism><entity>_data_source.dart` |
| `ServicePlugin` | `service` | `lib/src/domain/services/<capability>_service.dart` |
| `ProviderPlugin` | `provider` | `lib/src/data/providers/<driver><capability>_provider.dart` |
| `DiPlugin` | `di` | `lib/src/di/<snake>_module.dart` (entity and capability modules) |
| `MockPlugin` | `mock` | `lib/src/data/datasources/mock_<snake>_data_source.dart`, `lib/src/data/providers/mock_<snake>_provider.dart` |
| `CachePlugin` | `cache` | `lib/src/cache/<snake>_cache_policy.dart` |
| `SqlitePlugin` | `sqlite` | `lib/src/data/datasources/sqlite_<snake>_data_source.dart` |
| `SyncPlugin` | `sync` | `lib/src/sync/<snake>_sync_adapter.dart` |
| `StrategyPlugin` | `strategy` | `lib/src/strategy/<snake>_sync_strategy.dart` |
| `FormPlugin` | `form` | `lib/src/forms/zfa_form_slice.dart` |
| `ThemePlugin` | `theme` | `lib/src/theme/zfa_theme_spec.dart`, `lib/src/theme/theme_service.dart` |
| `SkinPlugin` | `skin` | `lib/src/skin/app_assets.dart` |
| `I18nPlugin` | `i18n` | `lib/src/i18n/strings.dart`, `lib/src/i18n/app_strings.dart` |
| `SkeletonPlugin` | `skeleton` | `lib/src/skeleton/<snake>_skeleton.dart` |
| `CompositeScaffolder` | `skin.composite` | `lib/src/skin/<snake>.dart` |
| `VocabularySchemaExporter` | `skin.vocabulary` | `lib/src/skin/ui_vocabulary_schema.dart` |
| *(`buildUpcasterLibrary`, not a plugin)* | — | `lib/migrations/<snake>_migrate.dart` |

Sources: [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L73-L84), [di_plugin.dart](lib/src/plugins/di/di_plugin.dart#L92-L106), [mock_plugin.dart](lib/src/plugins/mock/mock_plugin.dart#L49-L65), [theme_plugin.dart](lib/src/plugins/theme/theme_plugin.dart#L188-L200), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L175-L188), [vocabulary_schema_exporter.dart](lib/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart#L128-L138), [entity_command.dart](lib/src/cli/entity_command.dart#L138-L150)

The migration emitter sits outside the plugin system entirely: `zfa entity migrate` is a thin CLI shell that parses and validates the `--from`/`--to` grammar, calls `buildUpcasterLibrary`, and writes the result itself. It is still 100% `code_builder` and still a pure function of its inputs, but it is not a registry member and no capability names it.

Sources: [upcaster_emitter.dart](lib/src/plugins/migrate/upcaster_emitter.dart#L1-L48), [entity_command.dart](lib/src/cli/entity_command.dart#L1-L27)

## What the Default Registry Actually Ships

`zfaDefaultRegistry()` registers **21 emitters with empty inputs**, and both discoverability surfaces — `zfa catalog --json` via `bin/zfa.dart` and the `zuraffa_catalog` MCP tool — build their inventory from that single registry so the two can never disagree on the plugin set. The registered ids are `entity`, `usecase`, `repository`, `datasource`, `service`, `provider`, `route`, `state`, `view`, `controller`, `presenter`, `di`, `mock`, `cache`, `sync`, `sqlite`, `strategy`, `module`, `package`, `skeleton`, `i18n`, and the capabilities an agent can rely on are exactly `entity`, `usecase`, `repository`, `di`, `state`, `ui`, `route`, `i18n`.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L73), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L1-L8), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L141-L166), [default_registry_test.dart](test/core/plugin_system/default_registry_test.dart#L6-L57)

The six omissions are documented in the registry itself. `TuiPlugin`, `CompositeScaffolder`, and `VocabularySchemaExporter` all provide `Capability.ui`, and the registry enforces one provider per capability — `ControllerPlugin` already holds `ui`, so registering any of them would throw `CapabilityConflictException` by design. `SkinPlugin` (`assets`), `ThemePlugin` (`theme`), and `FormPlugin` (`form`) declare capabilities with no registered provider, which is why those three names never appear in the catalog's capability list even though the plugins are fully exported and fully tested.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L56-L71), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L69-L84), [capability.dart](lib/src/core/plugin_system/capability.dart#L35-L52)

The emitters are driven from three places, and knowing which one you are in tells you which shape to expect. The MCP code capability instantiates `EntityPlugin`, `ServicePlugin`, or `ProviderPlugin` and calls `plan()` directly to report the operation paths. The DDA pipeline never touches these classes; it drives `ZorphyDecoratorPlugin`, which wraps a six-stage build pipeline and its own transaction. And the plugin suites call the spec emitters' `emit…()` methods directly, which is why the presentation-tier emitters are covered by a compiles-clean gate that runs the real analyzer over their output rather than asserting substrings.

Sources: [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L73-L135), [zorphy_decorator_plugin.dart](lib/src/dda/compiler/zorphy_decorator_plugin.dart#L16-L47), [compiles_clean_test.dart](test/plugins/compiles_clean_test.dart#L11-L27), [mutation-scope-plugins.xml](mutation-scope-plugins.xml#L1-L16)

## Where to Go Next

The emitters make sense only against their input contract, so the natural next read is [Entity Descriptors and the Kernel Input Contract](11-entity-descriptors-and-the-kernel-input-contract) — it explains how one `EntityDescriptor` fans out to six platform emitters. To see where the `Class` and `Library` specs these plugins assemble actually come from, continue to [Builder Factories and the Shared Pattern Library](12-builder-factories-and-the-shared-pattern-library). For the design-system trio in depth — `AppAssets`, `ZfaThemeSpec`, and the typed strings surface — read [The Skin, Theme, and i18n Vocabulary System](13-the-skin-theme-and-i18n-vocabulary-system). If the verify gates caught your attention, [Atomic Multi-File Generation Transactions](8-atomic-multi-file-generation-transactions) covers what happens to a plan when `verify` returns a failure, and [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate) shows how the plugin scope is held to that standard.