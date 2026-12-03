The `zuraffa_codegen` package ships two Model Context Protocol (MCP) servers that translate the generator's static symbol set and live runtime state into a **JSON-RPC 2.0** tool surface an AI coding agent can call. This page documents the transport contract, the dispatch loop, the tool descriptors each server advertises, and how the capability objects partition responsibility — everything an intermediate developer needs to add a tool or drive the server from a client. The deeper mechanics of the live VM connection itself are covered separately in [The X-Ray VM Service Bridge for Live Introspection](21-the-x-ray-vm-service-bridge-for-live-introspection).

## Two Entrypoints, Two Server Personalities

The repository exposes the tool surface through two thin `bin/` entrypoints that share the same architectural shape: parse an optional VM-service URI from arguments, optionally construct an `XrayVmBridge`, then hand control to a `serve()` loop. The distinction is scope. The `zuraffa_catalog` server (`bin/zfa_mcp.dart`) is a **catalog-only** server whose single first-class tool returns the same deterministic JSON that `zfa catalog --json` prints, so an MCP client and a CLI operator see byte-identical output. The `zuraffa_codegen_mcp_server` (`bin/zuraffa_codegen_mcp_server.dart`) is the **full v8 codegen** server that groups twelve tools into four capabilities and additionally speaks Streamable HTTP/SSE through the same handler. Both entrypoints are deliberately minimal — the real work lives in `lib/src/mcp/`, and both are a pure function of the messages they are handed, which is why a test can drive them without a process or a pipe.

Sources: [zfa_mcp.dart](bin/zfa_mcp.dart#L1-L25), [zuraffa_codegen_mcp_server.dart](bin/zuraffa_codegen_mcp_server.dart#L1-L26)

```mermaid
flowchart TD
    A["bin/zfa_mcp.dart"] -->|xrayDartUriFromArgs| B["optional XrayVmBridge"]
    B --> C["serve(xray:)"]
    C --> D["ZfaMcpServer.handle"]

    E["bin/zuraffa_codegen_mcp_server.dart"] -->|xrayDartUriFromArgs| F["optional XrayVmBridge"]
    F --> G["serve(xray:) / handleHttp"]
    G --> H["McpCodegenServer.handle"]

    D --> I["JSON-RPC 2.0 response"]
    H --> I
```

The table below contrasts the two servers along the dimensions that matter when choosing which to run.

| Dimension | `zuraffa_catalog` (`ZfaMcpServer`) | `zuraffa_codegen_mcp_server` (`McpCodegenServer`) |
|---|---|---|
| Primary tool | `zuraffa_catalog` | 12 tools across 4 capabilities |
| Transport | stdio only | stdio **and** Streamable HTTP/SSE |
| Protocol version constant | `kZfaMcpProtocolVersion` (`2024-11-05`) | `kMcpCodegenProtocolVersion` (`2024-11-05`) |
| Server identity | `zuraffa_catalog` v1 | `zuraffa_codegen_mcp_server` v8 |
| Extension model | inline tool methods | pluggable `McpCapability` list |

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L1-L63), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L1-L79)

## The JSON-RPC 2.0 Contract

Both servers implement the same three-method envelope and the same error taxonomy, which is what lets the two transports (and the two servers) answer identical requests with identical bytes. The `handle` method is the single dispatch point: it reads `id`, refuses to answer a **notification** (any message without an `id`, per the JSON-RPC 2.0 spec that forbids replying to them), validates that `method` is a string, and switches over `initialize`, `tools/list`, and `tools/call`. Anything else becomes a `-32601` method-not-found error. The server never throws for a malformed method or tool call — those degrade into a JSON-RPC error object or an `isError` tool result.

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L77-L105), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L87-L108)

| JSON-RPC code | Constant | Meaning in these servers |
|---|---|---|
| `-32700` | (inline) | Parse error — the line was not valid JSON; answered with a `null` id |
| `-32600` | `invalidRequest` | Valid JSON but not an object; answered with a `null` id |
| `-32601` | `methodNotFound` | Unknown method string |
| `-32602` | `invalidParams` | Missing or non-string `method` |

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L44-L49), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L44-L49)

The `initialize` result performs real version negotiation rather than blindly echoing: it returns the client's requested `protocolVersion` only when that version is in the server's supported set, and otherwise answers with the server's own latest. It also advertises an empty `tools` capability map and a `serverInfo` identity block.

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L107-L125), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L133-L146)

