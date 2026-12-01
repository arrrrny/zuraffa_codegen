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
        ]),
      );
    });

    test('orders every plugin without a missing capability', () {
      final registry = zfaDefaultRegistry();

      expect(registry.ordered().length, registry.plugins.length);
    });

    test('provides the capabilities an agent can rely on', () {
      final registry = zfaDefaultRegistry();

      expect(
        registry.capabilities,
        containsAll(<Capability>[
          Capability.entity,
          Capability.usecase,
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
