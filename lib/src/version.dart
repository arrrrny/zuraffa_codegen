/// Version constants for the zuraffa_codegen generator.
///
/// Kept in lockstep with the `version:` in `pubspec.yaml` and the
/// `zuraffa_core` kernel line (arrrrny/zuraffa#2257).
library;

import 'package:pub_semver/pub_semver.dart';

/// The package version of `zuraffa_codegen` (prerelease line `8.0.0-dev.N`).
const String packageVersion = '8.0.0-dev.72';

/// The version the `zfa` tool reports for its generator backend.
///
/// Equal to [packageVersion] so a single bump moves both.
const String zfaToolVersion = packageVersion;

/// The `environment: sdk` floor this package itself declares.
///
/// Mirrored from `pubspec.yaml` and pinned by
/// `test/release/package_metadata_test.dart`: the generator cannot run on an
/// SDK older than the one it was built for, so this is also the floor every
/// emitted pubspec declares.
const String packageSdkConstraint = '^3.14.0';

/// The `zorphy` line this package itself resolves.
///
/// Mirrored from `pubspec.yaml` and pinned by
/// `test/release/package_metadata_test.dart`. A scaffolded app builds its
/// parts with the same builder this generator runs, so it declares the same
/// line instead of a frozen copy of it.
const String packageZorphyConstraint = '^3.11.9';

/// The `zorphy_annotation` line this package itself resolves.
///
/// Mirrored from `pubspec.yaml` and pinned by
/// `test/release/package_metadata_test.dart`. The annotation package is the
/// runtime half: generated parts reference its annotations, so emitted apps
/// keep it in `dependencies:` while `zorphy` (the builder) stays dev-only.
const String packageZorphyAnnotationConstraint = '^3.11.9';

/// The `environment: sdk` lower bound every emitted pubspec declares.
///
/// It is the language version the emitter's own output is proven stable
/// under: `zuraffa`'s Format step formats the emitted tree at exactly this
/// version and finds it byte-identical. Declaring a floor below it — `^3.11.0`
/// until arrrrny/zuraffa_codegen#456 — made a bare `dart format` parse the
/// emitted tree at 3.11 and rewrite the emitter's tall-style bytes, which is
/// why that repo carried a `--language-version` pin nobody could guess.
///
/// It is the package's own floor: an emitted app depends on this generator's
/// output, so a lower floor would be a claim this package cannot keep
/// (issue #733).
const String emittedSdkConstraint = packageSdkConstraint;

/// The Dart language version an SDK [constraint] pins: its lower bound.
///
/// This is the language of the tree an emitted pubspec describes, never
/// dart_style's own ceiling (`DartFormatter.latestLanguageVersion`): the
/// facade's `dart format` gate parses at the `environment: sdk` floor, so the
/// emitter must format at that same floor. Formatting at the ceiling works
/// only while the two agree; a future language-version-dependent formatting
/// rule would put the verify pin and the gate back in disagreement
/// (issue #1353).
Version sdkLanguageVersion(String constraint) {
  final parsed = VersionConstraint.parse(constraint);
  final min = switch (parsed) {
    // `Version` itself implements `VersionRange` (`min` is itself), so an
    // exact pin and a range share this case.
    VersionRange(:final Version min) => min,
    _ => null,
  };
  if (min == null) {
    throw ArgumentError.value(
      constraint,
      'constraint',
      'an SDK constraint must declare a lower bound',
    );
  }
  return min;
}

/// The `environment: flutter` floor every emitted Flutter pubspec declares.
///
/// Flutter ships a bundled Dart SDK, so the floor must never admit a Flutter
/// whose Dart is older than [emittedSdkConstraint]: Flutter 3.47.0 ships Dart
/// 3.13.0, and Flutter 3.50.0 ships Dart 3.14.0. It is also at or above the
/// floor `zuraffa_flutter`'s `verification/` harness and
/// `tools/flutter_smoke_gate.sh` declare (3.47.0), so the emitted facade never
/// undercuts the harness that proves it (issue #773).
const String emittedFlutterConstraint = '>=3.50.0';

/// The hosted Layer 3 line this generator was verified against.
///
/// An emitted app pins `zuraffa` to this line and `zuraffa_core` to
/// [packageZuraffaCoreConstraint] (the pubspec-mirrored kernel floor, equal
/// to this line only while the facade is unheld), never to [packageVersion]:
/// a release commit bumps the package version *before* that version is hosted,
/// so a self-pin makes `dart pub get` fail inside every gate that builds an
/// emitted app (issue #405).
///
/// Update it in the release commit only AFTER the line is hosted.
/// `test/release/layer_line_test.dart` pins it to the `zuraffa` /
/// `zuraffa_core` versions this package resolves, so a stale value is red
/// instead of silently emitted.
const String layerLine = '8.0.0-dev.72';

/// The `zuraffa_core` kernel floor this generator emits.
///
/// Mirrored from `pubspec.yaml`'s `dependencies.zuraffa_core` and pinned by
/// `test/release/package_metadata_test.dart`. Emitted apps declare this floor —
/// not [layerLine], the `zuraffa` facade line — because the facade can be held
/// back while the kernel advances, and generated code (the X-Ray seed seam, the
/// durable storage backends) needs the kernel that introduced the APIs it emits
/// (issue #2216: admitting `dev.66`/`dev.67` made `zfa_xray.dart` fail to
/// compile).
const String packageZuraffaCoreConstraint = '^8.0.0-dev.75';

/// The bare [packageZuraffaCoreConstraint] version, for emission sites that
/// need the version without the caret.
const String emittedCoreVersion = '8.0.0-dev.75';
