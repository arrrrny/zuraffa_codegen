/// The internationalization descriptor the i18n emitter builds from (ZCG-010 /
/// issue #67).
///
/// An [I18nSpec] is the generator-facing shape of an app's localization: the
/// ordered message set loaded from `assets/i18n/*.json` plus the class name and
/// default locale the typed surface is emitted under. Each [I18nMessage] is one
/// key — a plain string, an ICU plural, or an ICU gender — so the plugin is a
/// pure function of this value and the message set lives in exactly one place.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'i18n_patterns.zorphy.dart';

/// One ICU plural message: a `count` selector mapped to its per-case text.
@ZorphyValue()
final class $IcuPlural {
  /// Creates a plural message over [cases].
  const $IcuPlural({required this.cases});

  /// The ICU cases, keyed by `zero` / `one` / `two` / `few` / `many` / `other`.
  ///
  /// The `other` case is required by ICU; an emitted plural without it does not
  /// format. The case text may reference `{count}`.
  final Map<String, String> cases;
}

/// One ICU gender (select) message: a `gender` selector mapped to its per-case
/// text.
@ZorphyValue()
final class $IcuGender {
  /// Creates a gender message over [cases].
  const $IcuGender({required this.cases});

  /// The ICU cases, keyed by `female` / `male` / `other`. The `other` case is
  /// required by ICU.
  final Map<String, String> cases;
}

/// One message key the typed surface exposes.
///
/// Exactly one of [value], [plural] or [gender] is set: [value] is a plain
/// string getter, [plural] an ICU `plural(...)` getter taking an `int count`,
/// [gender] an ICU `gender(...)` getter taking a `String gender`.
@ZorphyValue()
final class $I18nMessage {
  /// Creates a message over [key] with exactly one payload set.
  const $I18nMessage({required this.key, this.value, this.plural, this.gender});

  /// The message key, e.g. `'greeting'`.
  final String key;

  /// The literal text for a plain message.
  final String? value;

  /// The ICU plural descriptor, when this key is a plural message.
  final IcuPlural? plural;

  /// The ICU gender descriptor, when this key is a gender message.
  final IcuGender? gender;
}

/// One app's typed localization surface and its reactive locale.
@ZorphyValue()
final class $I18nSpec {
  /// Creates an i18n spec over [messages].
  const $I18nSpec({
    required this.className,
    required this.defaultLocale,
    this.messages = const [],
  });

  /// The emitted strings class name, e.g. `'AppStrings'`.
  final String className;

  /// The default locale tag, e.g. `'en'`, the `activeLocale` signal is seeded
  /// with and the locale whose key set is the reference for `verify`.
  final String defaultLocale;

  /// The message set, in declaration order.
  final List<I18nMessage> messages;
}
