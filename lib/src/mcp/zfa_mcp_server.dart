/// The one MCP server: a JSON-RPC 2.0 surface over stdio (and Streamable
/// HTTP/SSE through [handleHttp]) that exposes the generator's full symbol set
/// for agent discovery (issue #60), its durable-runtime tools (#79), the live
/// X-Ray bridge (#63), and the capability groups that used to live in a second
/// server class (#46, #736). `zfa mcp` is the entrypoint.
///
/// The server speaks the Model Context Protocol over stdio: one JSON-RPC 2.0
/// message per line. It advertises a single tool, `zuraffa_catalog`, whose
/// result is the same deterministic [ZfaCatalog] JSON `zfa catalog --json`
/// prints — so an MCP client and a CLI operator see byte-identical output.
///
/// The server is a pure function of the messages it is handed ([handle]), so a
/// test drives it without a process or a pipe; [serve] is the thin stdio loop.
///
/// ## X-Ray tools (ZCG-012, #63)
///
/// A server built with an [XrayVmBridge] also advertises the two X-Ray tools,
/// which query a RUNNING app over its Dart VM service instead of the generator's
/// static symbol set:
///
///   * `xray_query_store` — the live `ZfaStore` records of one entity type;
///   * `xray_dispatch_intent` — a `@ZorphyIntent` dispatched in the app.
///
/// The bridge is optional because a generator-only server has no app to ask:
/// without one, both tools answer an `isError` result naming the missing
/// `--vm-service` rather than pretending the app is empty.
///
/// ## Durable-runtime tools (#79)
///
/// The same server also advertises the three durable-runtime tools, which wrap
/// the generator's own emitters and proof chain so an agent generates and
/// verifies without shelling out:
///
///   * `zfa_generate_usecase` — a standard `ZfaUseCase` or durable
///     `ZfaDurableUseCase` plus its `register<Task>DurableTask` helper;
///   * `zfa_generate_bootstrap` — an `AppBootstrap` wiring storage, the task
///     registry and the registered durable tasks;
///   * `zfa_proof_check` — the `zfa proof check` chain as a structured report.
///
/// Every tool answers a violation as an `isError` result carrying the findings
/// under `structuredContent`, never a thrown error, so the agent reads the
/// `--> fix:` hint instead of losing the connection.
library;

import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/code_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/test_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/xray_capability.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_durable_tools.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_spec_parsers.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_tool_descriptors.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_tool_support.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

/// The MCP protocol version this server speaks.
const String kZfaMcpProtocolVersion = '2024-11-05';

/// The protocol versions this server can negotiate (issue #60).
///
/// `initialize` echoes the client's requested version when it is one of these;
/// otherwise it answers with [kZfaMcpProtocolVersion], its own latest.
const Set<String> kZfaMcpSupportedProtocolVersions = {kZfaMcpProtocolVersion};

/// The stdio JSON-RPC server exposing the `zuraffa_catalog`, X-Ray and
/// durable-runtime tools.
class ZfaMcpServer {
  /// A server over the default plugin [registry].
  ///
  /// [xray] is the bridge to a RUNNING app; without one the two X-Ray tools
  /// answer an `isError` result instead of advertising a capability the server
  /// cannot reach.
  ///
  /// [workingDirectory] is the directory the durable tools resolve a relative
  /// `outputPath` / `projectPath` against; it defaults to the process cwd.
  ZfaMcpServer({
    PluginRegistry? registry,
    XrayVmBridge? xray,
    Directory? workingDirectory,
    List<McpCapability>? capabilities,
  }) : _registry = registry ?? zfaDefaultRegistry(),
       _xray = xray,
       _workingDirectory = workingDirectory ?? Directory.current,
       _capabilities =
           capabilities ??
           [
             ArchCapability(registry: registry),
             CodeCapability(),
             TestCapability(),
             XrayCapability(bridge: xray),
           ] {
    for (final capability in _capabilities) {
      for (final tool in capability.tools) {
        final name = tool['name'];
        if (name is String) _byTool[name] = capability;
      }
    }
  }

  final PluginRegistry _registry;
  final XrayVmBridge? _xray;

  /// The directory a relative `outputPath` / `projectPath` resolves against.
  final Directory _workingDirectory;

  /// The cohesive tool groups merged into this one server.
  final List<McpCapability> _capabilities;
  final Map<String, McpCapability> _byTool = <String, McpCapability>{};

