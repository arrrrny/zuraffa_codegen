/// The pubspec asset scanner behind the skin emitter (ZCG-010 / issue #69).
///
/// It reads the app's `pubspec.yaml` through the session's [FileSystem] — never
/// `dart:io` directly — and turns the `flutter: assets:` / `flutter: fonts:`
/// sections into a [SkinSpec]. That is the whole "validated against pubspec"
/// contract: the pubspec is the declaration, the tree is the truth, and the
/// plugin's `verify` compares the two.
///
/// A declared directory entry (`- assets/icons/`) is EXPANDED through the same
/// filesystem, sorted by path, so the emitted constant set is a deterministic
/// function of the tree as well as the declaration.
library;

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../../core/builder/patterns/skin_patterns.dart';
import '../../core/context/file_system.dart';

/// A pubspec the scanner cannot read as an asset manifest.
///
/// Carries the reason the run must stop instead of emitting an empty surface: a
/// missing or unparsable `pubspec.yaml` is a broken app, not an app with no
/// assets.
class SkinScanException implements Exception {
  /// Creates the exception for [message], with an optional [fixHint].
  SkinScanException(this.message, {this.fixHint});

  /// What went wrong, naming the file.
  final String message;

  /// The one-line remedy printed under the message.
  final String? fixHint;

  @override
  String toString() {
    final hint = fixHint;
    return hint == null
        ? 'SkinScanException: $message'
        : 'SkinScanException: $message\n  --> fix: $hint';
  }
}

/// Scans a package's `pubspec.yaml` into a [SkinSpec].
class PubspecAssetScanner {
  /// Creates a scanner over [pubspecPath] (the package root by default).
  const PubspecAssetScanner({this.pubspecPath = 'pubspec.yaml'});

  /// The pubspec path to read, relative to the session root.
  final String pubspecPath;

  /// Reads [pubspecPath] and returns the asset surface it declares.
  ///
  /// Throws a [SkinScanException] when the file is absent, unreadable, or not a
  /// YAML map — the fail-closed answer a generator needs, since a silently
  /// empty `AppAssets` would make every `AppAssets.x` reference a compile
  /// error in the consumer instead of a red run here.
  Future<SkinSpec> scan(FileSystem fileSystem) async {
    final source = await _read(fileSystem);
    final document = _parse(source);
    final flutter = document['flutter'];
    if (flutter is! Map) {
      return const SkinSpec(declared: [], assets: [], fonts: []);
    }

    final declared = <SkinAssetDeclaration>[];
    final assets = <SkinAsset>[];
    final usedNames = <String>{};
    for (final entry in _entries(flutter['assets'])) {
      final path = _declaredPath(entry);
      if (path == null) continue;
      final isDirectory = path.endsWith('/');
      final normalized = _normalizePath(path);
      if (normalized.isEmpty) continue;
      declared.add(
        SkinAssetDeclaration(path: normalized, isDirectory: isDirectory),
      );
      if (!isDirectory) {
        assets.add(
          SkinAsset(
            name: _uniqueName(skinAssetConstantName(normalized), usedNames),
            path: normalized,
          ),
        );
        continue;
      }
      for (final file in await _filesUnder(fileSystem, normalized)) {
        final assetPath = _joinUnder(normalized, file, fileSystem);
        assets.add(
          SkinAsset(
            name: _uniqueName(skinAssetConstantName(assetPath), usedNames),
            path: assetPath,
          ),
        );
      }
    }

    final fonts = <SkinFont>[];
    for (final entry in _entries(flutter['fonts'])) {
      if (entry is! Map) continue;
      final family = entry['family'];
      if (family is! String || family.trim().isEmpty) continue;
      final files = <String>[];
      for (final font in _entries(entry['fonts'])) {
        if (font is! Map) continue;
        final asset = font['asset'];
        if (asset is! String) continue;
        final normalized = _normalizePath(asset);
        if (normalized.isEmpty) continue;
        files.add(normalized);
        declared.add(
          SkinAssetDeclaration(path: normalized, isDirectory: false),
        );
      }
      fonts.add(
        SkinFont(
          name: _uniqueName(
            skinFontFamilyConstantName(family.trim()),
            usedNames,
          ),
          family: family.trim(),
          assets: files,
        ),
      );
    }

    return SkinSpec(declared: declared, assets: assets, fonts: fonts);
  }

