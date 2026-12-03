The data layer is where a generated Zuraffa application touches persistence, freshness policy, and offline reconciliation. This page documents the five emitters that own that layer: the mechanism-parameterized **DataSourcePlugin**, the entity-driven **SqlitePlugin**, **CachePlugin**, and **SyncPlugin**, and the CLI-driven **upcaster emitter** behind `zfa entity migrate`. All five share one architectural contract — capabilities in, a `GenerationPlan` of `FileOperation`s out, never a disk write — and all five are pure, deterministic functions of a resolved input value object. The scope here is the emitted artifacts and the invariants that keep them byte-identical and compilable; the plugin contract itself is covered in [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out), and the transaction that commits their output in [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback).

## The Shape of the Data Layer: Terminal Emitters on the Capability DAG

Every data-layer plugin is a **leaf** in the capability graph: each declares an empty `provides` set and only a `dependsOn` requirement, so it consumes an upstream capability and contributes nothing downstream. This is the structural signature of a terminal emitter — it turns resolved inputs into files and stops. The `DataSourcePlugin` depends on `Capability.repository` because it emits concrete implementations of the repository contract, while the SQLite, cache, and sync plugins depend on `Capability.entity` because they emit one artifact per resolved entity. Ordering is therefore total and conflict-free: the repository or entity capability is always planned first, and these plugins run after it without ever becoming a dependency for another plugin.

