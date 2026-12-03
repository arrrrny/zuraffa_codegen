Every generation plugin in `zuraffa_codegen` speaks one deliberately narrow contract: it declares the **capabilities** it provides and depends on, and it returns a **GenerationPlan** — a list of staged file operations plus human-readable diagnostics. A plugin never touches the disk. That single constraint is the architectural keystone of the whole generator: because plugins only *describe* what they want written, the [GenerationTransaction](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback) can validate, format, and commit the entire batch atomically, and a plugin becomes a pure, testable function of its inputs to a plan. This page dissects that contract — its types, its four lifecycle hooks, and the guarantees each hook makes — so you can implement a plugin with confidence.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L1-L7)

## The Shape of the Contract

The contract is defined by `ZuraffaCodegenPlugin`, an abstract class whose docstring states the rule plainly: *"A plugin never writes to disk. It declares the capabilities it provides and needs, then produces a plan of FileOperations; the GenerationTransaction owns the write."* The class exposes two identity getters (`id`, `name`), two capability sets (`provides`, `dependsOn`), and four lifecycle hooks (`validate`, `plan`, `generate`, `verify`), each with a sensible default so a minimal plugin only overrides what it needs.

The following diagram shows how the contract's types relate. A plugin declares **capabilities** (typed names, not plugin ids) and produces a **GenerationPlan** whose `operations` are **FileOperation** objects. The **GenerationContext** is the session bag handed to every hook, and **PluginContext** wraps it during validation with the resolved capability set.