## The Transport Layer: stdio and Streamable HTTP

The `McpCodegenServer` file is the only one that carries two transports, and it does so by funneling both through one decode path so they cannot drift on malformed input. The stdio `serve()` loop decodes stdin as UTF-8, splits on newlines, skips blank lines, and routes every other line through `handleRaw` — which JSON-decodes first (a bad line yields a `-32700` with a null id) and rejects non-object JSON with `-32600` before ever reaching `handle`. The HTTP transport is a single function, `handleHttp`, that takes a request body string, calls the very same `handleRaw`, and returns the JSON text (or `null` for a notification). Because both transports share `handleRaw`, a parse error, an invalid request, and a notification are handled identically whether the client is on stdio or HTTP.

Sources: [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L110-L131), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L211-L250)

```mermaid
flowchart LR
    STDIN["stdin bytes"] --> DEC["utf8.decoder + LineSplitter"]
    DEC --> HR["handleRaw"]
    HTTP["HTTP POST body"] --> HR
    HR --> JD{"jsonDecode"}
    JD -->|FormatError| PE["-32700 null id"]
    JD -->|not object| IR["-32600 null id"]
    JD -->|object| H["handle"]
    H -->|no id| NULL["null (notification)"]
    H -->|dispatch| RESP["JSON-RPC response"]
```

The catalog server's `serve()` loop inlines the same decode/validate logic directly rather than delegating to a `handleRaw` helper, but the observable behavior is identical: blank lines skipped, parse and invalid-request errors answered with a null id, notifications never answered.

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L394-L448)

## The Capability Model (Codegen Server)

The full codegen server's central design decision is the `McpCapability` interface: a capability is one cohesive group of tools that advertises its own descriptors via `tools` and answers a `tools/call` for any tool it owns via `call`. A capability **never touches the JSON-RPC envelope** — the server wraps whatever object the capability returns as the tool's text content — which makes each capability testable as a plain async function. The constructor indexes every tool name to its owning capability in a `_byTool` map, so `tools/call` dispatch is a single map lookup, and `tools/list` is a flat concatenation of every capability's descriptors.

Sources: [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L21-L39), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L58-L79), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L148-L150)

| Capability | Tools | Responsibility |
|---|---|---|
| `ArchCapability` | `zfa_make`, `zfa_build`, `zfa_skin_vocabulary` | Read-only architecture inspection |
| `CodeCapability` | `zfa_entity_create`, `zfa_service_create`, `zfa_provider_create` | Plan single-artifact emission (dry, never writes) |
| `TestCapability` | `zfa_proof_verify`, `zfa_mutation_gate` | Read-only proof and TDD-pairing verdicts |
| `XrayCapability` | `xray_query_store`, `xray_dispatch_intent`, `xray_tree`, `xray_diff` | Live-app introspection over the VM service |

Sources: [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L4-L12), [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L41-L96), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L23-L87), [test_capability.dart](lib/src/mcp/capabilities/test_capability.dart#L28-L73), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L20-L71)

### The Code-Emission and Verification Capabilities

`CodeCapability` is the clearest illustration of the "plan, never write" discipline: each `zfa_*_create` tool builds the corresponding v8 plugin (`EntityPlugin`, `ServicePlugin`, `ProviderPlugin`), runs its pure `plan()` against a fresh `GenerationContext`, and reports the file paths it *would* write. Because the plugin contract forbids a plugin from writing and `plan()` is pure, a create call is a safe dry inspection an agent can run before a real build. `TestCapability` follows the same read-only philosophy — `zfa_proof_verify` folds a `proof.v2`-style verdict by checking that every planned operation is a non-empty file with content, and `zfa_mutation_gate` walks the tree for unpaired sources while always reporting `survived: 0` because the tool inspects and never mutates.

Sources: [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L1-L12), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L123-L135), [test_capability.dart](lib/src/mcp/capabilities/test_capability.dart#L92-L131)

### The X-Ray Capability and the Unavailable-Bridge Contract

`XrayCapability` is the only capability whose tools depend on external state — a running app reachable through an `XrayVmBridge`. Its defining behavior is the **unavailable-bridge contract**: when constructed without a bridge (a generator-only server with no app to ask), every one of its four tools returns an `isError` result that names the missing `--vm-service` flag rather than pretending the app is empty. When a bridge is present, the store/intent pair delegates to `bridge.queryStore` / `bridge.dispatchIntent`, while the structural `xray_tree` and `xray_diff` pair delegates to `XrayBridgeHandlers`. Argument and misuse errors are caught and rendered as `isError` results, never allowed to crash the loop.

Sources: [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L1-L28), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L73-L135)

