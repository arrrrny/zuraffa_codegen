/// Pairs with `lib/src/mcp/mcp_tool_descriptors.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/mcp_tool_descriptors.dart';

void main() {
  final descriptors = <String, Map<String, Object?>>{
    'zuraffa_catalog': McpToolDescriptors.catalog(),
    'zuraffa_make': McpToolDescriptors.make(),
    'xray_query_store': McpToolDescriptors.xrayStore(),
    'xray_dispatch_intent': McpToolDescriptors.xrayIntent(),
    'zfa_generate_usecase': McpToolDescriptors.generateUseCase(),
    'zfa_generate_bootstrap': McpToolDescriptors.generateBootstrap(),
    'zfa_proof_check': McpToolDescriptors.proofCheck(),
  };

  group('McpToolDescriptors', () {
    test('every descriptor names the tool it describes', () {
      for (final entry in descriptors.entries) {
        expect(entry.value['name'], entry.key);
      }
    });

    test('every descriptor carries a description and an object schema', () {
      for (final descriptor in descriptors.values) {
        expect(descriptor['description'], isA<String>());
        expect((descriptor['description'] as String).trim(), isNotEmpty);
        final schema = descriptor['inputSchema'] as Map<String, Object?>;
        expect(schema['type'], 'object');
      }
    });

    test('every required property is declared in the schema', () {
      for (final entry in descriptors.entries) {
        final schema = entry.value['inputSchema'] as Map<String, Object?>;
        final required = schema['required'];
        if (required == null) continue;
        final properties = schema['properties'] as Map<String, Object?>;
        for (final name in required as List) {
          expect(
            properties,
            contains(name),
            reason: '${entry.key} requires an undeclared "$name"',
          );
        }
      }
    });

    test('the durable tools declare their required arguments', () {
      Map<String, Object?> schema(String name) =>
          descriptors[name]!['inputSchema'] as Map<String, Object?>;
      expect(schema('zfa_generate_usecase')['required'], [
        'name',
        'inputType',
        'outputType',
      ]);
      expect(schema('xray_query_store')['required'], ['store']);
      expect(schema('xray_dispatch_intent')['required'], ['intent']);
    });

    test('zfa_generate_usecase declares the expression fields it parses', () {
      Map<String, Object?> schema(String name) =>
          descriptors[name]!['inputSchema'] as Map<String, Object?>;
      final properties =
          schema('zfa_generate_usecase')['properties'] as Map<String, Object?>;
      Map<String, Object?>? declared(String name) =>
          properties[name] as Map<String, Object?>?;
      for (final name in [
        'registryHelperName',
        'decodeInitialInputExpression',
        'encodeInitialInputExpression',
        'decodeFinalOutputExpression',
      ]) {
        expect(
          declared(name)?['type'],
          'string',
          reason: 'zfa_generate_usecase must declare "$name"',
        );
      }
      final phasesSpec = properties['phases']! as Map<String, Object?>;
      final phases =
          (phasesSpec['items']! as Map<String, Object?>)['properties']
              as Map<String, Object?>;
      Map<String, Object?>? phaseDeclared(String name) =>
          phases[name] as Map<String, Object?>?;
      for (final name in [
        'decodeInputExpression',
        'encodeInputExpression',
        'decodeOutputExpression',
        'encodeOutputExpression',
      ]) {
        expect(
          phaseDeclared(name)?['type'],
          'string',
          reason: 'the phase schema must declare "$name"',
        );
      }
    });
  });
}
