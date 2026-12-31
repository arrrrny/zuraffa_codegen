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

    group('I18nPlugin — verify', () {
      late InMemoryFileSystem fs;
      late GenerationContext generation;

      setUp(() {
        fs = InMemoryFileSystem();
        generation = GenerationContext.create(fileSystem: fs);
      });

      Future<List<String>> reasonsFor(Map<String, String> locales) async {
        for (final entry in locales.entries) {
          await fs.write('assets/i18n/${entry.key}.json', entry.value);
        }
        final result = await I18nPlugin(spec: spec).verify(generation);
        return result.reasons;
      }

      test('a locale that matches the reference declares no problem', () async {
        final reasons = await reasonsFor({
          'en': '{"hello": "hello", "bye": "bye"}',
          'tr': '{"hello": "merhaba", "bye": "hoscakal"}',
        });
        // The clean case is what makes the two `isNotEmpty` guards decidable: an
        // inverted guard reports an unknown-key or missing-key problem here.
        expect(reasons, isEmpty);
      });

      test('a locale missing a key names the key', () async {
        final reasons = await reasonsFor({
          'en': '{"hello": "hello", "bye": "bye"}',
          'tr': '{"hello": "merhaba"}',
        });
        expect(reasons, hasLength(1));
        expect(reasons.single, contains('is missing keys'));
        expect(reasons.single, contains('bye'));
      });

      test('a locale with an unknown key names the key', () async {
        final reasons = await reasonsFor({
          'en': '{"hello": "hello"}',
          'tr': '{"hello": "merhaba", "extra": "fazla"}',
        });
        expect(reasons, hasLength(1));
        expect(reasons.single, contains('declares unknown keys'));
        expect(reasons.single, contains('extra'));
      });

      test('an undecodable locale file is reported, not skipped', () async {
        final reasons = await reasonsFor({
          'en': '{"hello": "hello"}',
          'tr': '{not json',
        });
        // A locale the plugin cannot read must fail the verify, not silently pass
        // as though every key matched.
        expect(reasons, hasLength(1));
        expect(reasons.single, contains('tr'));
      });

      test('a non-string value in the reference is reported by key', () async {
        final reasons = await reasonsFor({'en': '{"hello": 42}'});
        expect(reasons, hasLength(1));
        expect(reasons.single, contains('non-string values'));
        expect(reasons.single, contains('hello'));
      });

      test('a missing default locale file is reported', () async {
        final result = await I18nPlugin(spec: spec).verify(generation);
        expect(result.reasons.single, contains('is missing'));
      });
    });

    group('I18nPlugin — member shape', () {
      test('a selector message is a method, a simple one is a getter', () {
        const mixed = I18nSpec(
          className: 'AppStrings',
          defaultLocale: 'en',
          messages: [
            I18nMessage(key: 'simple', value: 'hi'),
            I18nMessage(
              key: 'counted',
              plural: IcuPlural(cases: {'other': '{count} items'}),
            ),
          ],
        );
        final source = I18nPlugin(spec: mixed).emitStrings();

        // `simple` carries a literal so it is a getter; `counted` takes a count so
        // it must be a method — emitting both as getters loses the parameter.
        expect(source, contains('String get simple'));
        expect(source, contains('String counted('));
        expect(source, isNot(contains('String get counted')));

        // The implementation must agree with the interface: a `@override`
        // getter where the interface declares `String counted(int count)` does
        // not satisfy it, and the emitted class stops compiling.
        final impl = I18nPlugin(spec: mixed).emitAppStrings();
        expect(impl, contains('String get simple'));
        expect(impl, contains('String counted('));
        expect(impl, isNot(contains('String get counted')));
      });
    });
  });

  group(r'I18nPlugin — $ escaping (issue 2160)', () {
    test(r'escapes a literal $ in a plain message', () {
      const spec = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [I18nMessage(key: 'total', value: 'Total: \$price')],
      );

      final source = I18nPlugin(spec: spec).emitAppStrings();

      // A literal `$` must reach the consumer as a dollar, not interpolate an
      // identifier: the emitted literal carries `\$price`.
      expect(source, contains(r'\$price'));
      expect(parseString(content: source).errors, isEmpty);
    });

    test(
      r'escapes a literal $ in a plural case and keeps {count} interpolation',
      () {
        const spec = I18nSpec(
          className: 'AppStrings',
          defaultLocale: 'en',
          messages: [
            I18nMessage(
              key: 'orderTotal',
              plural: IcuPlural(
                cases: {'other': 'Total: \$price: {count} items'},
              ),
            ),
          ],
        );

        final source = I18nPlugin(spec: spec).emitAppStrings();

        // The literal dollar is escaped, while the {count} placeholder still
        // becomes the ${count} interpolation — the escape never touches it.
        expect(source, contains(r'\$price'));
        expect(source, contains(r'${count} items'));
        expect(parseString(content: source).errors, isEmpty);
      },
    );

    test(r'escapes a literal $ in a gender case and keeps {count} literal', () {
      const spec = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'greet',
            gender: IcuGender(cases: {'other': 'Hi \$name, {count} seen'}),
          ),
        ],
      );

      final source = I18nPlugin(spec: spec).emitAppStrings();

      expect(source, contains(r'\$name'));
      // A gender body keeps {count} literal — never the undefined ${count}.
      expect(source, contains(r'Hi \$name, {count} seen'));
      expect(source, isNot(contains(r'${count}')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('escapes the default locale in the constructor seed', () {
      const spec = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'e\$n',
        messages: [I18nMessage(key: 'greeting', value: 'Hello')],
      );

      final source = I18nPlugin(spec: spec).emitAppStrings();

      // The seed literal carries `e\$n` — a literal dollar, not an interpolation.
      expect(source, contains(r"'e\$n'"));
      expect(parseString(content: source).errors, isEmpty);
    });

    test(
      r'negative control: a plain message without a literal $ is untouched',
      () {
        const spec = I18nSpec(
          className: 'AppStrings',
          defaultLocale: 'en',
          messages: [I18nMessage(key: 'greeting', value: 'Hello')],
        );

        final source = I18nPlugin(spec: spec).emitAppStrings();

        expect(source, contains(r'return "Hello";'));
        expect(source, isNot(contains(r'\$')));
      },
    );
  });

  group('I18nPlugin — intl import gating (issue 2160)', () {
    test('omits the package:intl import when no message is ICU', () {
      const spec = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [I18nMessage(key: 'greeting', value: 'Hello')],
      );

      final source = I18nPlugin(spec: spec).emitAppStrings();

      // A plain-only catalog needs no ICU helpers — importing it would be an
      // unused_import on a plain catalog, the defect this gates.
      expect(source, isNot(contains('package:intl')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('keeps the package:intl import when any message is ICU', () {
      const spec = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(key: 'greeting', value: 'Hello'),
          I18nMessage(
            key: 'itemCount',
            plural: IcuPlural(cases: {'other': '{count} items'}),
          ),
        ],
      );

      final source = I18nPlugin(spec: spec).emitAppStrings();

      // The negative control for the gate: an ICU body still needs the import.
      expect(source, contains('package:intl'));
      expect(parseString(content: source).errors, isEmpty);
    });
  });

  group('I18nPlugin — validate other-case and identifiers (issue 2160)', () {
    PluginContext context() => PluginContext(
      generation: GenerationContext.create(fileSystem: InMemoryFileSystem()),
      capabilities: const {Capability.i18n},
    );

    test('rejects a plural message missing the other case', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'itemCount',
            plural: IcuPlural(cases: {'one': '{count} item'}),
          ),
        ],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('itemCount') && r.contains('other'),
        ),
        isTrue,
        reason: 'expected a missing-"other" reason, got ${result.reasons}',
      );
    });

    test('rejects a gender message missing the other case', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'welcomeBack',
            gender: IcuGender(cases: {'female': 'ma’am', 'male': 'sir'}),
          ),
        ],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('welcomeBack') && r.contains('other'),
        ),
        isTrue,
        reason: 'expected a missing-"other" reason, got ${result.reasons}',
      );
    });

    test('accepts a plural carrying only the required other case', () async {
      const valid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(
            key: 'itemCount',
            plural: IcuPlural(cases: {'other': '{count} items'}),
          ),
        ],
      );

      final result = await I18nPlugin(spec: valid).validate(context());

      // `other` alone is a complete ICU plural — the required case, nothing more.
      expect(result.isValid, isTrue);
      expect(result.reasons, isEmpty);
    });

    test('rejects duplicate message keys', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [
          I18nMessage(key: 'dup', value: 'first'),
          I18nMessage(key: 'dup', value: 'second'),
        ],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any((r) => r.contains('dup') && r.contains('duplicate')),
        isTrue,
        reason: 'expected a duplicate-key reason, got ${result.reasons}',
      );
    });

    test('rejects a message key that is not a valid Dart identifier', () async {
      const invalid = I18nSpec(
        className: 'AppStrings',
        defaultLocale: 'en',
        messages: [I18nMessage(key: '2fast', value: 'x')],
      );

      final result = await I18nPlugin(spec: invalid).validate(context());

      expect(result.isValid, isFalse);
      expect(
        result.reasons.any(
          (r) => r.contains('2fast') && r.contains('identifier'),
        ),
        isTrue,
        reason: 'expected an identifier reason, got ${result.reasons}',
      );
    });
  });

  group('I18nPlugin — plan calls validate (issue 2160)', () {
    test(
      'plan refuses a spec missing the other case, naming the reason',
      () async {
        const invalid = I18nSpec(
          className: 'AppStrings',
          defaultLocale: 'en',
          messages: [
            I18nMessage(
              key: 'itemCount',
              plural: IcuPlural(cases: {'one': '{count} item'}),
            ),
          ],
        );

        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );

        // plan() validates before emitting: an invalid spec never reaches disk.
        await expectLater(
          I18nPlugin(spec: invalid).plan(generation),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test('plan still emits for a well-formed spec', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );

      final plan = await I18nPlugin(spec: spec).plan(generation);

      expect(plan.operations, hasLength(2));
    });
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
