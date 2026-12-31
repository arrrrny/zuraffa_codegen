part of 'app_hygiene_auditor.dart';

/// The `zuraffa*` packages an app resolves, read from its package config.
///
/// A 7.x version is what `ZFA017` reports: the import may look harmless, the
/// resolved package is the v7 framework.
final class _ZuraffaPackages {
  const _ZuraffaPackages(this._versions);

  /// Reads the app's resolved `zuraffa*` versions.
  ///
  /// Uses [ZfaPackageConfig.load] — which walks to the workspace root for a
  /// workspace member (issue #2040) — and [ZfaPubspec.load] for each
  /// `zuraffa*` package's declared version, so a quoted `version:` or a nested
  /// `version:` key cannot corrupt the read (#2043). A corrupt config or an
  /// unreadable pubspec fails closed: no version is invented and no
  /// version-based finding is raised.
  factory _ZuraffaPackages.read(String root) {
    final ZfaPackageConfig config;
    try {
      config = ZfaPackageConfig.load(root);
    } on ZfaMisuseError {
      return const _ZuraffaPackages(<String, String>{});
    }
    final versions = <String, String>{};
    for (final entry in config.packages) {
      if (!entry.name.startsWith('zuraffa')) continue;
      final version = _versionOf(entry.root);
      if (version == null) continue;
      versions[entry.name] = version;
    }
    return _ZuraffaPackages(versions);
  }

  final Map<String, String> _versions;

  /// The resolved version of [package], or `null` when it does not resolve.
  String? versionOf(String package) => _versions[package];

  /// The version the package at [packageRoot] declares, or `null` when it does
  /// not resolve or its pubspec is not a readable semantic version.
  static String? _versionOf(String packageRoot) {
    try {
      return ZfaPubspec.load(packageRoot).version?.toString();
    } on ZfaMisuseError {
      return null;
    } on FormatException {
      return null;
    }
  }
}

/// The `.zfa/proof_allowlist.json` migration window.
final class _Allowlist {
  const _Allowlist(this._exempt, this.issues);

  /// Reads [file]; a missing file exempts nothing, and an unreadable one is
  /// itself a finding so a corrupt list can never be a silent exemption.
  factory _Allowlist.read(File file, {required String filePath}) {
    if (!file.existsSync()) {
      return const _Allowlist(<String>{}, <ProofDiagnostic>[]);
    }
    final exempt = <String>{};
    final issues = <ProofDiagnostic>[];
    void unproven(String message) => issues.add(
      ProofDiagnostic.fromTrusted(
        code: AppHygieneAuditor.allowlistCode,
        severity: ProofSeverity.error,
        filePath: filePath,
        line: 0,
        column: 0,
        message: message,
        fixHint:
            '--> fix: give every entry a reason, a tracking issue and an '
            'expiry, or delete it',
      ),
    );
    final Object? decoded;
    try {
      decoded = jsonDecode(file.readAsStringSync());
    } on FormatException {
      unproven('$filePath is not valid JSON, so it exempts nothing');
      return _Allowlist(exempt, issues);
    }
    final entries = decoded is Map<String, Object?> ? decoded['entries'] : null;
    if (entries is! Map<String, Object?>) {
      unproven('$filePath declares no "entries" object, so it exempts nothing');
      return _Allowlist(exempt, issues);
    }
    for (final entry in entries.entries) {
      final fields = entry.value;
      final missing = <String>[];
      for (final field in AppHygieneAuditor.allowlistFields) {
        final value = fields is Map<String, Object?> ? fields[field] : null;
        if (value is String && value.trim().isNotEmpty) continue;
        missing.add(field);
      }
      if (missing.isEmpty) {
        exempt.add(normalizeRepoPath(entry.key));
        continue;
      }
      unproven(
        'allowlist entry "${entry.key}" is missing ${missing.join(', ')} — an '
        'unproven entry exempts nothing',
      );
    }
    return _Allowlist(exempt, issues);
  }

  final Set<String> _exempt;

  /// The entries that prove nothing, one finding each.
  final List<ProofDiagnostic> issues;

  /// Whether [relPath] carries a fully reasoned, tracked and dated entry.
  bool exempts(String relPath) => _exempt.contains(normalizeRepoPath(relPath));
}
