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
  });
}
