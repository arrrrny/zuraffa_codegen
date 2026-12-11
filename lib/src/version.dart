/// Version constants for the zuraffa_codegen generator.
///
/// Kept in lockstep with the `version:` in `pubspec.yaml` and the
/// `zuraffa_core` kernel line (arrrrny/zuraffa#2257).
library;

/// The package version of `zuraffa_codegen` (prerelease line `8.0.0-dev.N`).
const String packageVersion = '8.0.0-dev.23';

/// The version the `zfa` tool reports for its generator backend.
///
/// Equal to [packageVersion] so a single bump moves both.
const String zfaToolVersion = packageVersion;

/// The hosted Layer 3 line this generator was verified against.
///
/// An emitted app pins `zuraffa` and `zuraffa_core` to this line, never to
/// [packageVersion]: a release commit bumps the package version *before* that
/// version is hosted, so a self-pin makes `dart pub get` fail inside every gate
/// that builds an emitted app (issue #405).
///
/// Update it in the release commit only AFTER the line is hosted.
/// `test/release/layer_line_test.dart` pins it to the `zuraffa` /
/// `zuraffa_core` versions this package resolves, so a stale value is red
/// instead of silently emitted.
const String layerLine = '8.0.0-dev.23';
