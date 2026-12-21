import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC client error emitters', () {
    test('emit the error base and every typed subclass', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, contains('abstract class BrowserRpcError'));
      expect(client, contains('implements Exception'));
      expect(client, contains('final String message;'));
      expect(client, contains('final Object? cause;'));
      for (final subclass in [
        'BrowserRpcTransportError',
        'BrowserRpcUnsupportedCapabilityError',
        'BrowserRpcInvalidArgumentsError',
        'BrowserRpcPolicyDeniedError',
        'BrowserRpcExecutionError',
      ]) {
        expect(
          client,
          contains('class $subclass extends BrowserRpcError'),
          reason: subclass,
        );
      }
    });
  });
}
