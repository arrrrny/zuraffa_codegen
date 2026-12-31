/// Pairs with `lib/src/plugins/browser_rpc/browser_rpc_error_emitters.dart`;
/// the error taxonomy is emitted through the client library this builds.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC error emitters', () {
    test('emit the typed taxonomy with its wire dispatch', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(
        client,
        contains('abstract class BrowserRpcError implements Exception'),
      );
      expect(
        client,
        contains(
          "'unsupported_capability' =>"
          ' BrowserRpcUnsupportedCapabilityError(',
        ),
      );
      expect(
        client,
        contains(
          "'policy_denied' =>"
          ' BrowserRpcPolicyDeniedError(message, details: details),',
        ),
      );
      expect(
        client,
        contains(
          "'invalid_arguments' =>"
          ' BrowserRpcInvalidArgumentsError(',
        ),
      );
      expect(
        client,
        contains(
          "'transport' => BrowserRpcTransportError(message,"
          ' details: details),',
        ),
      );
      expect(
        client,
        contains('_ => BrowserRpcExecutionError(message, details: details),'),
      );
    });

    test('emit every subclass with its stable wire code', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      for (final code in const [
        'transport',
        'unsupported_capability',
        'invalid_arguments',
        'policy_denied',
        'execution',
      ]) {
        expect(client, contains("=> '$code';"), reason: code);
      }
    });

    test('Error.fromWire uses is checks, not unsafe as casts (#2209 group 4)', () async {
      // Regression: unchecked `as String?`/`as Map<...>?` casts threw TypeError
      // on malformed wire maps; they must degrade to defaults.
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, isNot(contains("wire['message'] as String?")));
      expect(
        client,
        isNot(contains("wire['details'] as Map<String, Object?>?")),
      );
      expect(client, contains('is String'));
    });
  });
}
