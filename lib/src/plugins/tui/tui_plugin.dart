/// The TUI plugin (ZCG-010 / issue #44).
///
/// Emits a `package:zuraffa_tui` screen class via `code_builder` **without**
/// importing `nocterm` (or Flutter): the screen is a plain Dart class carrying
/// its widget contract ids, and the emitted library imports `zuraffa_tui` so
/// the generated package binds to the TUI runtime at build time. The generator
/// itself names no `nocterm` symbol (AGENTS.md rules 2, 6).
library;

import 'package:code_builder/code_builder.dart';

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
  const TuiScreen({required this.name, this.widgets = const []});

  /// The screen name, e.g. `'Dashboard'`; the class is `<name>Screen`.
  final String name;

  /// The widget contract ids the screen composes, e.g. `'label'`.
  final List<String> widgets;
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
  String get screenPath => 'lib/src/tui/${snakeCase(screen.name)}_screen.dart';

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
      ..body = literalList(screen.widgets.map(literalString).toList()).code,
  );

  /// The `<name>Screen` class.
  Class screenClass() => Class(
    (b) => b
      ..name = '${screen.name}Screen'
      ..modifier = ClassModifier.final$
      ..methods.add(widgetsMethod()),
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
