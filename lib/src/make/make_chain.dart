/// `chain.yaml` parsing for `zfa make --from chain.yaml` (issue #131 / L2-004).
///
/// A chain file is the replayable, on-disk form of a make run: it parses to the
/// same [MakeStep] list the CLI assembles from `--then`, so
/// `zfa make --all --from chain.yaml` reproduces exactly the tree `zfa init`
/// seeded. The grammar is a `steps:` list whose entries are either a
/// `plugin[:Target]` token or a map carrying that token plus an inline `spec`.
library;

import 'dart:io';

import 'package:yaml/yaml.dart';

import 'make_step.dart';

/// Parses [text] (a `chain.yaml` document) into the make steps it declares.
///
/// Throws [FormatException] — the CLI maps it onto exit `2` — for a document
/// with no `steps` list or an empty one, because an empty chain is a usage
/// error, never a quiet success.
List<MakeStep> parseChainYaml(String text) {
  final Object? decoded;
  try {
    decoded = loadYaml(text);
  } on YamlException catch (error) {
    throw FormatException('invalid chain.yaml: ${error.message}');
  }
  if (decoded is! Map) {
    throw const FormatException(
      'chain.yaml must be a mapping with a steps list',
    );
  }
  final stepsNode = decoded['steps'];
  if (stepsNode is! List) {
    throw const FormatException(
      'chain.yaml has no steps list (expected `steps:\\n  - entity:Workout`)',
    );
  }
  if (stepsNode.isEmpty) {
    throw const FormatException('chain.yaml declares no steps');
  }
  final steps = <MakeStep>[
    for (final entry in stepsNode) _stepFromEntry(entry),
  ];
  return steps;
}

/// Reads and parses the chain file at [file].
List<MakeStep> parseChainFile(File file) {
  final String text;
  try {
    text = file.readAsStringSync();
  } on FileSystemException catch (error) {
    throw FormatException('cannot read chain file ${file.path}: $error');
  }
  return parseChainYaml(text);
}

MakeStep _stepFromEntry(Object? entry) {
  if (entry is String) return parseStepToken(entry);
  if (entry is Map) {
    final token = entry['step'];
    if (token is! String) {
      throw const FormatException(
        'a chain step with a spec must name it as `- step: plugin:Target`',
      );
    }
    final step = parseStepToken(token);
    final spec = entry['spec'];
    if (spec == null) return step;
    if (spec is! Map) {
      throw const FormatException('a chain step `spec` must be a mapping');
    }
    return MakeStep(
      plugin: step.plugin,
      target: step.target,
      spec: _plainMap(spec),
    );
  }
  throw FormatException(
    'malformed chain step (expected `plugin:Target` or `- step: plugin:Target`)',
  );
}

Map<String, Object?> _plainMap(Map<Object?, Object?> source) {
  final result = <String, Object?>{};
  for (final entry in source.entries) {
    result['${entry.key}'] = _plainValue(entry.value);
  }
  return result;
}

Object? _plainValue(Object? value) {
  if (value is Map) return _plainMap(value);
  if (value is List) return [for (final item in value) _plainValue(item)];
  return value;
}
