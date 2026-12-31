part of 'federated_plugin_audit.dart';

/// Parses [text] as a workflow mapping, or `null` when it is not one or does
/// not parse — the caller then fails closed.
YamlMap? _parseYamlMapping(String text) {
  try {
    final parsed = loadYaml(text);
    return parsed is YamlMap ? parsed : null;
  } on YamlException {
    return null;
  }
}

/// Every `uses:` reference under a parsed workflow [node], at any depth
/// (`jobs.*.uses` for reusable callers and `jobs.*.steps[].uses` for
/// actions). Comments are absent from the AST, so a commented-out `uses:`
/// never counts (#2086).
List<String> _usesRefs(dynamic node) {
  final refs = <String>[];
  if (node is YamlMap) {
    for (final entry in node.entries) {
      if (entry.key == 'uses' && entry.value is String) {
        refs.add(entry.value as String);
      } else {
        refs.addAll(_usesRefs(entry.value));
      }
    }
  } else if (node is YamlList) {
    for (final item in node) {
      refs.addAll(_usesRefs(item));
    }
  }
  return refs;
}

/// Whether the parsed workflow [node] sets `mode: diff` anywhere — the
/// mutation gate's diff-mode switch, read from the AST so a commented-out
/// `# mode: diff` does not satisfy it (#2086).
bool _hasModeDiff(dynamic node) {
  if (node is YamlMap) {
    for (final entry in node.entries) {
      final value = entry.value;
      if (entry.key == 'mode' && value is String && value == 'diff') {
        return true;
      }
      if (_hasModeDiff(value)) return true;
    }
  } else if (node is YamlList) {
    for (final item in node) {
      if (_hasModeDiff(item)) return true;
    }
  }
  return false;
}

/// Whether [source] participates in the workspace's platform contract: it
/// imports the platform interface package, names one of the contract types
/// that package declares (`SharePlatform`, `SharePlatformFailure`), or names
/// a v8 platform port (`ZuraffaAgentPlatformPort`). Only a module that owns
/// the contract has a platform lifecycle to dispose.
bool _ownsPlatform(_Workspace workspace, String source) {
  if (_platformImport(workspace).hasMatch(_code(source, keepStrings: true))) {
    return true;
  }
  final code = _code(source);
  if (_platformPort.hasMatch(code)) return true;
  return _platformContractNames(workspace)
      .any((name) => RegExp('\\b${RegExp.escape(name)}\\w*').hasMatch(code));
}

/// The import (or export) of the workspace's platform interface package.
RegExp _platformImport(_Workspace workspace) => RegExp(
  '^\\s*(?:import|export)\\s+[\'"]package:'
  '${RegExp.escape(workspace.pluginName)}_platform_interface/',
  multiLine: true,
);

/// The platform contract type names the interface package itself declares
/// (`SharePlatform`, `SharePlatformFailure`, `FakeSharePlatform`), read from
/// its own sources. A module naming one of them owns the contract; a module
/// naming an unrelated SDK type (`TargetPlatform`, `PlatformException`) does
/// not.
Set<String> _platformContractNames(_Workspace workspace) {
  final directory =
      workspace.members['${workspace.pluginName}_platform_interface'];
  if (directory == null) return const {};
  return {
    for (final source in _dartSources(p.join(directory, 'lib')))
      for (final match in _declaredType.allMatches(_code(source)))
        if (!match.group(1)!.startsWith('_') &&
            match.group(1)!.contains('Platform'))
          match.group(1)!,
  };
}

final RegExp _declaredType = RegExp(
  r'\b(?:abstract\s+|base\s+|final\s+|sealed\s+|interface\s+)*'
  r'(?:class|mixin|enum|typedef|extension\s+type)\s+([A-Za-z_]\w*)',
);

/// A platform contract port (`ZfaPlatformPort`, `ZuraffaAgentPlatformPort`):
/// the v8 kernel shape no unrelated SDK type uses.
final RegExp _platformPort = RegExp(r'\b[A-Z]\w*PlatformPort\b');

