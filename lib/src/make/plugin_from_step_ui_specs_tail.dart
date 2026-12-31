part of 'plugin_from_step.dart';

/// The value/kebab/output-dir builders, split out of this module so every
/// hand-written module stays under the 500-line ceiling (module-size gate).
String _kebab(String name) => snakeCase(name).replaceAll('_', '-');

/// The archetype specs one `entity:` step emits.
///
/// The step itself is the hierarchy ROOT; an optional `hierarchy` list adds
/// branches (each `implements` a node by name) that share the root's output
/// path unless they override it. A `value` root emits `@ZorphyValue` with its
/// `discriminator` / `explicitSubTypes` instead of `@ZorphyEntity` (#306).

/// The `zuraffa_tui` screen one `tui:` step declares.
///
/// The target names the screen; `widgets` is the widget contract id list the
/// emitted screen composes, and `outputDir` moves the scaffold out of
/// `lib/src/tui` when the consumer keeps its screens elsewhere (#1252).
TuiScreen _tuiScreen(MakeStep step) {
  return TuiScreen(
    name: _requireTarget(step),
    widgets: _stringList(step.spec['widgets']),
    outputDir: _tuiOutputDir(step),
  );
}

/// The package-relative screen directory a `tui:` step declares, or the
/// default `lib/src/tui`.
String _tuiOutputDir(MakeStep step) {
  final raw = step.spec['outputDir'];
  if (raw == null) return TuiScreen.defaultOutputDir;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has outputDir that is not a string',
    );
  }
  return _relativePath(step, 'outputDir', raw);
}
