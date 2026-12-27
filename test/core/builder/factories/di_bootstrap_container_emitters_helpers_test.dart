import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

/// Paired test for the container-emitter helper module extracted in #1936.
/// The helpers are private to the library, so their contracts are asserted
/// through the emitted `ZfaContainer` source they build.
void main() {
  group('DiBootstrapFactory container emitter helpers (#1936)', () {
    test(
      '_objectTypeParameter: the service registry binds T extends Object',
      () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );
        // register<T extends Object> / resolve<T extends Object> / require<T extends Object>
        expect(source, contains('register<T extends Object>'));
        expect(source, contains('resolve<T extends Object>'));
        expect(source, contains('require<T extends Object>'));
      },
    );

    test('_keyTypeParameter + _entityTypeParameter(bound:) give the sync outbox its K', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );
      // registerSyncOutbox<T extends ZorphyEntityBase<K>, K> and
      // syncOutbox<T extends ZorphyEntityBase<K>, K>.
      expect(source, contains('T extends ZorphyEntityBase<K>'));
      expect(source, contains('K'));
    });

    test(
      '_requireStoreBody: the guarded requireStore body is emitted verbatim',
      () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );
        expect(
          source,
          contains('ZfaContainer.store was resolved before bootstrap'),
        );
        expect(
          source,
          contains(
            "fixHint: 'Call ZuraffaBootstrap.run before resolving the store'",
          ),
        );
        expect(source, contains('return parent.requireStore();'));
        expect(
          source,
          contains('return _store = ZfaStore(registry: registry);'),
        );
      },
    );

    test(
      '_entityTypeParameter default bound stays strict-raw clean (#1225)',
      () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );
        expect(source, contains('T extends ZorphyEntityBase<Object?>'));
        expect(
          source,
          isNot(contains('T extends ZorphyEntityBase>')),
          reason: 'a raw bound reads as ZorphyEntityBase<dynamic> (#1225)',
        );
      },
    );
  });
}
