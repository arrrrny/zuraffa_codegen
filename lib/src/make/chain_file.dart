/// A saved `make` chain — `chain.yaml` as data, not a new format.
///
/// `zfa make --all --from chain.yaml` parses the file into the same
/// `List<MakeStep>` the CLI builds from `--then`, so a checked-in chain and a
/// one-off command line drive one representation (zuraffa_codegen#124). The
/// serializer is canonical: re-emitting a parsed chain reproduces a *canonical*
/// file byte-for-byte, which is what makes a canonical chain a determinism gate.
/// A hand-written chain with non-canonical spacing does not round-trip — parse
/// then re-emit it once to canonicalize.
///
/// This is the single canonical parser (issue #2045): it accepts every
/// `chain.yaml` shape — string tokens (`entity:Workout`), `plugin`/`target`/
/// `spec` maps, and the `step: 'plugin:Target'` shorthand maps — and rejects
/// unknown keys, a mix of `plugin` + `step`, and an empty `target: ""`.
/// `make_chain.dart` is a thin adapter over it that keeps the `FormatException`
/// contract the CLI commands catch.
library;

import 'dart:convert';

import 'package:yaml/yaml.dart';

import '../cli/cli_runner.dart';
import 'make_step.dart';

/// The one message for a step entry that is neither a token nor a map.
const String _malformedStepMessage =
    'malformed chain step (expected `plugin:Target` or `- step: plugin:Target`)';

/// Parses a `chain.yaml` document into its steps.
///
/// The canonical shape is a top-level `steps:` list whose entries are either a
/// string token `plugin[:Target]`, a `{plugin, target?, spec?}` map, or a
/// `{step: 'plugin:Target', spec?}` shorthand map:
///
/// ```yaml
/// steps:
///   - plugin: entity
///     target: Product
///   - entity:Workout
///   - step: usecase:UpdateProduct
///     spec: {"outputType": "Product"}
/// ```
///
/// Unknown keys, a map mixing `plugin` and `step`, and `target: ""` are usage
/// errors ([CliUsageException]), never silently ignored.
List<MakeStep> parseChainYaml(String text) {
  final Object? decoded;
  try {
    decoded = loadYaml(text);
  } on YamlException catch (error) {
    throw CliUsageException('invalid chain.yaml: $error');
  }
  if (decoded is! Map) {
    throw CliUsageException('chain.yaml must be a mapping with a steps list');
  }
  final rawSteps = decoded['steps'];
  if (rawSteps is! List) {
    throw CliUsageException(
      'chain.yaml has no steps list (expected `steps:\\n  - entity:Workout`)',
    );
  }
  if (rawSteps.isEmpty) {
    throw CliUsageException('chain.yaml declares no steps');
  }
  final steps = <MakeStep>[];
  for (final raw in rawSteps) {
    steps.add(_stepFromEntry(raw));
  }
  return steps;
}

/// Canonical `chain.yaml` for [steps] — re-parsing it yields the same steps,
/// and a *canonical* file round-trips byte-for-byte. The output terminates with
/// a trailing newline and quotes any `plugin`/`target` that is not a plain YAML
/// scalar, so the canonical form is unambiguous and re-parsable.
String chainToYaml(List<MakeStep> steps) {
  final lines = <String>['steps:'];
  for (final step in steps) {
    lines.add('  - plugin: ${_yamlScalar(step.plugin)}');
    final target = step.target;
    if (target != null) lines.add('    target: ${_yamlScalar(target)}');
    if (step.spec.isNotEmpty) lines.add('    spec: ${jsonEncode(step.spec)}');
  }
  return '${lines.join('\n')}\n';
}

/// Emits [value] as a plain YAML scalar when it is unambiguous, else as a
/// double-quoted (JSON) scalar that round-trips to the identical string.
String _yamlScalar(String value) =>
    _isPlainSafe(value) ? value : jsonEncode(value);

