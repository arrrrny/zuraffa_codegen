/// A clean-room reader for `.dart_tool/package_config.json` (issue #157).
///
/// The file format is frozen: `configVersion: 2`, as defined by the
/// dart-lang/tools `package_config` package. This reader owns the ~60 lines of
/// behaviour the skew contract needs — read the config, require
/// `configVersion == 2`, and resolve each `packages[].rootUri` against the
/// config file's own URI — rather than vendoring the upstream package. The
/// resolved map is iterated in **file order** (AGENTS.md rule 3): the
/// `packages` list order is preserved, never a hash order.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../core/errors/zfa_misuse_error.dart';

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

  /// Reads `<root>/.dart_tool/package_config.json` and resolves every entry.
  ///
  /// A missing config file yields an empty reader (the caller reports the
  /// layer as "not resolved"). A config whose `configVersion` is not `2`
  /// fails closed with a [ZfaMisuseError] carrying a `--> fix:` hint, never a
  /// silent empty map.
  factory ZfaPackageConfig.load(String root) {
    final config = File(p.join(root, '.dart_tool', 'package_config.json'));
    if (!config.existsSync()) return ZfaPackageConfig._(const []);
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) {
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
    final configDir = p.dirname(config.absolute.path);
    final resolved = <ZfaPackageEntry>[];
    for (final entry in rawPackages) {
      if (entry is! Map) continue;
      final name = entry['name'];
      if (name is! String) continue;
      final rootUri = entry['rootUri'] as String? ?? '';
      resolved.add(
        ZfaPackageEntry.fromTrusted(
          name: name,
          root: _resolveRootUri(rootUri, configDir),
        ),
      );
    }
    return ZfaPackageConfig._(resolved);
  }

  /// The resolved root of [name], or null when the package is absent.
  String? rootOf(String name) {
    for (final entry in packages) {
      if (entry.name == name) return entry.root;
    }
    return null;
  }

  /// Resolves a `rootUri` against [configDir].
  ///
  /// All three legal forms occur in practice: an absolute `file://` URI, a
  /// `../`-relative path, and a percent-encoded (`%20`) path.
  static String _resolveRootUri(String rootUri, String configDir) {
    const filePrefix = 'file://';
    if (rootUri.startsWith(filePrefix)) {
      final decoded = Uri.decodeComponent(rootUri.substring(filePrefix.length));
      final path = Uri.file(decoded).toFilePath();
      return p.normalize(p.isAbsolute(path) ? path : p.join(configDir, path));
    }
    return p.normalize(
      p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri),
    );
  }
}
