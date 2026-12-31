import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/browser_rpc/browser_rpc_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/form/form_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/theme/theme_plugin.dart';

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

  // --- issue #2172: _browserRpcSpec merges defaultSpecFor, so a bare step is
  // not empty; and rejects non-List methods/arguments instead of defaulting.
  test('a bare browser_rpc step gets the default capability method', () {
    final plugin = pluginFromStep(
      MakeStep(plugin: 'browser_rpc', target: 'MyBrowser'),
    ) as BrowserRpcPlugin;
    expect(plugin.spec.capability, 'MyBrowser');
    expect(plugin.spec.methods.map((method) => method.name), [
      'ping',
    ], reason: 'defaultSpecFor browser_rpc must supply the default method');
    expect(plugin.spec.methods.single.resultContract, 'Object?');
  });

  test('a browser_rpc step with a non-list methods spec is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'browser_rpc',
          target: 'MyBrowser',
          spec: const {'methods': 'not-a-list'},
        ),
      ),
      throwsA(isA<CliUsageException>()),
    );
  });

  test(
    'a browser_rpc method with a non-list arguments spec is a usage error',
    () {
      expect(
        () => pluginFromStep(
          MakeStep(
            plugin: 'browser_rpc',
            target: 'MyBrowser',
            spec: const {
              'methods': [
                {'name': 'ping', 'arguments': 'not-a-list'},
              ],
            },
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    },
  );

  // --- issue #2172: theme/form specs are forwarded, not dropped.
  test('a theme step forwards its tokens into the ThemeSpec', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'theme',
        spec: const {
          'tokens': [
            {'name': 'primary', 'type': 'int'},
            {'name': 'gap', 'type': 'double'},
          ],
        },
      ),
    ) as ThemePlugin;
    expect(plugin.spec.tokens.map((token) => [token.name, token.type]), [
      ['primary', 'int'],
      ['gap', 'double'],
    ]);
  });

  test('a theme step without tokens keeps the empty default', () {
    final plugin = pluginFromStep(MakeStep(plugin: 'theme')) as ThemePlugin;
    expect(plugin.spec.tokens, isEmpty);
  });

  test('a form step forwards debounceMs into the FormSpec debounce', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'form',
        target: 'LoginForm',
        spec: const {'debounceMs': 500},
      ),
    ) as FormPlugin;
    expect(plugin.spec.entity, 'LoginForm');
    expect(plugin.spec.debounce, const Duration(milliseconds: 500));
  });

  test('a form step without debounceMs keeps the 300ms default', () {
    final plugin = pluginFromStep(
      MakeStep(plugin: 'form', target: 'LoginForm'),
    ) as FormPlugin;
    expect(plugin.spec.debounce, const Duration(milliseconds: 300));
  });
}
