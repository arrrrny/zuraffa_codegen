/// The `theme` plugin: emits the design-system theme surface (ZCG-010 /
/// issue #65).
///
/// Three files are planned for one [ThemeSpec]:
///
///  * `theme/zfa_theme_spec.dart` — a `@ZorphyValue` abstract root whose fields
///    are the design tokens (color / typography / spacing). zorphy generates the
///    concrete value class from the annotation, so the token set is the source
///    of truth, never a hand-maintained mirror.
///  * `domain/services/theme_service.dart` — the `ThemeService` interface: a
///    reactive mode, a high-contrast flag and a platform-brightness source, plus
///    the two override operations. Each override returns `Result<void,
///    AppFailure>` and takes the `ZfaContext` last (`ZFA006`), and the interface
///    lives under `domain/services/` (`ZFA002`).
///  * `data/providers/theme_providers.dart` — the two concrete providers the
///    issue names: `SystemThemeProvider` (follows the platform) and
///    `OverrideThemeProvider` (an explicit mode it clears). A concrete
///    `*Provider` must live under `data/providers/` (`ZFA002`).
///
/// Emission is 100% `package:code_builder` and deterministic; every written
/// file carries the generated header.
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
      _resultMethod('setOverride', [
        Parameter(
          (p) => p
            ..name = 'mode'
            ..type = refer('String'),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = _zfaContextRef(),
        ),
      ]),
      _resultMethod('clearOverride', [
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = _zfaContextRef(),
        ),
      ]),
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
    setOverrideBody: const Code('return const Ok<void, AppFailure>(null);'),
    clearOverrideBody: const Code('return const Ok<void, AppFailure>(null);'),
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
    setOverrideBody: const Code(
      '_mode = mode;\nreturn const Ok<void, AppFailure>(null);',
    ),
    clearOverrideBody: const Code(
      "_mode = 'system';\nreturn const Ok<void, AppFailure>(null);",
    ),
    blockOverrides: true,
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

  /// Emits the `ThemeService` contract on its own: the interface lives under
  /// `domain/services/` (`ZFA002`), so it is no longer colocated with the
  /// providers.
  String emitThemeService({String? coreVersion}) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import('../../theme/zfa_theme_spec.dart'))
        ..body.add(themeServiceInterface()),
    ),
    coreVersion: coreVersion,
  );

  /// Emits the two concrete providers as their own compilation unit under
  /// `data/providers/` (`ZFA002`): a concrete `*Provider` must live there,
  /// beside the `ThemeService` it implements.
  String emitThemeProviders({String? coreVersion}) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(
          Directive.import('../../domain/services/theme_service.dart'),
        )
        ..directives.add(Directive.import('../../theme/zfa_theme_spec.dart'))
        ..body.addAll([systemProvider(), overrideProvider()]),
    ),
    coreVersion: coreVersion,
  );

  /// The generated file header every file this plugin writes carries, so a
  /// consumer can tell generated output from hand-written source at a glance.
  static const String _generatedHeader =
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT';

  /// Wraps [content] for [path] as a [FileOperation] carrying the generated
  /// header — the generatedFileHeader rule for every emitted file.
  FileOperation generatedFile(String path, String content) =>
      FileOperation.create(
        path: path,
        content: '$_generatedHeader\n\n$content',
      );

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final coreVersion = context.lockedCoreVersion;
    final operations = <FileOperation>[
      generatedFile(
        'lib/src/theme/zfa_theme_spec.dart',
        emitThemeSpec(coreVersion: coreVersion),
      ),
      generatedFile(
        'lib/src/domain/services/theme_service.dart',
        emitThemeService(coreVersion: coreVersion),
      ),
      generatedFile(
        'lib/src/data/providers/theme_providers.dart',
        emitThemeProviders(coreVersion: coreVersion),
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
    required Code setOverrideBody,
    required Code clearOverrideBody,
    bool blockOverrides = false,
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
        _overrideResult(
          'setOverride',
          [
            Parameter(
              (p) => p
                ..name = 'mode'
                ..type = refer('String'),
            ),
            Parameter(
              (p) => p
                ..name = 'ctx'
                ..type = _zfaContextRef(),
            ),
          ],
          setOverrideBody,
          block: blockOverrides,
        ),
        _overrideResult(
          'clearOverride',
          [
            Parameter(
              (p) => p
                ..name = 'ctx'
                ..type = _zfaContextRef(),
            ),
          ],
          clearOverrideBody,
          block: blockOverrides,
        ),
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

  static Method _resultMethod(String name, List<Parameter> parameters) =>
      Method(
        (m) => m
          ..name = name
          ..returns = _resultOfVoid()
          ..requiredParameters.addAll(parameters),
      );

  static Method _overrideResult(
    String name,
    List<Parameter> parameters,
    Code body, {
    required bool block,
  }) => Method(
    (m) => m
      ..name = name
      ..returns = _resultOfVoid()
      ..requiredParameters.addAll(parameters)
      ..annotations.add(refer('override'))
      ..body = block ? Block.of([body]) : body,
  );

  static TypeReference _resultOfVoid() => TypeReference(
    (t) => t
      ..symbol = 'Result'
      ..types.addAll([
        refer('void'),
        refer('AppFailure', 'package:zuraffa_core/zuraffa_core.dart'),
      ]),
  );

  static Reference _zfaContextRef() =>
      refer('ZfaContext', 'package:zuraffa_core/zuraffa_core.dart');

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
