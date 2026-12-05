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
library;

import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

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

/// The stdio JSON-RPC server exposing the `zuraffa_catalog` and X-Ray tools.
class ZfaMcpServer {
  /// A server over the default plugin [registry].
  ///
  /// [xray] is the bridge to a RUNNING app; without one the two X-Ray tools
  /// answer an `isError` result instead of advertising a capability the server
  /// cannot reach.
  ZfaMcpServer({PluginRegistry? registry, XrayVmBridge? xray})
    : _registry = registry ?? zfaDefaultRegistry(),
      _xray = xray;

  final PluginRegistry _registry;
  final XrayVmBridge? _xray;

  /// Handles one decoded JSON-RPC [message], returning the response object, or
  /// `null` when the message is a notification and MUST NOT be answered.
  ///
  /// A JSON-RPC notification is any request without an `id`; the spec forbids
  /// replying to it, so `notifications/initialized` and friends yield `null`
  /// rather than a bogus error. Never throws for a malformed method or tool
  /// call: those become a JSON-RPC error or an `isError` tool result. A
  /// non-object message is an invalid request.
  ///
  /// The X-Ray tools await a live VM, so the handler is asynchronous end to end
  /// — one shape for every tool rather than a sync path players could diverge
  /// from.
  Future<Map<String, Object?>?> handle(Map<String, Object?> message) async {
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
          'tools': [
            _catalogToolDescriptor(),
            _makeToolDescriptor(),
            _xrayStoreToolDescriptor(),
            _xrayIntentToolDescriptor(),
          ],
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
      default:
        return _result(id, _toolError('unknown tool "$name"'));
    }
  }

  Map<String, Object?> _callCatalog(Object? id, Object? rawArguments) {
    final ZfaCatalogInput input;
    try {
      input = _parseInput(rawArguments);
    } on Object catch (error) {
      return _result(id, _toolError('invalid arguments: $error'));
    }
    final catalog = ZfaCatalog.fromSymbols(registry: _registry, input: input);
    return _result(id, _toolJson(catalog.toJsonString()));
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
        for (final raw in _listOf(arguments['steps'])) _stepFrom(_mapOf(raw)),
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
      return _result(id, _toolError('invalid arguments: $error'));
    }
    return _result(
      id,
      _toolJson(makeOutcomeJson(outcome, check: arguments['check'] == true)),
    );
  }

  MakeStep _stepFrom(Map<String, Object?> raw) {
    final plugin = raw['plugin'];
    if (plugin is! String || plugin.isEmpty) {
      throw ArgumentError('a make step needs a "plugin" id');
    }
    final target = raw['target'];
    final spec = raw['spec'];
    return MakeStep(
      plugin: plugin,
      target: target is String && target.isNotEmpty ? target : null,
      spec: spec is Map<String, Object?>
          ? {
              for (final entry in spec.entries)
                entry.key.toString(): entry.value,
            }
          : const {},
    );
  }

  /// Answers `xray_query_store`: the live records the app's store returns.
  Future<Map<String, Object?>> _callXrayStore(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return _result(id, _xrayUnavailable('xray_query_store'));
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    try {
      final result = await bridge.queryStore(XrayStoreQuery.parse(arguments));
      return _result(id, _toolJson(jsonEncode(result.toJson())));
    } on ZfaMisuseError catch (error) {
      return _result(id, _toolError(error.toString()));
    }
  }

  /// Answers `xray_dispatch_intent`: the app's own verdict on one intent.
  Future<Map<String, Object?>> _callXrayIntent(
    Object? id,
    Object? rawArguments,
  ) async {
    final bridge = _xray;
    if (bridge == null) {
      return _result(id, _xrayUnavailable('xray_dispatch_intent'));
    }
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    final intent = arguments['intent'];
    if (intent is! String) {
      return _result(id, _toolError('"intent" must be an intent name'));
    }
    final payload = arguments['arguments'];
    try {
      final outcome = await bridge.dispatchIntent(
        intent: intent,
        arguments: payload is Map<String, Object?>
            ? payload
            : const <String, Object?>{},
      );
      return _result(id, _toolJson(jsonEncode(outcome.toJson())));
    } on ZfaMisuseError catch (error) {
      return _result(id, _toolError(error.toString()));
    }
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

  Map<String, Object?> _makeToolDescriptor() => {
    'name': 'zuraffa_make',
    'description':
        'Run one atomic, chainable make: plan every step, order by capability, '
        'and commit the whole chain in a single transaction. The same seam '
        '`zfa make` and the build.yaml builder drive. Set "check" to verify '
        'in an ephemeral sandbox without writing, or "dryRun" to plan only.',
    'inputSchema': {
      'type': 'object',
      'required': ['steps'],
      'properties': {
        'steps': {
          'type': 'array',
          'description': 'The chain: each entry is {"plugin","target","spec"}.',
          'items': {
            'type': 'object',
            'properties': {
              'plugin': {'type': 'string'},
              'target': {'type': 'string'},
              'spec': {'type': 'object'},
            },
          },
        },
        'root': {
          'type': 'string',
          'description': 'The project root the make runs against.',
        },
        'check': {'type': 'boolean'},
        'dryRun': {'type': 'boolean'},
        'withDeps': {'type': 'boolean'},
      },
    },
  };

  Map<String, Object?> _xrayStoreToolDescriptor() => {
    'name': 'xray_query_store',
    'description':
        'Query the LIVE ZfaStore records of one entity type in a running app '
        'over its Dart VM service — filtered, ordered and sliced by the typed '
        'query the app evaluates.',
    'inputSchema': {
      'type': 'object',
      'required': ['store'],
      'properties': {
        'store': {
          'type': 'string',
          'description': 'The entity type name to query, e.g. "Product".',
        },
        'where': {
          'type': 'array',
          'description':
              'Predicates every record must satisfy (logical AND), as the '
              'kernel emits them: {"field":"/price","op":"lt","value":100}.',
          'items': {'type': 'object'},
        },
        'orderBy': {
          'type': 'array',
          'description':
              'Orderings applied in sequence: '
              '{"field":"/price","descending":true}.',
          'items': {'type': 'object'},
        },
        'limit': {
          'type': 'integer',
          'description': 'The maximum number of records returned.',
        },
        'offset': {
          'type': 'integer',
          'description': 'The number of leading matches skipped.',
        },
      },
    },
  };

  Map<String, Object?> _xrayIntentToolDescriptor() => {
    'name': 'xray_dispatch_intent',
    'description':
        'Dispatch a @ZorphyIntent in a running app over its Dart VM service '
        'and report the app\'s own verdict — accepted, with the use case\'s '
        'data, or rejected with the fromWire reason.',
    'inputSchema': {
      'type': 'object',
      'required': ['intent'],
      'properties': {
        'intent': {
          'type': 'string',
          'description':
              'The intent class name the app registers, e.g. '
              '"AddToCart".',
        },
        'arguments': {
          'type': 'object',
          'description':
              'The intent payload, decoded by the intent\'s own fromWire on '
              'the app side.',
        },
      },
    },
  };

  /// A tool result carrying [text] as its one content block.
  static Map<String, Object?> _toolJson(String text) => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    'isError': false,
  };

  /// The tool error for an X-Ray call on a server with no VM bridge.
  static Map<String, Object?> _xrayUnavailable(String tool) => _toolError(
    '$tool needs a running app and this server has no Dart VM service '
    'bridge — start the server with --vm-service <the URI the app printed> '
    '(or set VM_SERVICE_URL).',
  );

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
/// parsing. [xray] is the bridge the X-Ray tools answer through, and is
/// ignored when an explicit [server] is handed in.
Future<void> serve({
  Stream<List<int>>? input,
  IOSink? output,
  ZfaMcpServer? server,
  XrayVmBridge? xray,
}) async {
  final stdinStream = input ?? stdin;
  final sink = output ?? stdout;
  final theServer = server ?? ZfaMcpServer(xray: xray);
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
    final response = await theServer.handle(decoded);
    if (response == null) continue; // a notification is never answered
    sink.writeln(jsonEncode(response));
  }
}
