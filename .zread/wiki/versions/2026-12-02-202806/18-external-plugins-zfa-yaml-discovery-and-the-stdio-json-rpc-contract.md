External plugins let a third party extend the generator **without the host ever importing their code**. Discovery is a manifest read plus a wire handshake: the host reads a `plugins:` list out of `zfa.yaml`, launches each entry as its own operating-system process, and asks it — over stdio JSON-RPC 2.0 — for a versioned `ZfaPluginContract` describing the files it wants to contribute. This page documents that boundary end to end: the manifest schema, the transport, the exact request/response shape, the version gate, and the failure modes that make a misbehaving plugin *actionable* rather than a bare stack frame. It is the external counterpart to the in-process [Plugin Contract](8-the-plugin-contract-capabilities-in-generation-plans-out), and it deliberately shares none of that machinery — the two meet only at the `GeneratedFileSpec`/`FileOperation` seam.

Sources: [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L9-L14), [zfa_plugin_contract.dart](lib/src/core/plugin_system/zfa_plugin_contract.dart#L1-L9)

## The Discovery Model: Manifest Plus Wire, Never Import

The foundational constraint is stated at the type level: `ExternalPluginConfig` documents that "the host never imports the plugin's code — discovery is purely the manifest plus the wire contract." A plugin is an opaque executable identified by a stable `id`, launched via `command` plus optional `arguments`; the host learns nothing about it except what it chooses to return over the wire. This is what makes an external plugin genuinely *external*: it can be written in any language, shipped as any binary, and swapped without recompiling the generator, because the only coupling is the JSON shape pinned by `ZfaPluginContract`.

The end-to-end acceptance fixture proves the property concretely — the sample plugin "imports nothing from the generator, which is the whole point of external discovery." It reads a single JSON-RPC request line from stdin and writes a single contract-result line to stdout, and the host drives it through the *real* stdio transport with no fake and no in-process call.

Sources: [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L9-L30), [sample_external_plugin.dart](test/fixtures/sample_external_plugin.dart#L1-L28), [external_plugin_e2e_test.dart](test/core/plugin_system/external_plugin_e2e_test.dart#L6-L31)

The following diagram shows the two-stage architecture: a pure manifest parse (`discoverExternalPlugins`) that produces configs, and a per-plugin launch-and-handshake (`loadExternalPlugin`) that produces a contract. The host code between them is where a caller decides what to do with each returned `GeneratedFileSpec`.

```mermaid
flowchart TD
    A["zfa.yaml document"] -->|"discoverExternalPlugins"| B["List&lt;ExternalPluginConfig&gt;"]
    B -->|"for each config"| C["loadExternalPlugin"]
    C -->|"start(command, arguments)"| D["PluginTransport (child process)"]
    D -->|"request('zfa/pluginContract')"| E["ZfaPluginContract.fromJson"]
    E --> F["pluginId + version + generatedFiles"]
    F -->|"host stages each spec"| G["FileOperation → GenerationTransaction"]
    E -.->|"unknown pluginApiVersion"| H["ZfaMisuseError + fix hint"]
    D -.->|"exit / timeout / error"| H
```

Sources: [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L99-L188), [file_operation.dart](lib/src/core/transaction/file_operation.dart#L1-L16)

## The `zfa.yaml` Manifest Schema

`discoverExternalPlugins` is a pure function over the YAML text: it `loadYaml`s the document, requires the top level to be a mapping, and reads the `plugins` key. An **absent or empty `plugins` key yields an empty list** — a project with no external plugins is valid, not an error — while a present-but-non-list `plugins`, or a non-mapping entry, surfaces a `ZfaMisuseError` whose fix hint names the exact shape expected. Each entry is normalized through `ExternalPluginConfig.fromJson`, which refuses a missing or non-string `id`/`command` and a non-list or non-string-element `arguments`, again with a field-specific fix hint.

| Field | Required | Type | Meaning | Failure if absent/wrong |
|-------|----------|------|---------|-------------------------|
| `id` | yes | non-empty string | The plugin's stable identifier | `ZfaMisuseError` naming `"id"` |
| `command` | yes | non-empty string | Executable that starts the process | `ZfaMisuseError` naming `"command"` |
| `arguments` | no | list of strings | Extra args passed to `command` (defaults to `[]`) | `ZfaMisuseError` naming `"arguments"` |

A representative manifest and the config it decodes to:

```yaml
plugins:
  - id: zfa.forms
    command: zfa-forms
    arguments: [--stdio]
  - id: zfa.audit
    command: zfa-audit
```

Sources: [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L32-L145), [external_plugin_loader_test.dart](test/core/plugin_system/external_plugin_loader_test.dart#L82-L108)

## The stdio JSON-RPC Transport

The wire boundary is abstracted behind `PluginTransport` (`start` / `request` / `close`) so the loader can be driven in tests without spawning a process; the production implementation is the private `_StdioPluginTransport`, which speaks JSON-RPC 2.0 over a child process's stdin/stdout. The request envelope is fixed: `{"jsonrpc": "2.0", "id": 1, "method": <method>, "params": <params>}`, written as one line and flushed. The loader issues exactly one method — `kZfaPluginContractMethod`, the constant `'zfa/pluginContract'` — and decodes the single reply line.

The transport is engineered against four concrete deadlock and liveness hazards, each documented inline:

- **Subscribe before writing.** stdout is turned into a *broadcast* stream and the reply subscription is attached before the request is written, so a line the plugin emits-and-flushes the instant it sees the request cannot be missed. A one-shot `.first` read would leave a subscription pending on timeout.
- **Always drain stderr.** A plugin that writes more than the OS pipe buffer (~64KB) before answering would block on that write and never emit its reply; stderr is therefore drained continuously, keeping a bounded 20-line tail so a crash can be reported with its real cause.
- **Exit-before-answer is the real error.** If the process exits non-zero without replying, `request` completes with a `ZfaMisuseError` carrying the exit code and stderr tail, instead of a generic 30-second `TimeoutException`.
- **Bounded teardown.** `close` closes stdin, then waits at most 5 seconds for exit before `kill()`ing, and never throws — a plugin that ignores stdin EOF cannot hang the `finally`.

Sources: [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L147-L322), [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L324-L347)

The handshake sequence below traces a single `loadExternalPlugin` call, including the three points at which a failure short-circuits to a `ZfaMisuseError` while still guaranteeing the transport is closed.

```mermaid
sequenceDiagram
    participant Host as loadExternalPlugin
    participant T as PluginTransport
    participant P as Plugin process
    Host->>T: start(command, arguments)
    T->>P: Process.start (subscribe stdout, drain stderr)
    Host->>T: request("zfa/pluginContract", {})
    T->>P: write JSON-RPC 2.0 line + flush
    alt healthy reply
        P-->>T: one JSON line {jsonrpc, id, result}
        T-->>Host: result map
    else plugin exits first
        P-->>T: nonzero exit (stderr tail captured)
        T-->>Host: ZfaMisuseError (exit code + tail)
    else no reply in 30s
        T-->>Host: TimeoutException
    end
    Host->>Host: ZfaPluginContract.fromJson(result)
    Host->>T: close() (always, in finally)
```

Sources: [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L170-L322), [external_plugin_loader_test.dart](test/core/plugin_system/external_plugin_loader_test.dart#L162-L194)

## The Versioned Contract and the `pluginApiVersion` Gate

`ZfaPluginContract` is the single source of truth for the wire shape. It carries `pluginApiVersion` (a `static const int` fixed at `1` — "the only plugin API version this build speaks"), the plugin's own `pluginId` and `version`, and the `generatedFiles` it contributes. `fromJson` checks `pluginApiVersion` **before anything else**: a mismatch throws a `ZfaMisuseError` whose fix hint names *both* the host's and the plugin's version, so an operator knows which side to rebuild. Only after the version gate passes does it decode `pluginId`, `version`, and each `GeneratedFileSpec` (path + contents), wrapping any malformed payload in a fix-hinted error rather than a raw `TypeError`.

| Contract field | Type | Role |
|----------------|------|------|
| `pluginApiVersion` | int (const `1`) | Version gate; host refuses any other value |
| `pluginId` | string | The plugin's stable id (echoes the manifest `id`) |
| `version` | string | The plugin's own version string |
| `generatedFiles` | list of `{path, contents}` | Files the plugin wants written; staged into `FileOperation`s |

Sources: [zfa_plugin_contract.dart](lib/src/core/plugin_system/zfa_plugin_contract.dart#L13-L128), [external_plugin_loader_test.dart](test/core/plugin_system/external_plugin_loader_test.dart#L138-L160)

## Failure Semantics: Every Error Is Actionable

Every rejection in this subsystem is a `ZfaMisuseError`, whose constructor *requires* a `fixHint` and whose `toString` renders the hint as the same `--> fix:` line the CLI exit protocol uses. This is a deliberate design invariant — "a misuse error without a remediation is the raw `StateError` this type exists to replace" — so an agent parsing generator output always receives a next step. The external-plugin path exercises this across the full failure surface: invalid YAML, wrong top-level shape, malformed entries, unknown `pluginApiVersion`, non-object replies, JSON-RPC `error` fields, non-object results, and non-zero exits.

| Failure condition | Where detected | Fix-hint intent |
|-------------------|----------------|-----------------|
| Invalid YAML / non-mapping root | `discoverExternalPlugins` | Fix `zfa.yaml` syntax / add `plugins` key |
| Missing `id`/`command`, bad `arguments` | `ExternalPluginConfig.fromJson` | Name the offending field and show an example |
| Unknown `pluginApiVersion` | `ZfaPluginContract.fromJson` | Rebuild plugin against host version (both named) |
| JSON-RPC `error` in reply | `_StdioPluginTransport.request` | Fix plugin to answer with a contract result |
| Non-object reply / result | `_StdioPluginTransport.request` | Return one JSON-RPC 2.0 contract object |
| Non-zero exit before answer | `_StdioPluginTransport.request` | Run the command by hand; includes stderr tail |
| No reply within 30s | `_StdioPluginTransport.request` | `TimeoutException` (transport still closed) |

Sources: [zfa_misuse_error.dart](lib/src/core/errors/zfa_misuse_error.dart#L1-L26), [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L37-L145), [external_plugin_loader.dart](lib/src/core/plugin_system/external_plugin_loader.dart#L286-L314)

## Relationship to the In-Process Registry and Next Steps

External plugins are architecturally distinct from the built-in `PluginRegistry`. The registry governs *in-process* emitters — enforcing one provider per capability, topological `dependsOn` ordering, and capability-conflict detection (covered in [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry)). External plugins never enter that registry; they contribute `GeneratedFileSpec`s over the wire, which the host stages into `FileOperation`s for the atomic `GenerationTransaction` (covered in [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback)). Note also that this stdio JSON-RPC surface is *not* the MCP server: the [MCP stdio server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server) is a host-facing tool the generator exposes, whereas the external-plugin transport is a generator-as-client channel the generator opens to a child. The loader is exported from the public barrel and exercised end to end by tests; the seam at which its returned files join a real run is the transaction commit.

Sources: [default_registry.dart](lib/src/core/plugin_system/default_registry.dart#L1-L73), [zuraffa_codegen.dart](lib/zuraffa_codegen.dart#L35-L45), [external_plugin_e2e_test.dart](test/core/plugin_system/external_plugin_e2e_test.dart#L1-L45)

To go deeper: follow the file-contribution seam into [Atomic Multi-File Commits: Transactions, Conflict Policies, and Rollback](10-atomic-multi-file-commits-transactions-conflict-policies-and-rollback), see how the `--> fix:` line is standardized in [Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line), or contrast this client-side transport with the host-facing [Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server).