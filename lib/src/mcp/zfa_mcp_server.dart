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
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/plugins/cache/cache_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presenter/presenter_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

/// The MCP protocol version this server speaks.
const String kZfaMcpProtocolVersion = '2024-11-05';

/// JSON-RPC error codes this server can return.
class _JsonRpcError {
  static const int methodNotFound = -32601;
  static const int invalidParams = -32602;
}

/// The stdio JSON-RPC server exposing the `zuraffa_catalog` tool.
class ZfaMcpServer {
  /// A server over the default plugin [registry].
  ZfaMcpServer({PluginRegistry? registry})
    : _registry = registry ?? _defaultRegistry();

  final PluginRegistry _registry;

  /// Handles one decoded JSON-RPC [message], returning the response object.
  ///
  /// Never throws for a malformed method or tool call: those become a JSON-RPC
  /// error or an `isError` tool result. A non-object message is an invalid
  /// request.
  Map<String, Object?> handle(Map<String, Object?> message) {
    final id = message['id'];
    final method = message['method'];
    if (method is! String) {
      return _error(id, _JsonRpcError.invalidParams, 'missing method');
    }
    switch (method) {
      case 'initialize':
        return _result(id, {
          'protocolVersion': kZfaMcpProtocolVersion,
          'capabilities': {'tools': <String, Object?>{}},
          'serverInfo': {'name': 'zuraffa_catalog', 'version': '1'},
        });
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

  /// The default plugin registry: every built-in emitter with empty inputs.
  ///
  /// The catalog's symbol sections come from the tool arguments; the registry
  /// only fixes the contractIds and capabilities an agent can rely on.
  static PluginRegistry _defaultRegistry() {
    final registry = PluginRegistry();
    registry.registerAll([
      EntityPlugin(entities: const []),
      UseCasePlugin(usecases: const []),
      RepositoryPlugin(entities: const []),
      DataSourcePlugin(dataSources: const []),
      ServicePlugin(services: const []),
      ProviderPlugin(providers: const []),
      RoutePlugin(),
      StatePlugin(),
      ViewPlugin(),
      ControllerPlugin(),
      PresenterPlugin(),
      DiPlugin(entities: const []),
      MockPlugin(entities: const []),
      CachePlugin(entities: const []),
      SyncPlugin(entities: const []),
      SqlitePlugin(entities: const []),
      StrategyPlugin(entities: const []),
    ]);
    return registry;
  }
}

/// The stdio loop: read one JSON-RPC message per line, write one response.
///
/// A blank line is skipped; a line that is not valid JSON gets a parse error
/// with a null id, per the JSON-RPC 2.0 spec. [input] is a raw byte stream
/// (`Stdin`); it is decoded as UTF-8 and split on newlines before parsing.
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
    if (decoded is! Map<String, Object?>) continue;
    sink.writeln(jsonEncode(theServer.handle(decoded)));
  }
}
