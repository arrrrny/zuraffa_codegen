/// The Three-Layer `SkewContract` (ZCG-013 / issue #47).
///
/// The v8 three-layer split (`arrrrny/zuraffa#2259`) has independently
/// versioned packages across three layers: `zorphy` / `zorphy_annotation`
/// (Layer 0, the wire archetypes and their annotations), `zuraffa_core`
/// (Layer 1), `zuraffa_codegen` (Layer 2, this package) and `zuraffa` /
/// `zuraffa_flutter` (Layer 3). [SkewContract] resolves Layers 0, 1 and 3 from
/// a `.dart_tool/package_config.json`, verifies each resolved package sits on
/// its layer's major line (`3.x` for Layer 0, `8.x` by default for Layers 1
/// and 3) and clears its declared surface floor, and reports any missing
/// layer. Layer 0 is also checked for lockstep: `zorphy` and
/// `zorphy_annotation` are released together, so a mixed pair is skew even
/// when each sits on the right major. A refusal lists every problem and ends
/// with a `--> fix:` line.
library;

import 'package:pub_semver/pub_semver.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package_config_reader.dart';
import 'pubspec_reader.dart';

part 'skew_contract.zorphy.dart';

/// One layer the contract checks.
enum SkewLayer {
  /// Layer 0 — the wire-archetype runtime (required: the archetypes every
  /// generated part extends).
  zorphy('zorphy', required: true, majorLine: '3'),

  /// Layer 0 — the archetype annotations (required: the `@Zorphy*` surface
  /// every generated part implements).
  zorphyAnnotation('zorphy_annotation', required: true, majorLine: '3'),

  /// Layer 1 — the runtime kernel (required: the generator's input contract).
  core('zuraffa_core', required: true),

  /// Layer 3 — the runtime facade (optional: a generated output).
  zuraffa('zuraffa', required: false),

  /// Layer 3 — the Flutter facade (optional: a generated output).
  flutter('zuraffa_flutter', required: false);

  /// Creates a layer for the package named [package].
  const SkewLayer(this.package, {required this.required, this.majorLine});

  /// The pub package name.
  final String package;

  /// Whether the layer must resolve for the contract to run. Layers 0 and 1
  /// are the generator's input and are required; the Layer 3 packages are
  /// generated outputs and are optional — when one does not resolve it is
  /// *skipped*, not a drift (issue #129).
  final bool required;

  /// The major line this layer is versioned on, or `null` for the contract's
  /// [SkewContract.expectedMajor].
  ///
  /// Layer 0 is on its own `3.x` line: `zorphy` shares no version scheme with
  /// the `8.x` Zuraffa packages, so checking it against `8` would refuse a
  /// healthy install.
  final String? majorLine;

  /// The major line this layer must sit on under [contractMajor].
  String expectedMajorFor(String contractMajor) => majorLine ?? contractMajor;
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
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `SkewResult`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $SkewResult {
  /// Creates a verdict.
  const $SkewResult({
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
      final major = version.major.toString();
      final layerMajor = layer.expectedMajorFor(expectedMajor);
      if (major != layerMajor) {
        skewed.add(
          '${layer.package}: major $major does not match the expected '
          '$layerMajor.x (version $version)',
        );
        continue;
      }
      final floor = _surfaceFloor(layer.package);
      if (floor != null && version < floor) {
        skewed.add(
          '${layer.package}: version $version is below the declared surface '
          'floor $floor',
        );
      }
    }

    // Layer 0 releases as one line: `zorphy` generates what
    // `zorphy_annotation` declares, so a mixed pair can compile against one
    // and emit for the other even when both majors match.
    final zorphyVersion = resolved[SkewLayer.zorphy.package];
    final annotationVersion = resolved[SkewLayer.zorphyAnnotation.package];
    if (zorphyVersion != null &&
        annotationVersion != null &&
        zorphyVersion != annotationVersion) {
      skewed.add(
        'zorphy $zorphyVersion and zorphy_annotation $annotationVersion are '
        'not in lockstep (Layer 0 releases together)',
      );
    }

    // `--strict` escalates a skipped optional layer back to a hard problem.
    if (strict && skipped.isNotEmpty) {
      unavailable.addAll(
        skipped.map((name) => '$name: not resolved from package_config'),
      );
      skipped.clear();
    }

    if (skewed.isNotEmpty && unavailable.isNotEmpty) {
      // Report both groups: the refusal must not drop an unavailable required
      // layer just because another layer is skewed (#2222). The verdict stays
      // `skewed` (drift); the report names both problem groups and both fix
      // steps.
      final lines = <String>['skew: refusal:'];
      for (final problem in [...skewed, ...unavailable]) {
        lines.add('  $problem');
      }
      lines.add(
        '--> fix: align zorphy and zorphy_annotation on the same 3.x release, '
        'and zuraffa_core, zuraffa and zuraffa_flutter on the '
        '$expectedMajor.x line at or above their surface floors; '
        'resolve the unavailable required layer(s) listed above with '
        '`dart pub get`',
      );
      return SkewResult.fromTrusted(
        ok: false,
        outcome: SkewOutcome.skewed,
        report: '${lines.join('\n')}\n',
      );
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
      return SkewResult.fromTrusted(
        ok: true,
        outcome: SkewOutcome.skipped,
        report: '${lines.join('\n')}\n',
      );
    }
    return SkewResult.fromTrusted(
      ok: true,
      outcome: SkewOutcome.clean,
      report:
          'skew: OK (Layer 0 on '
          '${SkewLayer.zorphy.expectedMajorFor(expectedMajor)}.x, '
          'Layers 1 & 3 on major $expectedMajor, floors clear)',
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
        '--> fix: align zorphy and zorphy_annotation on the same 3.x release, '
        'and zuraffa_core, zuraffa and zuraffa_flutter on the '
        '$expectedMajor.x line at or above their surface floors',
      );
    }
    return SkewResult.fromTrusted(
      ok: false,
      outcome: outcome,
      report: '${lines.join('\n')}\n',
    );
  }

  /// The SkewLayer package name -> resolved version map, in layer order.
  ///
  /// Reads the pubspec of each [SkewLayer] package only: an unrelated
  /// transitive dependency's pubspec is never opened, so a malformed one
  /// cannot crash the contract (#2222). Non-layer packages are neither
  /// resolved nor checked for skew.
  Map<String, Version> _resolvePackages() {
    final config = ZfaPackageConfig.load(root);
    final resolved = <String, Version>{};
    _roots.clear();
    for (final layer in SkewLayer.values) {
      final packageRoot = config.rootOf(layer.package);
      if (packageRoot == null) continue;
      _roots[layer.package] = packageRoot;
      final version = ZfaPubspec.load(packageRoot).version;
      if (version != null) resolved[layer.package] = version;
    }
    return resolved;
  }

  /// The declared `surface_floor:` from a package's pubspec, or null.
  ///
  /// Reuses the guarded [ZfaPubspec] reader (issue #2040): CRLF-normalized and
  /// YAML-error-guarded, so an absent or unparseable floor yields null (the
  /// layer is then checked without a floor) instead of a raw exception.
  Version? _surfaceFloor(String packageName) {
    final entry = _resolvedRoots[packageName];
    if (entry == null) return null;
    return ZfaPubspec.load(entry).surfaceFloor;
  }

  /// The package name -> resolved root, populated by [_resolvePackages].
  Map<String, String> get _resolvedRoots => _roots;
  final Map<String, String> _roots = <String, String>{};
}
