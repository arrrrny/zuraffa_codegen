import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/app_manifest.dart';

AppManifest _parse(Object? json) =>
    AppManifest.parse(json, source: '.zfa.json');

void main() {
  group('AppManifestParsing', () {
    test('reads tasks, reactions and their optional fields', () {
      final manifest = _parse({
        'app': {
          'name': 'demo_app',
          'persistence': 'inMemory',
          'tasks': [
            {
              'name': 'RefreshListings',
              'useCase': 'RefreshListingsUseCase',
              'importUri': 'package:demo_app/refresh.dart',
            },
          ],
          'reactions': [
            {
              'on': 'ListingChanged',
              'run': {
                'id': 'refresh',
                'intent': 'RefreshIntent',
                'arguments': {'id': 'event.id'},
              },
              'maxDepth': 3,
              'importUri': 'package:demo_app/reaction.dart',
            },
          ],
        },
      });

      expect(manifest.tasks.single.name, 'RefreshListings');
      final reaction = manifest.reactions.single;
      expect(reaction.on, 'ListingChanged');
      expect(reaction.maxDepth, 3);
    });

    test('a malformed enum names the field and the source', () {
      expect(
        () => _parse({
          'app': {'name': 'demo', 'persistence': 'not-a-backend'},
        }),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('persistence'),
          ),
        ),
      );
    });
  });

  group('rejects blank field names and argument expressions', () {
    Map<String, Object?> task(Map<String, Object?> extra) => {
      'name': 'A',
      'useCase': 'AUseCase',
      'importUri': 'package:demo/a.dart',
      ...extra,
    };

    Map<String, Object?> reaction(Map<String, Object?> extra) => {
      'on': 'A',
      'run': {'id': 'r', 'intent': 'B', ...extra},
      'importUri': 'package:demo/r.dart',
    };

    test('a blank fieldName is refused by name', () {
      expect(
        () => _parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'tasks': [
              task({'fieldName': '   '}),
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('app.tasks[0].fieldName'),
          ),
        ),
      );
    });

    test('a non-identifier fieldName is refused', () {
      expect(
        () => _parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'tasks': [
              task({'fieldName': 'not valid'}),
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('Dart identifier'),
          ),
        ),
      );
    });

    test('a blank constructorArgs expression is refused by key', () {
      expect(
        () => _parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'tasks': [
              task({
                'constructorArgs': {'repo': '   '},
              }),
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('app.tasks[0].constructorArgs.repo'),
          ),
        ),
      );
    });

    test('a blank constructorArgs key is refused', () {
      expect(
        () => _parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'tasks': [
              task({
                'constructorArgs': {'': 'repository'},
              }),
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('constructorArgs'),
          ),
        ),
      );
    });

    test('a blank run.arguments expression is refused by key', () {
      expect(
        () => _parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'reactions': [
              reaction({
                'arguments': {'k': '  '},
              }),
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('app.reactions[0].run.arguments.k'),
          ),
        ),
      );
    });

    test('a blank run.arguments key is refused', () {
      expect(
        () => _parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'reactions': [
              reaction({
                'arguments': {'': 'event.id'},
              }),
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('run.arguments'),
          ),
        ),
      );
    });
  });
}
