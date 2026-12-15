/// The v8 codegen MCP server: JSON-RPC 2.0 over stdio + Streamable HTTP/SSE
/// (ZCG-012, #46).
///
/// The server exposes the generator's v8 capabilities to AI coding agents as MCP
/// tools, grouped into four [McpCapability]s:
///
///   * [ArchCapability] — `zfa_make`, `zfa_build`, `zfa_skin_vocabulary`;
///   * [CodeCapability] — `zfa_entity_create`, `zfa_service_create`,
///     `zfa_provider_create`;
///   * [TestCapability] — `zfa_proof_verify`, `zfa_mutation_gate`;
///   * [XrayCapability] — `xray_query_store`, `xray_dispatch_intent`,
///     `xray_tree`, `xray_diff`.
///
/// The server is a pure function of the messages it is handed ([handle]), so a
/// test drives it without a process or a pipe; [serve] is the stdio loop and
/// [handleHttp] is the Streamable-HTTP/SSE transport. Every argument object is
/// validated by the owning capability (and, where a tool carries one, by the
/// Zorphy v3 `fromWire` schema the app evaluates), so a malformed call is an
/// `isError` tool result — never a crash and never an unhandled exception.
///
/// The module is pure Dart and emits no code, so it holds no `StringBuffer`:
/// the no_string_buffer conformance gate scans all of `lib/`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/code_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/test_capability.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/xray_capability.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

/// The MCP protocol version this server speaks.
const String kMcpCodegenProtocolVersion = '2024-11-05';

/// The protocol versions this server can negotiate.
const Set<String> kMcpCodegenSupportedProtocolVersions = {
  kMcpCodegenProtocolVersion,
};

/// JSON-RPC error codes this server returns.
class _JsonRpcError {
  static const int invalidRequest = -32600;
  static const int methodNotFound = -32601;
  static const int invalidParams = -32602;
}

/// The v8 codegen MCP server (ZCG-012, #46).
final class McpCodegenServer {
  /// A server over the given [capabilities], or the full default set.
  ///
  /// [registry] backs the architecture build report; [xray] is the live-app
  /// bridge the four X-Ray tools answer through — without one they answer an
  /// `isError` result naming the missing `--vm-service`.
  McpCodegenServer({
    PluginRegistry? registry,
    XrayVmBridge? xray,
    List<McpCapability>? capabilities,
  }) : _xray = xray,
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

  final List<McpCapability> _capabilities;
  final Map<String, McpCapability> _byTool = <String, McpCapability>{};
  final XrayVmBridge? _xray;

  /// Releases the X-Ray transport this server owns, if any. [serve] calls it
  /// when the session ends so the VM service socket does not outlive it.
  Future<void> close() async {
    await _xray?.close();
  }

  /// Handles one decoded JSON-RPC [message], returning the response object, or
  /// `null` when the message is a notification and MUST NOT be answered.
  ///
  /// Never throws for a malformed method or tool call: those become a JSON-RPC
  /// error or an `isError` tool result. A non-object message is an invalid
  /// request (handled by [handleRaw]).
  Future<Map<String, Object?>?> handle(Map<String, Object?> message) async {
    final id = message['id'];
    if (!message.containsKey('id')) return null;
    final method = message['method'];
    if (method is! String) {
      return _error(id, _JsonRpcError.invalidParams, 'missing method');
    }
    switch (method) {
      case 'initialize':
        return _result(id, _initializeResult(message['params']));
      case 'tools/list':
        return _result(id, {'tools': _allTools()});
      case 'tools/call':
        return _callTool(id, message['params']);
      default:
        return _error(
          id,
          _JsonRpcError.methodNotFound,
          'unknown method $method',
        );
    }
  }

