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
    // A member directory is not a workspace root: its pubspec carries
    // `resolution: workspace` and no `workspace:` of its own. Auditing it as
    // one made ZFA019 demand the workspace-level launch CI *inside* the
    // member (#1350), so an enclosing workspace wins over the invocation
    // directory.
    final workspaceRoot = _enclosingWorkspaceRoot(root) ?? root;
    final declared = _workspaceMembers(workspaceRoot);
    final members = Map<String, String>.of(
      declared.isNotEmpty ? declared : _directoryMembers(workspaceRoot),
    );
    // The workspace root is a package like any other, but `pub` rejects it as
    // a `workspace:` entry ("workspace members must be subdirectories"), so
    // it can only ever be a member by discovery. Include it whenever its
    // pubspec is readable so member-scoped audits see it too.
    final rootName = _readPubspec(
      p.join(workspaceRoot, 'pubspec.yaml'),
    )?['name'];
    if (rootName is String) members.putIfAbsent(rootName, () => workspaceRoot);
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
      root: workspaceRoot,
      pluginName: pluginName,
      members: members,
      pubspecs: pubspecs,
    );
  }

  /// The root of the workspace enclosing [root] when [root] is one of its
  /// members, else `null`.
  ///
  /// [root] is a member only when an ancestor pubspec's `workspace:` list
  /// names it. `resolution: workspace` alone is not membership: a package
  /// that resolves against a workspace without being listed in its
  /// `workspace:` is not a member, and auditing it must not inherit the
  /// unlisted ancestor's findings (ZFA019, #2086). A directory that declares
  /// `workspace:` itself is already a root and is never redirected upward.
  static String? _enclosingWorkspaceRoot(String root) {
    final own = _readPubspec(p.join(root, 'pubspec.yaml'));
    if (own == null || own['workspace'] is YamlList) return null;
    var directory = Directory(root).absolute;
    while (true) {
      final parent = directory.parent;
      if (parent.path == directory.path) return null;
      directory = parent;
      final workspace = _readPubspec(
        p.join(directory.path, 'pubspec.yaml'),
      )?['workspace'];
      if (workspace is! YamlList) continue;
      if (_declaresMember(workspace, directory.path, root)) {
        return directory.path;
      }
    }
  }

  /// Whether [workspace] (declared at [workspaceRoot]) lists [member].
  static bool _declaresMember(
    YamlList workspace,
    String workspaceRoot,
    String member,
  ) {
    final target = p.normalize(p.absolute(member));
    for (final entry in workspace) {
      if (entry is! String) continue;
      if (p.normalize(p.absolute(p.join(workspaceRoot, entry))) == target) {
        return true;
      }
    }
    return false;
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

/// [source] with comments removed, and string literals blanked unless
/// [keepStrings] is set. Contract checks read code, never prose: a comment
/// or a message naming `PlatformException` must not count as naming the
/// platform contract.
String _code(String source, {bool keepStrings = false}) {
  final chunks = <String>[];
  var index = 0;
  var plainStart = 0;
  while (index < source.length) {
    final code = source.codeUnitAt(index);
    String? special;
    var next = index;
    if (code == 0x2F /* / */ && source.startsWith('//', index)) {
      final end = source.indexOf('\n', index);
      next = end < 0 ? source.length : end;
      special = ' ';
    } else if (code == 0x2F && source.startsWith('/*', index)) {
      final end = source.indexOf('*/', index + 2);
      next = end < 0 ? source.length : end + 2;
      special = ' ';
    } else if (code == 0x27 || code == 0x22) {
      final start = index;
      final raw = index > 0 && source.codeUnitAt(index - 1) == 0x72 /* r */;
      final quote = code == 0x27 ? '\'' : '"';
      final delimiter = source.startsWith(quote * 3, index) ? quote * 3 : quote;
      var cursor = index + delimiter.length;
      while (cursor < source.length) {
        if (!raw && source.codeUnitAt(cursor) == 0x5C /* \ */ ) {
          cursor += 2;
          continue;
        }
        if (source.startsWith(delimiter, cursor)) {
          cursor += delimiter.length;
          break;
        }
        cursor++;
      }
      next = cursor > source.length ? source.length : cursor;
      special = keepStrings ? source.substring(start, next) : ' ';
    } else {
      index++;
      continue;
    }
    if (index > plainStart) chunks.add(source.substring(plainStart, index));
    chunks.add(special);
    index = next;
    plainStart = next;
  }
  if (plainStart < source.length) chunks.add(source.substring(plainStart));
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