Sources: [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L33-L44), [sqlite_plugin.dart](lib/src/plugins/sqlite/sqlite_plugin.dart#L27-L38), [cache_plugin.dart](lib/src/plugins/cache/cache_plugin.dart#L27-L38), [sync_plugin.dart](lib/src/plugins/sync/sync_plugin.dart#L28-L39), [capability.dart](lib/src/core/plugin_system/capability.dart#L9-L17)

The following diagram traces how a single resolved `EntityDescriptor` fans out to three entity-driven emitters, while a separate `DataSourceSpec` list drives the mechanism-parameterized data-source emitter; every branch converges on one `GenerationPlan` that the transaction owns.

```mermaid
flowchart LR
    subgraph Inputs
        ED["EntityDescriptor<br/>(name, fields, snakeName)"]
        DSS["List&lt;DataSourceSpec&gt;<br/>(entityType, mechanism)"]
    end
    ED --> SQLite["SqlitePlugin"]
    ED --> Cache["CachePlugin"]
    ED --> Sync["SyncPlugin"]
    DSS --> DS["DataSourcePlugin"]
    SQLite --> Plan["GenerationPlan<br/>List&lt;FileOperation&gt;"]
    Cache --> Plan
    Sync --> Plan
    DS --> Plan
    Plan --> TX["GenerationTransaction<br/>(owns the write)"]
```

The shared input contract is the `EntityDescriptor` value object, produced once by the analyzer-facing resolver and consumed by every entity-driven emitter instead of re-reading the AST. It carries the clean entity name, the principal key, the ordered field list, and derived naming helpers such as `snakeName` (used for file stems) and `repositoryName` / `descriptorName` (used by sibling emitters). Keeping this in one place is what makes each plugin a pure function of its input and is the concrete application of the "input contract = kernel descriptors" rule.

Sources: [entity_descriptor.dart](lib/src/plugins/entity_descriptor.dart#L1-L42), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L8), [plugin_interface.dart](lib/src/core/plugin_system/plugin_interface.dart#L16-L29)

## DataSourcePlugin: One Concrete Source per Mechanism

The `DataSourcePlugin` is the only data-layer emitter that is parameterized by **mechanism** rather than by entity alone. Its constructor takes a `List<DataSourceSpec>`, where each spec pairs an `entityType` with a `mechanism` string (`Remote`, `Local`, `InMemory`), and its `plan` emits one file per spec at `lib/src/data/datasources/<mechanism>_<entity>_data_source.dart`, with the stem computed by the total, deterministic `snakeCase` conversion (so `Remote` + `User` + `DataSource` becomes `remote_user_data_source`). An empty spec list plans zero operations, which the plugin's test pins explicitly. The emitted class is a `final class <Mechanism><Entity>DataSource` that `implements <Entity>Repository` — carrying **zero `*Impl` suffix** — and it funnels every SDK error onto the `Result.failure` channel as an `AppFailure.from(error, stackTrace)`.

Sources: [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L13-L59), [naming.dart](lib/src/core/builder/shared/naming.dart#L9-L25), [datasource_plugin_test.dart](test/plugins/datasource/datasource_plugin_test.dart#L23-L51)

The actual class body is built by `RepositoryFactory.dataSource`, which is the single source of truth for the persistence-axis contract. Each data source is a `final class` that implements the six context-last CRUD and reactive-query methods (`getById`, `query`, `watch`, `save`, `patch`, `delete`), decodes with `<Entity>.fromWire(raw)` at the ingress boundary, and wraps the synchronous body in a `try`/`on Object catch` that returns `Result.failure(AppFailure.from(...))`. The injected backend seam is typed `<Mechanism>Backend`, so the consumer wires a concrete backend per mechanism while the emitted data source stays mechanism-agnostic in its logic.

Sources: [repository_factory.dart](lib/src/core/builder/factories/repository_factory.dart#L18-L119)

## SqlitePlugin: Typed Column Accessors over a `ZfaStore`

The `SqlitePlugin` emits, for every `EntityDescriptor`, a `sqlite_<entity>_data_source.dart` under `lib/src/data/datasources/`, whose `Sqlite<Entity>DataSource` is a `final class` over two fields: a `ZfaStore` backend and a `row` map the constructor seeds. Its defining feature is a **typed column accessor per field** — one method named after the field, returning the field's declared `valueType`, reading `row['<field>']` — so the entity's columns become a typed surface rather than stringly-typed map lookups. On top of the accessors it exposes a CRUD pair: `upsert` (async, delegating to `_store.upsert<Entity>(value)`) and `get` (returning `<Entity>?` via `_store.get<Entity>(key)?.value`). The `ZfaStore` symbol is referenced through the `core(...)` helper, which resolves to Layer 1 (`package:zuraffa_core`), keeping the store contract in the kernel.

Sources: [sqlite_plugin.dart](lib/src/plugins/sqlite/sqlite_plugin.dart#L1-L124), [emitter_support.dart](lib/src/plugins/emitter_support.dart#L19-L25), [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L12-L46)

The plugin's test proves the two properties that matter for trust: the emitted file contains the `Sqlite<Entity>DataSource` class and a typed accessor for every field, and the emission carries **no `StringBuffer`** — the AGENTS.md rule 2 constraint that all output flows exclusively through `package:code_builder`.

Sources: [sqlite_plugin_test.dart](test/plugins/sqlite/sqlite_plugin_test.dart#L40-L58), [AGENTS.md](AGENTS.md#L8-L11)

## CachePlugin: A Typed Freshness-Policy Wrapper

The `CachePlugin` emits `<entity>_cache_policy.dart` under `lib/src/cache/`, whose `<Entity>CachePolicy` is a `final class` wrapping the kernel's closed `ZfaCachePolicy` union. It exposes two named strategies as methods: `policy()`, returning `ZfaCachePolicy.staleWhileRevalidate()`, and `offlineFirst()`, returning `ZfaCachePolicy.offlineFirst()`. Like the SQLite plugin, it references `ZfaCachePolicy` through `core(...)`, anchoring the freshness vocabulary in Layer 1 so a repository can declare its strategy per entity without the generator re-declaring the union. The wrapper is deliberately thin — it names intent (`staleWhileRevalidate`, `offlineFirst`) as typed methods rather than exposing raw enum values.

Sources: [cache_plugin.dart](lib/src/plugins/cache/cache_plugin.dart#L1-L73), [cache_plugin_test.dart](test/plugins/cache/cache_plugin_test.dart#L37-L52)

## SyncPlugin: Three-Way Patch Merge over a `ZfaSyncOutbox`

The `SyncPlugin` emits `<entity>_sync_adapter.dart` under `lib/src/sync/`, whose `<Entity>SyncAdapter` wraps a `ZfaSyncOutbox<Entity>` and resolves conflicts through the entity's own descriptor. Its `conflictingPaths(local, remote)` method takes two `ZorphyPatch<Entity>` values and returns `Set<String>` by delegating to `<Entity>.descriptor.conflictingPaths(local, remote)` — the exact conflict set a three-way merge surfaces — while `enqueue(key, localPatch, baseSnapshot)` returns a `ZfaSyncEntry<Entity>` from the outbox. Unlike the SQLite and cache plugins, the sync adapter imports Layer 3 (`package:zuraffa/zuraffa.dart` as `zfa`) because `ZfaSyncOutbox`, `ZfaSyncEntry`, and `ZorphyPatch` are application-package symbols. The plugin's test additionally asserts **determinism**: two `plan` runs over the same descriptor yield byte-identical path-and-content output, the concrete realization of AGENTS.md rule 3.

Sources: [sync_plugin.dart](lib/src/plugins/sync/sync_plugin.dart#L1-L131), [sync_plugin_test.dart](test/plugins/sync/sync_plugin_test.dart#L42-L78), [AGENTS.md](AGENTS.md#L11-L11)

The table below summarizes the four registry-resident data-layer emitters side by side, making the mechanism-versus-entity parameterization split and the Layer 1/Layer 3 sourcing difference explicit.

| Plugin | `id` | `dependsOn` | Output path | Emitted type | Kernel symbols (layer) |
| --- | --- | --- | --- | --- | --- |
| `DataSourcePlugin` | `datasource` | `repository` | `lib/src/data/datasources/<mechanism>_<entity>_data_source.dart` | `<Mechanism><Entity>DataSource` | `<Entity>Repository`, `Result`, `AppFailure` (L3 app) |
| `SqlitePlugin` | `sqlite` | `entity` | `lib/src/data/datasources/sqlite_<entity>_data_source.dart` | `Sqlite<Entity>DataSource` | `ZfaStore` (L1) |
| `CachePlugin` | `cache` | `entity` | `lib/src/cache/<entity>_cache_policy.dart` | `<Entity>CachePolicy` | `ZfaCachePolicy` (L1) |
| `SyncPlugin` | `sync` | `entity` | `lib/src/sync/<entity>_sync_adapter.dart` | `<Entity>SyncAdapter` | `ZfaSyncOutbox`, `ZfaSyncEntry`, `ZorphyPatch` (L3) |

Sources: [datasource_plugin.dart](lib/src/plugins/datasource/datasource_plugin.dart#L46-L58), [sqlite_plugin.dart](lib/src/plugins/sqlite/sqlite_plugin.dart#L40-L49), [cache_plugin.dart](lib/src/plugins/cache/cache_plugin.dart#L40-L48), [sync_plugin.dart](lib/src/plugins/sync/sync_plugin.dart#L41-L49), [spec_library.dart](lib/src/core/builder/shared/spec_library.dart#L21-L33)

## Migrations: The Upcaster Chain Behind `zfa entity migrate`

Schema migration is the one data-layer concern that is **not** a registry plugin. Instead it is a pure emitter function, `buildUpcasterLibrary({entity, fromVersion, toVersion})`, wrapped by the `zfa entity migrate <Entity> --from <n> --to <m>` CLI subcommand. The emitter produces one `_<snake>V<n>ToV<n+1>` step per hop in `[fromVersion, toVersion)` plus a `migrate<Entity>(raw, fromVersion)` runner. Each step copies the wire map (`Map<String, Object?>.of(raw)`), stamps the next `schemaVersion`, and returns it — the copy is precisely what prevents the upcaster from mutating the persisted map it was handed, so a v1 payload decodes through a v2 entity with no data loss. The runner applies every step whose hop starts at or below the running `fromVersion`, then stamps the target `schemaVersion`, and it **rejects** a runtime `fromVersion` below the baked `--from` with a `RangeError.range` rather than silently under-transforming.

Sources: [upcaster_emitter.dart](lib/src/plugins/migrate/upcaster_emitter.dart#L1-L120), [entity_command.dart](lib/src/cli/entity_command.dart#L1-L8)

```mermaid
flowchart TD
    raw["raw: Map&lt;String,Object?&gt;"] --> copy["current = Map.of(raw)"]
    copy --> guard{"fromVersion &lt; baked --from ?"}
    guard -->|yes| reject["throw RangeError.range(...)"]
    guard -->|no| s1["if fromVersion &lt;= 1:<br/>current = _productV1ToV2(current)"]
    s1 --> s2["if fromVersion &lt;= 2:<br/>current = _productV2ToV3(current)"]
    s2 --> stamp["current['schemaVersion'] = toVersion"]
    stamp --> out["return current"]
```

The CLI shell around the emitter is a strict grammar validator: it rejects unknown subcommands and flags, requires exactly one PascalCase entity name (validated by a regex that forbids leading lowercase and stray underscores so the stem flows cleanly into `snakeCase`), requires both `--from` and `--to`, enforces `--from >= 1`, and enforces `--to > --from` because migration only upgrades. On success it writes the deterministic library to `lib/migrations/<entity>_migrate.dart` under the effective working directory and prints an `emitted migrate<Entity> (from -> to): <relative>` line. Every failure path returns a usage exit code with a `--> fix:` line, consistent with the exit-code protocol.

Sources: [entity_command.dart](lib/src/cli/entity_command.dart#L28-L156), [naming.dart](lib/src/core/builder/shared/naming.dart#L9-L25)

The upcaster's test suite is the strictest in the data layer because it exercises all three trust tiers at once: a **golden** assertion on the emitted shape (the runner signature, the per-hop guard, the `schemaVersion` stamp, the `RangeError`), a **compiles-clean** gate that runs `dart analyze` on the emitted library in a temp package, and a **runtime** gate that actually executes the upcaster to prove a v1 payload emerges stamped at v2 with its data intact and the input map unmutated — plus a second runtime case proving a below-`--from` payload is rejected rather than under-transformed.

Sources: [upcaster_emitter_test.dart](test/plugins/migrate/upcaster_emitter_test.dart#L19-L186), [AGENTS.md](AGENTS.md#L12-L12)

## Cross-Cutting Invariants: Determinism, Zero `StringBuffer`, and Structural Validity

All five emitters obey the same non-negotiable rules that govern the whole generator. Emission is **100% `package:code_builder` with zero `StringBuffer`**; output is **deterministic** (same input yields byte-identical output, no timestamps or hash-order iteration); and every generator ships a golden test plus a compiles-clean test. The data-layer plugins satisfy the code_builder constraint by building only `Spec` fragments through the shared `emitter_support` helpers (`finalClass`, `finalField`, `method`, `generatedFile`), which route all Dart text through `CodeBuilderFactory.emit`.

Sources: [emitter_support.dart](lib/src/plugins/emitter_support.dart#L1-L70), [AGENTS.md](AGENTS.md#L8-L15)

Because per-plugin tests only `contains(...)`-match the emitted string, a plugin that emits structurally invalid Dart could still pass green. The `emitted_dart_validity_test` closes that gap for the cache, sync, and sqlite plugins (alongside the other v8 emitters) by parsing each emitted file and asserting the structural invariants whose violation makes output uncompilable — no top-level `return this;`, no uninitialized `final` field, no accessor reading an undeclared `row`. This is the deliberate structural-instead-of-live-analyzer fallback, since the emitted files reference app-level Layer 3 types that only exist in the consumer's package.

Sources: [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L21-L83), [emitted_dart_validity_test.dart](test/plugins/emitted_dart_validity_test.dart#L149-L160)

## Registry Placement and the Catalog Seam

All four registry-resident data-layer plugins are registered with **empty inputs** in `zfaDefaultRegistry`, the single registry both the `zfa catalog --json` CLI surface and the `zuraffa_catalog` MCP tool build from — so the two discoverability surfaces never disagree on the plugin set. Registration order mirrors the capability DAG: `DataSourcePlugin` follows `RepositoryPlugin`, and `CachePlugin`, `SyncPlugin`, and `SqlitePlugin` follow the entity and DI emitters. Because each declares an empty `provides` set, none of them triggers the one-provider-per-capability conflict that keeps the `ui`-providing plugins out of this registry.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L36-L73), [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L56-L62)

## Where to Go Next

Having traced how the data layer turns resolved inputs into persistence, cache, sync, and migration artifacts, continue with the emitters that consume those contracts and the trust gates that verify them. For the DI wiring that binds these data sources into repositories, read [Use Cases, Repositories, Services, and Providers](14-use-cases-repositories-services-and-providers) and [State, Controllers, Views, and Module Wiring](15-state-controllers-views-and-module-wiring). For the exact contract these plugins implement and the plan they return, see [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry). To understand how their `FileOperation`s are committed atomically, read [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback), and for the determinism and compiles-clean guarantees that gate every emission, see [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam) and [Testing Strategy: Golden Fixtures and Compiles-Clean Gates](29-testing-strategy-golden-fixtures-and-compiles-clean-gates).