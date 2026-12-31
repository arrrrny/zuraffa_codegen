import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC catalog emitters', () {
    test('emit the descriptor, catalog and policy decision', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final capability = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_capability.dart',
          )
          .content!;

      expect(
        capability,
        contains('final class BrowserRpcCapabilityDescriptor {'),
      );
      expect(capability, contains('final class BrowserRpcCatalog {'));
      expect(capability, contains('final class BrowserRpcPolicyDecision {'));
    });

    test('emit the capability-aware capability set', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final capability = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_capability.dart',
          )
          .content!;

      expect(capability, contains('CapabilitySet capabilitySet({'));
      expect(capability, contains('required BrowserRpcTransport transport'));
      expect(capability, contains('Set<String> provided'));
      expect(
        capability,
        contains('Map<String, BrowserRpcCapabilityAvailability> availability'),
      );
      expect(
        capability,
        contains('BrowserRpcCapabilityAvailability.unsupportedOnPlatform'),
      );
      expect(capability, contains('availability: resolved'));
    });

    test(r'escapes $ in schema/description strings (#2209 group 1)', () async {
      // Regression: code_builder's literalString leaves '$' raw, so a schema
      // key/value like $ref/$schema interpolated into generated code and broke
      // it. SpecLibrary.dartStringLiteral escapes '$' (and '\') before quoting.
      const spec = BrowserRpcSpec(
        capability: 'BrowserRpc',
        methods: [
          BrowserRpcMethodSpec(
            name: 'browser_probe',
            description: r'Uses $schema and $ref directives.',
            inputSchema: {
              'type': 'object',
              'properties': {
                r'$ref': {'type': 'string'},
              },
            },
          ),
        ],
      );
      final plan = await BrowserRpcPlugin(spec: spec).plan(browserRpcContext());
      // Scan every emitted artifact: the descriptor's description/inputSchema
      // may live in any operation, so the escape must hold wherever it lands.
      final emitted = [
        for (final operation in plan.operations)
          if (operation.content case final String content) content,
      ].join();

      expect(emitted, contains(r'\$schema'));
      expect(emitted, contains(r'\$ref'));
    });

    test(r'escapes $ref/$schema map KEYS in the catalog (#2209 group 1 key)', () async {
      // Regression: _literalJson's Map branch passed entry.key raw, so a schema
      // key like $ref emitted as '$ref' — a Dart interpolation of `ref` — and
      // the generated catalog did not compile (Undefined name 'ref'). The
      // description carries no '$' here so the escaped KEY is the only source
      // of \$ref: the old code emits the key raw and fails this assertion.
      const spec = BrowserRpcSpec(
        capability: 'BrowserRpc',
        methods: [
          BrowserRpcMethodSpec(
            name: 'browser_probe',
            description: 'plain description without interpolation',
            inputSchema: {
              'type': 'object',
              'properties': {
                r'$ref': {'type': 'string'},
                r'$schema': {'type': 'string'},
              },
            },
          ),
        ],
      );
      final plan = await BrowserRpcPlugin(spec: spec).plan(browserRpcContext());
      final emitted = [
        for (final operation in plan.operations)
          if (operation.content case final String content) content,
      ].join();

      expect(emitted, contains(r'\$ref'));
      expect(emitted, contains(r'\$schema'));
    });
  });
}
