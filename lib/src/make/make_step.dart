/// One atomic unit of work in a `zfa make` run.
///
/// A step names a plugin, the target it applies to (`entity:Product`), and the
/// spec payload that parameterises it. A chain is a `List<MakeStep>` — the same
/// shape `chain.yaml` parses — so the CLI, the MCP `zuraffa_make` tool and the
/// `build.yaml` builder all drive one representation (zuraffa_codegen#124).
library;

import 'dart:convert';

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
