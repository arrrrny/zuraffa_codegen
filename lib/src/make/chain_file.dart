/// A saved `make` chain — `chain.yaml` as data, not a new format.
///
/// `zfa make --all --from chain.yaml` parses the file into the same
/// `List<MakeStep>` the CLI builds from `--then`, so a checked-in chain and a
/// one-off command line drive one representation (zuraffa_codegen#124). The
/// serializer is canonical: re-emitting a parsed chain reproduces a *canonical*
/// file byte-for-byte, which is what makes a canonical chain a determinism gate.
/// A hand-written chain with non-canonical spacing does not round-trip — parse
/// then re-emit it once to canonicalize.
library;

import 'dart:convert';

import 'package:yaml/yaml.dart';

import '../cli/cli_runner.dart';
import 'make_step.dart';

/// Parses a `chain.yaml` document into its steps.
///
/// The canonical shape is a top-level `steps:` list whose entries carry
/// `plugin`, an optional `target`, and an optional inline-JSON `spec`:
///
/// ```yaml
/// steps:
///   - plugin: entity
///     target: Product
///   - plugin: usecase
///     target: UpdateProduct
///     spec: {"outputType": "Product"}
/// ```
List<MakeStep> parseChainYaml(String text) {
  final Object? decoded;
  try {
    decoded = loadYaml(text);
  } on YamlException catch (error) {
    throw CliUsageException('invalid chain.yaml: $error');
  }
  if (decoded is! Map) {
    throw CliUsageException('chain.yaml must be a mapping with a "steps" list');
  }
  final rawSteps = decoded['steps'];
  if (rawSteps is! List) {
    throw CliUsageException('chain.yaml must have a "steps" list');
  }
  final steps = <MakeStep>[];
  for (final raw in rawSteps) {
    if (raw is! Map) {
      throw CliUsageException('each chain step must be a mapping');
    }
    final plugin = raw['plugin'];
    if (plugin is! String || plugin.isEmpty) {
      throw CliUsageException('a chain step is missing a "plugin" id');
    }
    final target = raw['target'];
    if (target is! String && target != null) {
      throw CliUsageException('a chain step "target" must be a string');
    }
    final spec = _specOf(raw['spec']);
    steps.add(
      MakeStep(
        plugin: plugin,
        target: target is String && target.isNotEmpty ? target : null,
        spec: spec,
      ),
    );
  }
  if (steps.isEmpty) {
    throw CliUsageException('chain.yaml declares no steps');
  }
  return steps;
}

/// Canonical `chain.yaml` for [steps] — re-parsing it yields the same steps,
/// and a *canonical* file round-trips byte-for-byte. A file written with
/// non-canonical spacing does not (re-emitting always uses compact JSON); parse
/// and re-emit once to canonicalize it.
String chainToYaml(List<MakeStep> steps) {
  final lines = <String>['steps:'];
  for (final step in steps) {
    lines.add('  - plugin: ${step.plugin}');
    if (step.target != null) lines.add('    target: ${step.target}');
    if (step.spec.isNotEmpty) lines.add('    spec: ${jsonEncode(step.spec)}');
  }
  return lines.join('\n');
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
    throw CliUsageException('a chain step "spec" must be a JSON object');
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
