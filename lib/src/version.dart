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

/// The `environment: sdk` lower bound every emitted pubspec declares.
///
/// It is the language version the emitter's own output is proven stable
/// under: `zuraffa`'s Format step formats the emitted tree at exactly this
/// version and finds it byte-identical. Declaring a floor below it — `^3.11.0`
/// until arrrrny/zuraffa_codegen#456 — made a bare `dart format` parse the
/// emitted tree at 3.11 and rewrite the emitter's tall-style bytes, which is
/// why that repo carried a `--language-version` pin nobody could guess.
const String emittedSdkConstraint = '^3.13.0';
