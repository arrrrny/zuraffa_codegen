import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';

AppManifest _manifest() => AppManifest(
  name: 'demo_app',
  persistence: StorePersistence.inMemory,
  capabilities: const ['session'],
  syncTransport: 'none',
  cachePolicy: 'none',
  tasks: const [
    AppTaskSpec(
      name: 'RefreshListings',
      useCase: 'RefreshListingsUseCase',
      importUri: 'package:demo_app/src/domain/usecases/refresh.dart',
    ),
  ],
  routes: const [AppRouteSpec(name: 'Home', path: '/')],
  plugins: const [],
);

void main() {
  group('AppCompositionSmokeTest', () {
    test('the smoke test boots with a virtual clock and runs one task', () {
      final smoke = const AppCompositionFactory()
          .emit(_manifest())
          .operations
          .singleWhere(
            (operation) => operation.path == 'test/app_smoke_test.dart',
          )
          .content!;

      expect(smoke, startsWith(AppCompositionFactory.generatedHeader));
      expect(smoke, contains('ZfaVirtualClock(0)'));
      expect(smoke, contains('ZfaTask<int, int>'));
      expect(smoke, contains('runOrResume'));
      expect(smoke, contains("expect(routeAt('/')?.name, 'Home');"));
    });

    test('the clock import follows the kernel surface', () {
      const cases = <String, bool>{
        '8.0.0-dev.33': false,
        '8.0.0-dev.34': true,
        '8.0.0-dev.52': true,
        '8.0.0-dev.53': false,
      };
      for (final entry in cases.entries) {
        final smoke = const AppCompositionFactory()
            .emit(_manifest(), coreVersion: entry.key)
            .operations
            .singleWhere(
              (operation) => operation.path == 'test/app_smoke_test.dart',
            )
            .content!;
        expect(
          smoke.contains("import 'package:zuraffa_core/testing.dart';"),
          entry.value,
          reason: entry.key,
        );
        expect(
          smoke.contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
          isTrue,
          reason: entry.key,
        );
      }
    });
  });
}
