part of 'app_hygiene_auditor.dart';

/// The `zuraffa*` packages an app resolves, read from its package config.
///
/// A 7.x version is what `ZFA017` reports: the import may look harmless, the
/// resolved package is the v7 framework.
final class _ZuraffaPackages {
  const _ZuraffaPackages(this._versions);

  /// Reads `<root>/.dart_tool/package_config.json`; a missing or unreadable
  /// config resolves nothing, so no version-based finding can be invented.
  factory _ZuraffaPackages.read(String root) {
    final configDir = p.join(root, '.dart_tool');
    final config = File(p.join(configDir, 'package_config.json'));
    if (!config.existsSync()) return const _ZuraffaPackages(<String, String>{});
    final Object? decoded;
    try {
      decoded = jsonDecode(config.readAsStringSync());
    } on FormatException {
      return const _ZuraffaPackages(<String, String>{});
    }
    if (decoded is! Map<String, Object?>) {
      return const _ZuraffaPackages(<String, String>{});
    }
    final packages = decoded['packages'];
    if (packages is! List<Object?>) {
      return const _ZuraffaPackages(<String, String>{});
    }
    final versions = <String, String>{};
    for (final entry in packages) {
      if (entry is! Map<String, Object?>) continue;
      final name = entry['name'];
      final rootUri = entry['rootUri'];
      if (name is! String || !name.startsWith('zuraffa')) continue;
      if (rootUri is! String) continue;
      // rootUri is a URI reference (a relative path or an absolute file
      // URI), never a plain path to join.
      final packageRoot = Uri.directory(configDir)
          .resolve(rootUri)
          .toFilePath();
      final version = _pubspecVersion(packageRoot);
      if (version == null) continue;
      versions[name] = version;
    }
    return _ZuraffaPackages(versions);
  }

  final Map<String, String> _versions;

  /// The resolved version of [package], or `null` when it does not resolve.
  String? versionOf(String package) => _versions[package];

  /// The `version:` a package's `pubspec.yaml` declares.
  static String? _pubspecVersion(String rootUri) {
    final pubspec = File(p.join(rootUri, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return null;
    final match = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec.readAsStringSync());
    return match?.group(1);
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
