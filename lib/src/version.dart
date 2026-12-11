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
