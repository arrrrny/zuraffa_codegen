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
          Directive.import('package:intl/intl.dart'),
          Directive.import('strings.dart'),
        ])
        ..body.add(appStringsClass()),
    ),
  );

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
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

    final referenceKeys = _keys(await fs.read(base), base);
    final reasons = <String>[];
    for (final path in await _localeFiles(fs)) {
      if (path == base) continue;
      final keys = _keys(await fs.read(path), path);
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

  Set<String> _keys(String content, String path) {
    final decoded = jsonDecode(content);
    if (decoded is! Map) {
      throw FormatException('i18n: $path is not a JSON object');
    }
    return decoded.keys.cast<String>().toSet();
  }

  String _localeOf(String path) {
    final normalized = path.replaceAll('\\', '/');
    final name = normalized.split('/').last;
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
      return 'return Intl.plural(count, ${_namedArgs(message.plural!.cases)});';
    }
    if (message.gender != null) {
      return 'return Intl.gender(gender, ${_namedArgs(message.gender!.cases)});';
    }
    return 'return ${jsonEncode(message.value ?? '')};';
  }

  /// Renders [cases] as `Intl.plural` / `Intl.gender` named arguments.
  ///
  /// Each case becomes `name: 'text'`; a `{count}` placeholder in the text is
  /// interpolated to `${count}` so the selector value reaches the message.
  String _namedArgs(Map<String, String> cases) {
    final rendered = cases.entries
        .map((entry) {
          final text = entry.value.replaceAll('{count}', r'${count}');
          return '${entry.key}: ${jsonEncode(text)}';
        })
        .join(', ');
    return rendered.isEmpty ? '' : ' $rendered, ';
  }

  Constructor _constructor() => Constructor(
    (c) => c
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
          "ZfaSignal<String>('${spec.defaultLocale}')",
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
