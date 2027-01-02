/// One atomic unit of work in a `zfa make` run.
///
/// A step names a plugin, the target it applies to (`entity:Product`), and the
/// spec payload that parameterises it. A chain is a `List<MakeStep>` — the same
/// shape `chain.yaml` parses — so the CLI, the MCP `zuraffa_make` tool and the
/// `build.yaml` builder all drive one representation (zuraffa_codegen#124).
library;

import 'dart:convert';

import '../core/transaction/file_operation.dart';

/// A single `plugin[:target] [--spec <payload>]` step.
class MakeStep {
  const MakeStep({required this.plugin, this.target, this.spec = const {}});

  /// The plugin id, as `zfa catalog --json` reports it (`entity`, `usecase`…).
  final String plugin;

  /// The named target the plugin applies to, e.g. `Product`.
  final String? target;

  /// The plugin-specific payload. Empty means "use the plugin's default spec".
  final Map<String, Object?> spec;

  /// `entity:Product` (or `entity` when untargeted) — the spelling a diagnostic
  /// and a `chain.yaml` entry both use.
  String get label => target == null ? plugin : '$plugin:$target';

  @override
  String toString() => 'MakeStep($label)';
}

/// The plugin ids a `zfa make` step may name.
///
/// The canonical spelling is `plugin:Target`. Consumers also document the
/// inverse positional spelling `Target plugin` (e.g.
/// `zfa make ResolveSellerForPriceCheck usecase`), so the CLI folds a bare
/// target with the following known plugin into one step. Kept in sync with the
/// dispatch in `plugin_from_step_wiring.dart`.
const kMakePluginIds = <String>{
  'entity',
  'repository',
  'usecase',
  'agent_tools',
  'browser_rpc',
  'state',
  'di',
  'package',
  'module',
  'platform',
  'datasource',
  'service',
  'provider',
  'mock',
  'cache',
  'sync',
  'sqlite',
  'strategy',
  'skeleton',
  'i18n',
  'route',
  'controller',
  'presenter',
  'view',
  'dynamic_ui',
  'test',
  'form',
  'skin',
  'theme',
  'tui',
  'dda.durable',
};

/// Parses a `plugin[:target]` token.
///
/// A token with more than one `:` is a grammar error, not something to guess
/// at: targets are Dart type names and never contain a colon.
MakeStep parseStepToken(String token) {
  if (token.isEmpty) {
    throw const FormatException('empty make step');
  }
  final parts = token.split(':');
  if (parts.length > 2) {
    throw FormatException(
      'malformed make step "$token" (expected plugin[:Target])',
    );
  }
  final plugin = parts.first;
  if (plugin.isEmpty) {
    throw FormatException('malformed make step "$token" (missing plugin id)');
  }
  final target = parts.length == 2 && parts[1].isNotEmpty ? parts[1] : null;
  return MakeStep(plugin: plugin, target: target);
}

/// Decodes a `--spec` value: inline JSON when it starts with `{`, otherwise a
/// file path is the caller's job (the CLI reads it before calling this).
Map<String, Object?> decodeInlineSpec(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('a make spec must be a JSON object');
  }
  return decoded;
}

/// What one `zfa make` run produced.
class MakeOutcome {
  const MakeOutcome({
    required this.exitCode,
    required this.lines,
    this.operations = const [],
    this.diagnostics = const [],
  });

  /// The exit code the CLI maps straight onto the process.
  final int exitCode;

  /// Human-readable report lines (empty under `--json`).
  final List<String> lines;

  /// The planned operations, in commit order.
  final List<FileOperation> operations;

  /// `info:`-grade notes: synthesized dependencies, empty plans.
  final List<String> diagnostics;
}

/// The remediation hint for a failed make, shared by the text and `--json`
/// paths so machine output carries the same fix line a human sees.
String makeFixLine({required bool check}) => check
    ? 'fix the emitter so the emitted slice compiles '
          '(zuraffa_codegen#121, #122, #123)'
    : 'inspect the errors above and re-run `zfa make --dry-run`';

/// Renders a [MakeOutcome] as the machine-readable `--json` payload.
String makeOutcomeJson(MakeOutcome outcome, {required bool check}) =>
    const JsonEncoder.withIndent('  ').convert({
      'success': outcome.exitCode == 0,
      'exitCode': outcome.exitCode,
      'operations': [
        for (final operation in outcome.operations) operation.path,
      ],
      'diagnostics': outcome.diagnostics,
      'report': outcome.lines,
      if (outcome.exitCode != 0) 'fix': makeFixLine(check: check),
    });
