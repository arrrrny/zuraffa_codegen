This page is the bridge between the `zfa` operator and an **AI coding agent**. It documents the two machine-facing surfaces the generator ships: a **deterministic catalog JSON** that lets an agent discover everything a build can emit without reverse-engineering the plugin graph, and a pair of **MCP (Model Context Protocol) stdio servers** that expose that catalog — plus codegen planning, verification gates, and live-app introspection — as JSON-RPC 2.0 tools. The scope here is the *agent contract*: what the bytes look like, why they are byte-stable, and how the two transports (CLI and MCP) are kept from diverging. The plugin internals that produce the symbols, and the runtime the X-Ray tools inspect, are covered on their own pages.

## Two Servers, One Contract

The generator exposes **two distinct MCP servers**, and understanding why there are two is the first architectural decision an integrator must make. The smaller server, `zuraffa_catalog` (issue #60), is a *discoverability* surface: it advertises exactly one generator tool, `zuraffa_catalog`, whose result is the same deterministic JSON `zfa catalog --json` prints, plus the two live X-Ray tools when a VM bridge is attached. The larger server, `zuraffa_codegen_mcp_server` (ZCG-012, #46), is the *full v8 codegen* surface: it groups twelve tools into four capability objects and additionally speaks Streamable HTTP/SSE. Both are pure functions of the JSON-RPC messages they are handed, so a test drives either one without a process or a pipe — the `serve` loop is a thin stdio wrapper over a synchronous-in-shape `handle` method.

```mermaid
flowchart TD
    Agent["AI coding agent"] -->|"one JSON-RPC msg / line"| Stdio["stdio transport (serve)"]
    Agent -.->|"Streamable HTTP/SSE"| Http["handleHttp (codegen server only)"]

    Stdio --> Catalog["ZfaMcpServer\nbin/zfa_mcp.dart"]
    Stdio --> Codegen["McpCodegenServer\nbin/zuraffa_codegen_mcp_server.dart"]
    Http --> Codegen

    Catalog --> CatTool["zuraffa_catalog"]
    Catalog --> Xray2["xray_query_store\nxray_dispatch_intent"]

    Codegen --> Arch["ArchCapability\nzfa_make / zfa_build / zfa_skin_vocabulary"]
    Codegen --> Code["CodeCapability\nzfa_entity_create / _service_create / _provider_create"]
    Codegen --> Test["TestCapability\nzfa_proof_verify / zfa_mutation_gate"]
    Codegen --> Xray4["XrayCapability\nxray_query_store / _dispatch_intent / xray_tree / xray_diff"]

    CatTool --> ZfaCatalog["ZfaCatalog.fromSymbols\n(deterministic JSON)"]
    Arch --> ZfaCatalog
    Xray2 --> Bridge["XrayVmBridge\n(VmServiceXrayConnection)"]
    Xray4 --> Bridge
    Bridge -->|"evaluate probe in live isolate"| App["RUNNING app\nzfa_xray.dart probe"]
```

The diagram's prerequisite is the JSON-RPC 2.0 envelope: every arrow labeled "one JSON-RPC msg / line" carries a single request object, and every response is one line back. The `ZfaCatalog` node is shared — the CLI `catalog` command and the `zuraffa_catalog` tool both call `ZfaCatalog.fromSymbols`, which is the structural reason they cannot disagree. Sources: [zfa_mcp.dart](bin/zfa_mcp.dart#L1-L25), [zuraffa_codegen_mcp_server.dart](bin/zuraffa_codegen_mcp_server.dart#L1-L26), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L1-L24), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L1-L23)

## The Deterministic Catalog JSON

The catalog is a **fully ordered, JSON-able inventory** of a generation run's symbols, built from a `PluginRegistry` plus the resolved symbol inputs (`ZfaCatalogInput`). Its defining property is *determinism*: every section is sorted, so the same input always produces **byte-identical JSON** — no timestamps, no absolute paths, no hash-order iteration. This is the same determinism rule the generator applies to emitted code, applied here to the discoverability payload so an agent can diff two catalog snapshots and trust that a change means a real symbol change. The catalog is assembled by `ZfaCatalog.fromSymbols`, which sorts entities by name, fields by `(entity, name)`, repositories and datasources by name, services by capability, providers by `(driver, capability)`, and routes by `(className, path)`; the plugin-derived sections (`plugins`, `capabilities`, `contractIds`) are sorted by `fromRegistry`.

A subtle but load-bearing design choice is that **repositories and datasources are not declared inputs** — they are *derived* from each entity name exactly as the emitters derive them: `<Entity>Repository` and `Remote<Entity>DataSource` / `Local<Entity>DataSource` / `Mock<Entity>DataSource`. This keeps the catalog honest: it reports what the plugins will actually write, not a hand-maintained parallel list that could drift. The final JSON is rendered by `toJsonString`, which uses `JsonEncoder.withIndent('  ')` for stable two-space indentation. Sources: [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L1-L8), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L98-L123), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L168-L246), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L278-L294)

