The generator never hard-codes the order in which emitters run. Instead, every plugin declares the **capabilities** it provides and the capabilities it needs, and the `PluginRegistry` derives execution order from that declaration graph through a topological sort. This page explains the capability abstraction, the registration invariants that keep the graph unambiguous, the ordering and validation algorithms, and the single `zfaDefaultRegistry()` that both discoverability surfaces (the CLI catalog and the MCP server) build from — so an agent and a human never disagree about what the generator can emit. The scope here is the plugin-system core; the write itself belongs to the transaction layer covered in [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback).

## The Capability Abstraction

A `Capability` is an `extension type` over a `String` name — a zero-overhead value type whose identity *is* its name. Two capabilities with the same name are equal and hash alike, so they collapse to a single key in a `Set` or `Map`; two with different names are distinct. The library ships a fixed vocabulary of named constants (`entity`, `usecase`, `repository`, `di`, `state`, `ui`, `route`, `theme`, `assets`, `form`, `i18n`), each documented with the artifacts it represents. Because a capability is a value rather than a plugin reference, ordering is expressed between *roles* in the pipeline, not between concrete implementations.

Sources: [capability.dart](lib/src/core/plugin_system/capability.dart#L1-L53)

The design intent is captured in the type's own doc comment: plugins declare `provides` and `dependsOn` as capability names rather than plugin ids, so a dependency survives a plugin being swapped for another implementation of the same capability. This is the seam that lets, for example, a different `ui` provider replace the controller without rewriting every downstream `dependsOn`. The named constants are kept deliberately distinct — `route` is documented as separate from `ui` because a route is a navigation edge, not a widget — which prevents accidental over-coupling when two concepts happen to emit similar-looking code.

Sources: [capability.dart](lib/src/core/plugin_system/capability.dart#L4-L52)

## The Plugin Contract: Declaring Roles

Every emitter implements `ZuraffaCodegenPlugin`, whose capability surface is just two getters. `provides` returns the capabilities this plugin makes available to the plugins after it; `dependsOn` returns the capabilities that must be planned before this plugin's `plan` runs, defaulting to the empty set. The contract is explicit that `plan` is pure — it reads the tree through the session's `FileSystem` and returns `FileOperation`s but never writes — which is what makes a plugin testable without a temp directory and keeps the ordering meaningful: a plugin may read what an earlier plugin planned, and nothing more.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65)

The "no capability" pattern is a first-class idiom, not an omission. The view and presenter plugins both return an empty `provides` and depend on `Capability.ui`, because the controller already provides `ui` and a view or presenter only forwards to it. Declaring no capability keeps the one-provider-per-capability invariant intact while still positioning the plugin correctly in the order.

Sources: [presenter_plugin.dart](lib/src/plugins/presenter/presenter_plugin.dart#L29-L35), [view_plugin.dart](lib/src/plugins/view/view_plugin.dart#L25-L30)

## Registration Invariants

Registration is where ambiguity is rejected up front, before any plugin runs. `register` enforces two invariants: a plugin id must be unique within the registry (`DuplicatePluginException` otherwise), and no two plugins may claim the same capability (`CapabilityConflictException` otherwise). The registry maintains a `_providerByCapability` map so the second claimant is detected immediately, and `registerAll` simply folds `register` over an iterable. These checks are what guarantee the `dependsOn` graph has exactly one provider per capability — the precondition the topological sort relies on.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L63-L91)

| Exception | Raised when | Key fields |
|---|---|---|
| `DuplicatePluginException` | Two plugins share an `id` | `id` |
| `CapabilityConflictException` | Two plugins provide the same capability | `capability`, `first`, `second` |
| `MissingCapabilityException` | A `dependsOn` capability has no provider | `pluginId`, `capability` |
| `PluginCycleException` | The `dependsOn` graph contains a cycle | `pluginIds` |

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L16-L61)

## Capability-Based Ordering

`ordered()` is the only place execution order is decided. It first builds a `capability → plugin` provider map, then verifies every `dependsOn` capability has a provider — throwing `MissingCapabilityException` before any plugin runs if one is absent. It then performs a **depth-first topological sort**: `visit` recurses into each dependency's provider first, pushes the plugin onto a `done` set, and appends it to the ordered list only after its dependencies. Independent plugins retain their registration order because the outer loop iterates `_plugins` in registration sequence and `done` short-circuits revisits.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L104-L147)

The cycle guard is what distinguishes this from a naive sort. Before recursing, `visit` checks whether the plugin already sits on the current `stack`; if it does, it slices the stack from that index and throws `PluginCycleException` carrying the actual cycle members — reporting the real cycle instead of overflowing the stack. The result is wrapped unmodifiable, so callers cannot mutate the resolved order.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L127-L146)

The default registry's capability graph is a shallow DAG rooted at `entity`. The diagram below shows the provider edges; plugins that only consume a capability (empty `provides`) sit at the leaves.

