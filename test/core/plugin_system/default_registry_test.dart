import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/default_registry.dart';

void main() {
  group('zfaDefaultRegistry', () {
    test('registers every built-in emitter with empty inputs', () {
      final registry = zfaDefaultRegistry();

      expect(
        registry.plugins.map((p) => p.id),
        containsAll(<String>[
          'entity',
          'usecase',
          'agent_tools',
          'browser_rpc',
          'repository',
          'datasource',
          'service',
          'provider',
          'route',
          'state',
          'view',
          'controller',
          'presenter',
          'di',
          'mock',
          'cache',
          'sync',
          'sqlite',
          'strategy',
          'i18n',
          'dynamic_ui',
          'test',
          'form',
          'skin',
          'theme',
          'tui',
          'dda.durable',
        ]),
      );
    });

    test('registers the dda.durable emitter wired by `make` (issue #2203)', () {
      final registry = zfaDefaultRegistry();
      final plugin = registry.getById('dda.durable');
      expect(
        plugin,
        isNotNull,
        reason:
            'dda.durable is wired in pluginFromStep but omitted from '
            'zfaDefaultRegistry, hiding it from the catalog and the runner',
      );
      expect(plugin!.id, 'dda.durable');
      // It provides and depends on no capabilities, so registering it never
      // shadows an exclusive capability and never blocks the catalog.
      expect(plugin.provides, isEmpty);
    });

    test('registers several providers of the shared ui capability', () {
      final registry = zfaDefaultRegistry();
      final uiProviders = [
        for (final plugin in registry.plugins)
          if (plugin.provides.contains(Capability.ui)) plugin.id,
      ];

      // ControllerPlugin and TuiPlugin both emit UI; the registry allows a
      // shared capability to have more than one provider.
      expect(uiProviders, containsAll(<String>['controller', 'tui']));
    });

    test('orders every plugin without a missing capability', () {
      final registry = zfaDefaultRegistry();

      expect(registry.ordered().length, registry.plugins.length);
    });

    test('pins the emitted order of the full default registry', () {
      // The id tie-break (secondarySort) makes this order ours, not the sort
      // package's DFS discovery order. A change here is golden-affecting.
      const expected = [
        'agent_tools',
        'browser_rpc',
        'dda.durable',
        'dynamic_ui',
        'entity',
        'cache',
        'di',
        'form',
        'i18n',
        'mock',
        'module',
        'package',
        'platform',
        'provider',
        'repository',
        'datasource',
        'service',
        'skeleton',
        'skin',
        'sqlite',
        'strategy',
        'sync',
        'test',
        'theme',
        'tui',
        'usecase',
        'state',
        'controller',
        'presenter',
        'route',
        'view',
      ];

      final first = zfaDefaultRegistry().ordered().map((p) => p.id).toList();
      final second = zfaDefaultRegistry().ordered().map((p) => p.id).toList();
      expect(first, expected);
      // Byte-identical across two fresh runs.
      expect(second, first);
    });

    test('provides the capabilities an agent can rely on', () {
      final registry = zfaDefaultRegistry();

      expect(
        registry.capabilities,
        containsAll(<Capability>[
          Capability.entity,
          Capability.usecase,
          Capability.agentTools,
          Capability.repository,
          Capability.di,
          Capability.state,
          Capability.ui,
          Capability.route,
          Capability.i18n,
        ]),
      );
    });
  });
}
