import 'dart:convert';
import 'dart:io';

/// Appends a `dependency_overrides` block resolving `zuraffa_core` to
/// [coreRoot] in the emitted facade's pubspec, so a compiles-clean gate
/// measures the emitted code against the kernel the manifest was read from.
void overrideCore(Directory facade, Directory coreRoot) {
  final pubspec = File('${facade.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    '${pubspec.readAsStringSync()}'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n',
  );
}

/// Resolves a package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// `rootUri` is resolved exactly as the package config defines it: relative to
/// the config's own directory. One resolution shared by every gate, so the
/// copies cannot drift apart again.
Directory? resolvedPackageRoot(String name, {File? configFile}) {
  final config = configFile ?? File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  try {
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return null;
    final packages = decoded['packages'];
    if (packages is! List) return null;
    for (final entry in packages) {
      if (entry is Map && entry['name'] == name) {
        final uri = entry['rootUri'] as String?;
        if (uri == null) return null;
        // `rootUri` is relative to the directory holding package_config.json
        // (`.dart_tool/`), not the package root.
        final base = config.parent.uri;
        final resolved = base.resolve(uri);
        if (resolved.scheme != 'file') return null;
        final dir = Directory.fromUri(resolved);
        return dir.existsSync() ? dir : null;
      }
    }
  } on FormatException {
    return null;
  }
  return null;
}

/// The `zuraffa_core` package root this checkout resolves, or `null`.
Directory? zuraffaCorePackageRoot({File? configFile}) =>
    resolvedPackageRoot('zuraffa_core', configFile: configFile);

/// The `zuraffa` and `zuraffa_core` roots this checkout resolves, or `null`
/// when either is missing.
///
/// The pair a gate overrides its throwaway package with, so the gate measures
/// the emitted code against the line this generator resolved instead of
/// whatever the registry hosts (issue #405).
({Directory zuraffa, Directory zuraffaCore})? resolvedLayerLineRoots({
  File? configFile,
}) {
  final zuraffa = resolvedPackageRoot('zuraffa', configFile: configFile);
  final core = resolvedPackageRoot('zuraffa_core', configFile: configFile);
  if (zuraffa == null || core == null) return null;
  return (zuraffa: zuraffa, zuraffaCore: core);
}

/// Appends a `dependency_overrides` block pinning `zuraffa` and `zuraffa_core`
/// to [zuraffaRoot] / [zuraffaCoreRoot] in [project]'s pubspec.
///
/// Idempotent: a project that already carries overrides is left untouched, so
/// a gate may call this before every `dart pub get` it runs.
void overrideLayerLine(
  Directory project, {
  required Directory zuraffaRoot,
  required Directory zuraffaCoreRoot,
}) {
  final pubspec = File('${project.path}/pubspec.yaml');
  final source = pubspec.readAsStringSync();
  if (source.contains('dependency_overrides:')) return;
  pubspec.writeAsStringSync(
    '$source'
    'dependency_overrides:\n'
    '  zuraffa:\n'
    '    path: ${zuraffaRoot.path}\n'
    '  zuraffa_core:\n'
    '    path: ${zuraffaCoreRoot.path}\n',
  );
}
