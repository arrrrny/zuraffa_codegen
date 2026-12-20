import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/zfa_json.dart';

void main() {
  group('PackageManifest', () {
    PackageManifest parse(Object? json) =>
        packageManifestFromJson(json, source: '.zfa.json');

    test('reads every declared field', () {
      final manifest = parse({
        'package': {
          'name': 'ledger',
          'mode': 'zfa.package_mode',
          'plugins': ['di', 'mock'],
        },
      });

      expect(manifest.name, 'ledger');
      expect(manifest.mode, 'zfa.package_mode');
      expect(manifest.plugins, ['di', 'mock']);
    });

    test('defaults the mode and the plugin list', () {
      final manifest = parse({
        'package': {'name': 'ledger'},
      });

      expect(manifest.mode, 'zfa.package_mode');
      expect(manifest.plugins, isEmpty);
    });

    test('rejects a missing package object', () {
      expect(
        () => parse({'app': <String, Object?>{}}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('missing the "package" object'),
          ),
        ),
      );
    });

    test('rejects a non-object root and a non-object package', () {
      expect(() => parse(const []), throwsA(isA<FormatException>()));
      expect(
        () => parse({'package': 'ledger'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects an unknown package key', () {
      expect(
        () => parse({
          'package': {'name': 'ledger', 'modee': 'x'},
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('unknown "package" key "modee"'),
          ),
        ),
      );
    });

    test('rejects an invalid package name', () {
      for (final name in ['Ledger', '1ledger', '', 'led ger', 'class']) {
        expect(
          () => parse({
            'package': {'name': name},
          }),
          throwsA(isA<FormatException>()),
          reason: name,
        );
      }
    });

    test('rejects an empty mode and malformed plugin entries', () {
      expect(
        () => parse({
          'package': {'name': 'ledger', 'mode': ' '},
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => parse({
          'package': {'name': 'ledger', 'plugins': 'di'},
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => parse({
          'package': {
            'name': 'ledger',
            'plugins': ['di', ''],
          },
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => parse({
          'package': {
            'name': 'ledger',
            'plugins': ['di', '   '],
          },
        }),
        throwsA(isA<FormatException>()),
        reason: 'a whitespace-only plugin id is empty after trimming',
      );
    });

    test('trims the mode and every plugin id', () {
      final manifest = parse({
        'package': {
          'name': 'ledger',
          'mode': ' zfa.package_mode ',
          'plugins': [' di ', ' mock '],
        },
      });

      expect(manifest.mode, 'zfa.package_mode');
      expect(manifest.plugins, ['di', 'mock']);
    });

    test('the unknown-key message names the whole expected key set', () {
      expect(
        () => parse({
          'package': {'name': 'ledger', 'modee': 'x'},
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('(expected one of name|mode|plugins)'),
          ),
        ),
      );
    });
  });

  group('ZfaJsonMigration', () {
    test('recognizes the v8 shapes', () {
      expect(ZfaJsonMigration.isV8({'app': {}}), isTrue);
      expect(ZfaJsonMigration.isV8({'package': {}}), isTrue);
      expect(ZfaJsonMigration.isV8({'plugins': {}}), isFalse);
    });

    test('reads enabled plugins from defaults minus disabled', () {
      expect(
        ZfaJsonMigration.enabledPlugins({
          'plugins': {
            'defaults': {'di': true, 'mock': false, 'cache': true},
            'disabled': ['cache'],
          },
        }),
        ['di'],
      );
    });

    test('ignores non-boolean entries and a malformed plugin section', () {
      expect(
        ZfaJsonMigration.enabledPlugins({
          'name': 'x',
          'plugins': {
            'defaults': {'di': 'yes'},
            'disabled': 'cache',
          },
        }),
        isEmpty,
      );
      expect(ZfaJsonMigration.enabledPlugins({'plugins': 'nope'}), isEmpty);
    });

    test('migrates a v7 document into the v8 app shape', () {
      final migrated = ZfaJsonMigration(name: 'demo_app').migrate({
        'plugins': {
          'defaults': {'sqlite': true, 'cache': true, 'di': true},
        },
      });

      final app = migrated['app']! as Map<String, Object?>;
      expect(app['name'], 'demo_app');
      expect(app['persistence'], 'sqlite');
      expect(app['cachePolicy'], 'lru');
      expect(app['syncTransport'], 'none');
      expect(app['capabilities'], isEmpty);
      expect(app['plugins'], ['cache', 'di', 'sqlite']);
      expect(app['routes'], isEmpty);
      expect(app['tasks'], isEmpty);
    });

    test('defaults persistence and cache when the plugins are off', () {
      final app =
          (ZfaJsonMigration(name: 'demo').migrate({}))['app']!
              as Map<String, Object?>;
      expect(app['persistence'], 'inMemory');
      expect(app['cachePolicy'], 'none');
    });

    test('migrates into package mode from the v7 marker or the request', () {
      for (final migrated in [
        ZfaJsonMigration(name: 'ledger').migrate({
          'package_mode': true,
          'plugins': {
            'defaults': {'di': true},
          },
        }),
        ZfaJsonMigration(name: 'ledger', packageMode: true).migrate({
          'plugins': {
            'defaults': {'di': true},
          },
        }),
      ]) {
        final package = migrated['package']! as Map<String, Object?>;
        expect(package['name'], 'ledger');
        expect(package['mode'], 'zfa.package_mode');
        expect(package['plugins'], ['di']);
      }
    });

    test('is idempotent: a v8 document is returned unchanged', () {
      final document = {
        'app': {'name': 'demo', 'persistence': 'inMemory'},
      };
      expect(ZfaJsonMigration(name: 'other').migrate(document), same(document));
    });
  });
}
