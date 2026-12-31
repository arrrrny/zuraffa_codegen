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

    test('reads a declared reaction, defaulting its output to "on"', () {
      final manifest = parse({
        'app': {
          'name': 'demo',
          'persistence': 'sqlite',
          'reactions': [
            {
              'on': 'ScrapeRunCompleted',
              'run': {
                'id': 'ScheduleNextRefresh',
                'intent': 'RefreshListingsIntent',
                'arguments': {
                  'sellerId': 'event.sellerId',
                  'attempt': 'outcome.attempt',
                },
              },
              'maxDepth': 3,
              'retryKey': ['outcome.attempt'],
              'importUri': 'package:demo/src/reactions.dart',
            },
          ],
        },
      });

      final reaction = manifest.reactions.single;
      expect(reaction.on, 'ScrapeRunCompleted');
      expect(reaction.output, 'ScrapeRunCompleted');
      expect(reaction.reactionId, 'ScheduleNextRefresh');
      expect(reaction.intent, 'RefreshListingsIntent');
      expect(reaction.arguments, {
        'sellerId': 'event.sellerId',
        'attempt': 'outcome.attempt',
      });
      expect(reaction.maxDepth, 3);
      expect(reaction.retryKey, ['outcome.attempt']);
      expect(reaction.importUri, 'package:demo/src/reactions.dart');
    });

    test('an explicit reaction output wins over "on"', () {
      final manifest = parse({
        'app': {
          'name': 'demo',
          'persistence': 'sqlite',
          'reactions': [
            {
              'on': 'RunCompleted',
              'output': 'RunOutcome',
              'run': {'id': 'next', 'intent': 'NextIntent'},
              'importUri': 'package:demo/src/reactions.dart',
            },
          ],
        },
      });

      expect(manifest.reactions.single.output, 'RunOutcome');
      expect(manifest.reactions.single.maxDepth, isNull);
      expect(manifest.reactions.single.retryKey, isEmpty);
    });

    test('an unknown app key is a typed error naming the key', () {
      expect(
        () => parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'reaction': <Object?>[],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('unknown "app" key "reaction"'),
              contains('reactions'),
            ),
          ),
        ),
      );
    });

    test('duplicate reaction ids are refused', () {
      Map<String, Object?> reaction(String id) => {
        'on': 'A',
        'run': {'id': id, 'intent': 'B'},
        'importUri': 'package:demo/src/reactions.dart',
      };
      expect(
        () => parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'reactions': [reaction('same'), reaction('same')],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('duplicate reaction id "same"'),
          ),
        ),
      );
    });

    test('an empty retry-key expression is refused', () {
      expect(
        () => parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'reactions': [
              {
                'on': 'A',
                'run': {'id': 'r', 'intent': 'B'},
                'retryKey': ['  '],
                'importUri': 'package:demo/src/reactions.dart',
              },
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('app.reactions[0].retryKey[0]'),
          ),
        ),
      );
    });

    test('renders the intent and retry-key expressions', () {
      const reaction = AppReactionSpec(
        on: 'ScrapeRunCompleted',
        output: 'ScrapeRunOutcome',
        reactionId: 'ScheduleNextRefresh',
        intent: 'RefreshListingsIntent',
        importUri: 'package:demo/src/reactions.dart',
        arguments: {'sellerId': 'event.sellerId', 'attempt': 'outcome.attempt'},
        retryKey: ['outcome.attempt', 'outcome.version'],
      );

      expect(
        reaction.intentExpression,
        'RefreshListingsIntent(sellerId: event.sellerId, '
        'attempt: outcome.attempt)',
      );
      // The raw expression, before the emitter's formatter normalizes it.
      expect(reaction.retryKeyExpression, '(outcome.attempt, outcome.version)');
    });

    test('a single retry key is the expression itself, none renders null', () {
      const one = AppReactionSpec(
        on: 'A',
        output: 'B',
        reactionId: 'r',
        intent: 'NextIntent',
        importUri: 'package:demo/r.dart',
        retryKey: ['outcome.attempt'],
      );
      const none = AppReactionSpec(
        on: 'A',
        output: 'B',
        reactionId: 'r',
        intent: 'NextIntent',
        importUri: 'package:demo/r.dart',
      );

      expect(one.retryKeyExpression, 'outcome.attempt');
      expect(none.retryKeyExpression, isNull);
      expect(none.intentExpression, 'NextIntent()');
    });

    test('reaction errors name the exact field', () {
      Map<String, Object?> document(Map<String, Object?> reaction) => {
        'app': {
          'name': 'demo',
          'persistence': 'sqlite',
          'reactions': [reaction],
        },
      };

      void expectMessage(Map<String, Object?> reaction, String message) {
        expect(
          () => parse(document(reaction)),
          throwsA(
            isA<FormatException>().having((e) => e.message, 'message', message),
          ),
        );
      }

      expectMessage({
        'run': {'id': 'r', 'intent': 'B'},
        'importUri': 'package:demo/r.dart',
      }, '.zfa.json: "app.reactions[0].on" must be a non-empty string');
      expectMessage({
        'on': 'A',
        'run': {'intent': 'B'},
        'importUri': 'package:demo/r.dart',
      }, '.zfa.json: "app.reactions[0].run.id" must be a non-empty string');
      expectMessage({
        'on': 'A',
        'run': {'id': 'r'},
        'importUri': 'package:demo/r.dart',
      }, '.zfa.json: "app.reactions[0].run.intent" must be a non-empty string');
      expectMessage({
        'on': 'A',
        'output': '',
        'run': {'id': 'r', 'intent': 'B'},
        'importUri': 'package:demo/r.dart',
      }, '.zfa.json: "app.reactions[0].output" must be a non-empty string');
    });

    test('a reaction maxDepth must be positive', () {
      expect(
        () => parse({
          'app': {
            'name': 'demo',
            'persistence': 'sqlite',
            'reactions': [
              {
                'on': 'A',
                'run': {'id': 'r', 'intent': 'B'},
                'maxDepth': 0,
                'importUri': 'package:demo/src/reactions.dart',
              },
            ],
          },
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('maxDepth'),
          ),
        ),
      );
    });

    group('rejects derived field name defects', () {
      Map<String, Object?> task(
        String name,
        String useCase, {
        String? fieldName,
      }) {
        final spec = <String, Object?>{
          'name': name,
          'useCase': useCase,
          'importUri': 'package:demo/$name.dart',
        };
        if (fieldName != null) spec['fieldName'] = fieldName;
        return spec;
      }

      test('a useCase that strips to an empty stem is refused', () {
        expect(
          () => parse({
            'app': {
              'name': 'demo',
              'persistence': 'sqlite',
              'tasks': [task('A', 'UseCase')],
            },
          }),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains('derives an empty or invalid field name'),
            ),
          ),
        );
      });

      test('two tasks deriving the same field name are refused', () {
        expect(
          () => parse({
            'app': {
              'name': 'demo',
              'persistence': 'sqlite',
              'tasks': [
                task('First', 'AlphaUseCase'),
                task('Second', 'AlphaUseCase'),
              ],
            },
          }),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains('duplicate derived field name "alpha"'),
            ),
          ),
        );
      });

      test('two tasks sharing an explicit field name are refused', () {
        expect(
          () => parse({
            'app': {
              'name': 'demo',
              'persistence': 'sqlite',
              'tasks': [
                task('First', 'AlphaUseCase', fieldName: 'shared'),
                task('Second', 'BetaUseCase', fieldName: 'shared'),
              ],
            },
          }),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains('duplicate derived field name "shared"'),
            ),
          ),
        );
      });

      test(
        'a valid manifest with explicit, derived and argument fields parses',
        () {
          final manifest = parse({
            'app': {
              'name': 'demo',
              'persistence': 'sqlite',
              'tasks': [
                task('First', 'AlphaUseCase', fieldName: 'custom'),
                task('Second', 'BetaUseCase'),
              ],
              'reactions': [
                {
                  'on': 'A',
                  'run': {
                    'id': 'r',
                    'intent': 'B',
                    'arguments': {'k': 'event.k', 'n': 'outcome.x'},
                  },
                  'importUri': 'package:demo/r.dart',
                },
              ],
            },
          });

          expect(manifest.tasks.map((t) => t.resolvedFieldName).toList(), [
            'custom',
            'beta',
          ]);
          expect(manifest.reactions.single.arguments, {
            'k': 'event.k',
            'n': 'outcome.x',
          });
        },
      );
    });
  });
}