  /// Handles one raw JSON line, decoding it first.
  ///
  /// A line that is not valid JSON gets a parse error with a null id; a line
  /// that is valid JSON but not an object gets `-32600 Invalid Request`. This
  /// is the one entry point both transports share, so stdio and HTTP cannot
  /// drift on malformed input.
  Future<Map<String, Object?>?> handleRaw(String line) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(line);
    } on FormatException catch (error) {
      return _error(null, -32700, 'parse error: $error');
    }
    if (decoded is! Map<String, Object?>) {
      return _error(
        null,
        _JsonRpcError.invalidRequest,
        'invalid request: expected a JSON object',
      );
    }
    return handle(decoded);
  }

  Map<String, Object?> _initializeResult(Object? rawParams) {
    final params = rawParams is Map<String, Object?> ? rawParams : null;
    final requested = params?['protocolVersion'];
    final version =
        requested is String &&
            kMcpCodegenSupportedProtocolVersions.contains(requested)
        ? requested
        : kMcpCodegenProtocolVersion;
    return {
      'protocolVersion': version,
      'capabilities': {'tools': <String, Object?>{}},
      'serverInfo': {'name': 'zuraffa_codegen_mcp_server', 'version': '8'},
    };
  }

  List<Map<String, Object?>> _allTools() => [
    for (final capability in _capabilities) ...capability.tools,
  ];

  Future<Map<String, Object?>> _callTool(Object? id, Object? rawParams) async {
    final params = rawParams is Map<String, Object?> ? rawParams : null;
    final name = params?['name'];
    final capability = name is String ? _byTool[name] : null;
    if (name is! String || capability == null) {
      return _result(id, _toolError('unknown tool "$name"'));
    }
    final arguments = params?['arguments'];
    final map = arguments is Map<String, Object?>
        ? arguments
        : const <String, Object?>{};
    Object? payload;
    var isError = false;
    try {
      payload = await capability.call(name, map);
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
    return _result(id, {
      'content': [
        {'type': 'text', 'text': jsonEncode(payload)},
      ],
      'isError': isError,
    });
  }

  static Map<String, Object?> _toolError(String message) => {
    'content': [
      {
        'type': 'text',
        'text': jsonEncode({'error': message, 'isError': true}),
      },
    ],
    'isError': true,
  };

  static Map<String, Object?> _result(Object? id, Object? result) => {
    'jsonrpc': '2.0',
    'id': id,
    'result': result,
  };

  static Map<String, Object?> _error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };
}

/// The stdio loop: read one JSON-RPC message per line, write one response.
///
/// A blank line is skipped; every other line goes through [McpCodegenServer]
/// .handleRaw], so a parse error, an invalid request and a notification are
/// handled exactly as the HTTP transport handles them. [input] is a raw byte
/// stream (`Stdin`); [xray] is the live-app bridge the X-Ray tools answer
/// through and is ignored when an explicit [server] is handed in.
Future<void> serve({
  Stream<List<int>>? input,
  IOSink? output,
  McpCodegenServer? server,
  XrayVmBridge? xray,
}) async {
  final stdinStream = input ?? stdin;
  final sink = output ?? stdout;
  final theServer = server ?? McpCodegenServer(xray: xray);
  final lines = stdinStream
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  try {
    await for (final line in lines) {
      final text = line.trimRight();
      if (text.isEmpty) continue;
      final response = await theServer.handleRaw(text);
      if (response == null) continue; // a notification is never answered
      sink.writeln(jsonEncode(response));
    }
  } finally {
    await theServer.close();
  }
}

/// Handles one Streamable-HTTP/SSE POST body, returning the JSON text to send
/// back, or `null` for a notification (an empty body MUST NOT be answered).
///
/// This is the HTTP/SSE transport's per-request handler: it carries the same
/// decode/dispatch/encode path as [serve], so the two transports answer the
/// same request with byte-identical JSON. A real server reads the request body,
/// calls this, and writes the returned text as `application/json` (or, for a
/// streaming client, one `text/event-stream` `data:` frame per response).
Future<String?> handleHttp(McpCodegenServer server, String body) async {
  final response = await server.handleRaw(body);
  return response == null ? null : jsonEncode(response);
}
