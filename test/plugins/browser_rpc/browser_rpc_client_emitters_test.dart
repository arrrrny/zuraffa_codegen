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
  });
}
