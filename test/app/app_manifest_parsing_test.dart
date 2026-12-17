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
}
