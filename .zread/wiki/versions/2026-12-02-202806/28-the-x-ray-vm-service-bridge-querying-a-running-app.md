Static code generation and catalog introspection answer what an application's source code *declares*, but they cannot reveal what a live process is actually holding in memory, how its real `fromWire` decoders react to untrusted payloads, or which widget subtree is currently mounted on screen. The **X-Ray VM Service Bridge** closes this observability gap by connecting Layer 2's Model Context Protocol (MCP) servers directly to a **running v8 application** over the Dart VM Service Protocol, evaluating isolated JSON-in/JSON-out probe functions inside the live isolate and returning deterministic, actionable results to AI coding agents and engineering tools.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L1-L18), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L1-L16)

## From Static Discovery to Live Runtime Introspection

In the Zuraffa three-tier architecture, an AI agent normally interacts with the Layer 2 generator through static symbol catalogs and code generation tools. While sufficient for scaffolding entities, use cases, and repositories, static inspection is blind to **runtime state divergence**: an agent cannot know whether a `Product` record actually exists in the running app's `ZfaStore`, whether an `AddToCart` command carrying partial JSON will pass the entity's `fromWire` validation, or whether a conditional view branch rendered a `Scaffold` or an error boundary. The X-Ray bridge introduces a **live introspection channel** that treats the running application as an authoritative oracle rather than guessing from source files. Both MCP entrypoints—`zfa_mcp` and `zuraffa_codegen_mcp_server`—accept the VM service URI printed by `flutter run` or `dart run --enable-vm-service` via `--vm-service <uri>` (or the `VM_SERVICE_URL` environment variable) and conditionally attach the X-Ray tools when a URI is provided.

Sources: [zfa_mcp.dart](bin/zfa_mcp.dart#L1-L25), [zuraffa_codegen_mcp_server.dart](bin/zuraffa_codegen_mcp_server.dart#L1-L26)

Because Dart production runtimes lack runtime reflection, the bridge cannot arbitrarily introspect private heap objects. Instead, it employs a **seam-over-VM architecture**: the running app loads a library whose file path ends with `zfa_xray.dart` (`kXraySeamLibrarySuffix`) that exposes top-level probe functions accepting a single JSON-encoded Dart `String` and returning a JSON-encoded `String` result. This contract allows the MCP server to evaluate expressions via `VmService.evaluate` without requiring reflection, while keeping the bridge itself completely pure and unit-testable against an `XrayVmConnection` interface double.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L19-L68), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L104-L124)

## Architectural Topology: Pure Bridge and Lazy Transport

The X-Ray subsystem is partitioned along a strict **decision-versus-transport boundary**. `XrayVmBridge` and `XrayBridgeHandlers` contain zero dependency on `package:vm_service`; they decide *what* probe expression to evaluate and *how* to parse the JSON response. `VmServiceXrayConnection` implements the `XrayVmConnection` interface using `package:vm_service` and `package:vm_service_io` to manage the WebSocket connection, select the target isolate, and execute RPC calls.

The diagram below illustrates the end-to-end call path from an MCP stdio request through the capability/handler layer, across the pure bridge and lazy VM service connection, into the running application's `zfa_xray.dart` seam library:

```mermaid
sequenceDiagram
    participant Client as AI Agent / MCP Client
    participant Server as ZfaMcpServer / McpCodegenServer
    participant Cap as XrayCapability / Handlers
    participant Bridge as XrayVmBridge (Pure)
    participant Conn as VmServiceXrayConnection
    participant VM as Dart VM Service (ws://.../ws)
    participant App as Running Isolate (zfa_xray.dart)

    Client->>Server: JSON-RPC 2.0 (tools/call: xray_*)
    Server->>Cap: dispatch tool call
    Cap->>Bridge: queryStore / dispatchIntent / evaluate
    Bridge->>Conn: libraries() & evaluateString()
    Note over Conn, VM: Lazy _attach() on first call (10s timeout)
    Conn->>VM: getVM() & getIsolate()
    VM-->>Conn: Isolate & LibraryRef list
    Conn->>VM: evaluate(isolateId, libId, expr)
    VM->>App: invoke zfaXray*Json('...')
    App-->>VM: JSON String result
    VM-->>Conn: InstanceRef (String) or ErrorRef
    Conn-->>Bridge: raw JSON String
    Bridge-->>Cap: typed Domain Object / ZfaMisuseError
    Cap-->>Server: JSON payload / isError result
    Server-->>Client: JSON-RPC 2.0 response
```

This separation ensures that unit tests for bridge logic never require a live Dart VM, while integration tests for `VmServiceXrayConnection` can inject a scripted `vm.VmService` instance over an in-memory `StreamController` transport.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L110-L137), [vm_service_xray_connection_test.dart](test/mcp/vm_service_xray_connection_test.dart#L299-L329)

## Transport Mechanics and Isolate Selection

`VmServiceXrayConnection` is **deliberately lazy**: constructing the object performs no I/O, allowing an MCP server process to boot cleanly before an application is launched. On the first probe invocation, `_attach()` upgrades the printed HTTP URI to the VM Service WebSocket endpoint via `xrayWebSocketUri(Uri dartUri)` and calls `vmServiceConnectUri` bounded by `connectTimeout` (defaulting to 10 seconds). The URI upgrade rules are exact: `ws` and `wss` URIs pass through untouched; `http` upgrades to `ws` and `https` upgrades to `wss`; an empty path becomes `/ws`, a trailing slash appends `ws`, and any other path appends `/ws` (unless it already ends with `/ws`). Unsupported schemes such as `unix:` throw a `FormatException` immediately rather than failing ambiguously later.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L26-L53), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L274-L301)

Once connected, `libraries()` calls `getVM()` and iterates through reported isolates to find the application isolate. Service and system isolates that reject `getIsolate` with an `RPCError` are skipped. For each accessible isolate, `xrayLibraryCandidates` extracts valid `XrayVmLibrary` entries (discarding `LibraryRef` objects lacking an `id` or `uri`). The connection caches the selected isolate's libraries in `_libraries` and the isolate ID in `_isolateId`: the first isolate with libraries serves as the initial default, but any isolate carrying a library whose URI ends with `kXraySeamLibrarySuffix` (`zfa_xray.dart`) immediately wins and stops the search.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L55-L69), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L133-L211)

When `evaluateString` executes an expression, it verifies that the `vm.Response` returned by the VM is a `vm.InstanceRef` of kind `vm.InstanceKind.kString` via `xrayStringOf`. If the VM returns an `ErrorRef`, a non-string `InstanceRef` (such as `Null` or `Int`), or if an `RPCError` or socket `Object` is thrown mid-call, `VmServiceXrayConnection` catches the condition and raises a `ZfaMisuseError` with a targeted `fixHint` so the MCP server never crashes with an unhandled exception.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L71-L86), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L213-L259)

## The Seam Evaluation Engine and Safe Expression Quoting

`XrayVmBridge` orchestrates probe execution across candidate seam libraries through its internal `_ask(String probe, Map<String, Object?> payload)` and `_seamLibraries()` methods. First, `_seamLibraries()` filters the isolate's libraries to those ending in `_seamLibrarySuffix` (`zfa_xray.dart`) and sorts them lexicographically by URI. If no library matches the suffix, the bridge immediately throws a `ZfaMisuseError` instructing the operator to run the app with the v8 X-Ray probe library enabled. Otherwise, `_ask` constructs a Dart expression of the form `probeName('<json_payload>')` and evaluates it against each candidate library in deterministic URI order until one answers. If a candidate refuses evaluation with a `ZfaMisuseError`, the refusal is recorded and the next candidate is tried; if all candidates refuse, an aggregate `ZfaMisuseError` lists every refusal.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L488-L541)

Because the JSON payload is embedded directly into a Dart source expression string evaluated by the VM, `_dartStringLiteral` escapes backslashes (`\` $\to$ `\\`), single quotes (`'` $\to$ `\'`), dollar signs (`$` $\to$ `\$`), carriage returns, and newlines into a single inert single-quoted Dart string literal. This guarantees that adversarial entity names or intent arguments cannot break out of the string literal and inject arbitrary Dart code into the running isolate. When decoding the returned string in `_decode`, the bridge rejects non-JSON text, non-object JSON values, and app-side error envelopes of the form `{"error":"…","fixHint":"…"}`, converting any app-reported error and its remediation hint directly into a `ZfaMisuseError`.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L543-L593), [xray_vm_bridge_test.dart](test/mcp/xray_vm_bridge_test.dart#L349-L369)

## Live State and Intent Probes: Store Queries and Command Dispatch

The primary pair of X-Ray probes answers **"what is the running app holding?"** (`xray_query_store`) and **"what does the running app do with this command?"** (`xray_dispatch_intent`). Both probes are defined as constants on `XrayVmBridge`: `kXrayQueryStoreProbe` (`zfaXrayQueryStoreJson`) and `kXrayDispatchIntentProbe` (`zfaXrayDispatchIntentJson`).

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L60-L68), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L12-L23)

### Pre-Flight Validation of Store Queries

Before any network or VM call is made, `XrayStoreQuery.parse(Map<String, Object?> arguments)` validates untrusted MCP tool arguments so that malformed queries never reach a live store. The parser enforces five invariants:

1. **`store`**: Must be a non-empty string naming the entity type (e.g., `"Product"`).
2. **`where`**: Must be a list of predicate objects where each entry has a `field` string starting with `/` (a JSON pointer matching the generated entity descriptor) and an `op` belonging to `kXrayFilterOps`.
3. **`orderBy`**: Must be a list of ordering objects where `field` starts with `/` and `descending`, if present, is a boolean.
4. **`limit` and `offset`**: Must be non-negative integers (`null` when omitted).

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L70-L89), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L143-L279)

When serialized via `XrayStoreQuery.toJson()`, only non-empty keys are included in the JSON payload sent to the app. The app evaluates the query against its live `ZfaStore` and returns `{"store":"Product","total":12,"records":[{"key":…,"value":{…}}]}`, which `XrayVmBridge.queryStore` parses into an `XrayStoreQueryResult` containing `store`, `total` (the match count before `limit`/`offset` slicing), and `records` (`List<XrayStoreRecord>`). When serialized back to the MCP client via `XrayStoreQueryResult.toJson()`, the result includes both `total` and `count` (`records.length`).

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L281-L324), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L380-L427)

### Intent Dispatch and the Accepted/Rejected Distinction

When `XrayVmBridge.dispatchIntent({required String intent, Map<String, Object?> arguments})` is called, it sends `{"intent":"AddToCart","arguments":{…}}` to `zfaXrayDispatchIntentJson`. The app decodes `arguments` through the target `@ZorphyIntent` class's `fromWire` constructor and executes the bound use case. A critical architectural distinction governs the outcome:

- **App Verdict (`XrayIntentOutcome`)**: If the app successfully evaluates the probe and reports `{"intent":"AddToCart","accepted":false,"rejection":"sku: expected String, got null"}`, `dispatchIntent` returns an `XrayIntentOutcome` with `accepted == false` and `rejection` populated. This is a **valid, successful probe result** representing the application's own schema rejection—not an exception.
- **Bridge / Probe Failure (`ZfaMisuseError`)**: If the probe library is missing, the app returns `{"error":"…"}`, or the response lacks a boolean `accepted` field, the bridge throws a `ZfaMisuseError`.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L326-L359), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L429-L471), [xray_vm_bridge_test.dart](test/mcp/xray_vm_bridge_test.dart#L401-L416)

## Structural Widget Tree and ID-Keyed Diffing

While store and intent probes inspect domain state and command handling, `XrayBridgeHandlers` adds structural visibility into the rendered widget tree (`UiNode`) via two additional probes: `kXrayTreeProbe` (`zfaXrayTreeJson`) and `kXrayDiffProbe` (`zfaXrayDiffJson`). Both leverage the generic `XrayVmBridge.evaluate(probe, payload)` seam.

Sources: [xray_bridge_handlers.dart](lib/src/mcp/xray_bridge/xray_bridge_handlers.dart#L1-L35), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L476-L486)

`XrayBridgeHandlers.tree()` evaluates `zfaXrayTreeJson({})` and expects `{"root":{"id":"n1","name":"Scaffold","children":[…]}}`. Each node is parsed recursively by `XrayTreeNode.fromJson`, which mandates a non-empty string `id` and a string `name` for every node and throws a `FormatException` (wrapped in a `ZfaMisuseError` with a `fixHint`) if a node is malformed. `XrayBridgeHandlers.diff()` evaluates `zfaXrayDiffJson({})` expecting `before` and `after` tree objects, then computes an `XrayDiff` via `XrayDiff.between(before, after)`.

Sources: [xray_bridge_handlers.dart](lib/src/mcp/xray_bridge/xray_bridge_handlers.dart#L37-L95), [xray_diff.dart](lib/src/mcp/xray_bridge/xray_diff.dart#L35-L59)

`XrayDiff.between` flattens both `XrayTreeNode` hierarchies into id-keyed maps (`_flatten`) and compares them by **stable node ID** rather than positional index:

- An ID present only in `after` is added to `added` (sorted lexicographically).
- An ID present only in `before` is added to `removed` (sorted lexicographically).
- An ID present in both whose `name` differs is added to `changed` as an `XrayNodeChange(id, before, after)` (sorted by `id`).

Because comparison is keyed by node ID, reordering sibling children produces `isEmpty == true`, and renaming a single leaf widget (for example, Flutter's internal `Text` $\to$ `RichText` transition) is reported as a single entry in `changed` rather than a wholesale subtree replacement.

Sources: [xray_diff.dart](lib/src/mcp/xray_bridge/xray_diff.dart#L92-L170), [xray_diff_test.dart](test/mcp/xray_bridge/xray_diff_test.dart#L5-L33)

## Tool Surface, Unavailability Guards, and Error Rendering

The two MCP server binaries expose different subsets of the X-Ray tools depending on their role. `ZfaMcpServer` (entrypoint `bin/zfa_mcp.dart`) advertises `zuraffa_catalog`, `xray_query_store`, and `xray_dispatch_intent`, answering store and intent calls directly through `_callXrayStore` and `_callXrayIntent`. `McpCodegenServer` (entrypoint `bin/zuraffa_codegen_mcp_server.dart`) delegates X-Ray calls to `XrayCapability`, which implements `McpCapability` and exposes all four X-Ray tools (`xray_query_store`, `xray_dispatch_intent`, `xray_tree`, `xray_diff`). In both servers, if the server was started without `--vm-service` or `VM_SERVICE_URL` (`_xray == null` / `bridge == null`), calling any `xray_*` tool returns an `isError: true` result explicitly instructing the user to start the server with `--vm-service <uri>` rather than returning an empty or misleading payload.

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L51-L64), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L153-L201), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L20-L135)

All failures across the X-Ray stack are funneled through `ZfaMisuseError`, which renders both the diagnostic `message` and a mandatory `--> fix: <fixHint>` line in `toString()`. Both `ZfaMcpServer` and `McpCodegenServer` catch `ZfaMisuseError` (as well as `FormatException` and `ArgumentError`) and return structured tool errors with `isError: true`, ensuring that dropped WebSocket connections, missing seam libraries, or malformed arguments never terminate the MCP stdio loop.

Sources: [zfa_misuse_error.dart](lib/src/core/errors/zfa_misuse_error.dart#L10-L26), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L152-L186)

### X-Ray Tools and Probe Summary

| MCP Tool Name | Probe Function (`zfa_xray.dart`) | Input Schema / Payload | Successful Output Shape | Server Availability |
| :--- | :--- | :--- | :--- | :--- |
| `xray_query_store` | `zfaXrayQueryStoreJson` | `{"store": String, "where": List?, "orderBy": List?, "limit": Int?, "offset": Int?}` | `{"store": String, "total": Int, "count": Int, "records": List}` | `zfa_mcp` & `zuraffa_codegen_mcp_server` |
| `xray_dispatch_intent` | `zfaXrayDispatchIntentJson` | `{"intent": String, "arguments": Object?}` | `{"intent": String, "accepted": Bool, "data": Object?, "rejection": String?}` | `zfa_mcp` & `zuraffa_codegen_mcp_server` |
| `xray_tree` | `zfaXrayTreeJson` | `{}` | `{"capability": "xray-tree", "root": XrayTreeNode}` | `zuraffa_codegen_mcp_server` only |
| `xray_diff` | `zfaXrayDiffJson` | `{}` | `{"capability": "xray-diff", "added": List, "removed": List, "changed": List, "isEmpty": Bool}` | `zuraffa_codegen_mcp_server` only |

Sources: [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L30-L71), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L88-L140), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L19-L53)

## Next Steps in the Wiki

Now that you understand how the X-Ray VM Service Bridge queries live application state, dispatch intents, and diff widget trees over the Dart VM Service, continue exploring the runtime and verification architecture:

- **[Agent Integration: Deterministic Catalog JSON and the MCP stdio Server](7-agent-integration-deterministic-catalog-json-and-the-mcp-stdio-server)** — See how the static `zuraffa_catalog` tool and stdio JSON-RPC loop complement the live X-Ray tools.
- **[Entity Contracts and `@ZorphyIntent` Command Types](13-entity-contracts-and-atzorphyintent-command-types)** — Explore the generated entity descriptors (`toWire` / `fromWire`) and `@ZorphyIntent` command types that the X-Ray probes exercise at runtime.
- **[Use Cases, Repositories, Services, and Providers](14-use-cases-repositories-services-and-providers)** — Examine the use cases and repository layers that execute when `xray_dispatch_intent` dispatches a command in a running app.
- **[State, Controllers, Views, and Module Wiring](15-state-controllers-views-and-module-wiring)** — Understand how generated controllers and views construct the `UiNode` widget trees inspected by `xray_tree` and `xray_diff`.
- **[Exit Codes as an API: The Protocol and the `--&gt; fix:` Line](6-exit-codes-as-an-api-the-protocol-and-the-andgt-fix-line)** — Review how `ZfaMisuseError` and its `--> fix:` remediation line maintain a uniform machine-readable error contract across CLI and MCP surfaces.
- **[Testing Strategy: Golden Fixtures and Compiles-Clean Gates](29-testing-strategy-golden-fixtures-and-compiles-clean-gates)** — See how `XrayVmConnection` test doubles and scripted `vm.VmService` transports verify bridge behavior without requiring a live VM in CI.