/// A plain-safe YAML scalar: a non-empty run of identifier characters with no
/// whitespace or YAML indicators, and one YAML does not coerce to a non-string
/// scalar (number/bool/null forms such as `123`, `true`, `null`), so it parses
/// back to the same string bare.
bool _isPlainSafe(String value) {
  if (value.isEmpty) return false;
  for (final code in value.codeUnits) {
    final isAlpha =
        (code >= 0x41 && code <= 0x5A) || (code >= 0x61 && code <= 0x7A);
    final isDigit = code >= 0x30 && code <= 0x39;
    final isPlain =
        isAlpha || isDigit || code == 0x5F /* _ */ || code == 0x2D /* - */;
    if (!isPlain) return false;
  }
  // A plain-looking string `dart:yaml` would coerce to a non-string scalar
  // when written bare (e.g. `123` → int, `true` → bool, `null` → null) must
  // be quoted, or the emitted form does not re-parse to the same string.
  return !_yamlCoercesToNonString(value);
}

/// Whether the bare scalar [value] re-parses to a non-`String` under
/// `dart:yaml` — the coercion that would silently change or lose the value.
bool _yamlCoercesToNonString(String value) {
  try {
    return loadYaml(value) is! String;
  } on YamlException {
    // Not a plain scalar after all — quoting is the safe form either way.
    return true;
  }
}

MakeStep _stepFromEntry(Object? entry) {
  if (entry is String) return parseStepToken(entry);
  if (entry is! Map) {
    throw CliUsageException(_malformedStepMessage);
  }
  final keys = entry.keys.map((key) => '$key').toSet();
  final hasPlugin = keys.contains('plugin');
  final hasStep = keys.contains('step');
  final hasSpec = keys.contains('spec');

  if (hasPlugin && hasStep) {
    throw CliUsageException(
      'a chain step must not mix "plugin" and "step" keys',
    );
  }

  if (hasPlugin) {
    _rejectUnknownKeys(keys, const {'plugin', 'target', 'spec'});
    final plugin = entry['plugin'];
    if (plugin is! String || plugin.isEmpty) {
      throw CliUsageException('a chain step is missing a "plugin" id');
    }
    final rawTarget = entry['target'];
    String? target;
    if (rawTarget != null) {
      if (rawTarget is! String || rawTarget.isEmpty) {
        throw CliUsageException(
          'a chain step "target" must be a non-empty string',
        );
      }
      target = rawTarget;
    }
    return MakeStep(
      plugin: plugin,
      target: target,
      spec: _specOf(entry['spec']),
    );
  }

  if (hasStep) {
    _rejectUnknownKeys(keys, const {'step', 'spec'});
    final token = entry['step'];
    if (token is! String) {
      throw CliUsageException(
        'a chain step with a spec must name it as `- step: plugin:Target`',
      );
    }
    final step = parseStepToken(token);
    return MakeStep(
      plugin: step.plugin,
      target: step.target,
      spec: _specOf(entry['spec']),
    );
  }

  if (hasSpec) {
    throw CliUsageException(
      'a chain step with a spec must name it as `- step: plugin:Target`',
    );
  }

  throw CliUsageException(_malformedStepMessage);
}

void _rejectUnknownKeys(Set<String> keys, Set<String> allowed) {
  for (final key in keys) {
    if (!allowed.contains(key)) {
      throw CliUsageException(
        'a chain step has an unknown key "$key" (allowed: ${allowed.join(', ')})',
      );
    }
  }
}

Map<String, Object?> _specOf(Object? raw) {
  if (raw == null) return const {};
  final Object? decoded;
  if (raw is String) {
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (error) {
      throw CliUsageException(
        'a chain step "spec" must be inline JSON: $error',
      );
    }
  } else {
    decoded = raw;
  }
  if (decoded is! Map) {
    throw CliUsageException('a chain step `spec` must be a mapping');
  }
  return {
    for (final entry in decoded.entries) '${entry.key}': _jsonSafe(entry.value),
  };
}

Object? _jsonSafe(Object? value) {
  if (value is Map) {
    return {
      for (final entry in value.entries) '${entry.key}': _jsonSafe(entry.value),
    };
  }
  if (value is List) return [for (final item in value) _jsonSafe(item)];
  return value;
}