| Catalog section | Source | Sort key | Shape |
|---|---|---|---|
| `plugins` | registry | `id` | `{id, name, provides[], dependsOn[]}` |
| `capabilities` | registry | name | string |
| `contractIds` | registry | id | string |
| `entities` | input | `name` | `{name, principalKey, fields[]}` |
| `fields` | input | `(entity, name)` | `{entity, name, valueType}` |
| `repositories` | derived | name | `<Entity>Repository` |
| `datasources` | derived | name | `Remote/Local/Mock<Entity>DataSource` |
| `services` | input | `capability` | string |
| `providers` | input | `(driver, capability)` | `{driver, capability}` |
| `routes` | input | `(className, path)` | `{className, path}` |

Sources: [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L125-L166), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L248-L290)

## The `zfa catalog` CLI Surface

The CLI form is the human-and-agent entry point registered in the `zfa` executable. `zfa catalog` prints a human-readable listing (one line per plugin with its provided capabilities), while `zfa catalog --json` prints the full `ZfaCatalog.toJsonString()`. Both forms are derived from the *same* `ZfaCatalog` instance, so the human listing and the machine payload can never disagree — the `--json` flag only selects the renderer, not a second data path. When no `ZfaCatalogInput` is supplied, the command emits the registry-only catalog (plugins, capabilities, contractIds); when an input is supplied, the full symbol set is emitted. Sources: [catalog_command.dart](lib/src/cli/catalog_command.dart#L1-L40), [zfa.dart](bin/zfa.dart#L1-L31)

The no-divergence guarantee is not merely documentary — it is a **test-enforced invariant**. The MCP server test calls the `zuraffa_catalog` tool with empty arguments, extracts the `contractIds` from the returned JSON, and asserts they equal the `contractIds` of a `ZfaCatalog.fromSymbols` built over the same `zfaDefaultRegistry()` the CLI uses. If a future change ever let the tool and the CLI build from different registries, this test fails. Sources: [zfa_mcp_server_test.dart](test/mcp/zfa_mcp_server_test.dart#L199-L226), [catalog_command_test.dart](test/cli/catalog_command_test.dart#L41-L89)

## The MCP stdio Server: JSON-RPC 2.0

Both servers speak **JSON-RPC 2.0 over stdio, one message per line**. The protocol surface is deliberately minimal: `initialize` (with version negotiation), `tools/list` (advertise descriptors), and `tools/call` (invoke a tool). The server advertises protocol version `2024-11-05` and echoes the client's requested version when it is one the server supports, otherwise answering with its own latest — so version negotiation actually happens rather than being silently ignored. Three JSON-RPC semantics are enforced precisely: a **notification** (any request without an `id`) is never answered and yields `null`; an unknown method yields error `-32601`; a malformed line yields a parse error `-32700` with a null id, and a valid-JSON-but-not-an-object line yields `-32600 Invalid Request`.

Tool results follow the MCP content shape: `{"content": [{"type": "text", "text": "<json>"}], "isError": <bool>}`. A tool that fails validation returns `isError: true` with the remediation text — **never a crash and never an unhandled exception** — because the capability layer throws `ZfaMisuseError` / `ArgumentError` / `FormatException` and the server renders each as an error result. The `serve` loop is the only stateful part: it decodes UTF-8, splits on newlines, skips blank lines, and writes one response line per request. Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L36-L49), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L77-L125), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L359-L392), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L394-L448)

| JSON-RPC code | Meaning | When the server emits it |
|---|---|---|
| `-32700` | Parse error | The line is not valid JSON (null id) |
| `-32600` | Invalid request | Valid JSON but not an object (null id) |
| `-32601` | Method not found | Unknown `method` |
| `-32602` | Invalid params | `method` is missing or not a string |
| `isError: true` | Tool error | A tool's arguments fail validation |

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L44-L49), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L80-L104), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L110-L131)

## The Two Server Flavors Compared

