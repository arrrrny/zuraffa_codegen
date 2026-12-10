import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_composition_factory.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

AppManifest _manifest() => AppManifest(
  name: 'demo_app',
  persistence: StorePersistence.sqlite,
  capabilities: const ['session'],
  syncTransport: 'http',
  cachePolicy: 'lru',
  tasks: const [
    AppTaskSpec(
      name: 'RefreshListings',
      useCase: 'RefreshListingsUseCase',
      importUri: 'package:demo_app/src/domain/usecases/refresh.dart',
    ),
  ],
  routes: const [AppRouteSpec(name: 'Home', path: '/')],
  plugins: const ['sync'],
);

Map<String, String> _files(AppManifest manifest) => {
  for (final operation
      in const AppCompositionFactory().emit(manifest).operations)
    operation.path: operation.content!,
};

void main() {
  group('AppCompositionFactory', () {
    test('plans the bootstrap, barrel, pubspec and smoke test', () {
      final files = _files(_manifest());

      expect(
        files.keys,
        containsAll(<String>[
          'lib/src/app/demo_app_bootstrap.dart',
          'lib/src/app/demo_app.dart',
          'lib/src/app/jsonl_durable_storage.dart',
          'lib/src/app/sqlite_durable_storage.dart',
          'pubspec.yaml',
          'test/app_smoke_test.dart',
        ]),
      );
    });

    test('the bootstrap composes ZuraffaBootstrap and registers the task', () {
      final bootstrap = _files(
        _manifest(),
      )['lib/src/app/demo_app_bootstrap.dart']!;

      expect(bootstrap, startsWith(AppCompositionFactory.generatedHeader));
      expect(bootstrap, contains('class ZuraffaBootstrap'));
      expect(bootstrap, contains('class ZfaContainer'));
      expect(bootstrap, contains('RefreshListingsUseCase'));
      expect(
        bootstrap,
        contains('package:demo_app/src/domain/usecases/refresh.dart'),
      );
      // The exhaustive persistence switch names both durable backends, so
      // both storage libraries are emitted beside it.
      expect(bootstrap, contains('jsonl_durable_storage.dart'));
      expect(bootstrap, contains('sqlite_durable_storage.dart'));
    });

    test('the barrel carries every manifest fact as a const', () {
      final barrel = _files(_manifest())['lib/src/app/demo_app.dart']!;

      expect(barrel, startsWith(AppCompositionFactory.generatedHeader));
      expect(barrel, contains("export 'demo_app_bootstrap.dart';"));
      expect(barrel, contains("const String appName = 'demo_app';"));
      expect(
        barrel,
        contains("const List<String> appCapabilities = ['session'];"),
      );
      expect(
        barrel,
        contains(
          'const List<({String name, String path})> appRoutes = '
          "<({String name, String path})>[(name: 'Home', path: '/')];",
        ),
      );
      expect(barrel, contains("const List<String> appPlugins = ['sync'];"));
    });

    test('the pubspec is the hosted v8 set, never 7.x', () {
      final pubspec = _files(_manifest())['pubspec.yaml']!;

      expect(pubspec, contains('name: demo_app'));
      expect(pubspec, contains('zuraffa: ^8.'));
      expect(pubspec, contains('zuraffa_core: ^8.'));
      expect(pubspec, contains('zorphy_annotation:'));
      expect(pubspec, isNot(contains('^7.')));
      expect(pubspec, isNot(contains('zuraffa: ^7')));
    });

    test('the smoke test boots with a virtual clock and runs one task', () {
      final smoke = _files(_manifest())['test/app_smoke_test.dart']!;

      expect(smoke, startsWith(AppCompositionFactory.generatedHeader));
      expect(smoke, contains('ZfaVirtualClock(0)'));
      expect(smoke, contains('ZfaPersistenceDescriptor.inMemory()'));
      expect(
        smoke,
        contains('package:demo_app/src/app/demo_app_bootstrap.dart'),
      );
      expect(smoke, contains('ZfaTask<int, int>'));
      expect(smoke, contains('runOrResume'));
      expect(smoke, contains('expect(outcome.valueOrNull, 42);'));
    });

    test('a route path with a dollar sign is escaped in the literal', () {
      final barrel = _files(
        AppManifest(
          name: 'demo_app',
          persistence: StorePersistence.inMemory,
          capabilities: const [],
          syncTransport: 'none',
          cachePolicy: 'none',
          tasks: const [],
          routes: const [AppRouteSpec(name: 'Item', path: r'/items/$id')],
          plugins: const [],
        ),
      )['lib/src/app/demo_app.dart']!;

      expect(barrel, contains(r"path: '/items/\$id'"));
    });

    test('a second emission is byte-identical', () {
      final first = _files(_manifest());
      final second = _files(_manifest());

      expect(first, second);
    });

    test('every operation is a create with content', () {
      final operations = const AppCompositionFactory()
          .emit(_manifest())
          .operations;

      for (final FileOperation operation in operations) {
        expect(operation.type, FileOperationType.create);
        expect(operation.content, isNotNull);
        expect(operation.content, isNotEmpty);
      }
    });
  });
}
