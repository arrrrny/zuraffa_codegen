/// The federated workspace discovered at an audit root, kept in a part of
/// `federated_plugin_audit.dart` so the audit stays under the module ceiling
/// while discovery keeps its private, library-scoped surface.
part of 'federated_plugin_audit.dart';

/// The federated workspace discovered at a root.
final class _Workspace {
  const _Workspace({
    required this.root,
    required this.pluginName,
    required this.members,
    required this.pubspecs,
  });

  final String root;
  final String pluginName;

  /// Package name → absolute directory.
  final Map<String, String> members;

  /// Package name → parsed pubspec.
  final Map<String, YamlMap> pubspecs;

  /// The app-facing package directory: the `<pluginName>` workspace member
  /// when one exists under `packages/`, else the audit root itself when its
  /// own package is named `<pluginName>` (the fleet federated layout).
  String? get appFacingDirectory {
    final member = members[pluginName];
    if (member != null) return member;
    return _readPubspec(p.join(root, 'pubspec.yaml'))?['name'] == pluginName
        ? root
        : null;
  }

  /// The app-facing package pubspec, or `null` when no package is named
  /// `<pluginName>`.
  YamlMap? get appFacingPubspec {
    final directory = appFacingDirectory;
    if (directory == null) return null;
    return pubspecs[pluginName] ??
        _readPubspec(p.join(directory, 'pubspec.yaml'));
  }

  static _Workspace? discover(String root) {
    final declared = _workspaceMembers(root);
    final members = Map<String, String>.of(
      declared.isNotEmpty ? declared : _directoryMembers(root),
    );
    // The workspace root is a package like any other, but `pub` rejects it as
    // a `workspace:` entry ("workspace members must be subdirectories"), so
    // it can only ever be a member by discovery. Include it whenever its
    // pubspec is readable so member-scoped audits see it too.
    final rootName = _readPubspec(p.join(root, 'pubspec.yaml'))?['name'];
    if (rootName is String) members.putIfAbsent(rootName, () => root);
    if (members.isEmpty) return null;
    final interfaces =
        members.keys
            .where((name) => name.endsWith('_platform_interface'))
            .toList()
          ..sort();
    // A workspace whose interface package is misnamed (`_platform` instead of
    // `_platform_interface`) is still recognized, so the naming disagreement is
    // reportable instead of silently read as "not a federated workspace".
    final misnamed = interfaces.isEmpty
        ? (members.keys.where((name) => name.endsWith('_platform')).toList()
            ..sort())
        : const <String>[];
    final candidates = interfaces.isEmpty ? misnamed : interfaces;
    if (candidates.isEmpty) return null;
    final suffix = interfaces.isEmpty ? '_platform' : '_platform_interface';
    final pluginName = candidates.first.substring(
      0,
      candidates.first.length - suffix.length,
    );
    final pubspecs = <String, YamlMap>{};
    for (final entry in members.entries) {
      final pubspec = _readPubspec(p.join(entry.value, 'pubspec.yaml'));
      if (pubspec != null) pubspecs[entry.key] = pubspec;
    }
    return _Workspace(
      root: root,
      pluginName: pluginName,
      members: members,
      pubspecs: pubspecs,
    );
  }

  /// Members declared by the root pubspec's `workspace:`.
  static Map<String, String> _workspaceMembers(String root) {
    final pubspec = _readPubspec(p.join(root, 'pubspec.yaml'));
    final workspace = pubspec?['workspace'];
    if (workspace is! YamlList) return const {};
    final members = <String, String>{};
    for (final entry in workspace) {
      if (entry is! String) continue;
      final directory = p.join(root, entry);
      final memberPubspec = _readPubspec(p.join(directory, 'pubspec.yaml'));
      final name = memberPubspec?['name'];
      if (name is String && memberPubspec != null) {
        members[name] = directory;
      }
    }
    return members;
  }

  /// Members found by layout, for a workspace root that does not declare
  /// `workspace:` (an older plugin repository).
  static Map<String, String> _directoryMembers(String root) {
    for (final base in [p.join(root, 'packages'), root]) {
      final directory = Directory(base);
      if (!directory.existsSync()) continue;
      final members = <String, String>{};
      for (final entity in directory.listSync()) {
        if (entity is! Directory) continue;
        final pubspec = _readPubspec(p.join(entity.path, 'pubspec.yaml'));
        final name = pubspec?['name'];
        if (name is String && pubspec != null) members[name] = entity.path;
      }
      if (members.isNotEmpty) return members;
    }
    return const {};
  }

  static YamlMap? _readPubspec(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      final parsed = loadYaml(file.readAsStringSync());
      return parsed is YamlMap ? parsed : null;
    } on YamlException {
      return null;
    }
  }
}
