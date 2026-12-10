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

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// `rootUri` is resolved exactly as the package config defines it: relative to
/// the config's own directory. One resolution shared by every gate, so the two
/// copies cannot drift apart again.
Directory? zuraffaCorePackageRoot({File? configFile}) {
  final config = configFile ?? File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  try {
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return null;
    final packages = decoded['packages'];
    if (packages is! List) return null;
    for (final entry in packages) {
      if (entry is Map && entry['name'] == 'zuraffa_core') {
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
