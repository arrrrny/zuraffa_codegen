import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';

/// `I18nPlugin.verify` — the identical-keys gate (ZCG-010 / issue #67).
///
/// Every locale file under `assets/i18n/` must declare the exact same key set
/// as the default locale. A missing or extra key is a red run, reported as a
/// [ValidationResult] with one reason per offending locale — never a silent
/// pass, so a translator dropping a key fails the build instead of shipping a
/// runtime fallback.
void main() {
  const spec = I18nSpec(
    className: 'AppStrings',
    defaultLocale: 'en',
    messages: [
      I18nMessage(key: 'greeting', value: 'Hello'),
      I18nMessage(key: 'farewell', value: 'Goodbye'),
    ],
  );

  GenerationContext context(Map<String, String> files) {
    final fs = InMemoryFileSystem();
    for (final entry in files.entries) {
      fs.seed(entry.key, entry.value);
    }
    return GenerationContext.create(fileSystem: fs);
  }

  group('I18nPlugin.verify — identical keys', () {
    test('passes when every locale declares the same keys', () async {
      final ctx = context({
        'assets/i18n/en.json': '{"greeting": "Hello", "farewell": "Goodbye"}',
        'assets/i18n/de.json':
            '{"greeting": "Hallo", "farewell": "Auf Wiedersehen"}',
      });

      final result = await I18nPlugin(spec: spec).verify(ctx);

      expect(result.isValid, isTrue);
      expect(result.reasons, isEmpty);
    });

    test('fails when a locale is missing a key', () async {
      final ctx = context({
        'assets/i18n/en.json': '{"greeting": "Hello", "farewell": "Goodbye"}',
        'assets/i18n/de.json': '{"greeting": "Hallo"}',
      });

      final result = await I18nPlugin(spec: spec).verify(ctx);

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any((r) => r.contains('de') && r.contains('farewell')),
        isTrue,
        reason:
            'expected a missing-key reason naming de/farewell, '
            'got ${result.reasons}',
      );
    });

    test('fails when a locale declares an extra key', () async {
      final ctx = context({
        'assets/i18n/en.json': '{"greeting": "Hello", "farewell": "Goodbye"}',
        'assets/i18n/de.json':
            '{"greeting": "Hallo", "farewell": "Tschüss", "extra": "X"}',
      });

      final result = await I18nPlugin(spec: spec).verify(ctx);

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any((r) => r.contains('de') && r.contains('extra')),
        isTrue,
        reason:
            'expected an extra-key reason naming de/extra, '
            'got ${result.reasons}',
      );
    });

    test('passes when only the default locale exists', () async {
      final ctx = context({
        'assets/i18n/en.json': '{"greeting": "Hello", "farewell": "Goodbye"}',
      });

      final result = await I18nPlugin(spec: spec).verify(ctx);

      expect(result.isValid, isTrue);
    });
  });

  group('I18nPlugin.verify — malformed and non-string locales', () {
    test(
      'fails with a readable reason on malformed JSON, never a throw',
      () async {
        final ctx = context({
          'assets/i18n/en.json': '{"greeting": "Hello", "farewell": "Goodbye"}',
          'assets/i18n/de.json': '{"greeting": "Hallo", "farewell": }',
        });

        final result = await I18nPlugin(spec: spec).verify(ctx);

        expect(result.isValid, isFalse);
        expect(
          result.reasons.any(
            (r) => r.contains('de.json') && r.contains('JSON'),
          ),
          isTrue,
          reason:
              'expected a malformed-JSON reason naming de.json, '
              'got ${result.reasons}',
        );
      },
    );

    test('fails with a readable reason on a non-object top level', () async {
      final ctx = context({
        'assets/i18n/en.json': '{"greeting": "Hello", "farewell": "Goodbye"}',
        'assets/i18n/de.json': '["greeting", "farewell"]',
      });

      final result = await I18nPlugin(spec: spec).verify(ctx);

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('de.json') && r.contains('JSON object'),
        ),
        isTrue,
        reason:
            'expected a non-object reason naming de.json, got ${result.reasons}',
      );
    });

    test(
      'fails when a locale value is a nested object, not a string',
      () async {
        final ctx = context({
          'assets/i18n/en.json': '{"greeting": "Hello", "farewell": "Goodbye"}',
          'assets/i18n/de.json':
              '{"greeting": {"one": "Hallo {count}", "other": "Hallo"}, '
              '"farewell": "Auf Wiedersehen"}',
        });

        final result = await I18nPlugin(spec: spec).verify(ctx);

        expect(result.isValid, isFalse);
        expect(
          result.reasons.any(
            (r) => r.contains('de.json') && r.contains('non-string'),
          ),
          isTrue,
          reason:
              'expected a non-string-value reason naming de.json, '
              'got ${result.reasons}',
        );
      },
    );

    test('fails when the default locale value is a nested object', () async {
      final ctx = context({
        'assets/i18n/en.json':
            '{"greeting": {"other": "Hello"}, "farewell": "Goodbye"}',
      });

      final result = await I18nPlugin(spec: spec).verify(ctx);

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('en.json') && r.contains('string'),
        ),
        isTrue,
        reason:
            'expected a non-string-value reason naming en.json, '
            'got ${result.reasons}',
      );
    });
  });
}