The two entrypoints share the JSON-RPC envelope and the `serve` loop shape, but differ in tool count, transport, and identity. The codegen server is the one an agent driving a full v8 build should use; the catalog server is the minimal discoverability surface. Neither pubspec-declared `executables:` section exists, so both are launched with `dart run bin/<entry>.dart`. Sources: [zfa_mcp.dart](bin/zfa_mcp.dart#L1-L25), [zuraffa_codegen_mcp_server.dart](bin/zuraffa_codegen_mcp_server.dart#L1-L26), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L133-L150)

| Dimension | `zuraffa_catalog` (#60) | `zuraffa_codegen_mcp_server` (#46) |
|---|---|---|
| Entrypoint | `bin/zfa_mcp.dart` | `bin/zuraffa_codegen_mcp_server.dart` |
| Class | `ZfaMcpServer` | `McpCodegenServer` |
| `serverInfo.name` | `zuraffa_catalog` | `zuraffa_codegen_mcp_server` |
| `serverInfo.version` | `1` | `8` |
| Tools | 3 (catalog + 2 X-Ray) | 12 (4 capability groups) |
| Transports | stdio | stdio + Streamable HTTP/SSE (`handleHttp`) |
| Tool dispatch | `switch` on name | capability registry (`_byTool` map) |

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L52-L105), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L52-L108), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L239-L250)

## The v8 Codegen Server's Capability Groups

The codegen server's twelve tools are organized into four **`McpCapability` objects**, each a cohesive group that advertises its own descriptors and answers `tools/call` for the tools it owns. The `McpCapability` interface is intentionally narrow — a `tools` getter and an async `call(name, arguments)` — and a capability *never touches the JSON-RPC envelope*; the server wraps its returned object as the tool's text content. This is what makes each capability testable as a plain async function and what lets the server map tool name → owning capability through a single `_byTool` index built at construction. Sources: [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L21-L39), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L58-L79), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L148-L186)

| Capability | Tools | What it does |
|---|---|---|
| `ArchCapability` | `zfa_make`, `zfa_build`, `zfa_skin_vocabulary` | Read-only architecture planning and registry/vocabulary reporting |
| `CodeCapability` | `zfa_entity_create`, `zfa_service_create`, `zfa_provider_create` | Runs the real plugins' pure `plan()` and reports the files each would write (no disk writes) |
| `TestCapability` | `zfa_proof_verify`, `zfa_mutation_gate` | The two fail-closed gates: a `proof.v2`-style verdict and the TDD file-pairing verdict |
| `XrayCapability` | `xray_query_store`, `xray_dispatch_intent`, `xray_tree`, `xray_diff` | Live-app introspection over the Dart VM service |

