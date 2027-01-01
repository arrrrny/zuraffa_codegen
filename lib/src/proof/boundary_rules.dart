// zci-manifest-check: ignore-file — proof auditor — names the banned symbols it detects
part of 'boundary_hygiene_auditor.dart';

enum BoundaryRule {
  /// CRUD axis: Repository -> DataSource (`ZFA001`).
  crudAxis('ZFA001'),

  /// Behavioral axis: Service -> Provider (`ZFA002`).
  behavioralAxis('ZFA002'),

  /// Zero `*Impl` suffixes (`ZFA003`).
  noImpl('ZFA003'),

  /// Domain & presentation purity (`ZFA004`).
  purity('ZFA004'),

  /// UseCase dependency inversion (`ZFA005`).
  dependencyInversion('ZFA005'),

  /// Trusted boundary & context-last (`ZFA006`).
  trustedBoundary('ZFA006'),

  /// No lifecycle booleans (`ZFA007`).
  noBoolFlags('ZFA007'),

  /// UI & store contract skew (`ZFA008`).
  contractSkew('ZFA008'),

  /// Wire/persistence types must be zorphy archetypes (`ZFA010`).
  zorphyWire('ZFA010'),

  /// Deterministic durable task identity (`ZFA009`).
  durableTaskIdentity('ZFA009'),

  /// Dart syntax / parse errors (`ZFA000`).
  ///
  /// Numbered below the family on purpose: a file that does not parse can be
  /// proven by none of the other rules, so it is reported as the sentinel.
  syntaxError('ZFA000'),

  /// No `dynamic` type annotations (`ZFA011`).
  noDynamic('ZFA011'),

  /// No legacy `fromJson` / `toJson` JSON members or calls (`ZFA012`).
  noLegacyJson('ZFA012'),

  /// No Hive persistence descriptors or `hiveCe(...)` calls (`ZFA013`).
  noHivePersistence('ZFA013'),

  /// No `// ignore:` / `// ignore_for_file:` suppressions (`ZFA014`), except a
  /// floor-compat `// ignore: deprecated_member_use` on a tree whose `xml`
  /// floor is below 7.4.0, where `XmlNodeBuilder` does not exist and the
  /// suppression is necessary (#2669).
  noLintSuppression('ZFA014'),

  /// Consumer apps hold no hand-written architecture glue (`ZFA015`).
  handWrittenGlue('ZFA015'),

  /// Consumer apps hold no v7 locator / reactivity (`ZFA016`).
  v7Locator('ZFA016'),

  /// Consumer apps hold no v7 cancellation tokens or 7.x framework imports
  /// (`ZFA017`).
  v7Cancellation('ZFA017'),

  /// A durable phase body reads the wall clock or a random source (`ZFA018`).
  phaseWallClock('ZFA018'),

  /// A federated plugin workspace is not cohesive (`ZFA019`).
  federatedPluginHygiene('ZFA019'),

  /// The generated X-Ray seam is not release-safe (`ZFA020`).
  xrayReleaseGuard('ZFA020');

  /// Creates a rule with its wire [code].
  const BoundaryRule(this.code);

  /// The stable `ZFA0NN` wire token.
  final String code;

