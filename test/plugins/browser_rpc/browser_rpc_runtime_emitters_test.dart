import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';
import '../../support/untyped_catch.dart';

void main() {
  group('browser RPC runtime emitters', () {
    test('emit the dispatcher and both transport clients', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      String contentAt(String path) => plan.operations
          .singleWhere((operation) => operation.path == path)
          .content!;

      expect(
        contentAt('lib/src/domain/browser_rpc/browser_rpc_capability.dart'),
        contains('final class BrowserRpcDispatcher {'),
      );
      expect(
        contentAt(
          'lib/src/domain/browser_rpc/embedded_browser_rpc_client.dart',
        ),
        contains(
          'final class EmbeddedBrowserRpcClient '
          'implements BrowserRpcClient {',
        ),
      );
      expect(
        contentAt('lib/src/domain/browser_rpc/bridge_browser_rpc_client.dart'),
        contains(
          'final class BridgeBrowserRpcClient implements BrowserRpcClient {',
        ),
      );

      for (final operation in plan.operations) {
        final content = operation.content;
        if (content != null) {
          expectNoUntypedCatch(content, subject: operation.path);
        }
      }
    });
  });
}