## The Catalog Server's Tool Surface

The `zuraffa_catalog` server does not use the capability abstraction; it exposes three tools inline. The `zuraffa_catalog` tool parses its `arguments.input` object into a `ZfaCatalogInput` (entities, services, providers, routes — repositories and datasources are derived from entity names, exactly as the emitters derive them), builds a `ZfaCatalog.fromSymbols`, and returns its indented JSON string. Because `ZfaCatalog` sorts every section, the same input always yields byte-identical output — the property that makes the MCP result and the CLI output interchangeable. The two X-Ray tools (`xray_query_store`, `xray_dispatch_intent`) mirror the codegen server's bridge-backed pair, including the same unavailable-bridge error text.

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L127-L201), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L203-L253), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L100-L123), [zfa_catalog.dart](lib/src/core/catalog/zfa_catalog.dart#L168-L178)

```mermaid
flowchart TD
    CALL["tools/call zuraffa_catalog"] --> PARSE["_parseInput(arguments)"]
    PARSE --> CI["ZfaCatalogInput"]
    CI --> CAT["ZfaCatalog.fromSymbols(registry, input)"]
    CAT --> SORT["every section sorted"]
    SORT --> JSON["toJsonString (2-space indent)"]
    JSON --> RES["tool result: text block, isError=false"]
```

Tool descriptors are hand-built JSON Schema objects. The `CodeCapability` and `XrayCapability` descriptors support a `required` array (emitted only when non-empty), whereas the `ArchCapability` and `TestCapability` descriptors declare properties without a required list. This is a small but real inconsistency in the descriptor helpers across capability files, worth knowing if you add a tool and want uniform schema strictness.

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L269-L357), [code_capability.dart](lib/src/mcp/capabilities/code_capability.dart#L174-L197), [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L135-L148)

## The VM-Service URI and Lazy Connection

Both entrypoints resolve the VM-service URI through one shared helper, `xrayDartUriFromArgs`, which accepts `--vm-service <uri>`, `--vm-service=<uri>`, or the `VM_SERVICE_URL` environment variable, returning `null` when none is present so the server still starts (just without the X-Ray transport). The connection itself is deliberately lazy — constructing `VmServiceXrayConnection` is free, so a server can boot before any app is up, and the first `xray_*` call is the one that actually connects. The URI is upgraded from the `http`/`https` form an app prints to the `ws`/`wss` `/ws` path the protocol needs, and any other scheme is rejected up front rather than failing later and less clearly.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L88-L108), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L26-L53)

## Adding a Tool: The Extension Seam

The architecture makes the extension path concrete. For the codegen server, you implement `McpCapability` (a `tools` descriptor list plus a `call` method), add it to the constructor's capability list, and the server's `_byTool` index and `tools/list` aggregation pick it up automatically — no change to the dispatch loop. For the catalog server, you add a descriptor method and a `case` in `_callTool`. In both cases the rules are the same: return a plain JSON object and let the server wrap it, throw `ZfaMisuseError` (or `ArgumentError`) for bad arguments so they render as `isError` results, and never let an exception escape `handle`.

Sources: [arch_capability.dart](lib/src/mcp/capabilities/arch_capability.dart#L27-L39), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L152-L186), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L127-L140)

## Where to Go Next

Having read this page, the natural progression is to follow the live-introspection thread into [The X-Ray VM Service Bridge for Live Introspection](21-the-x-ray-vm-service-bridge-for-live-introspection), which opens up the `XrayVmBridge`, the probe protocol, and the `xray_tree`/`xray_diff` handlers this page only referenced at the boundary. To understand the deterministic catalog payload the `zuraffa_catalog` tool returns, read [Entity Descriptors and the Kernel Input Contract](11-entity-descriptors-and-the-kernel-input-contract) and [The Built-in Emitter Plugins and Their Responsibilities](10-the-built-in-emitter-plugins-and-their-responsibilities). For the assurance tools surfaced here (`zfa_proof_verify`, `zfa_mutation_gate`), continue to [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate) and [The Proof Chain and Receipt Verification](23-the-proof-chain-and-receipt-verification).