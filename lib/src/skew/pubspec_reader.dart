/// A clean-room reader for a package's `pubspec.yaml` (issue #157).
///
/// The old line scanner (`split('\n')` + `startsWith('version:')`) returned
/// the wrong value — or null — for quoted, nested, commented, CRLF and
/// space-before-colon pubspecs. This reader parses the YAML with `loadYaml`
/// and reads the top-level `version` through [Version.parse], so the value is
/// the one pub itself would resolve. No line scanning, ever.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

import '../core/errors/zfa_misuse_error.dart';

/// A read `pubspec.yaml`: its declared `version`, `resolution` and
/// `surface_floor`, when present and valid.
class ZfaPubspec {
  ZfaPubspec._(this.version, this.resolution, this.surfaceFloor);

  /// The declared version, or null when the pubspec has none or it is not a
  /// semantic version.
  final Version? version;

  /// The declared `resolution` (e.g. `workspace` for a pub workspace member),
  /// or null when absent.
  final String? resolution;

  /// The declared `surface_floor`, or null when absent or not a semantic
  /// version.
  final Version? surfaceFloor;

  /// Reads `<packageRoot>/pubspec.yaml` and parses its top-level `version`,
  /// `resolution` and `surface_floor`.
  ///
  /// A missing pubspec, or one without any of the keys, yields nulls. A
  /// pubspec that is not valid YAML fails closed with a [ZfaMisuseError]
  /// carrying a `--> fix:` hint, never a raw [YamlException].
  factory ZfaPubspec.load(String packageRoot) {
    final pubspec = File(p.join(packageRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return ZfaPubspec._(null, null, null);
    // Normalize CRLF line endings: a pubspec authored on Windows is legal, and
    // the YAML spec treats `\r\n` as a line break the loader must accept.
    // Every line ending is normalized, not just the first — `replaceFirst`
    // doubled every `\r\n` after line 1 into `\n\n`.
    final source = pubspec
        .readAsStringSync()
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final decoded = _decodeYaml(source, packageRoot);
    if (decoded == null) return ZfaPubspec._(null, null, null);
    final rawVersion = decoded['version'];
    final rawResolution = decoded['resolution'];
    final rawFloor = decoded['surface_floor'];
    return ZfaPubspec._(
      rawVersion is String ? _parseVersionOrNull(rawVersion) : null,
      rawResolution is String ? rawResolution : null,
      rawFloor is String ? _parseVersionOrNull(rawFloor) : null,
    );
  }

  /// Parses [source] as a YAML map, throwing [ZfaMisuseError] on malformed
  /// YAML and returning null when the document is not a mapping.
  static YamlMap? _decodeYaml(String source, String packageRoot) {
    try {
      final parsed = loadYaml(source);
      return parsed is YamlMap ? parsed : null;
    } on YamlException catch (e) {
      throw ZfaMisuseError(
        'pubspec.yaml at $packageRoot is not valid YAML: ${e.message}',
        fixHint: 'correct the YAML syntax in pubspec.yaml',
      );
    }
  }

  /// Parses [raw] as a semantic version, or null when it is not one.
  static Version? _parseVersionOrNull(String raw) {
    try {
      return Version.parse(raw);
    } on FormatException {
      return null;
    }
  }
}
