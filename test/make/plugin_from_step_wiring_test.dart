import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';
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
  // Issue #2203: `pluginFromStep` wires `dda.durable` -> `DdaMakePlugin(
  // DurableDdaPlugin())` but `zfaDefaultRegistry()` omitted it, hiding the
  // step from `zfa catalog --json` / the catalog MCP and giving it the
  // runner's fallback rank. Pin 1:1 parity: every id wired in `pluginFromStep`
  // is registered, and every registered id is wired (allowlisting deliberate
  // exceptions only).
  //
  // `wiredPluginIds` mirrors the `switch (step.plugin)` in
  // `plugin_from_step_wiring.dart`; adding a case without registering it here
  // fails test 1, and adding a registry entry without a case fails test 2.
  const wiredPluginIds = <String>[
    'entity',
    'repository',
    'usecase',
    'agent_tools',
    'browser_rpc',
    'state',
    'di',
    'package',
    'module',
    'platform',
    'datasource',
    'service',
    'provider',
    'mock',
    'cache',
    'sync',
    'sqlite',
    'strategy',
    'skeleton',
    'i18n',
    'route',
    'controller',
    'presenter',
    'view',
    'dynamic_ui',
    'test',
    'form',
    'skin',
    'theme',
    'tui',
    'dda.durable',
  ];

  /// Registered-but-not-wired ids that are deliberate exceptions (none today).
  const registeredNotWiredAllowlist = <String>[];

  group('pluginFromStep / zfaDefaultRegistry parity (issue #2203)', () {
    test('every plugin wired in pluginFromStep is registered', () {
      final registered = zfaDefaultRegistry().plugins.map((p) => p.id).toSet();
      final missing = wiredPluginIds
          .where((id) => !registered.contains(id))
          .toList();
      expect(
        missing,
        isEmpty,
        reason:
            'wired in pluginFromStep but not registered in '
            'zfaDefaultRegistry: $missing',
      );
    });

    test('every registered plugin is wired in pluginFromStep', () {
      final wired = wiredPluginIds.toSet();
      final unwired = zfaDefaultRegistry().plugins
          .map((p) => p.id)
          .where(
            (id) =>
                !wired.contains(id) &&
                !registeredNotWiredAllowlist.contains(id),
          )
          .toList();
      expect(
        unwired,
        isEmpty,
        reason:
            'registered in zfaDefaultRegistry but not wired in '
            'pluginFromStep (allowlist deliberate exceptions): $unwired',
      );
    });

    test('the dda.durable step resolves to the registered plugin', () {
      // Real boundary: an untargeted dda step (a DDA step scans the whole
      // tree and refuses a target/spec) resolves to a plugin the registry
      // actually carries, so `zfa make dda.durable` is both wired and catalogued.
      final resolved = pluginFromStep(MakeStep(plugin: 'dda.durable'));
      expect(resolved.id, 'dda.durable');
      expect(zfaDefaultRegistry().getById('dda.durable'), isNotNull);
    });
  });
}
