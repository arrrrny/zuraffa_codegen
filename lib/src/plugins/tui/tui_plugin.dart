/// The TUI plugin (ZCG-010 / issue #44).
///
/// Emits a `package:zuraffa_tui` screen class via `code_builder` **without**
/// importing `nocterm` (or Flutter): the screen extends the package's
/// documented [Screen] base, carries its widget contract ids, and composes
/// them through the widget library `zuraffa_tui` re-exports. The generator
/// itself names no `nocterm` symbol (AGENTS.md rules 2, 6).
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One TUI screen the plugin emits.
class TuiScreen {
  /// Creates a screen named [name] over [widgets] contract ids.
  ///
  /// [outputDir] is the package-relative directory the screen is written to;
  /// it defaults to [defaultOutputDir].
  const TuiScreen({
    required this.name,
    this.widgets = const [],
    this.outputDir = defaultOutputDir,
  });

  /// The directory the screen is written to when the spec names none.
  static const String defaultOutputDir = 'lib/src/tui';

  /// The screen name, e.g. `'Dashboard'`; the class is `<name>Screen`.
  final String name;

  /// The widget contract ids the screen composes, e.g. `'label'`.
  final List<String> widgets;

  /// The package-relative directory the screen is written to.
  final String outputDir;
}

/// Emits a `zuraffa_tui` screen for one [TuiScreen].
class TuiPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [screen].
  TuiPlugin({required this.screen});

  /// The screen to emit.
  final TuiScreen screen;

  /// The `zuraffa_tui` package URI the emitted screen imports.
  static const String tuiUrl = SpecUrls.zuraffaTui;

  @override
  String get id => 'tui';

  @override
  String get name => 'TUI plugin (zuraffa_tui screen, no nochterm)';

  @override
  Set<Capability> get provides => const {Capability.ui};

  @override
  Set<Capability> get dependsOn => const {};

  /// The colocated file the plan writes.
  String get screenPath =>
      p.posix.join(screen.outputDir, '${snakeCase(screen.name)}_screen.dart');

  @override
  Future<GenerationPlan> plan(GenerationContext context) async =>
      GenerationPlan(
        operations: [FileOperation.create(path: screenPath, content: emit())],
      );

  /// The `const widgets` list the screen composes.
  Method widgetsMethod() => Method(
    (m) => m
      ..name = 'widgets'
      ..returns = TypeReference(
        (t) => t
          ..symbol = 'List'
          ..types.add(refer('String')),
      )
      ..body = literalConstList(screen.widgets.map(literalString).toList())
          .code,
  );

  /// The `build` override that renders the composed widgets.
  ///
  /// `zuraffa_tui` exports [Screen] but not the `nocterm` context and
  /// component types its `build` signature names. The override therefore
  /// widens the parameter to `Object?` (a supertype of the context it is
  /// called with) and narrows the return to the concrete `Column` widget the
  /// package re-exports: a valid override that keeps the emitted file
  /// analyzable with a single `zuraffa_tui` import, and mountable because the
  /// class extends [Screen].
  Method buildMethod() => Method(
    (m) => m
      ..name = 'build'
      ..annotations.add(refer('override'))
      ..returns = refer('Column')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'context'
            ..type = refer('Object?'),
        ),
      )
      ..body = refer('Column').call([], {
        'children': refer('widgets')
            .call([])
            .property('map')
            .call([refer('Text').property('new')])
            .property('toList')
            .call([]),
      }).code,
  );

  /// The `<name>Screen` class.
  Class screenClass() => Class(
    (b) => b
      ..name = '${screen.name}Screen'
      ..modifier = ClassModifier.final$
      ..extend = refer('Screen')
      ..docs.add(
        '/// A `zuraffa_tui` screen composing the widget contract ids.',
      )
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..named = true
                  ..toSuper = true,
              ),
            ),
        ),
      )
      ..methods.add(widgetsMethod())
      ..methods.add(buildMethod()),
  );

  /// Emits the screen as a standalone compilation unit.
  String emit() => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import(tuiUrl))
        ..body.add(screenClass()),
    ),
  );
}
