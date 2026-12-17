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
  });
}
