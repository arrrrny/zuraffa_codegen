/// The `theme` plugin: emits the design-system theme surface (ZCG-010 /
/// issue #65).
///
/// Two colocated files are planned for one [ThemeSpec]:
///
///  * `zfa_theme_spec.dart` — a `@ZorphyValue` abstract root whose fields are
///    the design tokens (color / typography / spacing). zorphy generates the
///    concrete value class from the annotation, so the token set is the source
///    of truth, never a hand-maintained mirror.
///  * `theme_service.dart` — an `abstract interface class ThemeService` with a
///    reactive `mode`, a `highContrast` flag and a `platformBrightness` source,
///    plus the two providers the issue names: `SystemThemeProvider` (follows
///    the platform) and `OverrideThemeProvider` (an explicit mode it clears).
///
/// Emission is 100% `package:code_builder` and deterministic.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/theme_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the design-system theme spec and service for one [ThemeSpec].
class ThemePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [spec].
  ThemePlugin({required this.spec});

  /// The design system to emit.
  final ThemeSpec spec;

  @override
  String get id => 'theme';

  @override
  String get name =>
      'Theme plugin (ZfaThemeSpec tokens + reactive ThemeService)';

  @override
  Set<Capability> get provides => const {Capability.theme};

  @override
  Set<Capability> get dependsOn => const {};

  /// The `@ZorphyValue` abstract root: one `final` field per design token and a
  /// positional field-formal constructor zorphy turns into the concrete class.
  Class themeSpecClass() => Class(
    (b) => b
      ..name = '\$ZfaThemeSpec'
      ..abstract = true
      ..annotations.add(
        refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
      )
      ..constructors.add(_valueConstructor())
      ..fields.addAll([
        for (final token in spec.tokens)
          Field(
            (f) => f
              ..name = token.name
              ..type = refer(token.type)
              ..modifier = FieldModifier.final$,
          ),
      ]),
  );

  /// The `abstract interface class ThemeService` contract.
  Class themeServiceInterface() => CodeBuilderFactory.buildClass(
    name: 'ThemeService',
    abstract: true,
    modifier: ClassModifier.interface,
    methods: [
      _getter('spec', refer('ZfaThemeSpec')),
      _getter('mode', refer('String')),
      _getter('highContrast', refer('bool')),
      _getter('platformBrightness', _streamOf(refer('String'))),
      _voidMethod('setOverride', [
        Parameter(
          (p) => p
            ..name = 'mode'
            ..type = refer('String'),
        ),
      ]),
      _voidMethod('clearOverride', const []),
    ],
  );

  /// The `SystemThemeProvider`: follows the injected platform-brightness source.
  Class systemProvider() => _provider(
    name: 'SystemThemeProvider',
    docs: [
      '/// Follows the injected platform-brightness source.',
      '///',
      '/// Overrides are ignored by design: the system provider has no explicit',
      '/// mode of its own, so [setOverride] and [clearOverride] are no-ops.',
    ],
    fields: [
      _finalField('_spec', refer('ZfaThemeSpec')),
      _finalField('_platformBrightness', _streamOf(refer('String'))),
    ],
    getters: [
      _typedGetter('spec', refer('ZfaThemeSpec'), 'return _spec;'),
      _typedGetter('mode', refer('String'), "return 'system';"),
      _typedGetter(
        'highContrast',
        refer('bool'),
        'return false;',
        docs: [
          '/// Placeholder: high-contrast tokens are not yet wired from the',
          '/// ThemeSpec (follow-up to #65).',
        ],
      ),
      _typedGetter(
        'platformBrightness',
        _streamOf(refer('String')),
        'return _platformBrightness;',
      ),
    ],
    setOverride: '',
    clearOverride: '',
  );

  /// The `OverrideThemeProvider`: holds an explicit mode and clears it to system.
  Class overrideProvider() => _provider(
    name: 'OverrideThemeProvider',
    docs: [
      '/// Holds an explicit mode override and clears it back to `system`.',
    ],
    fields: [
      _finalField('_spec', refer('ZfaThemeSpec')),
      Field(
        (f) => f
          ..name = '_mode'
          ..type = refer('String'),
      ),
    ],
    getters: [
      _typedGetter('spec', refer('ZfaThemeSpec'), 'return _spec;'),
      _typedGetter('mode', refer('String'), 'return _mode;'),
      _typedGetter(
        'highContrast',
        refer('bool'),
        'return false;',
        docs: [
          '/// Placeholder: high-contrast tokens are not yet wired from the',
          '/// ThemeSpec (follow-up to #65).',
        ],
      ),
      _typedGetter(
        'platformBrightness',
        _streamOf(refer('String')),
        'return Stream<String>.empty();',
        docs: [
          '/// Placeholder: the override provider has no platform source, so it',
          '/// emits an empty stream (follow-up to #65).',
        ],
      ),
    ],
    setOverride: '_mode = mode;',
    clearOverride: "_mode = 'system';",
  );

  /// Emits the `@ZorphyValue` theme spec as a standalone compilation unit.
  String emitThemeSpec({String? coreVersion}) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        // The `@ZorphyValue` root's concrete sibling is generated into the
        // colocated part; without the directive zorphy has nowhere to write it
        // and the emitted library references a class that does not exist.
        ..directives.add(Directive.part('zfa_theme_spec.zorphy.dart'))
        ..body.add(themeSpecClass()),
    ),
    coreVersion: coreVersion,
  );

  /// Emits the `ThemeService` contract and its two providers.
  String emitThemeService({String? coreVersion}) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import('zfa_theme_spec.dart'))
        ..body.addAll([
          themeServiceInterface(),
          systemProvider(),
          overrideProvider(),
        ]),
    ),
    coreVersion: coreVersion,
  );

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final coreVersion = context.lockedCoreVersion;
    final operations = <FileOperation>[
      FileOperation.create(
        path: 'lib/src/theme/zfa_theme_spec.dart',
        content: emitThemeSpec(coreVersion: coreVersion),
      ),
      FileOperation.create(
        path: 'lib/src/theme/theme_service.dart',
        content: emitThemeService(coreVersion: coreVersion),
      ),
    ];
    return GenerationPlan(operations: operations);
  }

  Constructor _valueConstructor() => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        for (final token in spec.tokens)
          Parameter(
            (p) => p
              ..name = token.name
              ..toThis = true,
          ),
      ]),
  );

  Class _provider({
    required String name,
    List<String> docs = const [],
    required List<Field> fields,
    required List<Method> getters,
    required String setOverride,
    required String clearOverride,
  }) => Class(
    (b) => b
      ..name = name
      ..modifier = ClassModifier.final$
      ..docs.addAll(docs)
      ..implements.add(refer('ThemeService'))
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.addAll([
              for (final field in fields)
                Parameter(
                  (p) => p
                    ..name = field.name
                    ..toThis = true,
                ),
            ]),
        ),
      )
      ..fields.addAll(fields)
      ..methods.addAll([
        ...getters,
        _overrideVoid('setOverride', [
          Parameter(
            (p) => p
              ..name = 'mode'
              ..type = refer('String'),
          ),
        ], setOverride),
        _overrideVoid('clearOverride', const [], clearOverride),
      ]),
  );

  static Method _getter(String name, Reference returns) => Method(
    (m) => m
      ..name = name
      ..type = MethodType.getter
      ..returns = returns,
  );

  static Method _typedGetter(
    String name,
    Reference returns,
    String body, {
    List<String> docs = const [],
  }) => Method(
    (m) => m
      ..name = name
      ..type = MethodType.getter
      ..returns = returns
      ..docs.addAll(docs)
      ..annotations.add(refer('override'))
      ..body = Code(body),
  );

  static Method _voidMethod(String name, List<Parameter> parameters) => Method(
    (m) => m
      ..name = name
      ..returns = refer('void')
      ..requiredParameters.addAll(parameters),
  );

  static Method _overrideVoid(
    String name,
    List<Parameter> parameters,
    String body,
  ) => Method(
    (m) => m
      ..name = name
      ..returns = refer('void')
      ..requiredParameters.addAll(parameters)
      ..annotations.add(refer('override'))
      ..body = Code(body),
  );

  static Field _finalField(String name, Reference type) => Field(
    (b) => b
      ..name = name
      ..type = type
      ..modifier = FieldModifier.final$,
  );

  static TypeReference _streamOf(Reference inner) => TypeReference(
    (b) => b
      ..symbol = 'Stream'
      ..types.add(inner),
  );
}
