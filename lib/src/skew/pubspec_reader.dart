/// A clean-room reader for a package's `pubspec.yaml` version (issue #157).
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

/// A read `pubspec.yaml`: the declared `version`, when present and valid.
class ZfaPubspec {
  ZfaPubspec._(this.version);

  /// The declared version, or null when the pubspec has none.
  final Version? version;

  /// Reads `<packageRoot>/pubspec.yaml` and parses its top-level `version`.
  ///
  /// A missing pubspec, or one without a `version`, yields a null version.
  factory ZfaPubspec.load(String packageRoot) {
    final pubspec = File(p.join(packageRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return ZfaPubspec._(null);
    // Normalize CRLF line endings: a pubspec authored on Windows is legal, and
    // the YAML spec treats `\r\n` as a line break the loader must accept.
    final source = pubspec
        .readAsStringSync()
        .replaceFirst(RegExp('\r\n'), '\n')
        .replaceAll('\r', '\n');
    final decoded = loadYaml(source);
    if (decoded is! YamlMap) return ZfaPubspec._(null);
    final raw = decoded['version'];
    if (raw is! String) return ZfaPubspec._(null);
    return ZfaPubspec._(Version.parse(raw));
  }
}