/// [source] with comments removed, and string literals blanked unless
/// [keepStrings] is set. Contract checks read code, never prose: a comment
/// or a message naming `PlatformException` must not count as naming the
/// platform contract.
String _code(String source, {bool keepStrings = false}) {
  final chunks = <String>[];
  var index = 0;
  while (index < source.length) {
    final char = source[index];
    if (char == '/' && source.startsWith('//', index)) {
      final end = source.indexOf('\n', index);
      index = end < 0 ? source.length : end;
      continue;
    }
    if (char == '/' && source.startsWith('/*', index)) {
      final end = source.indexOf('*/', index + 2);
      index = end < 0 ? source.length : end + 2;
      chunks.add(' ');
      continue;
    }
    if (char == "'" || char == '"') {
      final start = index;
      final raw = index > 0 && source[index - 1] == 'r';
      final triple = source.startsWith(char + char + char, index);
      final delimiter = triple ? char + char + char : char;
      var cursor = index + delimiter.length;
      while (cursor < source.length) {
        if (!raw && source[cursor] == r'\') {
          cursor += 2;
          continue;
        }
        if (source.startsWith(delimiter, cursor)) {
          cursor += delimiter.length;
          break;
        }
        cursor++;
      }
      index = cursor > source.length ? source.length : cursor;
      chunks.add(keepStrings ? source.substring(start, index) : ' ');
      continue;
    }
    chunks.add(char);
    index++;
  }
  return chunks.join();
}

/// Whether [constraint] allows any version of major [major]: a pin on the
/// major line (`^7.1.0`, `7.1.0`, `>=7.0.0`) or a range reaching it
/// (`>=6.0.0 <8.0.0`). Open ends and unions recurse on their parts;
/// unparseable constraints are not version pins.
bool _pinsMajor(String constraint, int major) {
  final trimmed = constraint.trim();
  if (trimmed.isEmpty) return false;
  try {
    return _allowsMajor(VersionConstraint.parse(trimmed), major);
  } on FormatException {
    return false;
  }
}

/// Whether the parsed [constraint] includes a version whose major is
/// [major], walking ranges and unions so a caret above the line's first
/// version (`^7.1.0`) and a spanning range (`>=6.0.0 <8.0.0`) are both
/// caught, while an exclusive bound on the line (`<8.0.0` for v8) is not.
bool _allowsMajor(VersionConstraint constraint, int major) {
  if (constraint.isAny) return true;
  if (constraint is VersionUnion) {
    return constraint.ranges.any((range) => _allowsMajor(range, major));
  }
  if (constraint is! VersionRange) return false; // empty: allows nothing
  final min = constraint.min;
  final max = constraint.max;
  if (min != null && min.major == major) return true;
  if (max != null && max.major == major && constraint.includeMax) return true;
  if (min != null && min.major > major) return false; // starts above the line
  if (max != null && max.major < major) return false; // ends below the line
  if (min == null || max == null) {
    if (max != null && max.major == major && !constraint.includeMax) {
      return min != null && (min.major < major || min < max);
    }
    return true; // an open end reaches the line
  }
  return min.major < major && max.major > major; // bounded span across it
}

/// The platform token in [member] (`share_android` → `android`), or `null`
/// when [member] is not an implementation of [plugin].
String? _platformOf(String plugin, String member) {
  final prefix = '${plugin}_';
  if (!member.startsWith(prefix)) return null;
  final suffix = member.substring(prefix.length);
  return FederatedPlatform.values.any((platform) => platform.wireName == suffix)
      ? suffix
      : null;
}

/// Every Dart source under [directory], sorted, as raw text. Bounded to the
/// package's own `lib/` tree.
List<String> _dartSources(String directory) {
  final dir = Directory(directory);
  if (!dir.existsSync()) return const [];
  final files =
      dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [for (final file in files) file.readAsStringSync()];
}

String _relative(String root, String path) =>
    p.relative(path, from: root).replaceAll(r'\', '/');
