/// Parsers from a tool call's JSON arguments to the generator's spec types.
///
/// Split out of `zfa_mcp_server.dart` (module-size ceiling): these read wire
/// maps into `UseCaseEmissionSpec`, `ZfaCatalogInput` and `MakeStep`, which is
/// argument plumbing, not server state.
library;

import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_tool_support.dart';

/// Wire-to-spec parsers shared by the MCP tool handlers.
abstract final class McpSpecParsers {
  static UseCaseEmissionSpec useCaseSpec(Map<String, Object?> args) {
    final name = McpToolArguments.requiredString(args, 'name');
    final inputType = McpToolArguments.requiredString(args, 'inputType');
    final outputType = McpToolArguments.requiredString(args, 'outputType');
    final isDurable = McpToolArguments.optionalBool(args, 'isDurable');
    final rawTaskVersion = args['taskVersion'];
    if (rawTaskVersion != null && rawTaskVersion is! int) {
      throw ArgumentError.value(
        rawTaskVersion,
        'taskVersion',
        '"taskVersion" must be an integer',
      );
    }
    final rawPhases = args['phases'];
    if (rawPhases != null && rawPhases is! List) {
      throw ArgumentError.value(
        rawPhases,
        'phases',
        '"phases" must be an array of phase objects',
      );
    }
    final rawDependencies = args['dependencies'];
    if (rawDependencies != null && rawDependencies is! List) {
      throw ArgumentError.value(
        rawDependencies,
        'dependencies',
        '"dependencies" must be an array of dependency objects',
      );
    }
    final dependencies = <UseCaseDependencySpec>[
      for (final entry in McpToolArguments.listOf(rawDependencies))
        UseCaseDependencySpec(
          type: McpToolArguments.requiredString(
            McpToolArguments.mapOf(entry),
            'type',
          ),
          name: McpToolArguments.requiredString(
            McpToolArguments.mapOf(entry),
            'name',
          ),
        ),
    ];
    final phases = <DurablePhaseSpec>[
      for (final entry in McpToolArguments.listOf(rawPhases))
        DurablePhaseSpec(
          name: McpToolArguments.requiredString(
            McpToolArguments.mapOf(entry),
            'name',
          ),
          inputType: McpToolArguments.requiredString(
            McpToolArguments.mapOf(entry),
            'inputType',
          ),
          outputType: McpToolArguments.requiredString(
            McpToolArguments.mapOf(entry),
            'outputType',
          ),
          executeExpression: McpToolArguments.requiredString(
            McpToolArguments.mapOf(entry),
            'executeExpression',
          ),
          decodeInputExpression: McpToolArguments.optionalString(
            McpToolArguments.mapOf(entry),
            'decodeInputExpression',
          ),
          encodeInputExpression: McpToolArguments.optionalString(
            McpToolArguments.mapOf(entry),
            'encodeInputExpression',
          ),
          decodeOutputExpression: McpToolArguments.optionalString(
            McpToolArguments.mapOf(entry),
            'decodeOutputExpression',
          ),
          encodeOutputExpression: McpToolArguments.optionalString(
            McpToolArguments.mapOf(entry),
            'encodeOutputExpression',
          ),
        ),
    ];
    return UseCaseEmissionSpec(
      name: name,
      inputType: inputType,
      outputType: outputType,
      isDurable: isDurable,
      taskVersion: rawTaskVersion as int? ?? 1,
      imports: McpToolArguments.stringList(args, 'imports'),
      dependencies: dependencies,
      executeExpression: McpToolArguments.optionalString(
        args,
        'executeExpression',
      ),
      identityFields: McpToolArguments.stringList(args, 'identityFields'),
      identityExpression: McpToolArguments.optionalString(
        args,
        'identityExpression',
      ),
      phases: phases,
      registryHelperName: McpToolArguments.optionalString(
        args,
        'registryHelperName',
      ),
      decodeInitialInputExpression: McpToolArguments.optionalString(
        args,
        'decodeInitialInputExpression',
      ),
      encodeInitialInputExpression: McpToolArguments.optionalString(
        args,
        'encodeInitialInputExpression',
      ),
      decodeFinalOutputExpression: McpToolArguments.optionalString(
        args,
        'decodeFinalOutputExpression',
      ),
    );
  }

  static ZfaCatalogInput catalogInput(Object? rawArguments) {
    final arguments = rawArguments is Map<String, Object?>
        ? rawArguments
        : const <String, Object?>{};
    final rawInput = arguments['input'];
    final input = rawInput is Map<String, Object?>
        ? rawInput
        : const <String, Object?>{};

    final entities = <ZfaEntitySymbol>[
      for (final entry in McpToolArguments.listOf(input['entities']))
        ZfaEntitySymbol.fromTrusted(
          name: McpToolArguments.string(McpToolArguments.mapOf(entry), 'name'),
          principalKey: McpToolArguments.string(
            McpToolArguments.mapOf(entry),
            'principalKey',
          ),
          fields: [
            for (final field in McpToolArguments.listOf(
              McpToolArguments.mapOf(entry)['fields'],
            ))
              ZfaFieldSymbol.fromTrusted(
                name: McpToolArguments.string(
                  McpToolArguments.mapOf(field),
                  'name',
                ),
                valueType: McpToolArguments.string(
                  McpToolArguments.mapOf(field),
                  'valueType',
                ),
              ),
          ],
        ),
    ];

    final services = <ZfaServiceSymbol>[
      for (final entry in McpToolArguments.listOf(input['services']))
        ZfaServiceSymbol.fromTrusted(
          capability: McpToolArguments.string(
            McpToolArguments.mapOf(entry),
            'capability',
          ),
        ),
    ];

    final providers = <ZfaProviderSymbol>[
      for (final entry in McpToolArguments.listOf(input['providers']))
        ZfaProviderSymbol.fromTrusted(
          driver: McpToolArguments.string(
            McpToolArguments.mapOf(entry),
            'driver',
          ),
          capability: McpToolArguments.string(
            McpToolArguments.mapOf(entry),
            'capability',
          ),
        ),
    ];

    final routes = <ZfaRouteSymbol>[
      for (final entry in McpToolArguments.listOf(input['routes']))
        ZfaRouteSymbol.fromTrusted(
          className: McpToolArguments.string(
            McpToolArguments.mapOf(entry),
            'className',
          ),
          path: McpToolArguments.string(McpToolArguments.mapOf(entry), 'path'),
        ),
    ];

    return ZfaCatalogInput(
      entities: entities,
      services: services,
      providers: providers,
      routes: routes,
    );
  }

  static MakeStep makeStep(Map<String, Object?> raw) {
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
}