```mermaid
classDiagram
    class ZuraffaCodegenPlugin {
        +String id
        +String name
        +Set~Capability~ provides
        +Set~Capability~ dependsOn
        +validate(PluginContext) ValidationResult
        +plan(GenerationContext) GenerationPlan
        +generate(GenerationContext) void
        +verify(GenerationContext) ValidationResult
    }
    class GenerationPlan {
        +List~FileOperation~ operations
        +List~String~ diagnostics
    }
    class FileOperation {
        +FileOperationType type
        +String path
        +String content
    }
    class Capability {
        +String name
    }
    class GenerationContext {
        +FileSystem fileSystem
        +ContextStore store
        +GenerationOptions options
    }
    class PluginContext {
        +GenerationContext generation
        +Set~Capability~ capabilities
        +provides(Capability) bool
    }
    ZuraffaCodegenPlugin ..> GenerationPlan : plan returns
    ZuraffaCodegenPlugin ..> Capability : provides / dependsOn
    ZuraffaCodegenPlugin ..> GenerationContext : hooks receive
    ZuraffaCodegenPlugin ..> PluginContext : validate receives
    GenerationPlan o-- FileOperation : stages
    PluginContext o-- GenerationContext : wraps
```

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L65), [capability.dart](lib/src/core/plugin_system/capability.dart#L1-L9), [plugin_context.dart](lib/src/core/plugin_system/plugin_context.dart#L9-L25)

## Capabilities: The Unit of Ordering

A **Capability** is an `extension type` wrapping a `String` name, and it is the *only* unit of ordering between plugins. The design intent is stated in the source: plugins declare dependencies as capability names *"rather than plugin ids, so a dependency survives a plugin being swapped for another implementation of the same capability."* This is what lets the registry substitute implementations without rewriting dependency graphs.

The built-in capability vocabulary is a fixed set of typed constants — `entity`, `usecase`, `repository`, `di`, `state`, `ui`, `route`, `theme`, `assets`, `form`, and `i18n`. Note the deliberate distinction between `ui` and `route`: a route is a navigation edge, not a widget, so a feature may ship views without exposing a route. The table below summarizes each capability and what it represents.

| Capability | Represents |
|---|---|
| `entity` | Reading and describing Zorphy entities |
| `usecase` | Emitting use-case command types |
| `repository` | Emitting repository contracts |
| `di` | Emitting dependency-injection wiring |
| `state` | Emitting state and controller types |
| `ui` | Emitting view and component trees |
| `route` | Emitting typed routes and the router table |
| `theme` | Emitting the design-system theme spec and reactive theme service |
| `assets` | Emitting typed asset and font constants validated against `pubspec.yaml` |
| `form` | Emitting the reactive form-field state slice `ZfaFormSlice<T>` |
| `i18n` | Emitting the typed localization surface and the identical-keys verify gate |

Sources: [capability.dart](lib/src/core/plugin_system/capability.dart#L9-L53)

## The Four Lifecycle Hooks

The contract defines four hooks, run in a fixed order. Each has a default implementation, so a plugin that only emits files need override just `plan`. The critical semantic split is that **`plan` is pure** — it reads the tree and returns operations but never writes — while `generate` runs *after* the atomic commit for work that must observe the committed tree, and `verify` runs last and turns problems into a red run.

```mermaid
flowchart LR
    A[validate] --> B[plan]
    B --> C[GenerationTransaction commit]
    C --> D[generate]
    D --> E[verify]
    style B fill:#e8f5e9
    style C fill:#fff3e0
    style E fill:#ffebee
```

The table below contrasts the four hooks by their input, their return, and the guarantee each makes.

| Hook | Input | Returns | Guarantee |
|---|---|---|---|
| `validate` | `PluginContext` | `ValidationResult` | Reject a missing dependency before `plan` runs; reasons are collected, not short-circuited |
| `plan` | `GenerationContext` | `GenerationPlan` | Pure: reads the tree, stages operations, writes nothing |
| `generate` | `GenerationContext` | `void` | Runs after commit; a failure here is a red run |
| `verify` | `GenerationContext` | `ValidationResult` | Asserts the committed tree matches intent; a failed verify is a red run, not a silent pass |

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L31-L65), [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L4-L38)

The `ValidationResult` type reinforces the "collect every problem" philosophy. Its `failure` factory takes a `List<String>` of reasons and its `merge` method concatenates the reasons of two results, so one run reports every problem instead of forcing the operator to fix them one at a time. `PluginContext` carries the resolved capability set so a plugin can call `context.provides(Capability.entity)` during validation and fail fast on a missing dependency.

Sources: [plugin_lifecycle.dart](lib/src/core/plugin_system/plugin_lifecycle.dart#L7-L38), [plugin_context.dart](lib/src/core/plugin_system/plugin_context.dart#L14-L25)

## The Plan: Operations and Diagnostics

`GenerationPlan` is a `const` value class with two fields: `operations` (the staged `FileOperation` mutations the plugin contributes) and `diagnostics` (human-readable notes such as warnings or skipped inputs for the run report). Both default to empty, so `const GenerationPlan()` is a valid no-op plan. A `FileOperation` is itself a staged mutation — `create`, `update`, `append`, or `delete` — that records the content it wants plus enough evidence (`expectedHash`, `previousContent`) for the [ConflictDetector](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback) to detect a concurrent edit. Nothing reaches the disk until the transaction calls `apply`.

Sources: [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L29), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L15-L33)

## The Contract in Practice

The `UseCasePlugin` is the canonical minimal implementation: it declares `provides => {Capability.usecase}`, `dependsOn => {Capability.entity}`, and overrides only `plan`, returning one `FileOperation.create` per use case with content produced by `CodeBuilderFactory.emit`. The `EntityPlugin` follows the same shape, providing `Capability.entity` with no dependencies and emitting one annotated library per entity. Both are pure functions of their spec lists to a `GenerationPlan`.

The `I18nPlugin` demonstrates the fuller contract: it overrides `validate` (checking that each message sets exactly one of value/plural/gender and that case keys are legal), `plan` (two colocated files), and `verify` (re-reading the locale files to assert identical key sets). The `SkinPlugin` similarly pairs a `plan` that emits `AppAssets` with a `verify` that re-scans the pubspec declaration and fails the run when a declared asset is missing from the tree. These plugins show that `validate` and `verify` are where a plugin enforces cross-file invariants that a single `plan` cannot.

Sources: [usecase_plugin.dart](lib/src/plugins/usecase/usecase_plugin.dart#L41-L80), [entity_plugin.dart](lib/src/plugins/entity/entity_plugin.dart#L55-L84), [i18n_plugin.dart](lib/src/plugins/i18n/i18n_plugin.dart#L77-L188), [skin_plugin.dart](lib/src/plugins/skin/skin_plugin.dart#L34-L57)

## The External Contract: Capabilities Beyond the Process Boundary

The same "capabilities in, files out" philosophy extends across the process boundary to external plugins. An external plugin is discovered through `zfa.yaml`, launched as its own process, and speaks the versioned `ZfaPluginContract` over stdio JSON-RPC. The wire shape pins a `pluginApiVersion` the host checks *before* anything else: a host that reads an unknown version refuses the plugin with a `ZfaMisuseError` carrying a fix hint rather than mis-decoding the payload. The plugin's reply is a list of `GeneratedFileSpec` objects (`path` + `contents`) — the wire-level analogue of a `GenerationPlan`'s operations, which the host stages into file operations. The host never imports the plugin's code; discovery is purely the manifest plus the wire contract.

Sources: [zfa_plugin_contract.dart](lib/src/core/plugin_system/zfa_plugin_contract.dart#L1-L128), [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L9-L14)

## Where to Go Next

You now understand the contract every plugin implements. The natural next step is to see how the registry turns a set of these contracts into a deterministic execution order — [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry) — followed by [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback) to see how the staged operations become bytes on disk. To understand the session bag that every hook receives, read [Generation Sessions: Injectable File Systems, Context Stores, and Progress](12-generation-sessions-injectable-file-systems-context-stores-and-progress). For the external wire contract in depth, see [External Plugins: `zfa.yaml` Discovery and the stdio JSON-RPC Contract](18-external-plugins-zfa-yaml-discovery-and-the-stdio-json-rpc-contract).