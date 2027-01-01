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

    test('optional arguments are omitted from the wire map when not supplied '
        '(#2609 gap 1)', () async {
      // Regression: _typedInvocation emitted every argument unconditionally,
      // so an optional not supplied went on the wire as null. The emitted
      // entry must be the null-aware map entry, which omits the key.
      const spec = BrowserRpcSpec(
        capability: 'BrowserRpc',
        methods: [
          BrowserRpcMethodSpec(
            name: 'browser_probe',
            description: 'Probe.',
            arguments: [
              BrowserRpcArgumentSpec(name: 'req', type: 'String'),
              BrowserRpcArgumentSpec(name: 'opt', type: 'int', required: false),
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

      expect(client, contains("'opt': ?opt"));
      expect(client, contains("'req': req"));
    });

    test('the post-#141 14-method spec emits every helper with null-aware '
        'optional args (#2609 gaps 1 and 3)', () async {
      final plan = await BrowserRpcPlugin(spec: post141Spec)
          .plan(browserRpcContext());
      final client = plan.operations
          .singleWhere(
            (operation) =>
                operation.path ==
                'lib/src/domain/browser_rpc/browser_rpc_client.dart',
          )
          .content!;

      for (final invoke in [
        'profileActivate',
        'profileCreate',
        'profileDelete',
        'profileList',
        'profileUpdate',
        'recipeDelete',
        'recipeList',
        'recipeReplay',
        'recipeSave',
        'sessionDelete',
        'sessionHarvest',
        'sessionList',
        'sessionRestore',
        'markdownConvert',
      ]) {
        expect(client, contains(invoke), reason: 'missing helper $invoke');
      }
      for (final capability in [
        'profile_activate',
        'profile_create',
        'profile_delete',
        'profile_list',
        'profile_update',
        'recipe_delete',
        'recipe_list',
        'recipe_replay',
        'recipe_save',
        'session_delete',
        'session_harvest',
        'session_list',
        'session_restore',
        'markdown_convert',
      ]) {
        expect(
          client,
          contains("capability: '$capability'"),
          reason: 'missing wire capability $capability',
        );
      }
      // The four optional arguments must be null-aware, not passed as null.
      expect(client, contains('?includeDisabled'));
      expect(client, contains('?profileId'));
      expect(client, contains('?maxInputBytes'));
      // Required arguments stay plain.
      expect(client, contains("'name': name"));
      expect(client, contains("'profileId': profileId"));
      expect(client, contains("'html': html"));
    });
  });
}
