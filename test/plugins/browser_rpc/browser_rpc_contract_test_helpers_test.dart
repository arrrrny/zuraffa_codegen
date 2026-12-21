import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC contract test helpers', () {
    test('emit the recording policy and the loopback bridge', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final suite = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'test/domain/browser_rpc/browser_rpc_contract_test.dart',
          )
          .content!;

      expect(suite, contains('final class _RecordingPolicy'));
      expect(suite, contains('bool denyNext = false;'));
      expect(suite, contains('Future<BrowserRpcPolicyDecision> evaluate('));
      expect(suite, contains('final class _LoopbackBridge'));
    });
  });
}
