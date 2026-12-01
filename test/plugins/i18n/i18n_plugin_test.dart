import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';

/// `I18nPlugin` — the typed internationalization emitter (ZCG-010 / issue #67).
///
/// The contract under test:
///
///  * `Strings` is an `abstract interface class` with one typed getter per
///    message key, so a consumer references `strings.greeting` instead of a
///    stringly-typed `'greeting'` lookup.
///  * A plural message becomes an ICU `plural(...)` call and a gender message
///    an ICU `gender(...)` call, emitted as `String` getters that take the
///    selector argument.
///  * `AppStrings` is a `final class` holding a reactive
///    `ZfaSignal<String> activeLocale` plus a `locale` convenience getter, and
///    it implements `Strings` by switching on the active locale.
///  * Emission is 100% `package:code_builder` — the bytes are deterministic and
///    parse as valid Dart.
void main() {
  const spec = I18nSpec(
    className: 'AppStrings',
    defaultLocale: 'en',
    messages: [
      I18nMessage(key: 'greeting', value: 'Hello'),
      I18nMessage(
        key: 'itemCount',
        plural: IcuPlural(
          cases: {
            'zero': 'No items',
            'one': 'One item',
            'other': '{count} items',
          },
        ),
      ),
      I18nMessage(
        key: 'welcomeBack',
        gender: IcuGender(
          cases: {
            'female': 'Welcome back, ma’am',
            'male': 'Welcome back, sir',
            'other': 'Welcome back',
          },
        ),
      ),
    ],
  );

  group('I18nPlugin — descriptor', () {
    test('provides the i18n capability and depends on nothing', () {
      final plugin = I18nPlugin(spec: spec);
      expect(plugin.id, 'i18n');
      expect(plugin.name, isNotEmpty);
      expect(plugin.provides, contains(Capability.i18n));
      expect(plugin.dependsOn, isEmpty);
    });
  });

  group('I18nPlugin — typed Strings interface', () {
    test('emits one typed getter per simple message key', () {
      final source = I18nPlugin(spec: spec).emitStrings();

      expect(source, contains('abstract interface class Strings'));
      expect(source, contains('String get greeting;'));
      // Plural and gender messages take a selector argument.
      expect(source, contains('String itemCount(int count);'));
      expect(source, contains('String welcomeBack(String gender);'));
    });

    test('is deterministic — same spec, same bytes', () {
      expect(
        I18nPlugin(spec: spec).emitStrings(),
        equals(I18nPlugin(spec: spec).emitStrings()),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: I18nPlugin(spec: spec).emitStrings()).errors,
        isEmpty,
      );
    });
  });

  group('I18nPlugin — ICU plural / gender', () {
    test('emits an ICU plural(...) call for a plural message', () {
      final source = I18nPlugin(spec: spec).emitAppStrings();

      expect(source, contains('plural('));
      expect(source, contains('count'));
      expect(source, contains('No items'));
      expect(source, contains('One item'));
      expect(source, contains('{count} items'));
    });

    test('emits an ICU gender(...) call for a gender message', () {
      final source = I18nPlugin(spec: spec).emitAppStrings();

      expect(source, contains('gender('));
      expect(source, contains('Welcome back, ma’am'));
      expect(source, contains('Welcome back, sir'));
    });
  });

  group('I18nPlugin — AppStrings reactive activeLocale', () {
    test('holds a reactive ZfaSignal<String> activeLocale', () {
      final source = I18nPlugin(spec: spec).emitAppStrings();

      expect(source, contains('final class AppStrings implements Strings'));
      expect(source, contains('ZfaSignal<String> activeLocale;'));
      // The signal is seeded with the default locale.
      expect(source, contains("ZfaSignal<String>('en')"));
      expect(source, contains('String get locale'));
      expect(source, contains('activeLocale.value;'));
      expect(
        source,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
    });

    test('switches the active locale through the signal', () {
      final source = I18nPlugin(spec: spec).emitAppStrings();

      expect(source, contains('activeLocale.value = locale;'));
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: I18nPlugin(spec: spec).emitAppStrings()).errors,
        isEmpty,
      );
    });
  });

  group('I18nPlugin — plan', () {
    test(
      'plans the strings and app-strings files under lib/src/i18n',
      () async {
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final plan = await I18nPlugin(spec: spec).plan(generation);

        expect(plan.operations.map((o) => o.path), [
          'lib/src/i18n/strings.dart',
          'lib/src/i18n/app_strings.dart',
        ]);
        expect(
          plan.operations.every((o) => !o.content!.contains('StringBuffer')),
          isTrue,
        );
      },
    );

    test(
      'an empty message list still emits a valid Strings interface',
      () async {
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final plan = await I18nPlugin(
          spec: const I18nSpec(className: 'AppStrings', defaultLocale: 'en'),
        ).plan(generation);
        final stringsSource = plan.operations
            .firstWhere((o) => o.path.endsWith('strings.dart'))
            .content!;

        expect(stringsSource, contains('abstract interface class Strings'));
        expect(parseString(content: stringsSource).errors, isEmpty);
      },
    );
  });
}
