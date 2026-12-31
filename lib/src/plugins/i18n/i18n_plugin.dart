/// The `i18n` plugin: emits the typed internationalization surface (ZCG-010 /
/// issue #67).
///
/// Two colocated files are planned for one [I18nSpec]:
///
///  * `strings.dart` — an `abstract interface class Strings` with one typed
///    getter per message key. A plain message is a `String get`; a plural
///    message is a `String method(int count)`; a gender message is a
///    `String method(String gender)`. A consumer references `strings.greeting`
///    instead of a stringly-typed `'greeting'` lookup.
///  * `app_strings.dart` — a `final class <App>Strings implements Strings`
///    holding a reactive `ZfaSignal<String> activeLocale` (seeded with the
///    default locale), a `locale` convenience getter and a `setLocale` writer,
///    and the ICU `Intl.plural(...)` / `Intl.gender(...)` bodies the interface
///    declares.
///
/// The plugin also contributes the identical-keys `verify` gate: every locale
/// file under `assets/i18n/` must declare the same key set as the default
/// locale, or the run is red with one reason per offending locale.
///
/// Emission is 100% `package:code_builder` and deterministic.
library;

import 'dart:convert';

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/i18n_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/context/file_system.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_context.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the typed strings interface and its reactive implementation for one
/// [I18nSpec], and verifies every locale declares the same keys.
class I18nPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [spec].
  I18nPlugin({required this.spec});

  /// The localization to emit.
  final I18nSpec spec;

  /// The directory locale files are read from, relative to the session root.
  static const String assetsDir = 'assets/i18n';

  @override
  String get id => 'i18n';

  @override
  String get name =>
      'i18n plugin (typed <App>Strings + ICU plural/gender + activeLocale)';

  @override
  Set<Capability> get provides => const {Capability.i18n};

  @override
  Set<Capability> get dependsOn => const {};

  /// The case keys `Intl.plural` accepts (intl 0.20.x fixed parameter set).
  static const Set<String> _pluralCaseKeys = {
    'zero',
    'one',
    'two',
    'few',
    'many',
    'other',
  };

  /// The case keys `Intl.gender` accepts (intl 0.20.x fixed parameter set).
  static const Set<String> _genderCaseKeys = {'female', 'male', 'other'};

  @override
  Future<ValidationResult> validate(PluginContext context) async {
    final reasons = <String>[];
    final seenKeys = <String>{};
    for (final message in spec.messages) {
      if (!_isDartIdentifier(message.key)) {
        reasons.add(
          'i18n: message key "${message.key}" is not a valid Dart identifier',
        );
      }
      if (!seenKeys.add(message.key)) {
        reasons.add('i18n: duplicate message key "${message.key}"');
      }
      final payloads = [
        message.value,
        message.plural,
        message.gender,
      ].where((payload) => payload != null).length;
      if (payloads != 1) {
        reasons.add(
          'i18n: message "${message.key}" must set exactly one of '
          'value / plural / gender (found $payloads)',
        );
      }
      final plural = message.plural;
      if (plural != null) {
        for (final key in plural.cases.keys) {
          if (!_pluralCaseKeys.contains(key)) {
            reasons.add(
              'i18n: message "${message.key}" has invalid plural case '
              '"$key" (allowed: ${_pluralCaseKeys.join(', ')})',
            );
          }
        }
      }
      final gender = message.gender;
      if (gender != null) {
        for (final key in gender.cases.keys) {
          if (!_genderCaseKeys.contains(key)) {
            reasons.add(
              'i18n: message "${message.key}" has invalid gender case '
              '"$key" (allowed: ${_genderCaseKeys.join(', ')})',
            );
          }
        }
      }
      // ICU requires the `other` case on plural and gender; `Intl.plural` and
      // `Intl.gender` both declare it required, so a body without it would
      // not compile against the runtime helper.
      if (plural != null && !plural.cases.containsKey('other')) {
        reasons.add(
          'i18n: message "${message.key}" is missing the required "other" case',
        );
      }
      if (gender != null && !gender.cases.containsKey('other')) {
        reasons.add(
          'i18n: message "${message.key}" is missing the required "other" case',
        );
      }
    }
    return reasons.isEmpty
        ? ValidationResult.success()
        : ValidationResult.failure(reasons);
  }

  /// The `abstract interface class Strings` contract: one member per key.
  Class stringsInterface() => CodeBuilderFactory.buildClass(
    name: 'Strings',
    abstract: true,
    modifier: ClassModifier.interface,
    methods: [
      Method(
        (m) => m
          ..name = 'locale'
          ..type = MethodType.getter
          ..returns = refer('String'),
      ),
      for (final message in spec.messages) _interfaceMember(message),
    ],
  );

  /// The `final class <App>Strings` reactive implementation.
  Class appStringsClass() => Class(
    (b) => b
      ..name = spec.className
      ..modifier = ClassModifier.final$
      ..implements.add(refer('Strings'))
      ..fields.add(
        Field(
          (f) => f
            ..name = 'activeLocale'
            ..type = refer('ZfaSignal<String>', SpecUrls.zuraffaCore)
            ..modifier = FieldModifier.final$,
        ),
      )
      ..constructors.add(_constructor())
      ..methods.addAll([
        _localeGetter(),
        _setLocale(),
        for (final message in spec.messages) _implementation(message),
      ]),
  );

  /// Emits the `Strings` interface as a standalone compilation unit.
  String emitStrings() =>
      CodeBuilderFactory.emit(Library((b) => b..body.add(stringsInterface())));

  /// Emits the `<App>Strings` reactive implementation.
  String emitAppStrings() => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffaCore),
          // `package:intl` is gated on actual ICU usage: a plain-only catalog
          // would carry an unused_import, the defect this gates.
          if (spec.messages.any((m) => m.plural != null || m.gender != null))
            Directive.import('package:intl/intl.dart'),
          Directive.import('strings.dart'),
        ])
        ..body.add(appStringsClass()),
    ),
  );

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // Validate before emitting: an invalid spec (missing `other`, a duplicate
    // or non-identifier key) must never reach the transaction. The registry
    // runs the same `validate` first, so this guards direct `plan` callers.
    final validation = await validate(
      PluginContext(generation: context, capabilities: provides),
    );
    if (!validation.isValid) {
      throw FormatException(
        'i18n: spec "${spec.className}" is invalid, refusing to plan: '
        '${validation.reasons.join('; ')}',
      );
    }
    final operations = <FileOperation>[
      FileOperation.create(
        path: 'lib/src/i18n/strings.dart',
        content: emitStrings(),
      ),
      FileOperation.create(
        path: 'lib/src/i18n/app_strings.dart',
        content: emitAppStrings(),
      ),
    ];
    return GenerationPlan(operations: operations);
  }

  @override
  Future<ValidationResult> verify(GenerationContext context) async {
    final fs = context.fileSystem;
    final base = '$assetsDir/${spec.defaultLocale}.json';
    if (!await fs.exists(base)) {
      return ValidationResult.failure([
        'i18n: default locale file "$base" is missing',
      ]);
    }

    final baseDecoded = _decodeLocale(await fs.read(base), base);
    if (baseDecoded.error != null) {
      return ValidationResult.failure([baseDecoded.error!]);
    }
    final referenceKeys = baseDecoded.keys;

    final reasons = <String>[];
    for (final path in await _localeFiles(fs)) {
      if (path == base) continue;
      final decoded = _decodeLocale(await fs.read(path), path);
      if (decoded.error != null) {
        reasons.add(decoded.error!);
        continue;
      }
      final keys = decoded.keys;
      final missing = referenceKeys.difference(keys);
      final extra = keys.difference(referenceKeys);
      final locale = _localeOf(path);
      if (missing.isNotEmpty) {
        reasons.add(
          'i18n: locale "$locale" is missing keys '
          '${missing.toList()..sort()}',
        );
      }
      if (extra.isNotEmpty) {
        reasons.add(
          'i18n: locale "$locale" declares unknown keys '
          '${extra.toList()..sort()}',
        );
      }
    }
    return reasons.isEmpty
        ? ValidationResult.success()
        : ValidationResult.failure(reasons);
  }

  Future<List<String>> _localeFiles(FileSystem fs) async {
    final files = await fs.list(assetsDir);
    final json =
        files
            .map((p) => p.replaceAll('\\', '/'))
            .where((p) => p.endsWith('.json'))
            .toList()
          ..sort();
    return json;
  }

  /// Decodes one locale file into its key set, or a human-readable reason.
  ///
  /// A malformed file, a non-object top level, or a value that is not a string
  /// (the nested ICU sub-message shape) is a red run with a reason naming
  /// [path] — never a thrown [FormatException] that aborts the run, and never
  /// a key set the emitter cannot actually emit as a `String` getter.
  ({Set<String> keys, String? error}) _decodeLocale(
    String content,
    String path,
  ) {
    Object? decoded;
    try {
      decoded = jsonDecode(content);
    } on FormatException {
      return (keys: const <String>{}, error: 'i18n: $path is not valid JSON');
    }
    if (decoded is! Map) {
      return (
        keys: const <String>{},
        error: 'i18n: $path is not a JSON object',
      );
    }
    final nonString = <String>[];
    decoded.forEach((key, value) {
      if (value is! String) nonString.add('$key');
    });
    final keys = decoded.keys.cast<String>().toSet();
    if (nonString.isNotEmpty) {
      nonString.sort();
      return (
        keys: keys,
        error: 'i18n: $path has non-string values for keys $nonString',
      );
    }
    return (keys: keys, error: null);
  }

  /// The locale a locale-file path declares.
  ///
  /// [path] arrives from [_localeFiles], which has already normalized Windows
  /// separators — so this splits on `'/'` and does not normalize again. A second
  /// `replaceAll` here is unreachable defensive code: no test can reach it (the
  /// sweep could not), which makes it a source-shape finding, not coverage debt.
  String _localeOf(String path) {
    final name = path.split('/').last;
    return name.endsWith('.json')
        ? name.substring(0, name.length - '.json'.length)
        : name;
  }

  Method _interfaceMember(I18nMessage message) => Method(
    (m) => m
      ..name = message.key
      ..returns = refer('String')
      ..type = message.value != null ? MethodType.getter : null
      ..requiredParameters.addAll(_selectorParameters(message)),
  );

  Method _implementation(I18nMessage message) => Method(
    (m) => m
      ..name = message.key
      ..returns = refer('String')
      ..type = message.value != null ? MethodType.getter : null
      ..annotations.add(refer('override'))
      ..requiredParameters.addAll(_selectorParameters(message))
      ..body = Code(_body(message)),
  );

  List<Parameter> _selectorParameters(I18nMessage message) => [
    if (message.plural != null)
      Parameter(
        (p) => p
          ..name = 'count'
          ..type = refer('int'),
      ),
    if (message.gender != null)
      Parameter(
        (p) => p
          ..name = 'gender'
          ..type = refer('String'),
      ),
  ];

  String _body(I18nMessage message) {
    if (message.plural != null) {
      return 'return Intl.plural(count, '
          '${_namedArgs(message.plural!.cases, isPlural: true)}'
          'locale: activeLocale.value);';
    }
    if (message.gender != null) {
      return 'return Intl.gender(gender, '
          '${_namedArgs(message.gender!.cases, isPlural: false)}'
          'locale: activeLocale.value);';
    }
    return 'return ${_escapedJsonString(message.value ?? '')};';
  }

  /// Renders [cases] as `Intl.plural` / `Intl.gender` named arguments.
  ///
  /// Each case becomes `name: 'text'`. A literal `$` in a case is escaped so
  /// it reaches the consumer as a dollar instead of interpolating an
  /// identifier, and a plural body's `{count}` placeholder becomes the
  /// `${count}` interpolation — in that order, so the escape never touches the
  /// interpolation. A gender body's only parameter is `gender`, so it keeps
  /// `{count}` literal (interpolating there would emit an undefined `count`
  /// identifier that fails the consumer's `dart analyze`) and has no
  /// `{count}` to substitute.
  String _namedArgs(Map<String, String> cases, {required bool isPlural}) {
    final rendered = cases.entries
        .map(
          (entry) =>
              '${entry.key}: ${_icuArgBody(entry.value, isPlural: isPlural)}',
        )
        .join(', ');
    return rendered.isEmpty ? '' : ' $rendered, ';
  }

  /// The quoted literal for one ICU case body.
  ///
  /// The `{count}` placeholder is hidden behind a private-use sentinel that
  /// `jsonEncode` leaves untouched, so the `$` escape below cannot reach the
  /// interpolation spliced back in: the placeholder carries no `$` and is
  /// replaced after the escape, in that order.
  String _icuArgBody(String text, {required bool isPlural}) {
    if (!isPlural) {
      return _escapedJsonString(text);
    }
    final placeholder = _pickPlaceholder(text);
    final staged = text.replaceAll('{count}', placeholder);
    final escaped = jsonEncode(staged).replaceAll('\$', r'\$');
    return escaped.replaceAll(placeholder, r'${count}');
  }

  /// A private-use placeholder absent from [text]; `jsonEncode` leaves it
  /// untouched, so it can carry `{count}` through the JSON escape safely.
  String _pickPlaceholder(String text) {
    for (final code in const <int>[0xE000, 0xE001, 0xE002]) {
      final marker = String.fromCharCode(code);
      if (!text.contains(marker)) return marker;
    }
    throw StateError(
      'i18n: no placeholder sentinel available for the ICU body',
    );
  }

  /// The quoted literal for a plain message: every literal `$` escaped so it
  /// never interpolates. A plain body has no `{count}` to substitute — it
  /// stays literal text, as before.
  String _escapedJsonString(String value) =>
      jsonEncode(value).replaceAll('\$', r'\$');

  /// Renders [value] as a single-quoted Dart string literal, escaping the
  /// characters that would otherwise change the literal — `\`, `'`, a `$` (a
  /// literal dollar must never interpolate) and the line breaks.
  String _dartSingleQuoted(String value) {
    final escaped = value
        .replaceAll(r'\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll('\$', r'\$')
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r')
        .replaceAll('\t', r'\t');
    return "'$escaped'";
  }

  /// Whether [value] is a valid Dart identifier (letters, digits, `_`, `$`),
  /// matching the emitter's other identifier checks.
  bool _isDartIdentifier(String value) =>
      RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$').hasMatch(value);

  /// The `<App>Strings` constructor: the `owner` scoping the emitted signal's
  /// reactive island, plus an optional `activeLocale` seed.
  ///
  /// `ZfaSignal` is owner-keyed in the kernel — `ZfaSignal(owner, initial)` —
  /// so the owner is mandatory. It is a constructor PARAMETER rather than a
  /// `this` reference because a Dart initializer list cannot reference `this`;
  /// the kernel's own `ZfaController` / `ZfaDocument` take the same parameter
  /// for the same reason.
  Constructor _constructor() => Constructor(
    (c) => c
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'owner'
            // `required` alone emits inside the named group, and a redundant
            // `..named = true` here would be an equivalent mutant — the group
            // braces come from `activeLocale`'s `named` flag, so flipping
            // `owner`'s changes no output and the strict gate cannot kill it.
            ..required = true
            ..type = refer('Object'),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'activeLocale'
            ..named = true
            ..type = TypeReference(
              (b) => b
                ..symbol = 'ZfaSignal<String>'
                ..isNullable = true,
            ),
        ),
      )
      ..initializers.add(
        Code(
          'activeLocale = activeLocale ?? '
          'ZfaSignal<String>(owner, ${_dartSingleQuoted(spec.defaultLocale)})',
        ),
      ),
  );

  Method _localeGetter() => Method(
    (m) => m
      ..name = 'locale'
      ..type = MethodType.getter
      ..returns = refer('String')
      ..annotations.add(refer('override'))
      ..body = Code('return activeLocale.value;'),
  );

  Method _setLocale() => Method(
    (m) => m
      ..name = 'setLocale'
      ..returns = refer('void')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'locale'
            ..type = refer('String'),
        ),
      )
      ..body = Code('activeLocale.value = locale;'),
  );
}
