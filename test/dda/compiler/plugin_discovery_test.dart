import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/dda/compiler/plugin_discovery.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';

void main() {
  group('PluginDiscovery', () {
    const discovery = PluginDiscovery();

    test('discovers the five DDA plugins', () {
      final plugins = discovery.discover();

      expect(
        plugins.map((p) => p.id),
        containsAll(<String>[
          'dda.di',
          'dda.route',
          'dda.cache',
          'dda.middleware',
          'dda.durable',
        ]),
      );
      expect(plugins, hasLength(5));
    });

    test('every discovered plugin is a DdaPlugin', () {
      for (final plugin in discovery.discover()) {
        expect(plugin, isA<DdaPlugin>());
      }
    });

    test('discovery is deterministic in order', () {
      final first = discovery.discover().map((p) => p.id).toList();
      final second = discovery.discover().map((p) => p.id).toList();

      expect(first, second);
    });

    test('only keeps the named plugin, for a single-emitter make step', () {
      final plugins = const PluginDiscovery(only: <String>{'dda.durable'})
          .discover();

      expect(plugins.map((p) => p.id), <String>['dda.durable']);
    });

    test('the discovered set covers every default DDA annotation', () {
      final handled = <String>{
        for (final plugin in discovery.discover())
          for (final annotation in plugin.annotations) annotation,
      };

      expect(
        handled,
        containsAll(<String>[
          'Repository',
          'Datasource',
          'Service',
          'Provider',
          'ZfaRoute',
          'Cacheable',
          'CacheInvalidate',
          'Auth',
          'Retry',
          'TrackEvent',
        ]),
      );
    });
  });
}
