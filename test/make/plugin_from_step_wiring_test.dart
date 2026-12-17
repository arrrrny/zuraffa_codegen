import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';

/// Pairing test for the plugin wiring (AGENTS.md rule 11): a step resolves to
/// its plugin, and an unwired plugin fails loudly.
void main() {
  test('a plugin step resolves to its plugin', () {
    expect(
      pluginFromStep(MakeStep(plugin: 'entity', target: 'Product')).id,
      'entity',
    );
    expect(
      pluginFromStep(MakeStep(plugin: 'repository', target: 'Product')).id,
      'repository',
    );
  });

  test('a browser-rpc declaration step builds its spec', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'browser_rpc',
        target: 'BrowserRpc',
        spec: const {
          'version': '1.2.0',
          'methods': [
            {
              'name': 'browser_navigate',
              'description': 'Navigate the active tab.',
              'arguments': [
                {'name': 'url', 'type': 'String'},
              ],
              'mutability': 'mutating',
              'risk': 'medium',
              'requiredCapabilities': ['browser.tabs'],
              'resultContract': 'NavigationResult',
            },
          ],
        },
      ),
    ) as BrowserRpcPlugin;
    expect(plugin.spec.capability, 'BrowserRpc');
    expect(plugin.spec.version, '1.2.0');
    expect(plugin.spec.methods.single.name, 'browser_navigate');
    expect(plugin.spec.methods.single.mutability, 'mutating');
    expect(plugin.spec.methods.single.requiredCapabilities, ['browser.tabs']);
  });

  test('an explicit empty transports list is not read as both', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'browser_rpc',
        target: 'BrowserRpc',
        spec: const {
          'transports': <String>[],
          'methods': [
            {'name': 'ping', 'description': 'Ping.'},
          ],
        },
      ),
    ) as BrowserRpcPlugin;
    expect(plugin.spec.transports, isEmpty);
    expect(
      plugin.spec.problems,
      contains(contains('no transport is selected')),
    );
  });

  test('an unknown plugin fails loudly', () {
    expect(
      () => pluginFromStep(MakeStep(plugin: 'not_a_plugin')),
      throwsA(isA<CliUsageException>()),
    );
  });
}
