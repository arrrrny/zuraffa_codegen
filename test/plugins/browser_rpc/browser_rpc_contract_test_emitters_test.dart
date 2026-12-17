import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC contract-test emitters', () {
    test('emit the shared suite with its recording doubles', () async {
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
      expect(suite, contains('final class _LoopbackBridge'));
      expect(suite, contains('browser_navigate'));
    });
  });
}