Sources: [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L41-L133), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L23-L135), [test_capability.dart](lib/src/mcp/capabilities/test_capability.dart#L28-L131), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L20-L124)

The `CodeCapability` tools are **dry inspections by construction**: they build the same `EntityPlugin` / `ServicePlugin` / `ProviderPlugin` the CLI uses, call the pure `plan()`, and report the operation paths — the plugin contract forbids a plugin from writing, so a `zfa_*_create` call is safe to run before a real build. `TestCapability` mirrors this: `zfa_proof_verify` plans through the same pure `plan()` and folds a verdict where any empty path or missing content makes the proof `ok: false`, and `zfa_mutation_gate` only walks the tree for unpaired sources (reporting `survived: 0` because it inspects and never mutates). Sources: [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L1-L11), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L123-L135), [test_capability.dart](lib/src/mcp/capabilities/test_capability.dart#L92-L131)

## The X-Ray Live-App Tools

The X-Ray tools answer a different question from the catalog: not "what can the generator emit?" but "**what is the running app actually holding and doing?**" They reach a *live* app over its Dart VM service, and the bridge that carries them is optional — a generator-only server with no app to ask has every X-Ray tool answer an `isError` result naming the missing `--vm-service` rather than pretending the app is empty. The VM service URI arrives exactly as `flutter run` prints it (`http://127.0.0.1:PORT/TOKEN=/`), is supplied via `--vm-service <uri>` or the `VM_SERVICE_URL` environment variable, and is parsed by `xrayDartUriFromArgs`, which returns `null` when neither is present so the server still starts. The connection is deliberately **lazy**: constructing it is free, so a server can boot before any app is up and the first `xray_*` call is the one that connects. Sources: [zfa_mcp.dart](bin/zfa_mcp.dart#L18-L24), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L73-L130), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L1-L16), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L88-L108)

The bridge works through a **probe contract** rather than reflection, because a reflection-free runtime has nothing to reflect on — the app must expose the probe itself. The running app loads a library whose path ends with `zfa_xray.dart` and exposes top-level functions that each take one JSON string and return one JSON string: `zfaXrayQueryStoreJson`, `zfaXrayDispatchIntentJson`, `zfaXrayTreeJson`, and `zfaXrayDiffJson`. The bridge evaluates the probe inside the running isolate, tries each seam library in URI order so the same VM always picks the same library, and renders any app-side `{"error":…,"fixHint":…}` answer as a `ZfaMisuseError` carrying the app's own remediation. A malformed answer is never a silently-empty result — it is a misuse error naming the fix. Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L19-L54), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L60-L89), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L483-L541), [xray_bridge_handlers.dart](lib/src/mcp/xray_bridge/xray_bridge_handlers.dart#L24-L75)

```mermaid
sequenceDiagram
    participant Agent
    participant Server as McpCodegenServer
    participant Cap as XrayCapability
    participant Bridge as XrayVmBridge
    participant Conn as VmServiceXrayConnection
    participant App as Running app (zfa_xray.dart)

    Agent->>Server: tools/call xray_query_store {store:"Product", where:[…]}
    Server->>Cap: call("xray_query_store", args)
    Cap->>Bridge: queryStore(XrayStoreQuery.parse(args))
    Bridge->>Conn: evaluateString(library, "zfaXrayQueryStoreJson('…')")
    Conn->>App: evaluate probe in live isolate
    App-->>Conn: {"store":"Product","total":12,"records":[…]}
    Conn-->>Bridge: JSON string
    Bridge-->>Cap: XrayStoreQueryResult
    Cap-->>Server: result.toJson()
    Server-->>Agent: {content:[{text}], isError:false}
```

The store query is validated *before* the app is asked: `XrayStoreQuery.parse` rejects a missing store name, a non-pointer field, an unknown predicate op, and a negative slice, each as a `ZfaMisuseError` naming the fix — so a malformed request can never reach a live store. The intent dispatch is different in one important way: a payload the app *rejects* comes back as `accepted: false` with the `fromWire` reason, which is the app's legitimate verdict rather than a bridge failure. Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L126-L200), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L429-L471)

## Running the Servers

Because the package declares no `executables:` map, an integrator launches either server directly from source with the Dart runner, optionally attaching the X-Ray bridge. The stdio server reads messages until EOF; the codegen server additionally exposes `handleHttp` for a Streamable-HTTP/SSE front. The X-Ray tools are inert (answering `isError`) until a `--vm-service` URI or `VM_SERVICE_URL` is provided, so the same launch command works for both a generator-only session and a live-app session. Sources: [zfa_mcp.dart](bin/zfa_mcp.dart#L12-L24), [zuraffa_codegen_mcp_server.dart](bin/zuraffa_codegen_mcp_server.dart#L13-L25), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L88-L108)

```bash
# Minimal discoverability server (catalog + X-Ray tools, no live app)
dart run bin/zfa_mcp.dart

# Full v8 codegen server, attached to a running app's VM service
dart run bin/zuraffa_codegen_mcp_server.dart --vm-service http://127.0.0.1:8181/TOKEN=/

# The CLI equivalent of the zuraffa_catalog tool result
dart run bin/zfa.dart catalog --json
```

Sources: [zfa.dart](bin/zfa.dart#L20-L30), [catalog_command.dart](lib/src/cli/catalog_command.dart#L22-L28), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L211-L237)

## Where to Go Next

The agent-integration surfaces are the *outermost* layer of the generator; the pages below it explain the machinery these tools sit on top of. To understand the plugin contract that makes `zfa_*_create` a safe dry inspection, read [The Plugin Contract: Capabilities In, Generation Plans Out](8-the-plugin-contract-capabilities-in-generation-plans-out) and [Capability-Based Plugin Ordering and the Default Registry](9-capability-based-plugin-ordering-and-the-default-registry) — the latter names the `zfaDefaultRegistry()` both the CLI and the catalog tool share. For the determinism guarantee that the catalog JSON inherits, see [Deterministic Emission: The code_builder Factory and Formatting Seam](11-deterministic-emission-the-code_builder-factory-and-formatting-seam). The verification tools (`zfa_proof_verify`, `zfa_mutation_gate`) are documented in [Proof Chains, SHA-256 Receipts, and Verdict Precedence](24-proof-chains-sha-256-receipts-and-verdict-precedence) and [The Mutation Gate and TDD File-Pairing Enforcement](27-the-mutation-gate-and-tdd-file-pairing-enforcement). The live-app X-Ray tools are grounded in [The X-Ray VM Service Bridge: Querying a Running App](28-the-x-ray-vm-service-bridge-querying-a-running-app). Finally, the exit-code and `-->` fix discipline the CLI shares with the tool error results is specified in [Exit Codes as an API: The Protocol and the `-->` fix: Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line).