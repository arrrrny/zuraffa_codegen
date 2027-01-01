import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/i18n/i18n_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the i18n emitter (issue #2099).
///
/// The i18n plugin emits typed `<App>Strings` with ICU plural/gender messages
/// through its real `emitStrings` path. Two cases: a spec with plural and
/// gender messages (happy) and a spec with no messages (edge — the empty list).
void main() {
  const happy = I18nSpec(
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

  test('happy path — plural + gender messages emit the strings class', () {
    recordGoldenSource(
      plugin: 'i18n',
      caseName: 'happy',
      emit: () => I18nPlugin(spec: happy).emitStrings(),
    );
  });

  test('edge — spec with no messages emits the empty strings class', () {
    recordGoldenSource(
      plugin: 'i18n',
      caseName: 'edge',
      emit: () => I18nPlugin(
        spec: const I18nSpec(className: 'AppStrings', defaultLocale: 'en'),
      ).emitStrings(),
    );
  });
}
