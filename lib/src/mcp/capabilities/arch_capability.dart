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

import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';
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

  Future<Map<String, Object?>> _make(Map<String, Object?> arguments) async {
    final planned = <String>[];
    final entity = arguments['entity'];
    if (entity != null) {
      final plugin = _entityPlugin(
        _objectPayload(
          entity,
          'entity',
          '{"name": "Product", "principalKey": "id", '
              '"fields": [{"name": "id", "valueType": "String"}]}',
        ),
      );
      final plan = await plugin.plan(GenerationContext.create());
      planned.addAll(_paths(plan));
    }
    final service = arguments['service'];
    if (service != null) {
      final plugin = _servicePlugin(
        _objectPayload(service, 'service', '{"capability": "Product"}'),
      );
      final plan = await plugin.plan(GenerationContext.create());
      planned.addAll(_paths(plan));
    }
    final provider = arguments['provider'];
    if (provider != null) {
      final plugin = _providerPlugin(
        _objectPayload(
          provider,
          'provider',
          '{"driver": "rest", "capability": "Product"}',
        ),
      );
      final plan = await plugin.plan(GenerationContext.create());
      planned.addAll(_paths(plan));
    }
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

  List<String> _paths(GenerationPlan plan) =>
      plan.operations.map((operation) => operation.path).toList();

  Map<String, Object?> _objectPayload(
    Object? value,
    String key,
    String example,
  ) {
    if (value is! Map<String, Object?>) {
      throw ZfaMisuseError(
        '"$key" must be an object',
        fixHint: 'pass "$key" as an object, e.g. "$key": $example',
      );
    }
    return value;
  }

  EntityPlugin _entityPlugin(Map<String, Object?> entity) {
    final name = _requiredString(entity, 'name');
    final principalKey = _requiredString(entity, 'principalKey');
    final fields = <PatternField>[
      for (final entry in _fields(entity['fields']))
        PatternField(
          name: _requiredString(_map(entry), 'name'),
          type: _requiredString(_map(entry), 'valueType'),
        ),
    ];
    return EntityPlugin(
      entities: [
        EntitySpec(name: name, principalKey: [principalKey], fields: fields),
      ],
    );
  }

  ServicePlugin _servicePlugin(Map<String, Object?> service) {
    final capability = _requiredString(service, 'capability');
    return ServicePlugin(
      services: [ServiceSpec(capability: capability, methods: const [])],
    );
  }

  ProviderPlugin _providerPlugin(Map<String, Object?> provider) {
    final driver = _requiredString(provider, 'driver');
    final capability = _requiredString(provider, 'capability');
    return ProviderPlugin(
      providers: [
        ProviderSpec(driver: driver, capability: capability, methods: const []),
      ],
    );
  }

  String _requiredString(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String || value.trim().isEmpty) {
      throw ZfaMisuseError(
        '"$key" is required and must be a non-empty string',
        fixHint:
            'pass "$key" as a non-empty string, '
            'e.g. "$key": "${_exampleValue(key)}"',
      );
    }
    return value.trim();
  }

  String _exampleValue(String key) => switch (key) {
    'name' => 'Product',
    'principalKey' => 'id',
    'valueType' => 'String',
    'capability' => 'ProductService',
    'driver' => 'rest',
    _ => 'value',
  };

  List<Object?> _fields(Object? value) {
    if (value is! List) {
      throw ZfaMisuseError(
        '"fields" must be a list',
        fixHint:
            'pass "fields" as a list of {name, valueType} objects, '
            'e.g. "fields": [{"name": "id", "valueType": "String"}]',
      );
    }
    return value.cast<Object?>();
  }

  Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};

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
