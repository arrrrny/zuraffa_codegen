/// The Three-Layer `SkewContract` (ZCG-013 / issue #47).
///
/// The v8 three-layer split (`arrrrny/zuraffa#2259`) has three independently
/// versioned packages: `zuraffa_core` (Layer 1), `zuraffa_codegen` (Layer 2,
/// this package) and `zuraffa` / `zuraffa_flutter` (Layer 3). [SkewContract]
/// resolves Layers 1 and 3 from a `.dart_tool/package_config.json`, verifies
/// each resolved package sits on the expected major line (`8.x` by default)
/// and clears its declared surface floor, and reports any missing layer. A
/// refusal lists every problem and ends with a `--> fix:` line.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// One layer the contract checks.
enum SkewLayer {
  /// Layer 1 — the runtime kernel (required: the generator's input contract).
  core('zuraffa_core', required: true),

  /// Layer 3 — the runtime facade (optional: a generated output).
  zuraffa('zuraffa', required: false),

  /// Layer 3 — the Flutter facade (optional: a generated output).
  flutter('zuraffa_flutter', required: false);

  /// Creates a layer for the package named [package].
  const SkewLayer(this.package, {required this.required});

  /// The pub package name.
  final String package;

  /// Whether the layer must resolve for the contract to run. Layer 1 is the
  /// generator's input and is required; the Layer 3 packages are generated
  /// outputs and are optional — when one does not resolve it is *skipped*, not
  /// a drift (issue #129).
  final bool required;
}

/// The class of verdict a [SkewContract] run produced.
///
/// The distinction is the exit-code contract the doctor maps onto (issue #129):
/// a resolved-but-skewed layer is **drift** (exit 3), a required layer that
/// cannot be resolved is **unavailable** (usage, exit 2), and an optional
/// Layer 3 package that does not resolve is **skipped** (exit 0 unless
/// `--strict`).
enum SkewOutcome {
  /// Every resolved layer is on the expected major and clears its floor.
  clean,

  /// Only optional Layer 3 packages were unresolved; not a failure unless
  /// `--strict`.
  skipped,

  /// A required layer could not be resolved — the contract cannot run as
  /// invoked (usage / exit 2).
  unavailable,

  /// A layer resolved but sits on the wrong major or below its surface floor
  /// (drift / exit 3).
  skewed,
}

/// The verdict of one skew run.
class SkewResult {
  /// Creates a verdict.
  const SkewResult({
    required this.ok,
    required this.outcome,
    required this.report,
  });

  /// True when there is no hard problem (clean, or skipped in non-strict mode).
  final bool ok;

  /// The class of verdict, which the doctor maps onto the exit protocol.
  final SkewOutcome outcome;

  /// The human-readable report, ending with a `--> fix:` line when not ok.
  final String report;
}

/// Resolves and checks the three layers against a package config.
final class SkewContract {
  /// Creates a contract over [root].
  SkewContract({
    required this.root,
    this.expectedMajor = '8',
    this.strict = false,
  });

  /// The package root whose `.dart_tool/package_config.json` is read.
  final String root;

  /// The expected major line, e.g. `'8'`.
  final String expectedMajor;

  /// Whether an unresolved *optional* Layer 3 package escalates to a hard
  /// (unavailable) problem — the `zfa doctor --strict` gate (issue #129).
  final bool strict;

  /// Resolves every layer and returns the verdict.
  SkewResult run() {
    final resolved = _resolvePackages();
    final skewed = <String>[];
    final unavailable = <String>[];
    final skipped = <String>[];

    for (final layer in SkewLayer.values) {
      final version = resolved[layer.package];
      if (version == null) {
        if (layer.required) {
          unavailable.add('${layer.package}: not resolved from package_config');
        } else {
          skipped.add(layer.package);
        }
        continue;
      }
      final major = version.split('.').first;
      if (major != expectedMajor) {
        skewed.add(
          '${layer.package}: major $major does not match the expected '
          '$expectedMajor.x (version $version)',
        );
        continue;
      }
      final floor = _surfaceFloor(layer.package);
      if (floor != null && _compareVersions(version, floor) < 0) {
        skewed.add(
          '${layer.package}: version $version is below the declared surface '
          'floor $floor',
        );
      }
    }

    // `--strict` escalates a skipped optional layer back to a hard problem.
    if (strict && skipped.isNotEmpty) {
      unavailable.addAll(
        skipped.map((name) => '$name: not resolved from package_config'),
      );
      skipped.clear();
    }

    if (skewed.isNotEmpty) {
      return _refusal(SkewOutcome.skewed, skewed);
    }
    if (unavailable.isNotEmpty) {
      return _refusal(SkewOutcome.unavailable, unavailable);
    }
    if (skipped.isNotEmpty) {
      final lines = <String>['skew: skipped (optional Layer 3 not resolved):'];
      for (final name in skipped) {
        lines.add('  skipped: $name not resolved');
      }
      lines.add(
        '--> fix: none (optional layer; pass --strict to treat as a failure)',
      );
      return SkewResult(
        ok: true,
        outcome: SkewOutcome.skipped,
        report: '${lines.join('\n')}\n',
      );
    }
    return SkewResult(
      ok: true,
      outcome: SkewOutcome.clean,
      report: 'skew: OK (layers 1 & 3 on major $expectedMajor, floors clear)',
    );
  }