  /// Releases the X-Ray transport this server owns, if any. [serve] calls it
  /// when the session ends so the VM service socket does not outlive it.
  Future<void> close() async {
    await _xray?.close();
  }

  /// Handles one decoded JSON-RPC [message], returning the response object, or
  /// `null` when the message is a notification and MUST NOT be answered.
  ///
  /// A JSON-RPC notification is any request without an `id`; the spec forbids
  /// replying to it, so `notifications/initialized` and friends yield `null`
  /// rather than a bogus error. Never throws for a malformed method or tool
  /// call: those become a JSON-RPC error or an `isError` tool result. A
  /// non-object message is an invalid request.
  ///
  /// Two checks come before the dispatch (issue #161): a message whose
  /// `jsonrpc` member is not exactly `"2.0"` is `-32600 Invalid Request` — we
  /// emit the member on every reply and must not accept a peer that omits it —
  /// and a handler that throws past its own guards is answered instead of
  /// escaping [serve] and killing the connection. A `ZfaMisuseError` there is
  /// the caller's to fix, so a `tools/call` gets the `isError` tool result
  /// carrying its hint and anything else a hint-less `-32603`; any other throw
  /// is a real defect and answers `-32603 Internal Error` with the detail on
  /// stderr only. The error carries the request's `id`, so the caller is
  /// answered rather than left waiting on a request that never resolves.
  ///
  /// The X-Ray tools await a live VM, so the handler is asynchronous end to end
  /// — one shape for every tool rather than a sync path players could diverge
  /// from.
  Future<Map<String, Object?>?> handle(Map<String, Object?> message) async {
    final id = message['id'];
    // No JSON-RPC 2.0 message may omit the version, and an id-less message
    // that omits it is not a notification either (a notification is a
    // well-formed 2.0 request without an `id`), so it is still answered — with
    // a null id, the same shape a parse error takes.
    if (message['jsonrpc'] != '2.0') {
      return JsonRpcEnvelope.error(
        id,
        JsonRpcError.invalidRequest,
        'invalid request: jsonrpc must be "2.0"',
      );
    }
    // A notification carries no `id` and MUST NOT be answered (JSON-RPC 2.0).
    if (!message.containsKey('id')) return null;
    final method = message['method'];
    if (method is! String) {
      return JsonRpcEnvelope.error(
        id,
        JsonRpcError.invalidParams,
        'missing method',
      );
    }
    try {
      return await _dispatch(id, method, message);
    } on ZfaMisuseError catch (error) {
      // A misuse error is the caller's to fix, so it takes the shape every
      // other call path uses (see `_callXrayStore`/`_callXrayIntent`): a tool
      // result carrying the `--> fix:` hint, never a wire-level error that
      // drops it. It is reachable — `_callProofCheck` has no catch of its own,
      // and `vm_service_xray_connection.dart` rethrows RPC failures as a
      // `ZfaMisuseError` so they never escape as anything else.
      if (method == 'tools/call') {
        return JsonRpcEnvelope.result(
          id,
          McpToolResult.error(error.toString()),
        );
      }
      return JsonRpcEnvelope.error(
        id,
        JsonRpcError.internalError,
        'internal error',
      );
    } on Object catch (error) {
      // A throw here is a defect in a tool handler, never the client's fault:
      // answer it as an internal error and keep serving, so one bad call ends
      // one request instead of the session. The detail goes to stderr — every
      // other message this file puts on the wire is curated, and a
      // `FileSystemException` would carry an absolute host path.
      stderr.writeln('zfa_mcp: internal error on $method: $error');
      return JsonRpcEnvelope.error(
        id,
        JsonRpcError.internalError,
        'internal error',
      );
    }
  }

