import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/store_binding_factory.dart';

AppManifest parse(Object? json) => AppManifest.parse(json, source: '.zfa.json');

void main() {
  group('AppManifest', () {
    test('reads every declared field', () {
      final manifest = parse({
        'app': {
          'name': 'demo_app',
          'persistence': 'sqlite',
          'capabilities': ['session', 'i18n'],
          'syncTransport': 'http',
          'cachePolicy': 'lru',
          'tasks': [
            {
              'name': 'RefreshListings',
              'useCase': 'RefreshListingsUseCase',
              'importUri':
                  'package:demo_app/src/domain/usecases/'
                  'refresh_listings_use_case.dart',
              'constructorArgs': {'repo': 'repository'},
            },
          ],
          'routes': [
            {'name': 'Home', 'path': '/'},
          ],
          'plugins': ['sync', 'cache'],
        },
      });

      expect(manifest.name, 'demo_app');
      expect(manifest.persistence, StorePersistence.sqlite);
      expect(manifest.capabilities, ['session', 'i18n']);
      expect(manifest.syncTransport, 'http');
      expect(manifest.cachePolicy, 'lru');
      expect(manifest.tasks.single.name, 'RefreshListings');
      expect(manifest.tasks.single.resolvedFieldName, 'refreshListings');
      expect(manifest.tasks.single.constructorArgs, {'repo': 'repository'});
      expect(manifest.routes.single.path, '/');
      expect(manifest.plugins, ['sync', 'cache']);
    });

    test('defaults the optional kinds and lists', () {
      final manifest = parse({
        'app': {'name': 'demo', 'persistence': 'inMemory'},
      });

      expect(manifest.syncTransport, 'none');
      expect(manifest.cachePolicy, 'none');
      expect(manifest.capabilities, isEmpty);
      expect(manifest.tasks, isEmpty);
      expect(manifest.routes, isEmpty);
      expect(manifest.plugins, isEmpty);
    });

    test('a declared fieldName wins over the derived one', () {
      final manifest = parse({
        'app': {
          'name': 'demo',
          'persistence': 'fileWal',
          'tasks': [
            {
              'name': 'T',
              'useCase': 'RefreshListingsUseCase',
              'importUri': 'package:demo/t.dart',
              'fieldName': 'refresh',
            },
          ],
        },
      });

      expect(manifest.tasks.single.resolvedFieldName, 'refresh');
    });

    test('a document without an app object is refused', () {
      expect(
        () => parse({'other': true}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('missing the "app" object'),
          ),
        ),
      );
    });

    test('an invalid package name is refused', () {
      expect(
        () => parse({
          'app': {'name': 'Demo-App', 'persistence': 'sqlite'},
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('"app.name" must be a lowercase Dart package name'),
          ),
        ),
      );
    });

    test('an unknown persistence is refused with the accepted set', () {
      expect(
        () => parse({
          'app': {'name': 'demo', 'persistence': 'hive'},
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('unknown persistence "hive"'),
          ),
        ),
      );
    });

    test('an unknown sync transport or cache policy is refused', () {
      for (final entry in [
        {'syncTransport': 'carrier-pigeon'},
        {'cachePolicy': 'forever'},
      ]) {
        expect(
          () => parse({
            'app': {'name': 'demo', 'persistence': 'sqlite', ...entry},
          }),
          throwsA(isA<FormatException>()),
          reason: '$entry',
        );
      }
    });

    test('duplicate task names are refused', () {
      Map<String, Object?> task(String name) => {
        'name': name,
        'useCase': '${name}UseCase',
        'importUri': 'package:demo/$name.dart',
      };
      expect(
        () => parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'tasks': [task('A'), task('A')],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('duplicate task name "A"'),
          ),
        ),
      );
    });

    test('a task missing its importUri is refused by index', () {
      expect(
        () => parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'tasks': [
              {'name': 'A', 'useCase': 'AUseCase'},
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('app.tasks[0].importUri'),
          ),
        ),
      );
    });

    test('a route path must start with a slash', () {
      expect(
        () => parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'routes': [
              {'name': 'Home', 'path': 'home'},
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('must start with "/"'),
          ),
        ),
      );
    });

    test('an entry is a JSON document, not a string', () {
      expect(
        () => parse(jsonDecode('"not an object"')),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
