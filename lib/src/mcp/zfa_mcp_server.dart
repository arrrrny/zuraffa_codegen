/// The `zuraffa_catalog` MCP tool: a stdio JSON-RPC server that exposes the
/// generator's full symbol set for agent discovery (issue #60).
///
/// The server speaks the Model Context Protocol over stdio: one JSON-RPC 2.0
/// message per line. It advertises a single tool, `zuraffa_catalog`, whose
/// result is the same deterministic [ZfaCatalog] JSON `zfa catalog --json`
/// prints — so an MCP client and a CLI operator see byte-identical output.
///
/// The server is a pure function of the messages it is handed ([handle]), so a
/// test drives it without a process or a pipe; [serve] is the thin stdio loop.
library;

import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';

/// The MCP protocol version this server speaks.
const String kZfaMcpProtocolVersion = '2024-11-05';

/// The protocol versions this server can negotiate (issue #60).
///
/// `initialize` echoes the client's requested version when it is one of these;
/// otherwise it answers with [kZfaMcpProtocolVersion], its own latest.
const Set<String> kZfaMcpSupportedProtocolVersions = {kZfaMcpProtocolVersion};

/// JSON-RPC error codes this server can return.
class _JsonRpcError {
  static const int invalidRequest = -32600;
  static const int methodNotFound = -32601;
  static const int invalidParams = -32602;
}

/// The stdio JSON-RPC server exposing the `zuraffa_catalog` tool.
class ZfaMcpServer {
  /// A server over the default plugin [registry].
  ZfaMcpServer({PluginRegistry? registry})
    : _registry = registry ?? zfaDefaultRegistry();

  final PluginRegistry _registry;

  /// Handles one decoded JSON-RPC [message], returning the response object, or
  /// `null` when the message is a notification and MUST NOT be answered.
  ///
  /// A JSON-RPC notification is any request without an `id`; the spec forbids
  /// replying to it, so `notifications/initialized` and friends yield `null`
  /// rather than a bogus error. Never throws for a malformed method or tool
  /// call: those become a JSON-RPC error or an `isError` tool result. A
  /// non-object message is an invalid request.
  Map<String, Object?>? handle(Map<String, Object?> message) {
    final id = message['id'];
    // A notification carries no `id` and MUST NOT be answered (JSON-RPC 2.0).
    if (!message.containsKey('id')) return null;
    final method = message['method'];
    if (method is! String) {
      return _error(id, _JsonRpcError.invalidParams, 'missing method');
    }
    switch (method) {
      case 'initialize':
        return _result(id, _initializeResult(message['params']));
      case 'tools/list':
        return _result(id, {
          'tools': [_catalogToolDescriptor()],
        });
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

  Map<String, Object?> _callTool(Object? id, Object? rawParams) {
    final params = rawParams is Map<String, Object?> ? rawParams : null;
    final name = params?['name'];
    if (name != 'zuraffa_catalog') {
      return _result(id, _toolError('unknown tool "$name"'));
    }
    final ZfaCatalogInput input;
    try {
      input = _parseInput(params?['arguments']);
    } on Object catch (error) {
      return _result(id, _toolError('invalid arguments: $error'));
    }
    final catalog = ZfaCatalog.fromSymbols(registry: _registry, input: input);
    return _result(id, {
      'content': [
        {'type': 'text', 'text': catalog.toJsonString()},
      ],
      'isError': false,
    });
  }

  /// Parses the `arguments` object into a [ZfaCatalogInput].
  ZfaCatalogInput _parseInput(Object? rawArguments) {
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const {};
    final rawInput = arguments['input'];
    final input = rawInput is Map<String, Object?> ? rawInput : const {};

    final entities = <ZfaEntitySymbol>[
      for (final entry in _listOf(input['entities']))
        ZfaEntitySymbol(
          name: _string(_mapOf(entry), 'name'),
          principalKey: _string(_mapOf(entry), 'principalKey'),
          fields: [
            for (final field in _listOf(_mapOf(entry)['fields']))
              ZfaFieldSymbol(
                name: _string(_mapOf(field), 'name'),
                valueType: _string(_mapOf(field), 'valueType'),
              ),
          ],
        ),
    ];

    final services = <ZfaServiceSymbol>[
      for (final entry in _listOf(input['services']))
        ZfaServiceSymbol(capability: _string(_mapOf(entry), 'capability')),
    ];

    final providers = <ZfaProviderSymbol>[
      for (final entry in _listOf(input['providers']))
        ZfaProviderSymbol(
          driver: _string(_mapOf(entry), 'driver'),
          capability: _string(_mapOf(entry), 'capability'),
        ),
    ];

    final routes = <ZfaRouteSymbol>[
      for (final entry in _listOf(input['routes']))
        ZfaRouteSymbol(
          className: _string(_mapOf(entry), 'className'),
          path: _string(_mapOf(entry), 'path'),
        ),
    ];

    return ZfaCatalogInput(
      entities: entities,
      services: services,
      providers: providers,
      routes: routes,
    );
  }

  static List<Object?> _listOf(Object? value) =>
      value is List ? value.cast<Object?>() : const [];

  static Map<String, Object?> _mapOf(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static String _string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw ArgumentError('"$key" must be a string');
    }
    return value;
  }

  Map<String, Object?> _catalogToolDescriptor() => {
    'name': 'zuraffa_catalog',
    'description':
        'List every symbol the generator can emit (entities, fields, '
        'repositories, datasources, services, providers, routes, '
        'contractIds) as one deterministic JSON payload.',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'input': {
          'type': 'object',
          'description':
              'The resolved symbol inputs; omit for an empty catalog.',
          'properties': {
            'entities': {'type': 'array'},
            'services': {'type': 'array'},
            'providers': {'type': 'array'},
            'routes': {'type': 'array'},
          },
        },
      },
    },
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

  static Map<String, Object?> _toolError(String message) => {
    'content': [
      {'type': 'text', 'text': message},
    ],
    'isError': true,
  };
}

/// The stdio loop: read one JSON-RPC message per line, write one response.
///
/// A blank line is skipped; a line that is not valid JSON gets a parse error
/// with a null id, and a line that is valid JSON but not an object gets an
/// `-32600 Invalid Request` with a null id, both per the JSON-RPC 2.0 spec. A
/// notification (a request with no `id`) is never answered. [input] is a raw
/// byte stream (`Stdin`); it is decoded as UTF-8 and split on newlines before
/// parsing.
Future<void> serve({
  Stream<List<int>>? input,
  IOSink? output,
  ZfaMcpServer? server,
}) async {
  final stdinStream = input ?? stdin;
  final sink = output ?? stdout;
  final theServer = server ?? ZfaMcpServer();
  final lines = stdinStream
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  await for (final line in lines) {
    final text = line.trimRight();
    if (text.isEmpty) continue;
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException catch (error) {
      sink.writeln(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': null,
          'error': {'code': -32700, 'message': 'parse error: $error'},
        }),
      );
      continue;
    }
    if (decoded is! Map<String, Object?>) {
      sink.writeln(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': null,
          'error': {
            'code': _JsonRpcError.invalidRequest,
            'message': 'invalid request: expected a JSON object',
          },
        }),
      );
      continue;
    }
    final response = theServer.handle(decoded);
    if (response == null) continue; // a notification is never answered
    sink.writeln(jsonEncode(response));
  }
}
