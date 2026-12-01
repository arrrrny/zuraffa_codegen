/// The architecture-inspection capabilities of the v8 codegen MCP server
/// (ZCG-012, #46).
///
/// A capability is one cohesive group of MCP tools: it advertises its tool
/// descriptors and answers a `tools/call` for any of them with one JSON object.
/// [ArchCapability] is the read-only inspection group — the whole-architecture
/// plan (`zfa_make`), the default-registry build (`zfa_build`) and the skin
/// `$UiNode` vocabulary (`zfa_skin_vocabulary`) — and it declares the shared
/// [McpCapability] contract every other capability file implements.
///
/// The module is pure Dart and emits no code, so it holds no `StringBuffer`:
/// the no_string_buffer conformance gate scans all of `lib/`.
library;

import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';

/// One cohesive group of MCP tools the codegen server exposes.
///
/// [tools] is the descriptor list advertised under `tools/list`; [call] answers
/// one `tools/call` for a tool this capability owns. A capability never touches
/// the JSON-RPC envelope — the server wraps its returned object as the tool's
/// text content — so a capability is testable as a plain async function.
abstract interface class McpCapability {
  /// The tool descriptors this capability advertises.
  List<Map<String, Object?>> get tools;

  /// Answers one tool call, returning the JSON object the tool result carries.
  ///
  /// Throws a [ZfaMisuseError] (or an [ArgumentError]) for invalid arguments,
  /// which the server renders as an `isError` tool result — never a crash.
  Future<Map<String, Object?>> call(
    String name,
    Map<String, Object?> arguments,
  );
}

/// The read-only architecture-inspection tools (ZCG-012, #46).
final class ArchCapability implements McpCapability {
  /// A capability over [registry], the plugin set `zfa_build` reports.
  ArchCapability({PluginRegistry? registry})
    : _registry = registry ?? zfaDefaultRegistry();

  final PluginRegistry _registry;

  @override
  List<Map<String, Object?>> get tools => [
    _tool(
      name: 'zfa_make',
      description:
          'Plan a whole v8 architecture stack (entity + service + provider) in '
          'one call and report the planned operations.',
      properties: {
        'entity': _object('The entity to emit: {name, principalKey, fields}.'),
        'service': _object('The capability service: {capability}.'),
        'provider': _object('The driver provider: {driver, capability}.'),
      },
    ),
    _tool(
      name: 'zfa_build',
      description:
          'Report the default plugin registry build — every contractId the '
          'generator can emit, sorted.',
      properties: const {},
    ),
    _tool(
      name: 'zfa_skin_vocabulary',
      description:
          'List the registered skin UiNode vocabulary contractIds the '
          'generator can emit.',
      properties: const {},
    ),
  ];

  @override
  Future<Map<String, Object?>> call(
    String name,
    Map<String, Object?> arguments,
  ) async {
    switch (name) {
      case 'zfa_make':
        return _make(arguments);
      case 'zfa_build':
        return _build();
      case 'zfa_skin_vocabulary':
        return _skinVocabulary();
      default:
        throw ZfaMisuseError(
          'ArchCapability does not own tool "$name"',
          fixHint: 'call one of: zfa_make, zfa_build, zfa_skin_vocabulary',
        );
    }
  }

  Map<String, Object?> _make(Map<String, Object?> arguments) {
    final planned = <String>[];
    final entity = arguments['entity'];
    if (entity is Map<String, Object?>) planned.add('entity');
    final service = arguments['service'];
    if (service is Map<String, Object?>) planned.add('service');
    final provider = arguments['provider'];
    if (provider is Map<String, Object?>) planned.add('provider');
    if (planned.isEmpty) {
      throw const ZfaMisuseError(
        'zfa_make needs at least one of "entity", "service" or "provider"',
        fixHint:
            'pass {"entity":{…}} and/or {"service":{…}} and/or '
            '{"provider":{…}}',
      );
    }
    return {'capability': 'make', 'operations': planned};
  }

  Map<String, Object?> _build() {
    final catalog = ZfaCatalog.fromRegistry(_registry);
    return {
      'capability': 'build',
      'contractIds': catalog.contractIds,
      'capabilities': catalog.capabilities,
    };
  }

  Map<String, Object?> _skinVocabulary() {
    final registry = UiNodeRegistry();
    return {
      'capability': 'skin',
      'contractId': 'skin.vocabulary',
      'contractIds': registry.contractIds,
    };
  }

  static Map<String, Object?> _tool({
    required String name,
    required String description,
    required Map<String, Object?> properties,
  }) => {
    'name': name,
    'description': description,
    'inputSchema': {'type': 'object', 'properties': properties},
  };

  static Map<String, Object?> _object(String description) => {
    'type': 'object',
    'description': description,
  };
}
