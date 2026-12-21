/// Pairs with
/// `lib/src/plugins/browser_rpc/browser_rpc_contract_test_suite_emitters.dart`;
/// the emitted suite is the contract test this plan operation writes.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC contract-test suite emitters', () {
    test('emit the transport-grouped contract suite', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final suite = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'test/domain/browser_rpc/browser_rpc_contract_test.dart',
          )
          .content!;

      expect(suite, contains('void runContractSuite('));
      expect(suite, contains("group('\$name transport contract', () {"));
      expect(suite, contains('EmbeddedBrowserRpcClient('));
      expect(suite, contains('_dispatcher.dispatch('));
      expect(suite, contains('_policy.denyNext = false;'));
    });

    test('emit the reduced-provided and override guards', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final suite = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'test/domain/browser_rpc/browser_rpc_contract_test.dart',
          )
          .content!;

      expect(
        suite,
        contains('derives availability from the provided requirement tokens'),
      );
      expect(
        suite,
        contains('a supported override never resurrects an unavailable'),
      );
    });
  });
}
