/// A clean-room reader for `.dart_tool/package_config.json` (issue #157).
///
/// The file format is frozen: `configVersion: 2`, as defined by the
/// dart-lang/tools `package_config` package. This reader owns the ~60 lines of
/// behaviour the skew contract needs — read the config, require
/// `configVersion == 2`, and resolve each `packages[].rootUri` against the
/// config file's own URI — rather than vendoring the upstream package. The
/// resolved map is iterated in **file order** (AGENTS.md rule 3): the
/// `packages` list order is preserved, never a hash order.
///
/// A workspace member has no `.dart_tool/package_config.json` of its own; its
/// entries live at the workspace root, so `load` walks up to the enclosing
/// workspace root (issue #2040).
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../core/errors/zfa_misuse_error.dart';
import 'pubspec_reader.dart';

part 'package_config_reader.zorphy.dart';

/// One resolved package entry: its name and the absolute root it points at.
@ZorphyValue()
class $ZfaPackageEntry {
  /// Creates an entry for [name] rooted at [root].
  const $ZfaPackageEntry({required this.name, required this.root});

  /// The pub package name.
  final String name;

  /// The absolute filesystem root of the package.
  final String root;
}

/// A read `package_config.json`: the package entries in file order.
class ZfaPackageConfig {
  ZfaPackageConfig._(this.packages);

  /// The package entries, in the order they appear in the config file.
  final List<ZfaPackageEntry> packages;

  /// Reads the `package_config.json` for [root] — the local one when present,
  /// else the one at the enclosing pub workspace root for a workspace member.
  ///
  /// A missing config with no enclosing workspace yields an empty reader (the
  /// caller reports the layer as "not resolved"). A config that is not valid
  /// JSON, is not an object, has a non-2 `configVersion`, or has an entry
  /// with an empty/non-string `rootUri` or a malformed escape in it fails
  /// closed with a [ZfaMisuseError] carrying a `--> fix:` hint, never a
  /// silent empty map.
  factory ZfaPackageConfig.load(String root) {
    final local = File(p.join(root, '.dart_tool', 'package_config.json'));
    if (local.existsSync()) return _readConfig(local.path);
    // A workspace member: the workspace root owns the one config that lists
    // every member. Walk up to the nearest such root (issue #2040).
    final workspaceRoot = _enclosingWorkspaceRoot(root);
    if (workspaceRoot == null) return ZfaPackageConfig._(const []);
    return _readConfig(
      p.join(workspaceRoot, '.dart_tool', 'package_config.json'),
    );
  }

  /// The resolved root of [name], or null when the package is absent.
  String? rootOf(String name) {
    for (final entry in packages) {
      if (entry.name == name) return entry.root;
    }
    return null;
  }

  /// Reads and validates [configPath], resolving every `rootUri`.
  static ZfaPackageConfig _readConfig(String configPath) {
    final decoded = _decodeJson(configPath);
    if (decoded is! Map<String, Object?>) {
      throw ZfaMisuseError(
        'package_config.json is not a JSON object',
        fixHint: 'restore a valid package_config.json (run `dart pub get`)',
      );
    }
    final version = decoded['configVersion'];
    if (version != 2) {
      throw ZfaMisuseError(
        'package_config.json has configVersion $version, expected 2',
        fixHint:
            'upgrade the Dart SDK that produced the config (configVersion 2 '
            'is the current package_config format)',
      );
    }
    final rawPackages = decoded['packages'];
    if (rawPackages is! List) {
      throw ZfaMisuseError(
        'package_config.json has no packages list',
        fixHint: 'restore a valid package_config.json (run `dart pub get`)',
      );
    }
    final configDir = p.dirname(p.absolute(configPath));
    final resolved = <ZfaPackageEntry>[];
    for (final entry in rawPackages) {
      if (entry is! Map) continue;
      final name = entry['name'];
      if (name is! String) continue;
      final rootUri = entry['rootUri'];
      if (rootUri is! String) {
        throw ZfaMisuseError(
          'package_config.json entry "$name" has a non-string rootUri',
          fixHint: 'restore a valid package_config.json (run `dart pub get`)',
        );
      }
      resolved.add(
        ZfaPackageEntry.fromTrusted(
          name: name,
          root: _resolveRootUri(rootUri, configDir),
        ),
      );
    }
    return ZfaPackageConfig._(resolved);
  }

