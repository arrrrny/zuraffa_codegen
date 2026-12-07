import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/i18n_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/conflict_detector.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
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
      expect(
        plugin.name,
        'i18n plugin (typed <App>Strings + ICU plural/gender + activeLocale)',
      );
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
      // The signal is owner-keyed, so the constructor takes the owner and seeds
      // the signal with the default locale under it.
      expect(source, contains('required Object owner'));
      expect(source, contains("ZfaSignal<String>(owner, 'en')"));
      // activeLocale is an optional NAMED constructor parameter, so a caller
      // can seed it as `AppStrings(activeLocale: …)` — never positional.
      expect(source, contains('ZfaSignal<String>? activeLocale}'));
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

  group('I18nPlugin — gender {count} placeholder (finding 1)', () {
    test('does not interpolate {count} into a gender body', () {
      const genderSpec = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'greeting',
            gender: IcuGender(
              cases: {'female': 'hi {count}', 'other': 'hello {count}'},
            ),
          ),
        ],
      );

      final source = I18nPlugin(spec: genderSpec).emitAppStrings();

      // The gender body keeps {count} literal — never the undefined ${count}.
      expect(source, contains('hi {count}'));
      expect(source, isNot(contains(r'hi ${count}')));
      expect(source, isNot(contains(r'hello ${count}')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('still interpolates {count} into a plural body', () {
      final source = I18nPlugin(spec: spec).emitAppStrings();

      expect(source, contains(r'{count} items'));
      // The plural case text reaches the message via ${count}.
      expect(source, contains(r'${count} items'));
    });
  });

  group('I18nPlugin — validate (findings 4, 5, 6)', () {
    PluginContext context() => PluginContext(
      generation: GenerationContext.create(fileSystem: InMemoryFileSystem()),
      capabilities: const {Capability.i18n},
    );

    test('rejects a message that sets more than one payload', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'weird',
            value: 'x',
            plural: IcuPlural(cases: {'other': '{count}'}),
          ),
        ],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('weird') && r.contains('exactly one'),
        ),
        isTrue,
        reason:
            'expected an exactly-one reason naming weird, got ${result.reasons}',
      );
    });

    test('names both payload separators exactly, so the reason is greppable', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [I18nMessage(key: 'empty')],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      // The exact sentence, not `contains('exactly one')`: every separator in
      // it is a mutation surface, and a diagnostic a reader cannot grep for is
      // a diagnostic that drifts.
      expect(
        result.reasons,
        contains(
          'i18n: message "empty" must set exactly one of '
          'value / plural / gender (found 0)',
        ),
      );
    });

    test('derives a locale from a Windows-separated asset path', () async {
      final fs = _BackslashListingFileSystem()
        ..seed('assets/i18n/en.json', '{"greeting": "Hello"}')
        ..seed('assets/i18n/de.json', '{"other": "x"}');

      // `verify` is the tree-observing half: it is what reads the locale files
      // the tree actually holds, so it is where a Windows listing is normalized.
      final result = await I18nPlugin(spec: spec)
          .verify(GenerationContext.create(fileSystem: fs));

      expect(result.isValid, isFalse);
      // A path that keeps its backslashes is not a `.json` file at all, and one
      // split on the wrong separator yields the whole path as the "locale" —
      // both shapes fail to name `de` here.
      expect(
        result.reasons,
        contains('i18n: locale "de" is missing keys [greeting]'),
        reason: 'reasons were ${result.reasons}',
      );
    });

    test('rejects a payload-less message (finding 6)', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [I18nMessage(key: 'empty')],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('empty') && r.contains('exactly one'),
        ),
        isTrue,
        reason:
            'expected an exactly-one reason naming empty, got ${result.reasons}',
      );
    });

    test('rejects an unknown plural case key (finding 4)', () async {
      // `many` IS valid for plural — it must pass; a real typo must be rejected.
      const valid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'itemCount',
            plural: IcuPlural(cases: {'other': 'x', 'many': 'lots'}),
          ),
        ],
      );

      const typo = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'itemCount',
            plural: IcuPlural(cases: {'other': 'x', 'numerous': 'lots'}),
          ),
        ],
      );

      final ok = await I18nPlugin(spec: valid).validate(context());
      expect(ok.isValid, isTrue);

      final result = await I18nPlugin(spec: typo).validate(context());
      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('itemCount') && r.contains('numerous'),
        ),
        isTrue,
        reason: 'expected an invalid plural case reason, got ${result.reasons}',
      );
    });

    test('rejects an unknown gender case key (finding 4)', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'welcomeBack',
            gender: IcuGender(cases: {'other': 'back', 'they': 'them'}),
          ),
        ],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('welcomeBack') && r.contains('they'),
        ),
        isTrue,
        reason: 'expected an invalid gender case reason, got ${result.reasons}',
      );
    });

    test('accepts a well-formed spec', () async {
      final result = await I18nPlugin(spec: spec).validate(context());
      expect(result.isValid, isTrue);
      expect(result.reasons, isEmpty);
    });
  });

  group('I18nPlugin — re-run is an explicit conflict (finding 7)', () {
    test(
      'a second plan over an existing tree conflicts, never a silent overwrite',
      () async {
        final fs = InMemoryFileSystem()
          ..seed('lib/src/i18n/strings.dart', 'existing')
          ..seed('lib/src/i18n/app_strings.dart', 'existing');
        final generation = GenerationContext.create(fileSystem: fs);

        final plan = await I18nPlugin(spec: spec).plan(generation);

        for (final operation in plan.operations) {
          expect(operation.type, FileOperationType.create);
          expect(
            await ConflictDetector.detectConflict(operation, fs),
            'File already exists',
          );
        }
      },
    );
  });
}

/// A file system that lists the same files with Windows separators, the shape a
/// real listing returns on Windows (`assets\\i18n\\de.json`).
final class _BackslashListingFileSystem extends InMemoryFileSystem {
  @override
  Future<List<String>> list(String path, {bool recursive = false}) async =>
      (await super.list(
        path,
        recursive: recursive,
      )).map((String file) => file.replaceAll('/', r'\')).toList();
}
