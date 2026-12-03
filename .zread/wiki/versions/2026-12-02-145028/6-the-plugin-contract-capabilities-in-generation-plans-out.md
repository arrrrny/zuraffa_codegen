Every code generator eventually faces the same architectural fork: do plugins write files, or do they describe files? `zuraffa_codegen` takes the second path without exception. A plugin declares **what it can do** and **what it needs**, then returns a **plan** — a list of staged file operations plus human-readable notes. It never touches disk. This page documents that contract: the abstract interface, the capability vocabulary that orders it, the registry that resolves the order, and the versioned wire shape an out-of-process plugin must speak. Understanding this boundary is the prerequisite for reading anything else in the *Core Generation Engine* section, because every emitter in the catalog is a pure function of its inputs to one of these plans.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L7)

## The Shape of the Contract

The entire in-process contract is one abstract class with six members, four of which are lifecycle hooks. The library documentation states the invariant plainly: a plugin never writes to disk, it declares capabilities and produces a plan of `FileOperation`s, and the `GenerationTransaction` owns the write. That split is what makes a run atomic and a plugin testable without a temp directory — a test can hand a plugin an in-memory tree and assert on the returned operations, with no filesystem side effects to clean up.

| Member | Kind | Default | Role |
|---|---|---|---|
| `id` | `String get` | required | Stable identifier, unique within a registry |
| `name` | `String get` | required | Human-readable label for reports |
| `provides` | `Set<Capability> get` | required | Capabilities offered to plugins ordered after this one |
| `dependsOn` | `Set<Capability> get` | `const {}` | Capabilities that must be planned first |
| `validate` | `Future<ValidationResult>` | `success()` | Check configuration against the session |
| `plan` | `Future<GenerationPlan>` | empty plan | Produce the file operations contributed |
| `generate` | `Future<void>` | no-op | Observe the committed tree; a failure is a red run |
| `verify` | `Future<ValidationResult>` | `success()` | Assert the committed tree matches intent |

