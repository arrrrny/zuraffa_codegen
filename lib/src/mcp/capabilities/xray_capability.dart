/// The live X-Ray capabilities of the v8 codegen MCP server (ZCG-012, #46).
///
/// [XrayCapability] exposes the four X-Ray tools over a live app's Dart VM
/// service: the store/intent pair the [XrayVmBridge] already carries
/// (`xray_query_store`, `xray_dispatch_intent`) and the structural tree pair
/// the [XrayBridgeHandlers] adds (`xray_tree`, `xray_diff`).
///
/// Without a bridge — a generator-only server with no app to ask — every tool
/// answers an `isError` result naming the missing `--vm-service` instead of
/// pretending the app is empty. The module is pure Dart and emits no code, so
/// it holds no `StringBuffer`: the no_string_buffer conformance gate scans all
/// of `lib/`.
library;

import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_bridge_handlers.dart';
import 'package:zuraffa_codegen/src/mcp/xray_bridge/xray_diff.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

/// The live-app X-Ray tools (ZCG-012, #46).
final class XrayCapability implements McpCapability {
  /// A capability over [bridge]; without one every tool answers unavailable.
  XrayCapability({XrayVmBridge? bridge})
    : _bridge = bridge,
      _handlers = bridge == null ? null : XrayBridgeHandlers(bridge: bridge);

  final XrayVmBridge? _bridge;
  final XrayBridgeHandlers? _handlers;

  @override
  List<Map<String, Object?>> get tools => [
    _tool(
      name: 'xray_query_store',
      description:
          'Query the LIVE ZfaStore records of one entity type in a running '
          'app over its Dart VM service.',
      properties: {
        'store': _string('The entity type name, e.g. "Product".'),
        'where': _array('Predicates every record must satisfy (AND).'),
        'orderBy': _array('Orderings applied in sequence.'),
        'limit': _integer('The maximum number of records returned.'),
        'offset': _integer('The number of leading matches skipped.'),
      },
      required: ['store'],
    ),
    _tool(
      name: 'xray_dispatch_intent',
      description:
          'Dispatch a @ZorphyIntent in a running app and report the app\'s own '
          'verdict — accepted with data, or rejected with the fromWire reason.',
      properties: {
        'intent': _string('The intent class name, e.g. "AddToCart".'),
        'arguments': _object('The intent payload.'),
      },
      required: ['intent'],
    ),
    _tool(
      name: 'xray_tree',
      description:
          'Read the live UiNode/widget tree a running app renders over its '
          'Dart VM service.',
      properties: const {},
    ),
    _tool(
      name: 'xray_diff',
      description:
          'Compute the structural diff between the before/after widget trees '
          'a running app reports.',
      properties: const {},
    ),
  ];

  @override
  Future<Map<String, Object?>> call(
    String name,
    Map<String, Object?> arguments,
  ) async {
    final bridge = _bridge;
    if (bridge == null) {
      return _unavailable(name);
    }
    try {
      switch (name) {
        case 'xray_query_store':
          final result = await bridge.queryStore(
            XrayStoreQuery.parse(arguments),
          );
          return result.toJson();
        case 'xray_dispatch_intent':
          final intent = arguments['intent'];
          if (intent is! String) {
            throw const ZfaMisuseError(
              '"intent" must be an intent name',
              fixHint: 'pass the @ZorphyIntent class name, e.g. "AddToCart"',
            );
          }
          final payload = arguments['arguments'];
          final outcome = await bridge.dispatchIntent(
            intent: intent,
            arguments: payload is Map<String, Object?>
                ? payload
                : const <String, Object?>{},
          );
          return outcome.toToolJson();
        case 'xray_tree':
          final node = await _handlers!.tree();
          return {'capability': 'xray-tree', 'root': node.toToolJson()};
        case 'xray_diff':
          final diff = await _handlers!.diff();
          return {'capability': 'xray-diff', ...diff.toToolJson()};
        default:
          throw ZfaMisuseError(
            'XrayCapability does not own tool "$name"',
            fixHint:
                'call one of: xray_query_store, xray_dispatch_intent, '
                'xray_tree, xray_diff',
          );
      }
    } on ZfaMisuseError catch (error) {
      return _error(error.toString());
    } on FormatException catch (error) {
      return _error('invalid arguments: ${error.message}');
    }
  }

  Map<String, Object?> _unavailable(String tool) => _error(
    '$tool needs a running app and this server has no Dart VM service '
    'bridge — start the server with --vm-service <the URI the app printed> '
    '(or set VM_SERVICE_URL).',
  );

  static Map<String, Object?> _error(String message) => {
    'error': message,
    'isError': true,
  };

  static Map<String, Object?> _tool({
    required String name,
    required String description,
    required Map<String, Object?> properties,
    List<String> required = const [],
  }) => {
    'name': name,
    'description': description,
    'inputSchema': {
      'type': 'object',
      'properties': properties,
      if (required.isNotEmpty) 'required': required,
    },
  };

  static Map<String, Object?> _string(String description) => {
    'type': 'string',
    'description': description,
  };

  static Map<String, Object?> _integer(String description) => {
    'type': 'integer',
    'description': description,
  };

  static Map<String, Object?> _array(String description) => {
    'type': 'array',
    'description': description,
  };

  static Map<String, Object?> _object(String description) => {
    'type': 'object',
    'description': description,
  };
}