  /// Reads [configPath] as JSON, failing closed with [ZfaMisuseError] on a
  /// malformed document instead of a raw [FormatException].
  static Map<String, Object?>? _decodeJson(String configPath) {
    try {
      final decoded = jsonDecode(File(configPath).readAsStringSync());
      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException catch (e) {
      throw ZfaMisuseError(
        'package_config.json is not valid JSON: ${e.message}',
        fixHint: 'restore a valid package_config.json (run `dart pub get`)',
      );
    }
  }

  /// The nearest ancestor of [root] that is a pub workspace root containing
  /// [root] and holding a `.dart_tool/package_config.json`, or null.
  ///
  /// [root] must declare `resolution: workspace` (read through [ZfaPubspec])
  /// and an ancestor's `workspace:` list must cover it; the ancestor must also
  /// carry the workspace's `package_config.json`. Mirrors the proof layer's
  /// `_enclosingWorkspaceRoot` (federated_plugin_audit_workspace.dart) without
  /// importing across layers.
  static String? _enclosingWorkspaceRoot(String root) {
    if (ZfaPubspec.load(root).resolution != 'workspace') return null;
    var directory = Directory(root).absolute;
    while (true) {
      final parent = directory.parent;
      if (parent.path == directory.path) return null;
      directory = parent;
      final pubspec = _readPubspecMap(p.join(directory.path, 'pubspec.yaml'));
      if (pubspec == null) continue;
      final workspace = pubspec['workspace'];
      if (workspace is! YamlList) continue;
      if (!_declaresMember(workspace, directory.path, root)) continue;
      if (!File(p.join(directory.path, '.dart_tool', 'package_config.json'))
          .existsSync()) {
        continue;
      }
      return directory.path;
    }
  }

  /// Whether [workspace] (declared at [workspaceRoot]) lists [member], as a
  /// relative or absolute path.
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

  /// The parsed top-level pubspec at [path], or null when missing/invalid.
  static YamlMap? _readPubspecMap(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      final parsed = loadYaml(file.readAsStringSync());
      return parsed is YamlMap ? parsed : null;
    } on YamlException {
      return null;
    }
  }

  /// Resolves a `rootUri` against [configDir].
  ///
  /// All three legal forms occur in practice: an absolute `file://` URI, a
  /// `../`-relative path, and a percent-encoded (`%20`) path. Every path
  /// segment is percent-decoded, so `%20` becomes a space and `%23` a `#`.
  /// A malformed escape fails closed with a [ZfaMisuseError] instead of
  /// leaking the raw [ArgumentError] that `Uri.decodeComponent` throws.
  static String _resolveRootUri(String rootUri, String configDir) {
    if (rootUri.isEmpty) {
      throw ZfaMisuseError(
        'package_config.json entry has an empty rootUri',
        fixHint: 'restore a valid package_config.json (run `dart pub get`)',
      );
    }
    if (rootUri.startsWith('file://')) {
      // Decode the path after the scheme. A full encoder percent-encodes the
      // '/' separators too (%2F), which `Uri.parse(...).toFilePath()` refuses
      // to decode (throws "Illegal path character"), and a literal '#' would
      // be read as a fragment — so the text after the scheme is decoded
      // directly: %20/%23/%2F all resolve to their characters.
      final path = _decodeRootUriSegment(rootUri.substring('file://'.length));
      return p.normalize(p.isAbsolute(path) ? path : p.join(configDir, path));
    }
    final decoded = rootUri.split('/').map(_decodeRootUriSegment).join('/');
    return p.normalize(
      p.isAbsolute(decoded) ? decoded : p.join(configDir, decoded),
    );
  }

  /// Percent-decodes [text] as one `rootUri` path, failing closed with a
  /// [ZfaMisuseError] on a malformed escape instead of leaking the raw
  /// [ArgumentError] that `Uri.decodeComponent` throws.
  static String _decodeRootUriSegment(String text) {
    try {
      return Uri.decodeComponent(text);
    } on ArgumentError {
      throw ZfaMisuseError(
        'package_config.json rootUri has an invalid escape',
        fixHint: 'restore a valid package_config.json (run `dart pub get`)',
      );
    }
  }
}
