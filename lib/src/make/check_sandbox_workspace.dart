part of 'check_sandbox.dart';

/// Copies the project's [name] manifest into [sandbox] when it exists.
///
/// A `path:` dependency or override is rewritten to an absolute path: read
/// verbatim from the sandbox, `../` points inside `.dart_tool/`, and pub
/// answers `No pubspec.yaml found for package …` instead of resolving the
/// package the project resolved (zuraffa_codegen#944). The lockfile is copied
/// as-is: its path entries carry a stale relative `description: {path: …}`
/// that pub re-resolves from the sandbox manifest, so the copy only pins the
/// versions the project already chose.
File? _copyManifest(String root, Directory sandbox, String name) {
  final source = File(p.join(root, name));
  if (!source.existsSync()) return null;
  final content = name == 'pubspec.lock'
      ? source.readAsStringSync()
      : _absolutePathDependencies(source.readAsStringSync(), root);
  return File(p.join(sandbox.path, name))..writeAsStringSync(content);
}

/// The manifest sections whose entries declare a dependency source.
const _dependencySections = {
  'dependencies',
  'dev_dependencies',
  'dependency_overrides',
};

/// [manifest]'s text with every relative `path:` dependency source resolved
/// against [projectRoot].
///
/// The rewrite is structural, never a bare `path:` line match: only the
/// `path:` entry of a dependency in one of [_dependencySections] is a source.
/// A plain `path: ^1.9.0` line constrains the `path` package, and rewriting it
/// textually produced `<root>/^1.9.0`, which pub rejects as an invalid version
/// constraint (zuraffa_codegen#944 review). The document's own text is kept
/// apart from the rewritten values, so comments and formatting survive.
String _absolutePathDependencies(String manifest, String projectRoot) {
  final YamlNode document;
  try {
    document = loadYamlNode(manifest);
  } on YamlException {
    return manifest;
  }
  if (document is! YamlMap) return manifest;
  final replacements = <({int start, int end, String text})>[];
  for (final section in _dependencySections) {
    final entries = document[section];
    if (entries is! YamlMap) continue;
    for (final source in entries.nodes.values) {
      if (source is! YamlMap) continue;
      final pathNode = source.nodes['path'];
      if (pathNode is! YamlScalar) continue;
      final raw = pathNode.value;
      if (raw is! String || raw.startsWith('file:') || p.isAbsolute(raw)) {
        continue;
      }
      final span = pathNode.span;
      final first = span.text.isEmpty ? '' : span.text[0];
      final quote = first == '"' || first == "'" ? first : '';
      final resolved = p.normalize(p.join(projectRoot, raw));
      replacements.add((
        start: span.start.offset,
        end: span.end.offset,
        text: '$quote$resolved$quote',
      ));
    }
  }
  var result = manifest;
  for (final replacement
      in replacements..sort((a, b) => b.start.compareTo(a.start))) {
    result = result.replaceRange(
      replacement.start,
      replacement.end,
      replacement.text,
    );
  }
  return result;
}

/// Materializes the workspace members [root] declares into [sandbox], at
/// their project-relative paths, so the staged root manifest names packages
/// that exist in the sandbox (zuraffa_codegen#2708).
///
/// The root manifest is copied verbatim apart from its path dependencies; its
/// `workspace:` list is not rewritten, so a member missing from the sandbox
/// leaves the staged workspace incomplete and the sandbox build answers
/// `No workspace packages matching <member>`. A member manifest gets the same
/// absolute-path rewrite the root manifest receives: a relative `path:`
/// inside the sandbox would resolve against the sandbox, not the project.
/// Member trees are copied without their own `.dart_tool` — the sandbox
/// resolves through the staged root manifest and the rewritten package config.
void _copyWorkspaceMembers(String root, Directory sandbox) {
  final pubspecFile = File(p.join(root, 'pubspec.yaml'));
  if (!pubspecFile.existsSync()) return;
  final YamlNode document;
  try {
    document = loadYamlNode(pubspecFile.readAsStringSync());
  } on YamlException {
    return;
  }
  if (document is! YamlMap) return;
  final members = document['workspace'];
  if (members is! YamlList) return;
  for (final entry in members) {
    if (entry is! String) continue;
    if (p.isAbsolute(entry)) continue; // workspace members are project-relative
    final source = Directory(p.join(root, entry));
    if (!File(p.join(source.path, 'pubspec.yaml')).existsSync()) continue;
    if (p.equals(p.canonicalize(source.path), p.canonicalize(root))) {
      continue; // the root is not its own member
    }
    _copyMemberTree(source, Directory(p.join(sandbox.path, entry)));
  }
}

/// Copies [source] into [target], rewriting every `pubspec.yaml` in the tree
/// against its own directory and skipping nested `.dart_tool` directories.
void _copyMemberTree(Directory source, Directory target) {
  target.createSync(recursive: true);
  for (final entity in source.listSync(recursive: false)) {
    final relative = p.relative(entity.path, from: source.path);
    if (entity is Directory) {
      if (p.basename(entity.path) == '.dart_tool') continue;
      _copyMemberTree(entity, Directory(p.join(target.path, relative)));
    } else if (entity is File) {
      final content = relative == 'pubspec.yaml'
          ? _absolutePathDependencies(entity.readAsStringSync(), source.path)
          : entity.readAsStringSync();
      File(p.join(target.path, relative)).writeAsStringSync(content);
    }
  }
}
