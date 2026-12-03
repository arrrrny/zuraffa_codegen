The presentation tier is where a Zuraffa feature stops being data and becomes something a user can see and drive. In the v8 contract (ZCG-006 / issue #40) that tier is emitted by four cooperating plugins — `StatePlugin`, `ControllerPlugin`, `ViewPlugin`, and `ModulePlugin` — each producing one class (or class pair) from a single shared descriptor. This page documents what each emitter produces, the exact capability chain that orders them, and how the module facade composes finished features into a micro-frontend surface. It deliberately stops at the presentation boundary: entity contracts live in [Entity Contracts and `@ZorphyIntent` Command Types](13-entity-contracts-and-atzorphyintent-command-types), the use cases the controller dispatches to live in [Use Cases, Repositories, Services, and Providers](14-use-cases-repositories-services-and-providers), and the design-system assets live in [Skin, Theme, and i18n: Typed Asset Constants and Vocabulary](16-skin-theme-and-i18n-typed-asset-constants-and-vocabulary).
Sources: [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L1-L16), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L1-L9), [view_plugin.dart](lib/src/plugins/view/view_plugin.dart#L1-L7), [module_plugin.dart](lib/src/plugins/module/module_plugin.dart#L1-L12)

## The Presentation Tier at a Glance

Every presentation emitter is a `ZuraffaCodegenPlugin`: it declares the capabilities it **provides** and the capabilities it **depends on**, then returns code-builder specs — it never touches disk. The registry performs a topological sort over the `dependsOn` graph, so the run order is derived from the capability contract rather than a hand-maintained list that silently drifts. That single rule produces the linear chain the whole tier hangs on: `entity` + `usecase` feed `state`, `state` feeds `ui` (the controller), `ui` feeds the view, and the module facade depends on nothing at all.

```mermaid
graph LR
    E[EntityPlugin<br/>provides entity] --> S
    U[UseCasePlugin<br/>provides usecase] --> S
    S[StatePlugin<br/>provides state] --> C
    C[ControllerPlugin<br/>provides ui] --> V
    V[ViewPlugin<br/>provides nothing] --> P[PresenterPlugin<br/>compatibility]
    M[ModulePlugin<br/>provides nothing] -.composes.-> S
    M -.composes.-> C
    M -.composes.-> V
```

The capability declarations are the load-bearing contract. Note that the view and the module **add no capability** — they consume what the controller already provides — which is precisely why the default registry can hold exactly one `ui` provider without conflict.

| Plugin | `provides` | `dependsOn` | Emits |
|---|---|---|---|
| `StatePlugin` | `state` | `entity`, `usecase` | `$<E>DomainState`, `$<E>UiState` (a pair) |
| `ControllerPlugin` | `ui` | `state` | `<E>Controller extends ZfaController<D, U>` |
| `ViewPlugin` | *(none)* | `ui` | `<E>View` (read-only signal + slice getters) |
| `ModulePlugin` | *(none)* | *(none)* | `<Name>Module` (feature facade) |

Sources: [capability.dart](lib/src/core/plugin_system/capability.dart#L9-L53), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L104-L147), [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L36-L42), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L29-L32), [view_plugin.dart](lib/src/plugins/view/view_plugin.dart#L25-L30), [module_plugin.dart](lib/src/plugins/module/module_plugin.dart#L40-L44)

## The Shared Descriptor: `VpcFeature` and `VpcIntent`

All four presentation emitters read from one descriptor pair, so the *shape* of a feature is defined in exactly one place. A **`VpcIntent`** names one `@ZorphyIntent` command, the `UseCase` that runs it, the entity type it produces, and the `UiState` slice it settles. A **`VpcFeature`** bundles the entity name, the kebab-case feature id (which drives file names), and the intent list, and derives the class names from them: `domainStateClass` → `<E>DomainState`, `uiStateClass` → `<E>UiState`, `controllerClass` → `<E>Controller`.

The `slices` getter is the quiet piece of engineering that keeps the view and controller consistent: it walks the intents in first-declared order and **deduplicates by slice name**, because two intents (say a load and a save) may settle the same `activeSlice`. The `submit` slice the form commits through is declared on the UI state but deliberately excluded here, so it never leaks into the view's slice getters.

| Descriptor member | Resolves to | Consumed by |
|---|---|---|
| `VpcFeature.domainStateClass` | `<E>DomainState` | `StatePlugin`, `ControllerPlugin` base |
| `VpcFeature.uiStateClass` | `<E>UiState` | `StatePlugin`, `ControllerPlugin`, `ViewPlugin` |
| `VpcFeature.controllerClass` | `<E>Controller` | `ControllerPlugin`, `PresenterPlugin` |
| `VpcFeature.slices` | deduped `(name, type)` list | `ViewPlugin` getters |
| `VpcIntent.slice` | e.g. `activeSlice` | `ControllerPlugin` dispatch, `ViewPlugin` |

Sources: [vpc_patterns.dart](lib/src/core/builder/patterns/vpc_patterns.dart#L9-L34), [vpc_patterns.dart](lib/src/core/builder/patterns/vpc_patterns.dart#L36-L77)

## State: The Two Axes

`StatePlugin` emits **one class per axis**, because the v8 state contract has two orthogonal concerns that must not be collapsed into one mutable bag of fields. Both are emitted as `abstract class $<Name>` roots annotated with `@ZorphyState()`; zorphy generates the concrete class from that abstract root, so the emitted part is the source of truth and a hand-written concrete mirror would only drift.

The **`$<E>DomainState extends ZfaFeatureState`** axis is normalized storage. Its entities live in ID-keyed `AsyncSlice<T>` slices, addressed by `sliceFor(id)` (which reads `slice<T>(id)`) and written by `bindEntity(entity)`, which derives the key from the entity's generated `ZorphyEntityDescriptor.principalKeyOf(entity)` — the AOT-safe seam that replaces a `runtimeType` switch. The **`$<E>UiState`** axis is the transient edit buffer: a single `ZorphyPatch<Entity>? get editDraft` plus the `activeSlice` / `submitSlice` `AsyncSlice` getters. An edit is one patch (preview / commit / undo), not one nullable setter per entity field.

| Axis | Root | Shape | Purpose |
|---|---|---|---|
| Domain state | `$<E>DomainState` | ID-keyed `AsyncSlice<T>` registry | normalized storage; one update fans out to every view keyed on that id |
| UI state | `$<E>UiState` | `ZorphyPatch<E>?` draft + transient slices | transient edit buffer; one patch, not N setters |

`buildFiles` emits the pair as colocated `.zfa.dart` part files under the feature directory (`<feature>_domain_state.zfa.dart` and `<feature>_ui_state.zfa.dart`), each a self-contained compilation unit importing Layer 1 (`zuraffa`) and the zorphy annotations. The emitted bytes are deterministic — the same descriptor always yields byte-identical source — because every spec passes through the single `CodeBuilderFactory.emit` seam.

Sources: [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L44-L101), [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L103-L132), [code_builder_factory.dart](lib/src/core/builder/code_builder_factory.dart#L87-L105)

## Controllers: The Single Dispatch Loop

`ControllerPlugin` retires the v6/v7 multi-method `Controller` + `Presenter` ceremony. It emits one **`<E>Controller extends ZfaController<DomainState, UiState>`** whose only entry point is `dispatchIntent(intent, ctx)`. The base reference is built by `VpcFactory.controllerBase`, so the generic `ZfaController<D, U>` shape is defined once and every controller derives from it.

The constructor takes `initialDomain`, `initialUi`, and a `ReactionRunner`, plus one **required named** use-case parameter per intent; those parameters initialize `late final` fields, so the controller holds no mutable wiring state after construction. `dispatchIntent` is a single `switch` over the intent's runtime type that routes each `XIntent()` to a private `_runX` handler, with a `Result.failure(AppFailure.unexpected(...))` default for any unhandled intent.

Each `_runX` handler is where the loading → ready/failed lifecycle lives. It first patches the named slice to `AsyncSlice<T>.loading()`, awaits the use case, then folds the `Result` into `AsyncSlice<T>.ready(value)` or `AsyncSlice<T>.failed(failure)` — writing through `patchUiState((ui) => ui.copyWith(<slice>: ...))`. The controller therefore never touches domain storage directly; it drives the UI-state slices the view reads.

```mermaid
sequenceDiagram
    participant V as View
    participant C as Controller
    participant UC as UseCase
    participant S as UiState slice
    V->>C: dispatchIntent(XIntent(), ctx)
    C->>S: patch to AsyncSlice.loading()
    C->>UC: call(intent, ctx)
    UC-->>C: Result<value, failure>
    C->>S: fold to ready(value) / failed(failure)
    C-->>V: Result<Object?, AppFailure>
```

Sources: [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L34-L58), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L69-L174), [vpc_factory.dart](lib/src/core/builder/factories/vpc_factory.dart#L13-L21)

## Views: Pure Render Over the UI-State Signal

`ViewPlugin` emits a **`<E>View`** that holds no mutable state whatsoever. Its single field is a `final ZfaReadonlySignal<UiState>`, injected through the constructor, and `current()` returns `uiState.value`. For each distinct slice from `VpcFeature.slices` it exposes one `AsyncSlice<T> get <slice>Slice` getter that reads `uiState.value.<slice>` — so a renderer binds to state, never to controller methods, and the `ZorphyPatch` draft in `UiState` remains the only edit buffer. A feature with no intents emits a bare view with no slice getters, which the test suite asserts explicitly.

The class shell itself is built by `VpcFactory.viewClass`, keeping the read-only-signal field definition in one place. Because the view adds no capability and only reads the `ui` the controller provides, it sits at the very end of the dependency chain and cannot force any plugin to run before the controller.

Sources: [view_plugin.dart](lib/src/plugins/view/view_plugin.dart#L32-L100), [vpc_factory.dart](lib/src/core/builder/factories/vpc_factory.dart#L51-L68)

## Module Wiring and the Capability Registry

`ModulePlugin` is the micro-frontend seam (ZCG-010 / issue #44). Given a `ModuleSpec(name, features)`, it emits a `final class <Name>Module` whose one method, `features()`, returns a `const` `List<String>` of the feature contract ids the module composes. It is pure `package:code_builder`, deterministic, and free of any Flutter or `nocterm` import — the same self-contained-library discipline the compiles-clean gate enforces by running the real analyzer over its output.

Wiring these plugins into a run is the registry's job, and the registry enforces two invariants that shape what the presentation tier can look like. First, **one provider per capability**: registering a second plugin that provides `ui` throws `CapabilityConflictException` by design, which is exactly why the `ui`-providing skin/TUI plugins are exported from the barrel but not registered — `ControllerPlugin` already owns `ui`. Second, **ordering is a topological sort** of `dependsOn`, so an unprovided dependency fails fast with `MissingCapabilityException` and a cycle reports the actual cycle via `PluginCycleException` rather than overflowing the stack. The default registry therefore lists the presentation plugins in the order `State → View → Controller → Presenter`, and the sort guarantees the controller runs after the state it depends on regardless of list position.

| Invariant | Enforced in | Effect on the presentation tier |
|---|---|---|
| One provider per capability | `register` | Only `ControllerPlugin` may provide `ui`; a second `ui` provider is rejected |
| Topological `dependsOn` order | `ordered()` | Controller always runs after `state` is planned |
| Missing dependency | `ordered()` | A feature wired without its `state` provider fails before any plugin runs |

Sources: [module_plugin.dart](lib/src/plugins/module/module_plugin.dart#L14-L68), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L69-L84), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L104-L147), [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L36-L73)

## The Retired Presenter Ceremony

One compatibility emitter remains in the registry: `PresenterPlugin`. In v6/v7 a presenter carried one hand-written method per interaction, each duplicating the same loading/ready/failed dance. In v8 that boilerplate is gone — the controller owns the single `dispatchIntent` loop — so the presenter is now a **mechanical** surface generated from the same intent list: one `final <E>Controller` field and one typed forwarder per intent that simply builds `const XIntent()` and calls `controller.dispatchIntent(...)`. Because it is emitted from the same `VpcFeature` intent set, it cannot drift from the controller, and it declares no capability of its own (it only forwards to the `ui` the controller provides).

Sources: [presenter_plugin.dart](lib/src/plugins/presenter/presenter_plugin.dart#L1-L11), [presenter_plugin.dart](lib/src/plugins/presenter/presenter_plugin.dart#L37-L106)

## Where to Go Next

With the presentation tier understood, the natural next steps are the layers it sits between and the rules that govern the whole generator. Read [Use Cases, Repositories, Services, and Providers](14-use-cases-repositories-services-and-providers) for the commands the controller dispatches to, [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) for the `plan`/`generate`/`verify` lifecycle these plugins implement, and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry) for the full topological-sort and conflict-detection machinery summarized here. To see how the emitted `.zfa.dart` parts are committed atomically, continue to [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback).