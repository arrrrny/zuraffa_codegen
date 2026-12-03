The X-Ray bridge answers a question no generator can answer from source: **what is the running app actually holding, and what does it actually do?** It is a two-part mechanism — a pure decision layer (`XrayVmBridge`) that decides *what* to ask a live isolate and how to read the answer, and a `package:vm_service` transport (`VmServiceXrayConnection`) that physically asks. Between them sits a deliberately narrow contract: one JSON payload in, one JSON payload out, evaluated inside the target isolate by an app-side probe library whose file name ends in `zfa_xray.dart`. This page documents that contract, the validation that happens before anything reaches the wire, the isolate/library selection algorithm, and the failure taxonomy that turns every VM-side mishap into a `ZfaMisuseError` carrying its own remediation.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L1-L17), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L1-L16)

## Why a Seam Over the VM, Not Reflection

A v8 (Zuraffa) runtime is reflection-free by construction: there is nothing to introspect, no mirror API, no dynamic dispatch to hook. The only introspection channel that exists is the Dart VM service protocol, and the only thing it can evaluate is an expression in a loaded library. X-Ray therefore inverts the usual arrangement — instead of the tool reaching into the app, **the app exposes the probe itself**, and the tool evaluates that probe. The bridge's own documentation names this the seam-over-VM shape that `zfa skin drive` proved, and states plainly that it is the only shape that works against a reflection-free runtime.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L3-L17)

The layering below is the whole architecture in one view: an MCP tool call enters through a capability, is validated and shaped by the pure bridge, is carried as a single string expression by the transport, and is answered by app-side Dart that the bridge never trusts blindly.

```mermaid
flowchart TD
    A["MCP client<br/>tools/call"] --> B["XrayCapability<br/>4 xray_* tools"]
    B --> C["XrayVmBridge (pure)<br/>validate · shape · decode"]
    C --> D["XrayVmConnection<br/>(interface, double-able)"]
    D --> E["VmServiceXrayConnection<br/>package:vm_service"]
    E -->|"evaluate(isolate, lib, expr)"| F["Running app isolate"]
    F -->|"zfaXray*Json(String) → JSON string"| E
    E -->|"String answer"| C
    C -->|"typed result or ZfaMisuseError"| B
    B -->|"payload + isError"| A
```

Sources: [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L21-L29), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L104-L124), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L110-L121)

## The App-Side Probe Contract

Four top-level functions, one library suffix, one string argument, one JSON string returned. That is the entire surface the app must implement; everything else in this subsystem is either validation or transport. The suffix constant is `zfa_xray.dart` and the two primary probe names are fixed constants, so both sides of the wire reference the same identifiers rather than re-typing strings.

| Probe constant | Function the app exposes | Request payload | Answer payload |
| --- | --- | --- | --- |
| `kXrayQueryStoreProbe` | `zfaXrayQueryStoreJson` | `{"store":…,"where":[…],"orderBy":[…],"limit":…,"offset":…}` | `{"store":…,"total":…,"records":[{"key":…,"value":{…}}]}` |
| `kXrayDispatchIntentProbe` | `zfaXrayDispatchIntentJson` | `{"intent":…,"arguments":{…}}` | `{"intent":…,"accepted":true,"data":{…}}` or `{"accepted":false,"rejection":"…"}` |
| `kXrayTreeProbe` | `zfaXrayTreeJson` | `{}` | `{"root":{"id":…,"name":…,"children":[…]}}` |
| `kXrayDiffProbe` | `zfaXrayDiffJson` | `{}` | `{"before":{…},"after":{…}}` |

Two properties of this contract are load-bearing. First, the query vocabulary is not a new invention: `where` and `orderBy` entries are exactly the maps `ZfaQuery.toWire` / `ZorphyFilter.toWire` already emit, so the app rebuilds a typed query through `fromWire` with no second dialect to learn. Second, an intent rejection is **data, not failure** — `accepted: false` with a `rejection` string is the app's `fromWire` verdict, and the bridge returns it as a legitimate outcome rather than raising.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L19-L53), [xray_bridge_handlers.dart](lib/src/mcp/xray_bridge/xray_bridge_handlers.dart#L24-L28)

One boundary worth stating explicitly, because it is verified rather than assumed: this repository contains **no emitter for the probe library**. A repository-wide search for `zfa_xray` matches only the bridge's contract constants and the tests; the library itself is produced by the app-side v8 layer, outside this codebase. Within these walls the probe is a specification, not a generated artifact.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L60-L68), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L185-L189)

## Pure Decisions, Impure Transport

The split is not cosmetic. `XrayVmBridge` is a `final class` over an `abstract interface class XrayVmConnection` with exactly two methods — `libraries()` and `evaluateString(...)` — and the interface's documentation states the reason: the bridge's behaviour is asserted on a double, so a live Dart VM is never a unit-test prerequisite. `package:vm_service` is imported in precisely one production file, the transport, which keeps the dependency's blast radius to a single module.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L104-L124), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L18-L24)

The interface contract also encodes failure semantics rather than leaving them to implementations: `libraries()` must return a deterministic order and never throw for a library it cannot describe, while `evaluateString` **throws `ZfaMisuseError` when the current library cannot answer**, which the bridge reads as "try the next candidate". That single convention is what makes multi-library fallback composable.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L109-L124)

## Connection Lifecycle: URI Upgrade, Lazy Attach, Isolate Selection

Construction is free. `VmServiceXrayConnection` opens nothing in its constructor — the documentation is explicit that this lets an MCP server start before any app exists, with the first `xray_*` call being the one that connects, and that a paused-at-start test runner is not the target. The first RPC is bounded by `connectTimeout`, defaulting to ten seconds.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L11-L15), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L116-L131), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L274-L299)

The URI arrives exactly as `flutter run` or `dart run --enable-vm-service` prints it, and `xrayWebSocketUri` upgrades it. The rules are total and deliberately unguessy:

| Printed scheme / path | Result |
| --- | --- |
| `ws` / `wss` | passed through untouched |
| `http` / `https` | scheme becomes `ws` / `wss` |
| path empty | `/ws` appended |
| path ends in `/` | `ws` appended to the path |
| path ends in `/ws` | left as-is |
| path ends in `ws` but not the `/ws` segment (e.g. `/abcws`) | `/ws` appended |
| any other scheme (`unix:`, proxy URLs) | `FormatException` — guessing would fail later and less clearly |

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L26-L53)

Isolate selection is where the bridge earns its "live" claim. `libraries()` calls `getVM`, walks the reported isolates in order, calls `getIsolate` on each, and builds candidates from `LibraryRef`s that carry both an id and a uri — an id-less ref is dropped rather than carried as a candidate that can only fail. The first isolate yielding candidates becomes the default; **an isolate carrying a `zfa_xray.dart` library replaces it and wins immediately**, with the documented rationale that the same VM must always answer from the same isolate. Service/system isolates that refuse `getIsolate` with an `RPCError` are skipped, not fatal. The chosen isolate id and library list are then cached, and `close()` clears both while tolerating an already-dead socket.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L55-L69), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L133-L211), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L261-L272)

```mermaid
flowchart TD
    S["libraries()"] --> G["getVM"]
    G -->|"RPCError / Object"| M1["ZfaMisuseError<br/>app may have restarted"]
    G --> I{"isolates empty?"}
    I -->|"yes"| M2["ZfaMisuseError<br/>no isolates to inspect"]
    I -->|"no"| L["for each isolate:<br/>getIsolate"]
    L -->|"RPCError"| L
    L --> C["candidates = refs with id + uri"]
    C --> D{"any candidate?"}
    D -->|"no"| L
    D -->|"yes, first"| B["best = candidates"]
    D -->|"yes, has zfa_xray.dart"| W["best = candidates; break"]
    B --> N{"more isolates?"}
    N -->|"yes"| L
    N -->|"no / break"| R{"best == null?"}
    W --> R
    R -->|"yes"| M3["ZfaMisuseError<br/>no app isolate library"]
    R -->|"no"| E["cache + return"]
```

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L134-L211)

## Validation Before the Wire

`XrayStoreQuery.parse` is the gate every `xray_query_store` argument passes through, and its contract is that a malformed request **can never reach a live store**. Each rejection is a `ZfaMisuseError` whose `fixHint` is mandatory — the error type requires one, on the grounds that a misuse error without remediation is the raw `StateError` this type exists to replace.

| Rejected input | Detection point | Fix hint carries |
| --- | --- | --- |
| missing / blank / non-string `store` | `parse` | example `{"store":"Product"}` |
| `where` / `orderBy` not a list, or entries not objects | `_maps` | a concrete predicate example |
| predicate `field` not a JSON pointer (no leading `/`) | `_predicates` | `{"field":"/price","op":"lt","value":100}` |
| unknown predicate `op` | `_predicates` against `kXrayFilterOps` | the full allowed-op list with per-op semantics |
| non-boolean `descending` | `_orderings` | `true` = descending, `false`/omit = ascending |
| negative or non-integer `limit` / `offset` | `_slice` | a whole-number example |

The op whitelist is the sixteen verbs `ZorphyFilter.toWire` emits — `eq`, `neq`, `in`, `isNull`, `isNotNull`, `lt`, `lte`, `gt`, `gte`, `contains`, `startsWith`, `and`, `or`, `not`, `nested` — so a typo fails at the tool boundary instead of silently matching nothing inside the app. Serialization is subtractive: `toJson` emits only the keys the query actually sets, so a predicate-free query asks the app for the whole store rather than for an empty filter.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L70-L89), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L143-L164), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L183-L278), [zfa_misuse_error.dart](lib/src/core/errors/zfa_misuse_error.dart#L11-L25)

## Candidate Resolution and Expression Safety

`_seamLibraries` filters the transport's library list to those whose uri ends with the seam suffix and sorts them by uri, so candidate order is a pure function of the isolate's library set. If none match, the bridge fails with the count of libraries it inspected and a hint naming both required probe functions — never an empty result.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L522-L541)

`_ask` then builds one expression, `probe('<json>')`, and tries candidates in that stable order, collecting each refusal. A candidate that raises `ZfaMisuseError` is skipped; the first success is decoded and returned; if all refuse, the aggregate error names every library and every reason. The payload is quoted by `_dartStringLiteral` into a single single-quoted Dart literal with `\`, `'`, `$`, newline and carriage return escaped — the stated purpose being that a store name or intent argument **can never escape the expression the VM evaluates**. This is verified adversarially: a test drives a store name of `x'); evil($boom\` and asserts the payload round-trips losslessly while the expression stays inert.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L488-L520), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L583-L593), [xray_vm_bridge_test.dart](test/mcp/xray_vm_bridge_test.dart#L349-L369)

## Answer Decoding: Strict by Default

The bridge never guesses. `_decode` requires valid JSON, then a JSON **object**, then converts an app-side `{"error":…,"fixHint":…}` payload into a `ZfaMisuseError` that carries the app's own hint — the design goal being that an agent receives remediation instead of a bare stack frame. Type-specific decoding is equally unforgiving: a store answer without a `records` list is an error, a non-object record is an error, a non-object record `value` is an error, and an intent answer without a boolean `accepted` is an error. Only two defaults exist, both conservative fallbacks rather than guesses: a missing `store` echoes the requested store, and a missing `total` falls back to the decoded record count.

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L543-L580), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L380-L427), [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L452-L470)

On the transport side, only a `String` instance counts as an answer. `xrayStringOf` returns `null` for a `null`, an int or an `ErrorRef`, and `xrayEvaluateFailure` renders the reason for the message — the documented rationale being that reading a non-string as JSON would turn a probe rejection into a misleading parse error. Every `RPCError` and every non-RPC `Object` (a `WebSocketException` or `StateError` when the app vanishes mid-call) is converted to `ZfaMisuseError`, explicitly so nothing escapes `handle()` / `serve()` as a non-`ZfaMisuseError` and crashes the server.

Sources: [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L71-L86), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L213-L259)

## The Structural Pair: Tree and Id-Keyed Diff

`XrayBridgeHandlers` extends the same seam with the two probes that let an agent *see* the app. `tree()` requires a `root` object and parses it through `XrayTreeNode.fromJson`, which rejects a node lacking a non-empty string `id` or a string `name` with a `FormatException` naming the field — so a malformed tree fails at the boundary instead of diffing an empty tree. `diff()` requires both `before` and `after` objects and hands them to `XrayDiff.between`.

Sources: [xray_bridge_handlers.dart](lib/src/mcp/xray_bridge/xray_bridge_handlers.dart#L30-L95), [xray_diff.dart](lib/src/mcp/xray_bridge/xray_diff.dart#L35-L59)

The diff is computed **by id, not by position**. Both trees are flattened into id-keyed maps; an id only in `after` is added, only in `before` is removed, and an id present in both with a different `name` is one change. All three collections are sorted, which makes the result deterministic and makes a pure reordering a no-op rather than a wholesale subtree replacement.

Sources: [xray_diff.dart](lib/src/mcp/xray_bridge/xray_diff.dart#L92-L135), [xray_diff.dart](lib/src/mcp/xray_bridge/xray_diff.dart#L157-L169)

## Tool Surface and Server Wiring

`XrayCapability` publishes the four tools and owns their JSON schemas; `McpCodegenServer` builds it with whatever bridge it was handed, defaulting to `null`. The null case is designed, not accidental: every tool answers an `isError` result whose text names `--vm-service` and `VM_SERVICE_URL`, which the capability's documentation frames as refusing to pretend the app is empty.

Sources: [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L1-L13), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L31-L71), [xray_capability.dart](lib/src/mcp/capabilities/xray_capability.dart#L126-L135), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L51-L76)

Both executable entrypoints resolve the URI identically — flag first, environment second, `null` meaning "run without the X-Ray transport" rather than refusing to start:

```dart
final dartUri = xrayDartUriFromArgs(args, env: Platform.environment);
final xray = dartUri == null
    ? null
    : XrayVmBridge(connection: VmServiceXrayConnection(dartUri: dartUri));
await serve(xray: xray);
```

Sources: [zuraffa_codegen_mcp_server.dart](bin/zuraffa_codegen_mcp_server.dart#L19-L25), [zfa_mcp.dart](bin/zfa_mcp.dart#L18-L24), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L88-L108)

| Invocation | Resolved URI |
| --- | --- |
| `--vm-service http://127.0.0.1:8181/TOKEN=/` | that value |
| `--vm-service=http://127.0.0.1:8181/TOKEN=/` | that value |
| no flag, `VM_SERVICE_URL` set and non-empty | the environment value |
| flag present | the flag wins over the environment |
| neither present | `null` → server runs, X-Ray tools answer unavailable |

The catalog server surfaces the same bridge as two tools (`xray_query_store`, `xray_dispatch_intent`) with its own descriptors and the same unavailable message; the tree/diff pair belongs to the codegen server's capability. The full JSON-RPC framing, capability grouping and transport parity are documented separately in [The MCP Catalog Server and JSON-RPC Tool Surface](20-the-mcp-catalog-server-and-json-rpc-tool-surface).

Sources: [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L14-L19), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L55-L63), [zfa_mcp_server.dart](lib/src/mcp/zfa_mcp_server.dart#L293-L340), [mcp_codegen_server.dart](lib/src/mcp/mcp_codegen_server.dart#L148-L179)

## Failure Taxonomy

Every X-Ray failure mode terminates in one error type, which is why an agent-facing surface can stay uniform. The table is the diagnostic map; the `fixHint` column is not advisory prose but a required constructor argument.

| Symptom | Raised at | Fix hint direction |
| --- | --- | --- |
| no `zfa_xray.dart` among loaded libraries | `_seamLibraries` | run the app with the v8 probe enabled in a debug/JIT VM |
| every seam library refused the probe | `_ask` | expose the probe as a top-level function; use a VM that serves the protocol |
| answer is not JSON / not an object | `_decode` | answer `jsonEncode` of the documented object |
| app returned `{"error":…}` | `_decode` | the app's own `fixHint`, else a generic retry |
| store answer lacks `records`, or a record/value is not an object | `queryStore` | the exact record shape |
| intent answer lacks boolean `accepted` | `dispatchIntent` | the accepted/rejected shapes |
| no isolates / no evaluable library | `libraries()` | start a debug build so `package:` libraries load in a JIT isolate |
| `getVM` refused or socket dropped | `libraries()` | the app may have restarted — confirm and retry |
| probe library refused the evaluate | `evaluateString` | expose the probe under the seam suffix |
| connect timeout / cannot connect | `_attach` | check the printed URI and that the service is listening |
| unsupported URI scheme | `xrayWebSocketUri` | `FormatException`; use http/https/ws/wss |

Sources: [xray_vm_bridge.dart](lib/src/mcp/xray_vm_bridge.dart#L513-L519), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L141-L168), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L230-L257), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L283-L298)

## How the Bridge Is Verified Without a VM

The test strategy mirrors the pure/transport split exactly. The bridge is driven by a hand-written `XrayVmConnection` double that records every `(library uri, expression)` pair it was asked to evaluate and can refuse per library, which is how candidate fallback order, literal quoting and payload losslessness are asserted with no Dart VM present. The transport is driven by a scripted `vm.VmService` injected through a `@visibleForTesting` constructor parameter — production always connects lazily from the URI — covering seam-isolate selection with caching, first-isolate fallback, and lazy isolate selection before `evaluate`.

Sources: [xray_vm_bridge_test.dart](test/mcp/xray_vm_bridge_test.dart#L7-L64), [vm_service_xray_connection.dart](lib/src/mcp/vm_service_xray_connection.dart#L112-L121), [vm_service_xray_connection_test.dart](test/mcp/vm_service_xray_connection_test.dart#L110-L159), [vm_service_xray_connection_test.dart](test/mcp/vm_service_xray_connection_test.dart#L161-L209)

Below that, pure-function units cover the URI upgrade table (including the `/abcws` case and the rejected scheme), candidate mapping, string extraction, arg/env precedence, capability advertisement and the bridge-less unavailable path, tree parsing, and diff determinism by id. The subsystem also complies with the repository's emission ban: each library's doc comment records that the module is pure Dart, emits no code, and therefore holds no `StringBuffer`, because the conformance gate walks the AST of all of `lib/`. The pairing of each source file with a same-named test file is enforced by the gate described in [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate), and the scan itself in [Hard Constraints and Conformance Scans](26-hard-constraints-and-conformance-scans).

Sources: [vm_service_xray_connection_test.dart](test/mcp/vm_service_xray_connection_test.dart#L10-L56), [vm_service_xray_connection_test.dart](test/mcp/vm_service_xray_connection_test.dart#L261-L295), [xray_capability_test.dart](test/mcp/capabilities/xray_capability_test.dart#L23-L32), [xray_diff_test.dart](test/mcp/xray_bridge/xray_diff_test.dart#L5-L40), [xray_bridge_handlers.dart](lib/src/mcp/xray_bridge/xray_bridge_handlers.dart#L14-L17), [no_string_buffer_codegen_test.dart](test/core/no_string_buffer_codegen_test.dart#L10-L29)

## Where to Go Next

The bridge is the runtime-facing half of the agent surface; the message framing, capability registry and stdio/HTTP parity that carry its results are in [The MCP Catalog Server and JSON-RPC Tool Surface](20-the-mcp-catalog-server-and-json-rpc-tool-surface). For the error contract every X-Ray failure funnels into, and the plugin-side capability model this subsystem mirrors, see [The Plugin Contract: Capabilities In, Generation Plans Out](6-the-plugin-contract-capabilities-in-generation-plans-out). The assurance gates that keep this bridge honest — file pairing, mutation coverage and the `StringBuffer` ban — are in [Mutation Testing and the TDD File-Pairing Gate](22-mutation-testing-and-the-tdd-file-pairing-gate) and [Hard Constraints and Conformance Scans](26-hard-constraints-and-conformance-scans).