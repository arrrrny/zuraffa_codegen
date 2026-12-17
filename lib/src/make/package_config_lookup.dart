/// Reads a consumer package's `package_config.json` and `pubspec.yaml`.
///
/// The type resolver needs three facts from them: the root package's own
/// name, the directory a `rootUri` points at, and the file a `package:` URI
/// names. Keeping the parsing here makes each one assertable against a temp
/// directory instead of only through a full analyzer run.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// The root package metadata the type resolver reads.
final class PackageConfigLookup {
  /// Creates a lookup for the package rooted at [projectRoot].
  const PackageConfigLookup({required this.projectRoot});

  /// The consumer package root.
  final String projectRoot;

  /// The package's own name, from the root `package_config.json` entry or
  /// `pubspec.yaml`.
  String? get packageName {
    final config = File(
      p.join(projectRoot, '.dart_tool', 'package_config.json'),
    );
    if (config.existsSync()) {
      try {
        final decoded = jsonDecode(config.readAsStringSync());
        if (decoded is Map && decoded['packages'] is List) {
          final configDir = p.dirname(config.path);
          for (final entry in decoded['packages'] as List) {
            if (entry is! Map) continue;
            final name = entry['name'];
            final rootUri = entry['rootUri'];
            if (name is! String || rootUri is! String) continue;
            if (p.equals(resolveRootUri(rootUri, configDir), projectRoot)) {
              return name;
            }
          }
        }
      } on FormatException {
        // A corrupt config is not a name source; the pubspec still is.
      }
    }
    final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
    if (pubspec.existsSync()) {
      final yaml = loadYaml(pubspec.readAsStringSync());
      if (yaml is Map && yaml['name'] is String) return yaml['name'] as String;
    }
    return null;
  }

  /// Resolves a package_config `rootUri` against the directory holding it.
  static String resolveRootUri(String rootUri, String configDir) {
    if (rootUri.startsWith('file:')) {
      try {
        return p.normalize(Uri.parse(rootUri).toFilePath());
      } on UnsupportedError {
        // Fall through to path joining.
      }
    }
    return p.normalize(
      p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri),
    );
  }

  /// The file a `package:` [uri] names, or `null` when the config cannot map it.
  String? packageUriPath(Uri uri) {
    final segments = uri.pathSegments;
    if (segments.isEmpty) return null;
    final config = File(
      p.join(projectRoot, '.dart_tool', 'package_config.json'),
    );
    if (!config.existsSync()) return null;
    try {
      final decoded = jsonDecode(config.readAsStringSync());
      if (decoded is! Map || decoded['packages'] is! List) return null;
      final configDir = p.dirname(config.path);
      for (final entry in decoded['packages'] as List) {
        if (entry is! Map || entry['name'] != segments.first) continue;
        final rootUri = entry['rootUri'];
        if (rootUri is! String) return null;
        final root = resolveRootUri(rootUri, configDir);
        final packageUri = entry['packageUri'];
        final packageRoot = packageUri is String
            ? p.normalize(p.join(root, packageUri))
            : p.join(root, 'lib');
        return p.normalize(p.join(packageRoot, segments.skip(1).join('/')));
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}
