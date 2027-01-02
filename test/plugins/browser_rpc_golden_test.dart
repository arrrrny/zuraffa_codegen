import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the browser-rpc plugin (issue #2099).
///
/// The browser-rpc plugin emits the RPC contract/client per `BrowserRpcSpec`
/// through its real `plan` path. Two cases: a two-method spec with a mutating
/// method (happy) and a single ping method pinned to the embedded transport
/// (edge).
void main() {
  const rpcSpec = BrowserRpcSpec(
    capability: 'BrowserRpc',
    version: '1.2.0',
    methods: [
      BrowserRpcMethodSpec(
        name: 'browser_navigate',
        description: 'Navigate the active tab.',
        arguments: [BrowserRpcArgumentSpec(name: 'url', type: 'String')],
        mutability: 'mutating',
        risk: 'medium',
        requiredCapabilities: ['browser.tabs'],
        resultContract: 'NavigationResult',
      ),
      BrowserRpcMethodSpec(
        name: 'browser_snapshot',
        description: 'Read the page as text.',
      ),
    ],
  );

  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — two-method spec emits the contract and client', () async {
    await recordGoldenPlan(
      plugin: 'browser_rpc',
      caseName: 'happy',
      emit: () async =>
          (await BrowserRpcPlugin(spec: rpcSpec).plan(context())).operations,
    );
  });

  test('edge — a single ping method on the embedded transport', () async {
    await recordGoldenPlan(
      plugin: 'browser_rpc',
      caseName: 'edge',
      emit: () async => (await BrowserRpcPlugin(
        spec: const BrowserRpcSpec(
          capability: 'BrowserRpc',
          methods: [BrowserRpcMethodSpec(name: 'ping', description: 'Ping.')],
          transports: ['embedded'],
        ),
      ).plan(context())).operations,
    );
  });

  test('nullable — a nullable optional argument emits a JSON Schema type '
      'array (#2742)', () async {
    await recordGoldenPlan(
      plugin: 'browser_rpc',
      caseName: 'nullable',
      emit: () async => (await BrowserRpcPlugin(
        spec: const BrowserRpcSpec(
          capability: 'BrowserRpc',
          methods: [
            BrowserRpcMethodSpec(
              name: 'profile_list',
              description: 'List profiles.',
              arguments: [
                BrowserRpcArgumentSpec(
                  name: 'includeDisabled',
                  type: 'bool?',
                  required: false,
                ),
                BrowserRpcArgumentSpec(
                  name: 'profileId',
                  type: 'String?',
                  required: false,
                ),
              ],
              resultContract: 'ProfileList',
            ),
          ],
        ),
      ).plan(context())).operations,
    );
  });
}
