/// The code-emission capabilities of the v8 codegen MCP server (ZCG-012, #46).
///
/// [CodeCapability] turns a JSON argument object into the v8 plugin specs the
/// generator already ships (`EntityPlugin`, `ServicePlugin`, `ProviderPlugin`),
/// runs their pure `plan()` and reports the file operations each would write —
/// the same code_builder emission the CLI produces, never a second emitter and
/// never a `StringBuffer`.
///
/// The capability plans; it never writes to disk (the plugin contract forbids a
/// plugin writing, and `plan()` is pure), so a `zfa_*_create` call is a safe
/// dry inspection an agent can run before a real build.
library;

import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';

/// The single-artifact code-emission tools (ZCG-012, #46).
final class CodeCapability implements McpCapability {
  /// A capability that plans against the current working directory.
  CodeCapability();

  @override
  List<Map<String, Object?>> get tools => [
    _tool(
      name: 'zfa_entity_create',
      description:
          'Plan the @ZorphyEntity contract and @ZorphyIntent commands for one '
          'entity and report the files it would write.',
      properties: {
        'name': _stringProp('The entity class name, e.g. "Product".'),
        'principalKey': _stringProp('The principal-key field name, e.g. "id".'),
        'fields': _array('The entity fields: [{name, valueType}].'),
      },
      required: ['name', 'principalKey'],
    ),
    _tool(
      name: 'zfa_service_create',
      description:
          'Plan the <Capability>Service contract for one capability and report '
          'the file it would write.',
      properties: {
        'capability': _stringProp(
          'The capability name, e.g. "ProductService".',
        ),
      },
      required: ['capability'],
    ),
    _tool(
      name: 'zfa_provider_create',
      description:
          'Plan the <Driver><Capability>Provider for one driver/capability '
          'pair and report the file it would write.',
      properties: {
        'driver': _stringProp('The driver name, e.g. "rest".'),
        'capability': _stringProp('The capability the driver implements.'),
      },
      required: ['driver', 'capability'],
    ),
  ];

  @override
  Future<Map<String, Object?>> call(
    String name,
    Map<String, Object?> arguments,
  ) async {
    switch (name) {
      case 'zfa_entity_create':
        return _plan('entity', _entityPlugin(arguments));
      case 'zfa_service_create':
        return _plan('service', _servicePlugin(arguments));
      case 'zfa_provider_create':
        return _plan('provider', _providerPlugin(arguments));
      default:
        throw ZfaMisuseError(
          'CodeCapability does not own tool "$name"',
          fixHint:
              'call one of: zfa_entity_create, zfa_service_create, '
              'zfa_provider_create',
        );
    }
  }

  EntityPlugin _entityPlugin(Map<String, Object?> arguments) {
    final name = _required(arguments, 'name');
    final principalKey = _required(arguments, 'principalKey');
    final fields = <PatternField>[
      for (final entry in _list(arguments['fields']))
        PatternField(
          name: _string(_map(entry), 'name'),
          type: _string(_map(entry), 'valueType'),
        ),
    ];
    return EntityPlugin(
      entities: [
        EntitySpec(name: name, principalKey: [principalKey], fields: fields),
      ],
    );
  }

  ServicePlugin _servicePlugin(Map<String, Object?> arguments) {
    final capability = _required(arguments, 'capability');
    return ServicePlugin(
      services: [ServiceSpec(capability: capability, methods: const [])],
    );
  }

  ProviderPlugin _providerPlugin(Map<String, Object?> arguments) {
    final driver = _required(arguments, 'driver');
    final capability = _required(arguments, 'capability');
    return ProviderPlugin(
      providers: [
        ProviderSpec(driver: driver, capability: capability, methods: const []),
      ],
    );
  }

  Future<Map<String, Object?>> _plan(
    String capability,
    ZuraffaCodegenPlugin plugin,
  ) async {
    final context = GenerationContext.create();
    final plan = await plugin.plan(context);
    final operations = plan.operations.map((op) => op.path).toList();
    return {
      'capability': capability,
      'contractId': capability,
      'operations': operations,
    };
  }

  EntityPlugin entityPluginForProof(Map<String, Object?> arguments) =>
      _entityPlugin(arguments);

  ServicePlugin servicePluginForProof(Map<String, Object?> arguments) =>
      _servicePlugin(arguments);

  ProviderPlugin providerPluginForProof(Map<String, Object?> arguments) =>
      _providerPlugin(arguments);

  static String _required(Map<String, Object?> arguments, String key) {
    final value = arguments[key];
    if (value is! String || value.trim().isEmpty) {
      throw ZfaMisuseError(
        '"$key" is required and must be a non-empty string',
        fixHint: 'pass "$key" as a non-empty string, e.g. "$key": "Product"',
      );
    }
    return value.trim();
  }

  static List<Object?> _list(Object? value) =>
      value is List ? value.cast<Object?>() : const [];

  static Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static String _string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw ZfaMisuseError(
        '"$key" must be a string',
        fixHint: 'pass "$key" as a string',
      );
    }
    return value;
  }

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

  static Map<String, Object?> _stringProp(String description) => {
    'type': 'string',
    'description': description,
  };

  static Map<String, Object?> _array(String description) => {
    'type': 'array',
    'description': description,
  };
}