  /// Handles one raw JSON line, decoding it first.
  ///
  /// A line that is not valid JSON gets a parse error with a null id; a line
  /// that is valid JSON but not an object gets `-32600 Invalid Request`, and a
  /// top-level array is refused with the batch-specific `-32600`. This is the
  /// one entry point both transports share (`serve` and `handleHttp` in `mcp_transports.dart`), so
  /// stdio and HTTP cannot drift on malformed input.
  Future<Map<String, Object?>?> handleRaw(String line) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(line);
    } on FormatException catch (error) {
      return JsonRpcEnvelope.error(null, -32700, 'parse error: $error');
    }
    if (decoded is List) {
      // A top-level array is a JSON-RPC 2.0 batch. This server speaks
      // 2024-11-05, where batching is still legal, and refuses it anyway:
      // MCP removed batching in 2025-06-18 (spec changelog, "Remove support
      // for JSON-RPC batching", PR #416) and no client this server serves
      // sends one. Answering -32600 keeps the decision stated instead of
      // half-implementing a feature the protocol dropped — do not "fix" this
      // into a batch executor.
      return JsonRpcEnvelope.error(
        null,
        JsonRpcError.invalidRequest,
        'invalid request: this server does not accept a JSON-RPC batch '
        '(a top-level array) — MCP removed batch support in its '
        '2025-06-18 revision',
      );
    }
    if (decoded is! Map<String, Object?>) {
      return JsonRpcEnvelope.error(
        null,
        JsonRpcError.invalidRequest,
        'invalid request: expected a JSON object',
      );
    }
    return handle(decoded);
  }

  /// Every tool this server advertises: its own durable/catalog/X-Ray set
  /// first, then each capability's tools that it does not already own (the
  /// X-Ray store/intent pair exists in both, and the server's own handler is
  /// the one that answers it).
  List<Map<String, Object?>> _allTools() {
    final own = <Map<String, Object?>>[
      McpToolDescriptors.catalog(),
      McpToolDescriptors.make(),
      McpToolDescriptors.xrayStore(),
      McpToolDescriptors.xrayIntent(),
      McpToolDescriptors.generateUseCase(),
      McpToolDescriptors.generateBootstrap(),
      McpToolDescriptors.proofCheck(),
    ];
    final names = <Object?>{for (final tool in own) tool['name']};
    return [
      ...own,
      for (final capability in _capabilities)
        for (final tool in capability.tools)
          if (!names.contains(tool['name'])) tool,
    ];
  }

  /// Routes one validated request to its handler.
  Future<Map<String, Object?>> _dispatch(
    Object? id,
    String method,
    Map<String, Object?> message,
  ) async {
    switch (method) {
      case 'initialize':
        return JsonRpcEnvelope.result(id, _initializeResult(message['params']));
      case 'tools/list':
        return JsonRpcEnvelope.result(id, {'tools': _allTools()});
      case 'tools/call':
        return _callTool(id, message['params']);
      default:
        return JsonRpcEnvelope.error(
          id,
          JsonRpcError.methodNotFound,
          'unknown method $method',
        );
    }
  }

  /// Builds the `initialize` result, negotiating the protocol version.
  ///
  /// Echoes the client's requested `protocolVersion` when the server supports
  /// it; otherwise answers with the server's own latest
  /// ([kZfaMcpProtocolVersion]) so version negotiation actually happens.
  Map<String, Object?> _initializeResult(Object? rawParams) {
    final params = rawParams is Map<String, Object?> ? rawParams : null;
    final requested = params?['protocolVersion'];
    final version =
        requested is String &&
            kZfaMcpSupportedProtocolVersions.contains(requested)
        ? requested
        : kZfaMcpProtocolVersion;
    return {
      'protocolVersion': version,
      'capabilities': {'tools': <String, Object?>{}},
      'serverInfo': {'name': 'zuraffa_catalog', 'version': '1'},
    };
  }

  Future<Map<String, Object?>> _callTool(Object? id, Object? rawParams) async {
    final params = rawParams is Map<String, Object?> ? rawParams : null;
    final name = params?['name'];
    switch (name) {
      case 'zuraffa_catalog':
        return _callCatalog(id, params?['arguments']);
      case 'zuraffa_make':
        return _callMake(id, params?['arguments']);
      case 'xray_query_store':
        return _callXrayStore(id, params?['arguments']);
      case 'xray_dispatch_intent':
        return _callXrayIntent(id, params?['arguments']);
      case 'zfa_generate_usecase':
        return McpDurableTools(workingDirectory: _workingDirectory)
            .generateUseCase(id, params?['arguments']);
      case 'zfa_generate_bootstrap':
        return McpDurableTools(workingDirectory: _workingDirectory)
            .generateBootstrap(id, params?['arguments']);
      case 'zfa_proof_check':
        return McpDurableTools(workingDirectory: _workingDirectory)
            .proofCheck(id, params?['arguments']);
      default:
        final capability = name is String ? _byTool[name] : null;
        if (capability == null) {
          return JsonRpcEnvelope.result(
            id,
            McpToolResult.error('unknown tool "$name"'),
          );
        }
        return _callCapability(
          id,
          capability,
          name as String,
          params?['arguments'],
        );
    }
  }

  /// Answers one tool owned by a merged capability, with the same
  /// error-to-`isError` rendering the server gives its own handlers.
  Future<Map<String, Object?>> _callCapability(
    Object? id,
    McpCapability capability,
    String name,
    Object? rawArguments,
  ) async {
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    Object? payload;
    var isError = false;
    try {
      payload = await capability.call(name, arguments);
      if (payload is Map<String, Object?> && payload['isError'] == true) {
        isError = true;
      }
    } on ZfaMisuseError catch (error) {
      payload = {'error': error.toString()};
      isError = true;
    } on ArgumentError catch (error) {
      payload = {'error': error.message};
      isError = true;
    } on FormatException catch (error) {
      payload = {'error': 'invalid arguments: ${error.message}'};
      isError = true;
    }
    return JsonRpcEnvelope.result(id, {
      'content': [
        {'type': 'text', 'text': jsonEncode(payload)},
      ],
      'isError': isError,
    });
  }

  Map<String, Object?> _callCatalog(Object? id, Object? rawArguments) {
    final ZfaCatalogInput input;
    try {
      input = McpSpecParsers.catalogInput(rawArguments);
    } on Object catch (error) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.error('invalid arguments: $error'),
      );
    }
    final catalog = ZfaCatalog.fromSymbols(registry: _registry, input: input);
    return JsonRpcEnvelope.result(
      id,
      McpToolResult.json(catalog.toJsonString()),
    );
  }

  /// Answers `zuraffa_make`: the same atomic, chainable make the CLI runs.
  ///
  /// The tool is a thin adapter over [runMake] — one `MakeRunner` seam behind
  /// `bin/zfa`, this MCP tool and the `build.yaml` builder. `steps` is the
  /// chain; `root` is the project the make runs against (default `.`).
  Future<Map<String, Object?>> _callMake(
    Object? id,
    Object? rawArguments,
  ) async {
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    final MakeOutcome outcome;
    try {
      final steps = <MakeStep>[
        for (final raw in McpToolArguments.listOf(arguments['steps']))
          McpSpecParsers.makeStep(McpToolArguments.mapOf(raw)),
      ];
      final root = arguments['root'];
      outcome = await runMake(
        steps: steps,
        root: root is String && root.isNotEmpty ? root : '.',
        withDeps: arguments['withDeps'] != false,
        check: arguments['check'] == true,
        dryRun: arguments['dryRun'] == true,
      );
    } on Object catch (error) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.error('invalid arguments: $error'),
      );
    }
    return JsonRpcEnvelope.result(
      id,
      McpToolResult.json(
        makeOutcomeJson(outcome, check: arguments['check'] == true),
      ),
    );
  }

  /// Answers `xray_query_store`: the live records the app's store returns.
  Future<Map<String, Object?>> _callXrayStore(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.xrayUnavailable('xray_query_store'),
      );
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    try {
      final result = await bridge.queryStore(XrayStoreQuery.parse(arguments));
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.json(jsonEncode(result.toJson())),
      );
    } on ZfaMisuseError catch (error) {
      return JsonRpcEnvelope.result(id, McpToolResult.error(error.toString()));
    }
  }

  /// Answers `xray_dispatch_intent`: the app's own verdict on one intent.
  Future<Map<String, Object?>> _callXrayIntent(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.xrayUnavailable('xray_dispatch_intent'),
      );
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    final intent = arguments['intent'];
    if (intent is! String) {
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.error('"intent" must be an intent name'),
      );
    }
    final payload = arguments['arguments'];
    try {
      final outcome = await bridge.dispatchIntent(
        intent: intent,
        arguments: payload is Map<String, Object?>
            ? payload
            : const <String, Object?>{},
      );
      return JsonRpcEnvelope.result(
        id,
        McpToolResult.json(jsonEncode(outcome.toToolJson())),
      );
    } on ZfaMisuseError catch (error) {
      return JsonRpcEnvelope.result(id, McpToolResult.error(error.toString()));
    }
  }
}