Only `id`, `name`, and `provides` are mandatory. The test suite pins this deliberately: a `_BarePlugin` that overrides nothing else validates clean, plans empty, generates, and verifies successfully, with `dependsOn` empty. The defaults exist so a plugin that only contributes files implements exactly one method.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65), [plugin_interface_test.dart](test/core/plugin_system/plugin_interface_test.dart#L52-L82)

The four hooks are not interchangeable, and their ordering is a correctness property rather than a convention. `plan` is **pure**: it reads the tree through the session's `FileSystem` and returns operations, but never writes. `generate` runs **after** the atomic commit, for work that must observe the committed tree. `verify` runs **last**, and a failed verify is a red run rather than a silent pass. The lifecycle enum names these four stages — `validate`, `plan`, `generate`, `verify` — and the enum is the single source of truth for stage identity.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L33-L64), [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L3-L5)

## Capabilities: The Ordering Currency

The subtle design decision is that plugins declare dependencies on **capability names**, not plugin ids. The `Capability` type is an `extension type const Capability(String name)` — a zero-cost wrapper whose equality and hashing are string equality, verified by a test asserting that equal names are equal capabilities and hash alike. Because the dependency is expressed against a capability, it **survives a plugin being swapped for another implementation of the same capability**: replacing the entity emitter does not invalidate the ten plugins that depend on `entity`.

The vocabulary is a closed set of eleven named constants, each documented with the concrete artifact it covers.

| Capability | Emits |
|---|---|
| `entity` | Reading and describing Zorphy entities |
| `usecase` | Use-case command types |
| `repository` | Repository contracts |
| `di` | Dependency-injection wiring |
| `state` | State and controller types |
| `ui` | View and component trees |
| `route` | Typed routes and the router table |
| `theme` | Design-system theme spec and reactive theme service |
| `assets` | Typed asset and font constants, validated against `pubspec.yaml` |
| `form` | Reactive form-field state slice `ZfaFormSlice<T>` |
| `i18n` | Typed localization surface, ICU messages, `activeLocale` signal |

Two of these carry explicit design rationale worth internalizing. `route` is documented as **distinct from `ui`** because a route is a navigation edge, not a widget — a feature may ship views without exposing a route, or a route table with no feature views of its own. Collapsing them would force a false ordering between navigation and rendering.

Sources: [capability.dart](lib/src/core/plugin_system/capability.dart#L4-L53)

## The Registry as the Only Ordering Authority

Ordering is centralized in `PluginRegistry` for a stated reason: the registry is the only place ordering is decided, because a plugin's `plan` may read what an earlier plugin planned, and the order must be a topological sort of the `dependsOn` graph rather than a hand-maintained list that silently drifts when a plugin is added. Registration itself enforces two invariants eagerly — a duplicate `id` throws `DuplicatePluginException`, and two plugins claiming the same capability throw `CapabilityConflictException` naming both claimants.

| Exception | Raised when | Verified by |
|---|---|---|
| `DuplicatePluginException` | Two plugins register the same `id` | `rejects a duplicate id` |
| `CapabilityConflictException` | Two plugins provide one capability | `rejects two plugins providing one capability` |
| `MissingCapabilityException` | A `dependsOn` capability has no provider | `reports a dependency no plugin provides` |
| `PluginCycleException` | The `dependsOn` graph contains a cycle | `reports a cycle instead of overflowing` |

The sort is a depth-first topological walk that tracks an explicit stack, so a cycle is reported as the actual offending plugin list instead of a stack overflow. Independent plugins keep registration order — a test registers `ui`-provider `b` before `entity`-provider `a` and asserts the order stays `['b', 'a']`, confirming the sort is a *stable* topological sort rather than a total reordering.

Sources: [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L1-L61), [plugin_registry_test.dart](test/core/plugin_system/plugin_registry_test.dart#L50-L121)

The resulting graph for the built-in set has `entity` as the single root, and the shape explains why the registry matters. The following diagram shows only the capability edges that the built-in plugins actually declare; the prerequisite is that an arrow points from a consumer to the capability it consumes, and the sort guarantees the provider is planned first.

```mermaid
graph TD
    entity["Capability.entity<br/>EntityPlugin"] --> usecase["Capability.usecase<br/>UseCasePlugin"]
    entity --> repository["Capability.repository<br/>RepositoryPlugin"]
    entity --> di["Capability.di<br/>DiPlugin"]
    entity --> form["Capability.form<br/>FormPlugin"]
    entity --> state["Capability.state<br/>StatePlugin"]
    usecase --> state
    repository --> datasource["DataSourcePlugin<br/>provides nothing"]
    state --> route["Capability.route<br/>RoutePlugin"]
    state --> ui["Capability.ui<br/>ControllerPlugin"]
    ui --> presenter["PresenterPlugin"]
    ui --> view["ViewPlugin"]
    theme["Capability.theme<br/>ThemePlugin"]
    assets["Capability.assets<br/>SkinPlugin"]
    i18n["Capability.i18n<br/>I18nPlugin"]
```

Three properties of this graph are load-bearing. First, `StatePlugin` declares **two** dependencies — `{Capability.entity, Capability.usecase}` — so it cannot be planned until both the entity and use-case emitters have run. Second, several plugins (`ServicePlugin`, `ProviderPlugin`, `DataSourcePlugin`) declare `provides => const {}`: they consume the graph without extending it, which is legal and common. Third, the registry enforces **one provider per capability**, and `zfaDefaultRegistry` documents the consequence explicitly — the `ui`-providing `TuiPlugin`, `CompositeScaffolder`, and `VocabularySchemaExporter` are exported but deliberately **not registered**, because `ControllerPlugin` already provides `Capability.ui` and a second registration would throw by design.

Sources: [state_plugin.dart](lib/src/plugins/state/state_plugin.dart#L36-L42), [service_plugin.dart](lib/src/plugins/service/service_plugin.dart#L41-L41), [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L40-L43), [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L56-L71)

## Validation Before Planning

Validation receives a `PluginContext` that bundles the generation session with the **resolved capability set** for the run. Its purpose is stated as rejection at the right time: a plugin can refuse a missing dependency during validation instead of failing halfway through `plan`. The probe is a single method, `provides(Capability)`, and a test confirms a plugin observes `true` for a capability present in the set and `false` for one absent.

The verdict type, `ValidationResult`, is constructed only through `success([message])` and `failure(reasons, [message])` factories, and its `reasons` list is wrapped unmodifiable — a test asserts that mutating it throws `UnsupportedError`. The important behavior is `merge`: reasons are **collected rather than short-circuited**, so one run reports every problem instead of making the operator fix them one at a time. `PluginRegistry.validateAll` folds every plugin's verdict through `merge` in execution order, and a test with two failing plugins asserts the final result contains both `'missing config'` and `'bad template'`.

Sources: [plugin_context.dart](lib/src/core/plugin_system/plugin_context.dart#L9-L25), [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L7-L38), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L149-L160), [plugin_registry_test.dart](test/core/plugin_system/plugin_registry_test.dart#L157-L199)

## Plans, Not Writes

`GenerationPlan` is a two-field value object: `operations`, the staged file mutations the plugin contributes, and `diagnostics`, human-readable notes such as warnings or skipped inputs for the run report. Both default to empty, and a test pins that default. The diagnostics channel matters operationally — a plugin that skips an input can say so in the report rather than silently emitting less than expected, and a test confirms a plan carrying `['skipped cache']` surfaces it.

The unit inside `operations` is `FileOperation`, which is itself a *plan* rather than a write. Its own documentation is explicit that nothing touches disk until `apply` runs, which is what makes the batch atomic: the transaction can validate every path, format every payload, and then commit — or roll back the ones already written. Each operation records `expectedHash` from the content the planner saw, so a concurrent edit cannot be silently overwritten unless `force` opts out.

| Factory | Constraint |
|---|---|
| `FileOperation.create` | File must not exist unless `force` |
| `FileOperation.update` | File must exist and still hold `previousContent` |
| `FileOperation.append` | Same conflict shape as `update`; concatenates on apply |
| `FileOperation.delete` | File must exist and still hold `previousContent` |

The purity of `plan` is what makes the whole surface reachable from an agent. The MCP code capability calls `plugin.plan(context)` on a fresh `GenerationContext` and reports back only the operation **paths**, never writing anything — the plan is inspectable as data. Emission discipline is preserved by routing all Dart text through `CodeBuilderFactory.emit`, keeping output 100% `package:code_builder` with zero `StringBuffer`.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L29), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L1-L33), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L123-L135), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L25)

## The External Wire Contract

An out-of-process plugin speaks a **versioned** contract over stdio JSON-RPC. The host never imports the plugin's code — discovery is purely the `zfa.yaml` manifest plus the wire shape. `ZfaPluginContract` carries `pluginApiVersion`, the plugin's `pluginId`, its `version`, and the `GeneratedFileSpec`s it contributes; the current build speaks exactly one version, pinned as `pluginApiVersion = 1`.

| Aspect | In-process plugin | External plugin |
|---|---|---|
| Discovery | Registered in `PluginRegistry` | `plugins:` list in `zfa.yaml` |
| Coupling | Imports `ZuraffaCodegenPlugin` | Imports nothing from the generator |
| Output unit | `FileOperation` list | `GeneratedFileSpec` (`path` + `contents`) |
| Ordering | `provides` / `dependsOn` capabilities | Not part of the wire contract |
| Version gate | Compile-time | `pluginApiVersion` checked at decode |

The end-to-end fixture makes the decoupling concrete: `sample_external_plugin.dart` reads one JSON-RPC request line and answers with one contract result line, importing only `dart:convert` and `dart:io`. The host launches it as a child process, issues one `zfa/pluginContract` request, decodes the reply, and **always** closes the transport — even when the contract is rejected, a behavior verified by two tests that track closure through both the success and failure paths.

Sources: [zfa_plugin_contract.dart](lib/src/core/plugin_system/zfa_plugin_contract.dart#L1-L72), [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L9-L14), [sample_external_plugin.dart](test/fixtures/sample_external_plugin.dart#L1-L28), [external_plugin_loader_test.dart](test/core/plugin_system/external_plugin_loader_test.dart#L162-L194)

## Failure Is Always Actionable

Every contract violation at the boundary resolves to `ZfaMisuseError`, and that type is engineered so remediation cannot be omitted: there is no constructor without a `fixHint`, and `toString` renders the hint as a `--> fix:` line matching the CLI exit protocol. The rationale is agent-facing — a raw `StateError` tells an agent *that* something is wrong but never *how* to fix it.

The version gate is the canonical example. A host reading an unknown `pluginApiVersion` refuses the plugin with a message naming both the host's version and the plugin's, plus a hint telling the operator which side to rebuild; a test drives a reply stamped `pluginApiVersion: 99` and asserts the rendered error contains `--> fix:`. Malformed payloads get the same treatment: `GeneratedFileSpec.fromJson` names the offending field in its hint so a bad plugin's output is actionable rather than a bare `TypeError`.

Sources: [zfa_misuse_error.dart](lib/src/core/errors/zfa_misuse_error.dart#L1-L26), [zfa_plugin_contract.dart](lib/src/core/plugin_system/zfa_plugin_contract.dart#L91-L128), [external_plugin_loader_test.dart](test/core/plugin_system/external_plugin_loader_test.dart#L138-L160)

## Writing a Plugin Against This Contract

The contract reduces to a short checklist, each item traceable to an enforced invariant. Declare an `id` unique in your registry, or registration throws. Declare `provides` as capabilities rather than plugin ids, and claim a capability no other registered plugin claims. Express ordering only through `dependsOn`, and keep the graph acyclic. Put configuration checks in `validate` and return every reason you find, since `merge` collects them. Build content through `CodeBuilderFactory.emit` and return `FileOperation`s from `plan` — never write. Use `generate` only for work that must see the committed tree, and `verify` to assert the outcome. If your plugin runs out of process, speak `pluginApiVersion` 1 and return `generatedFiles` as `{path, contents}` objects.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L38-L65), [plugin_registry.dart](lib/src/core/plugin_system/plugin_registry.dart#L69-L84), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L25)

## Where to Go Next

The contract is the input side of the engine; the session it runs against is the subject of [Generation Sessions and the Context Bag](7-generation-sessions-and-the-context-bag), which details the `GenerationContext`, `ContextStore`, and progress reporting that plugins read. What happens to a plan after it is returned — validation, formatting, commit, and rollback — is [Atomic Multi-File Generation Transactions](8-atomic-multi-file-generation-transactions). For the concrete set of emitters that implement this interface, continue to [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities), and for the shared `Spec`-assembly helpers they build on, see [Builder Factories and the Shared Pattern Library](12-builder-factories-and-the-shared-pattern-library). The constraints that keep emission byte-stable are covered in [Determinism and the Golden-Test Discipline](27-determinism-and-the-golden-test-discipline).