import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC client emitters', () {
    test('emit the enums, the capability set and the error taxonomy', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, contains('enum BrowserRpcRisk { low, medium, high }'));
      expect(client, contains('final class CapabilitySet {'));
      expect(
        client,
        contains(
          'final class BrowserRpcTransportError extends BrowserRpcError {',
        ),
      );
    });

    test('emit the capability availability API', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, contains('enum BrowserRpcCapabilityAvailability {'));
      expect(client, contains('supported,'));
      expect(client, contains('unsupportedOnPlatform,'));
      expect(client, contains('notOnThisTransport,'));
      expect(client, contains('final BrowserRpcTransport? transport;'));
      expect(client, contains('final String platform;'));
      expect(
        client,
        contains(
          'final Map<String, BrowserRpcCapabilityAvailability> availability;',
        ),
      );
      expect(
        client,
        contains(
          'BrowserRpcCapabilityAvailability? availabilityOf(String capability)',
        ),
      );
      expect(client, contains("'transport': transport!.name"));
      expect(client, contains("'availability': {"));
    });

    test('CapabilitySet.fromWire uses is checks, not unsafe as casts (#2209 '
        'group 4)', () async {
      // Regression: unchecked `as String?`/`as List` casts threw TypeError on
      // malformed wire maps; they must degrade to defaults/drops.
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, isNot(contains("wire['version'] as String?")));
      expect(client, isNot(contains("wire['platform'] as String?")));
      expect(client, isNot(contains("wire['capabilities'] as List")));
      expect(client, contains('is String'));
    });
  });
}
