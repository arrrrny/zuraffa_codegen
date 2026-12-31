import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import 'browser_rpc_fixture.dart';

void main() {
  group('browser RPC contract emitters', () {
    test('emit the request and response values', () async {
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, contains('final class BrowserRpcRequest {'));
      expect(client, contains('final class BrowserRpcResponse {'));
    });

    test('the typed invocation calls the client invoke member (#2209 group 3b)', () async {
      // Regression: the emitted typed body called the bare free invoke(), which
      // an argument named invoke shadowed; it must qualify this.invoke.
      final plan = await BrowserRpcPlugin(spec: demoSpec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, contains('this.invoke('));
    });

    test('optional dynamic/Null arguments are not emitted as dynamic? (#2209 '
        'group 3c)', () async {
      // Regression: _nullableType appended '?' to dynamic/Null/void, emitting
      // invalid `dynamic?`/`Null?` optional parameters.
      const spec = BrowserRpcSpec(
        capability: 'BrowserRpc',
        methods: [
          BrowserRpcMethodSpec(
            name: 'browser_probe',
            description: 'Probe.',
            arguments: [
              BrowserRpcArgumentSpec(
                name: 'opts',
                type: 'dynamic',
                required: false,
              ),
              BrowserRpcArgumentSpec(
                name: 'maybe',
                type: 'Null',
                required: false,
              ),
            ],
          ),
        ],
      );
      final plan = await BrowserRpcPlugin(spec: spec).plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      expect(client, isNot(contains('dynamic?')));
      expect(client, isNot(contains('Null?')));
    });

    test(
      'Request.fromWire uses is checks, not unsafe as casts (#2209 group 4)',
      () async {
        final plan = await BrowserRpcPlugin(spec: demoSpec)
            .plan(browserRpcContext());
        final client = plan.operations
            .singleWhere(
              (operation) =>
                  operation.path ==
                  'lib/src/domain/browser_rpc/browser_rpc_client.dart',
            )
            .content!;

        expect(client, isNot(contains("wire['capability'] as String?")));
        expect(
          client,
          isNot(contains("wire['arguments'] as Map<String, Object?>?")),
        );
        expect(client, contains('is String'));
      },
    );
  });
}