  /// The remediation hint every violation of this rule carries.
  String get fixHint => switch (this) {
    crudAxis =>
      'name domain interfaces <Entity>Repository and put concrete '
          '<Entity>DataSource classes in lib/src/data/datasources/',
    behavioralAxis =>
      'name domain interfaces <Capability>Service and put concrete '
          '<Capability>Provider classes in lib/src/data/providers/',
    noImpl =>
      'rename the type or file after the role it plays (Generator, Emitter, '
          'Factory) — never an *Impl implementation detail',
    purity =>
      'move flutter/data/platform code out of domain & presentation; decode '
          'external maps at the data boundary with .fromWire, not .fromTrusted',
    dependencyInversion =>
      'depend on the *Repository / *Service interface, never a concrete '
          '*DataSource / *Provider',
    trustedBoundary =>
      'return Result<T, AppFailure> (or Future/Stream of it) and take '
          'ZfaContext as the last parameter',
    noBoolFlags =>
      'replace the boolean flag with an AsyncSlice<T> / explicit state — '
          'behavioral APIs take no lifecycle booleans',
    contractSkew =>
      'align the UiScreenDocument binding paths and contractId selectors with '
          'the @ZorphyState / @ZorphyEntity fields and ZfaTypeRegistry',
    zorphyWire =>
      'declare the type as an abstract \$<Name> spec carrying a @Zorphy* '
          'annotation and add a <name>.zorphy.dart part directive — never '
          'write a concrete class with a hand-rolled toWire/fromWire',
    durableTaskIdentity =>
      'pass deterministic intent fields (e.g., input.orderId) instead of '
          'runtime context, wall-clock reads or random generators',
    syntaxError => 'fix the syntax error, then re-run the proof check',
    noDynamic =>
      'replace dynamic with Object? and decode payloads with '
          '<Model>.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow()',
    noLegacyJson =>
      'replace fromJson/toJson with Zorphy fromWire(..., mode: '
          'ZorphyWireMode.strict).getOrThrow() and toWire()',
    noHivePersistence =>
      'use ZfaPersistenceDescriptor.sqlite(...) or '
          'ZfaPersistenceDescriptor.fileWal(...) — the Hive backend is out of '
          'scope',
    noLintSuppression =>
      'remove the suppression and fix the underlying analyzer finding; a '
          '// ignore: deprecated_member_use is exempt only when the tree declares '
          'an xml floor below 7.4.0 (#2669)',
    handWrittenGlue =>
      'regenerate with zfa make; if the shape cannot be generated, that is a '
          'zuraffa_codegen gap — file it, do not hand-write',
    v7Locator =>
      'resolve through ZfaContainer; reactive state is ZfaSignal / '
          'AsyncSlice',
    v7Cancellation =>
      'call ZfaContext.throwIfCancelled() and return Result instead of a '
          'CancelToken; bump to the v8 line',
    phaseWallClock =>
      'take time from ZfaContext.clock / ZfaPhaseRuntime and ids from '
          'RandomIdService',
    federatedPluginHygiene =>
      'endorse every platform implementation with flutter.plugin.platforms.'
          '<os>.default_package, name the interface <name>_platform_interface '
          'with a verified token, keep every member version in lockstep, drop '
          'dependency_overrides and v7 constraints, dispose the platform in '
          'ZfaModule.stop(), and commit hardened launch CI',
    xrayReleaseGuard =>
      'keep every ext.zuraffa.* registration and every diagnostic field inside '
          'the debug-only assert / kDebugMode guard of the generated '
          'zfa_xray.dart, and reach the seam only through its generated probes',
  };
}

/// One rule violation at [path].
@ZorphyValue()
class $BoundaryViolation {
  /// Creates a violation of [rule] at [path] with [message].
  ///
  /// [line] and [column] locate the offending token for rules that report a
  /// precise position (`ZFA009`); the tree-scoped rules leave them at `0`.
  const $BoundaryViolation({
    required this.rule,
    required this.path,
    required this.message,
    this.line = 0,
    this.column = 0,
  });

  /// The rule that was broken.
  final BoundaryRule rule;

  /// The repo-relative path of the offending file.
  final String path;

  /// What is wrong, in one line.
  final String message;

  /// The 1-based source line of the offending token, or `0` when unlocated.
  final int line;

  /// The 1-based source column of the offending token, or `0` when unlocated.
  final int column;
}

/// The derived wire names, report line and typed diagnostic of a
/// [BoundaryViolation].
extension BoundaryViolationReport on BoundaryViolation {
  /// The stable `ZFA0NN` code.
  String get code => rule.code;

  /// The stable `ZFA0NN` code, under its wire name.
  String get ruleId => rule.code;

  /// The repo-relative path of the offending file, under its wire name.
  String get filePath => path;

  /// The full report line, ending with the `--> fix:` prescription.
  String get reportLine => '$code $path: $message\n--> fix: ${rule.fixHint}';

  /// This finding as a typed [ProofDiagnostic].
  ///
  /// `ZFA009` is the one rule whose grade depends on the run: a warning by
  /// default, an error under [strict]. Every other rule is always an error.
  ProofDiagnostic toDiagnostic({required bool strict}) =>
      ProofDiagnostic.fromTrusted(
        code: code,
        severity: rule == BoundaryRule.durableTaskIdentity && !strict
            ? ProofSeverity.warning
            : ProofSeverity.error,
        filePath: path,
        line: line,
        column: column,
        message: message,
        fixHint: '--> fix: ${rule.fixHint}',
      );
}

/// Audits a source tree for the proof.v2 boundary rules.