  /// Builds a non-ok refusal verdict carrying an actionable `--> fix:` line.
  SkewResult _refusal(SkewOutcome outcome, List<String> problems) {
    final lines = <String>['skew: refusal:'];
    for (final problem in problems) {
      lines.add('  $problem');
    }
    if (outcome == SkewOutcome.unavailable) {
      lines.add(
        '--> fix: resolve the required layer (run `dart pub get` in a '
        'resolved package) — a required layer is unavailable, not skewed',
      );
    } else {
      lines.add(
        '--> fix: align zuraffa_core, zuraffa and zuraffa_flutter on the '
        '$expectedMajor.x line at or above their surface floors',
      );
    }
    return SkewResult(
      ok: false,
      outcome: outcome,
      report: '${lines.join('\n')}\n',
    );
  }

  /// The package name -> resolved version map.
  Map<String, String> _resolvePackages() {
    final config = File(p.join(root, '.dart_tool', 'package_config.json'));
    final resolved = <String, String>{};
    if (!config.existsSync()) return resolved;
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return resolved;
    final packages = decoded['packages'];
    if (packages is! List) return resolved;
    final configDir = p.dirname(config.absolute.path);
    for (final entry in packages) {
      if (entry is! Map) continue;
      final name = entry['name'];
      if (name is! String) continue;
      final rootUri = _resolveRootUri(
        entry['rootUri'] as String? ?? '',
        configDir,
      );
      _roots[name] = rootUri;
      final version = _readVersion(rootUri);
      if (version != null) resolved[name] = version;
    }
    return resolved;
  }

  /// Reads the `version:` from a package's pubspec, or null.
  String? _readVersion(String packageRoot) {
    final pubspec = File(p.join(packageRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return null;
    for (final line in pubspec.readAsStringSync().split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('version:')) {
        return trimmed.substring('version:'.length).trim();
      }
    }
    return null;
  }

  /// The declared `surface_floor:` from a package's pubspec, or null.
  String? _surfaceFloor(String packageName) {
    final entry = _resolvedRoots[packageName];
    if (entry == null) return null;
    final pubspec = File(p.join(entry, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return null;
    for (final line in pubspec.readAsStringSync().split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('surface_floor:')) {
        return trimmed.substring('surface_floor:'.length).trim();
      }
    }
    return null;
  }

  /// The package name -> resolved root, populated by [_resolvePackages].
  Map<String, String> get _resolvedRoots => _roots;
  final Map<String, String> _roots = <String, String>{};

  /// Resolves a `rootUri` against [configDir].
  String _resolveRootUri(String rootUri, String configDir) {
    if (rootUri.startsWith('file://')) {
      final path = Uri.file(
        Uri.decodeComponent(rootUri.substring('file://'.length)),
      ).toFilePath();
      return p.isAbsolute(path) ? path : p.join(configDir, path);
    }
    return p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri);
  }

  /// Parses a dotted version into its release core and pre-release identifiers.
  ///
  /// A `-`-separated suffix marks a pre-release (`8.0.0-dev.5`); its identifiers
  /// are kept so a pre-release can be ordered against its own release. The
  /// release core is the dot-separated numeric run *before* the first `-`.
  static _ParsedVersion _parseVersion(String version) {
    final dash = version.indexOf('-');
    final core = dash < 0 ? version : version.substring(0, dash);
    final pre = dash < 0 ? '' : version.substring(dash + 1);
    final release = <int>[];
    for (final part in core.split('.')) {
      final n = int.tryParse(part);
      if (n != null) release.add(n);
    }
    final preParts = <int>[];
    if (pre.isNotEmpty) {
      for (final part in pre.split('.')) {
        final n = int.tryParse(part);
        if (n != null) preParts.add(n);
      }
    }
    return _ParsedVersion(release, preParts);
  }

  /// Compares two dotted version strings using semantic pre-release ordering.
  ///
  /// A final release ranks *above* every one of its own pre-releases, so
  /// `8.0.0 > 8.0.0-dev.5` and a package on `8.0.0` clears a
  /// `surface_floor: 8.0.0-dev.5`. Among pre-releases of the same release the
  /// numeric identifiers decide (`8.0.0-dev.5 > 8.0.0-dev.1`).
  static int _compareVersions(String a, String b) {
    final pa = _parseVersion(a);
    final pb = _parseVersion(b);
    final len = pa.release.length > pb.release.length
        ? pa.release.length
        : pb.release.length;
    for (var i = 0; i < len; i++) {
      final x = i < pa.release.length ? pa.release[i] : 0;
      final y = i < pb.release.length ? pb.release[i] : 0;
      if (x != y) return x < y ? -1 : 1;
    }
    final aPre = pa.preRelease.isNotEmpty;
    final bPre = pb.preRelease.isNotEmpty;
    if (aPre != bPre) return aPre ? -1 : 1;
    if (!aPre) return 0;
    final preLen = pa.preRelease.length > pb.preRelease.length
        ? pa.preRelease.length
        : pb.preRelease.length;
    for (var i = 0; i < preLen; i++) {
      final x = i < pa.preRelease.length ? pa.preRelease[i] : 0;
      final y = i < pb.preRelease.length ? pb.preRelease[i] : 0;
      if (x != y) return x < y ? -1 : 1;
    }
    return 0;
  }
}

/// A parsed version: its release core and pre-release numeric identifiers.
class _ParsedVersion {
  const _ParsedVersion(this.release, this.preRelease);

  /// The dot-separated numeric components before any `-` suffix.
  final List<int> release;

  /// The numeric identifiers of the `-` pre-release suffix, empty for a release.
  final List<int> preRelease;
}
