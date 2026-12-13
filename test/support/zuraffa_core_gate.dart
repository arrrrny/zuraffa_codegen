import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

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

/// Resolves [packageName]'s root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// `rootUri` is resolved exactly as the package config defines it: relative to
/// the config's own directory. One resolution shared by every gate, so the
/// copies cannot drift apart again.
Directory? resolvedPackageRoot(String packageName, {File? configFile}) {
  final config = configFile ?? File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  try {
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return null;
    final packages = decoded['packages'];
    if (packages is! List) return null;
    for (final entry in packages) {
      if (entry is Map && entry['name'] == packageName) {
        final uri = entry['rootUri'] as String?;
        if (uri == null) return null;
        // `rootUri` is relative to the directory holding package_config.json
        // (`.dart_tool/`), not the package root. The base is made absolute
        // first: a relative base would leave a relative `rootUri` schemeless.
        final base = config.absolute.parent.uri;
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

/// Resolves the `zuraffa_core` package root, or `null` when it cannot be found.
Directory? zuraffaCorePackageRoot({File? configFile}) =>
    resolvedPackageRoot('zuraffa_core', configFile: configFile);

/// The `zuraffa_core` version this package resolves, read from the resolved
/// package's own `pubspec.yaml`, or `null` when it cannot be read.
///
/// The emitters stamp it into their header comment; a hardcoded copy drifts
/// from the dependency the gates actually certify against.
String? zuraffaCoreVersion({File? configFile}) {
  final root = zuraffaCorePackageRoot(configFile: configFile);
  if (root == null) return null;
  final pubspec = File.fromUri(root.uri.resolve('pubspec.yaml'));
  if (!pubspec.existsSync()) return null;
  final doc = loadYaml(pubspec.readAsStringSync());
  if (doc is! YamlMap) return null;
  final version = doc['version'];
  return version is String && version.trim().isNotEmpty ? version.trim() : null;
}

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

/// The `zorphy` and `zorphy_annotation` roots this checkout resolves, or
/// `null` when either is missing.
///
/// The pair must move together: `zorphy` is the generator and
/// `zorphy_annotation` the types its output implements, and a resolver is free
/// to pair a newer annotation with an older generator (both constraints are
/// carets). The generated parts then miss members the annotation declares, and
/// every emitted tree stops compiling. A gate that builds an emitted app pins
/// both to the pair this generator was certified against.
({Directory zorphy, Directory zorphyAnnotation})? resolvedZorphyRoots({
  File? configFile,
}) {
  final zorphy = resolvedPackageRoot('zorphy', configFile: configFile);
  final annotation = resolvedPackageRoot(
    'zorphy_annotation',
    configFile: configFile,
  );
  if (zorphy == null || annotation == null) return null;
  return (zorphy: zorphy, zorphyAnnotation: annotation);
}

/// Appends or merges a `dependency_overrides` block pinning the `zorphy` /
/// `zorphy_annotation` pair to [zorphyRoot] / [zorphyAnnotationRoot] in
/// [project]'s pubspec.
void overrideZorphyPair(
  Directory project, {
  required Directory zorphyRoot,
  required Directory zorphyAnnotationRoot,
}) => _overridePaths(project, {
  'zorphy': zorphyRoot,
  'zorphy_annotation': zorphyAnnotationRoot,
});

/// Appends or merges a `dependency_overrides` block pinning `zuraffa` and
/// `zuraffa_core` to [zuraffaRoot] / [zuraffaCoreRoot] in [project]'s pubspec.
///
/// Idempotent per entry: an override the pubspec already carries is left
/// alone, and unrelated overrides are preserved, so a gate may call this
/// before every `dart pub get` it runs.
void overrideLayerLine(
  Directory project, {
  required Directory zuraffaRoot,
  required Directory zuraffaCoreRoot,
}) => _overridePaths(project, {
  'zuraffa': zuraffaRoot,
  'zuraffa_core': zuraffaCoreRoot,
});

/// Appends or merges [entries] as path `dependency_overrides` in [project]'s
/// pubspec, preserving every override it already carries.
void _overridePaths(Directory project, Map<String, Directory> entries) {
  final pubspec = File('${project.path}/pubspec.yaml');
  final source = pubspec.readAsStringSync();
  final document = loadYaml(source);
  final overrides = document is YamlMap
      ? document['dependency_overrides']
      : null;
  final missing = [
    for (final entry in entries.entries)
      if (overrides is! YamlMap || overrides[entry.key] == null)
        '  ${entry.key}:\n    path: ${entry.value.path}\n',
  ].join();
  if (missing.isEmpty) return;

  final header = RegExp(
    r'^dependency_overrides:[ \t]*$',
    multiLine: true,
  ).firstMatch(source);
  if (header == null) {
    final separator = source.endsWith('\n') ? '' : '\n';
    pubspec.writeAsStringSync(
      '$source${separator}dependency_overrides:\n$missing',
    );
    return;
  }
  final lineEnd = source.indexOf('\n', header.end);
  final insertAt = lineEnd == -1 ? source.length : lineEnd + 1;
  pubspec.writeAsStringSync(
    '${source.substring(0, insertAt)}'
    '${lineEnd == -1 ? '\n' : ''}$missing'
    '${source.substring(insertAt)}',
  );
}

/// The `zuraffa_core` version this checkout actually resolves, read from the
/// resolved package's own `pubspec.yaml`.
///
/// A gate that emits code and then *runs* it must stamp the kernel it is really
/// compiling against. A hardcoded stamp announces the surface it was written
/// against, so a release bump silently pairs old emitted code with a new kernel
/// — `layerLine` moves, the stamp does not, and the emitted imports describe a
/// surface the resolved kernel no longer has.
///
/// Throws when the version cannot be read: a gate that cannot name its own
/// kernel must fail loudly rather than emit for a guess.
String resolvedCoreVersion() {
  final root = resolvedPackageRoot('zuraffa_core');
  if (root == null) {
    throw StateError(
      'zuraffa_core is not resolvable from package_config.json, so a gate that '
      'runs emitted code cannot name the kernel it compiles against.',
    );
  }
  final pubspec = File('${root.path}/pubspec.yaml');
  if (!pubspec.existsSync()) {
    throw StateError(
      'resolved zuraffa_core has no pubspec.yaml at ${root.path}',
    );
  }
  final match = RegExp(
    r'^version:[ \t]*(\S+)',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());
  final version = match?.group(1);
  if (version == null) {
    throw StateError(
      'the resolved zuraffa_core pubspec declares no parsable version.',
    );
  }
  return version;
}
