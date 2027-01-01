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

    test('both emitted clients lead invoke with the ctx.abortFailure guard '
        '(#2609 gap 2)', () async {
      // Regression: the emitted invoke had no cancellation guard, so a
      // cancelled context reached bridge.send / the dispatcher. Each client
      // must fail fast with a transport error before any send or dispatch.
      final plan = await BrowserRpcPlugin(spec: post141Spec)
          .plan(browserRpcContext());
      String contentAt(String path) => plan.operations
          .singleWhere((operation) => operation.path == path)
          .content!;

      final bridge = contentAt(
        'lib/src/domain/browser_rpc/bridge_browser_rpc_client.dart',
      );
      final embedded = contentAt(
        'lib/src/domain/browser_rpc/embedded_browser_rpc_client.dart',
      );
      for (final content in [bridge, embedded]) {
        expect(content, contains('final abort = ctx.abortFailure;'));
        expect(
          content,
          contains('BrowserRpcTransportError(abort.message, cause: abort)'),
        );
      }
      // The bridge guard precedes bridge.send; the embedded guard precedes
      // dispatcher.dispatch.
      expect(
        bridge.indexOf('final abort = ctx.abortFailure;'),
        lessThan(bridge.indexOf('bridge.send')),
      );
      expect(
        embedded.indexOf('final abort = ctx.abortFailure;'),
        lessThan(embedded.indexOf('dispatcher.dispatch')),
      );
    });
  });
}