```mermaid
graph TD
    entity["entity · EntityPlugin"] --> usecase["usecase · UseCasePlugin"]
    entity --> repository["repository · RepositoryPlugin"]
    entity --> di["di · DiPlugin"]
    entity --> state["state · StatePlugin"]
    usecase --> state
    repository --> datasource["datasource · DataSourcePlugin"]
    state --> route["route · RoutePlugin"]
    state --> controller["ui · ControllerPlugin"]
    controller --> view["view · ViewPlugin"]
    controller --> presenter["presenter · PresenterPlugin"]
    entity --> mock["mock · MockPlugin"]
    entity --> cache["cache · CachePlugin"]
    entity --> sync["sync · SyncPlugin"]
    entity --> sqlite["sqlite · SqlitePlugin"]
    entity --> strategy["strategy · StrategyPlugin"]
    i18n["i18n · I18nPlugin"]
```

The concrete declarations behind this graph are summarized below. Note that `datasource`, `service`, `provider`, `mock`, `cache`, `sync`, `sqlite`, and `strategy` provide no capability — they are consumers positioned by their `dependsOn` — while `module`, `package`, `skeleton`, and `i18n` depend on nothing and therefore keep their registration order.

| Plugin | provides | dependsOn |
|---|---|---|
| `entity` | `entity` | — |
| `usecase` | `usecase` | `entity` |
| `repository` | `repository` | `entity` |
| `datasource` | — | `repository` |
| `state` | `state` | `entity`, `usecase` |
| `route` | `route` | `state` |
| `controller` | `ui` | `state` |
| `view` / `presenter` | — | `ui` |
| `di` | `di` | `entity` |
| `i18n` | `i18n` | — |

Sources: [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L35-L42), [controller_plugin.dart](lib/src/plugins/controller/controller_plugin.dart#L28-L32), [route_plugin.dart](lib/src/plugins/route/route_plugin.dart#L36-L39), [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L40-L43)

## Validation in Execution Order

`validateAll` runs every plugin's `validate` in the same `ordered()` sequence, wrapping the generation context in a `PluginContext` that carries the resolved capability set. The key property is that failures are **merged, not short-circuited**: `ValidationResult.merge` concatenates the `reasons` from both sides, so one run reports every problem instead of forcing the operator to fix them one at a time. A plugin can therefore reject a missing dependency at validation time — via `PluginContext.provides` — rather than failing halfway through `plan`.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L149-L160), [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L7-L38), [plugin_context.dart](lib/src/core/plugin_system/plugin_context.dart#L9-L25)

## The Default Registry

`zfaDefaultRegistry()` is the single source of truth for the built-in plugin set. It constructs a fresh `PluginRegistry` and registers every built-in emitter with **empty inputs** — the catalog's symbol sections come from resolved inputs at query time, while the registry fixes the `contractId`s and capabilities an agent can rely on. Both discoverability surfaces build from this one function: `zfa catalog --json` on the CLI and the `zuraffa_catalog` MCP tool, which is why the two never disagree on the plugin set.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L73)

The registry's construction documents a subtle but important constraint. The `ui`-providing skin/TUI plugins (`TuiPlugin`, `CompositeScaffolder`, `VocabularySchemaExporter`) are exported from the barrel but deliberately **not** registered here, because the registry enforces one provider per capability and `ControllerPlugin` already provides `Capability.ui` — registering a second `ui` provider would throw `CapabilityConflictException` by design. The plugins that declare no capability (`module`, `package`, `skeleton`, `i18n`) register cleanly alongside the rest.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L56-L71)

The default registry's guarantees are locked down by tests: it registers every built-in emitter, `ordered()` produces a full-length order with no missing capability, and `capabilities` contains at least `entity`, `usecase`, `repository`, `di`, `state`, `ui`, `route`, and `i18n`. These assertions are what keep the registry a reliable contract for downstream tooling.

Sources: [default_registry_test.dart](test/core/plugin_system/default_registry_test.dart#L5-L58)

## How the Registry Is Consumed

Two consumers turn the registry into agent-facing output. `ZfaCatalog.fromRegistry` walks `registry.plugins`, emitting for each a record of `id`, `name`, sorted `provides`, and sorted `dependsOn`, plus the sorted capability set and `contractId`s — every section sorted so identical input yields byte-identical JSON. On the MCP side, the `zfa_build` tool answers with exactly that catalog's `contractIds` and `capabilities`, giving an agent a deterministic inventory of the default build without reverse-engineering the plugin graph.

Sources: [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L141-L166), [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L117-L124)

## Where to Go Next

The ordering decided here feeds directly into the write phase — see [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback) for how the ordered `FileOperation`s are committed atomically. The plugin contract itself is dissected in [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out), and the deterministic JSON the registry produces is covered from the agent's perspective in [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server). For how the emitted artifacts are shaped per domain, continue to [Entity Contracts and `@ZorphyIntent` Command Types](13-entity-contracts-and-atzorphyintent-command-types).