  Future<String> _read(FileSystem fileSystem) async {
    try {
      return await fileSystem.read(pubspecPath);
    } on Object catch (error) {
      throw SkinScanException(
        'cannot read $pubspecPath: $error',
        fixHint: 'run zfa from the package root that holds pubspec.yaml',
      );
    }
  }

  Map<Object?, Object?> _parse(String source) {
    final Object? document;
    try {
      document = loadYaml(source);
    } on YamlException catch (error) {
      throw SkinScanException(
        'cannot parse $pubspecPath: ${error.message}',
        fixHint: 'fix the YAML in $pubspecPath',
      );
    }
    if (document is! Map) {
      throw SkinScanException(
        '$pubspecPath is not a YAML map',
        fixHint: 'restore the package manifest at $pubspecPath',
      );
    }
    return document;
  }

  /// The declared entries of [value] as a list; a scalar or absent value
  /// declares nothing.
  List<Object?> _entries(Object? value) =>
      value is List ? value.toList() : const [];

  /// The path [entry] declares: the string itself, or its `path` key.
  String? _declaredPath(Object? entry) {
    if (entry is String) return entry;
    if (entry is Map) {
      final path = entry['path'];
      if (path is String) return path;
    }
    return null;
  }

  /// The FILES under [directory], as sorted paths, so the expansion is
  /// deterministic and subdirectories never become constants.
  Future<List<String>> _filesUnder(
    FileSystem fileSystem,
    String directory,
  ) async {
    final listed = await fileSystem.list(directory, recursive: true);
    return listed.where((path) => !fileSystem.isDirectorySync(path)).toList()
      ..sort();
  }

  /// [listed] (which a real filesystem resolves absolutely) re-rooted under the
  /// declared [directory], so an absolute claim-stamp path can never leak into
  /// the emitted constant.
  ///
  /// The tail is computed against `fileSystem.resolve(directory)`, not a
  /// substring search: the declared directory name can appear earlier in an
  /// absolute path (e.g. `/Users/dev/my_assets_app/assets/logo.png` under a
  /// directory named `assets`), and the first occurrence corrupts the tail.
  String _joinUnder(String directory, String listed, FileSystem fileSystem) {
    final normalizedListed = listed.replaceAll(r'\', '/');
    final resolvedDirectory = fileSystem
        .resolve(directory)
        .replaceAll(r'\', '/');
    final resolvedListed = fileSystem.resolve(listed).replaceAll(r'\', '/');
    final root = resolvedDirectory.replaceFirst(RegExp(r'^/+'), '');
    final listedClean = resolvedListed.replaceFirst(RegExp(r'^/+'), '');
    final tail = listedClean == root
        ? ''
        : listedClean.startsWith('$root/')
        ? listedClean.substring(root.length + 1)
        : p.posix.basename(normalizedListed);
    // One join over a separator-free tail: spelling the two cases out by hand
    // gave the rules a ternary whose branches the only reachable input cannot
    // tell apart.
    return p.posix.join(directory, tail);
  }

  /// [path] with separators normalized and any trailing slash dropped.
  String _normalizePath(String path) {
    var normalized = path.replaceAll(r'\', '/').trim();
    while (normalized.contains('//')) {
      normalized = normalized.replaceAll('//', '/');
    }
    if (normalized.startsWith('./')) normalized = normalized.substring(2);
    if (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }

  /// [base], suffixed with the first free ordinal when it is already taken.
  String _uniqueName(String base, Set<String> used) {
    var candidate = base;
    var ordinal = 2;
    while (!used.add(candidate)) {
      candidate = '$base$ordinal';
      ordinal++;
    }
    return candidate;
  }
}
