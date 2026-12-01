import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';

/// `I18nSpec` — the internationalization descriptor the i18n emitter builds
/// from (ZCG-010 / issue #67).
///
/// The contract under test: an [I18nSpec] is a pure, const-constructible value
/// carrying the emitted class name, the default locale, and the ordered message
/// set. Each [I18nMessage] sets exactly one payload — a plain [I18nMessage.value],
/// an [IcuPlural], or an [IcuGender] — and each ICU case map is preserved
/// verbatim, including the ICU-required `other` case. Message order is the
/// declaration order of the emitted getters, so it is pinned here rather than
/// inferred downstream.
void main() {
  group('I18nSpec', () {
    test('defaults to an empty message set', () {
      const spec = I18nSpec(className: 'AppStrings', defaultLocale: 'en');
      expect(spec.messages, isEmpty);
      expect(spec.className, 'AppStrings');
      expect(spec.defaultLocale, 'en');
    });

    test('carries the messages in declaration order', () {
      const spec = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(key: 'greeting', value: 'Hello'),
          I18nMessage(
            key: 'itemCount',
            plural: IcuPlural(cases: {'one': 'One item', 'other': '{count}'}),
          ),
          I18nMessage(
            key: 'welcomeBack',
            gender: IcuGender(cases: {'female': 'ma’am', 'other': 'back'}),
          ),
        ],
      );

      expect(spec.messages.map((m) => m.key), [
        'greeting',
        'itemCount',
        'welcomeBack',
      ]);
    });

    test('is const-constructible over a fixed message set', () {
      const a = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'tr',
        messages: [I18nMessage(key: 'greeting', value: 'Merhaba')],
      );
      const b = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'tr',
        messages: [I18nMessage(key: 'greeting', value: 'Merhaba')],
      );
      expect(a.messages.single.key, b.messages.single.key);
      expect(a.messages.single.value, 'Merhaba');
      expect(a.defaultLocale, b.defaultLocale);
    });
  });

  group('I18nMessage', () {
    test('a plain message sets only value', () {
      const message = I18nMessage(key: 'greeting', value: 'Hello');
      expect(message.value, 'Hello');
      expect(message.plural, isNull);
      expect(message.gender, isNull);
    });

    test('a plural message sets only plural', () {
      const message = I18nMessage(
        key: 'itemCount',
        plural: IcuPlural(cases: {'other': '{count} items'}),
      );
      expect(message.value, isNull);
      expect(message.plural, isNotNull);
      expect(message.gender, isNull);
    });

    test('a gender message sets only gender', () {
      const message = I18nMessage(
        key: 'welcomeBack',
        gender: IcuGender(cases: {'other': 'Welcome back'}),
      );
      expect(message.value, isNull);
      expect(message.plural, isNull);
      expect(message.gender, isNotNull);
    });
  });

  group('IcuPlural', () {
    test('preserves every ICU case, including the required other case', () {
      const plural = IcuPlural(
        cases: {
          'zero': 'No items',
          'one': 'One item',
          'other': '{count} items',
        },
      );
      expect(plural.cases.keys, ['zero', 'one', 'other']);
      expect(plural.cases['zero'], 'No items');
      expect(plural.cases['one'], 'One item');
      expect(plural.cases['other'], '{count} items');
    });

    test('is const-constructible over a case map', () {
      const a = IcuPlural(cases: {'other': '{count}'});
      const b = IcuPlural(cases: {'other': '{count}'});
      expect(a.cases, b.cases);
      expect(a.cases['other'], '{count}');
    });
  });

  group('IcuGender', () {
    test('preserves every ICU case, including the required other case', () {
      const gender = IcuGender(
        cases: {'female': 'ma’am', 'male': 'sir', 'other': 'Welcome back'},
      );
      expect(gender.cases.keys, ['female', 'male', 'other']);
      expect(gender.cases['female'], 'ma’am');
      expect(gender.cases['male'], 'sir');
      expect(gender.cases['other'], 'Welcome back');
    });

    test('is const-constructible over a case map', () {
      const a = IcuGender(cases: {'other': 'Welcome back'});
      const b = IcuGender(cases: {'other': 'Welcome back'});
      expect(a.cases, b.cases);
      expect(a.cases['other'], 'Welcome back');
    });
  });
}
