import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skeleton/skeleton_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/composite_scaffolder.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart';

/// Compiles-clean gate for the ZCG-010 ecosystem emitters (issue #44).
///
/// The per-plugin suites only assert substrings and
/// `parseString(...).errors.isEmpty` — syntax, never semantics — which is why
/// `PackagePlugin` shipped emitting `implements PackageCompatibility,
/// PackageUseCaseTool` with no import directive: both symbols were unresolved
/// and the scaffold could not be analyzed in a consumer, yet every test stayed
/// green (review finding on #78). This gate runs the real analyzer over each
/// new emitter's actual output.
///
/// **Scope.** `TuiPlugin` is excluded: its output imports
/// `package:zuraffa_tui`, which is not a resolved dependency of this pure-Dart
/// package, so the analyzer would report an unresolved import rather than a
/// defect under test (the same reason the router emitter is excluded from
/// `compiles_clean_test.dart`). The five emitters covered here are pure Dart:
/// `PackagePlugin` resolves its framework symbols from the real `zuraffa`
/// package; the other four emit self-contained libraries.
void main() {
  test('module, package, skeleton, composite and vocabulary emit compilable '
      'Dart', () {
    final zuraffaRoot = _zuraffaPackageRoot();
    if (zuraffaRoot == null) {
      markTestSkipped(
        'zuraffa package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa dependency',
      );
      return;
    }

    final temp = Directory.systemTemp.createTempSync('zcg_ecosystem_clean_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_ecosystem_clean\n'
      'environment:\n'
      '  sdk: ^3.11.0\n'
      'dependencies:\n'
      '  zuraffa:\n'
      '    path: ${zuraffaRoot.path}\n',
    );

    final emitters = <String, String>{
      'module.dart': ModulePlugin(
        module: const ModuleSpec(name: 'Catalog', features: ['product']),
      ).emit(),
      'package.dart': PackagePlugin(
        package: const PackageSpec(name: 'ledger', mode: 'zfa.package_mode'),
      ).emit(),
      'skeleton.dart': SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 'feature', bones: ['lib', 'test']),
      ).emit(),
      'composite.dart': CompositeScaffolder(
        name: 'LoginSurface',
        children: ['zfa.button', 'zfa.label'],
      ).emit(),
      'vocabulary.dart': VocabularySchemaExporter(
        registry: UiNodeRegistry(),
      ).emit(),
    };
    for (final entry in emitters.entries) {
      File('${lib.path}/${entry.key}').writeAsStringSync(entry.value);
    }

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: temp.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not compile:\n${analyze.stdout}',
    );
  });
}

/// Resolves the `zuraffa` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// A hosted `zuraffa` dependency resolves straight from its own
/// `package_config.json` entry. In the monorepo git checkout the generator
/// consumes, `zuraffa` is not a direct dependency — it is the parent of the
/// `zuraffa_core` checkout — so that layout is the fallback. When neither
/// resolves, the caller decides: the gate must hold in CI, never silently skip.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;

  String? rootUriFor(String name) {
    for (final entry in packages) {
      if (entry is Map && entry['name'] == name) {
        return entry['rootUri'] as String?;
      }
    }
    return null;
  }

  Directory? asDirectory(String? uri) {
    if (uri == null) return null;
    var path = uri;
    if (path.startsWith('file://')) {
      path = path.substring('file://'.length);
    }
    final dir = Directory(path);
    return dir.existsSync() ? dir : null;
  }

  // A hosted `zuraffa` dependency: its own package_config entry.
  final direct = asDirectory(rootUriFor('zuraffa'));
  if (direct != null && _isZuraffaPackage(direct)) return direct;

  // The monorepo git checkout: `zuraffa` is the parent of `zuraffa_core`. The
  // parent must actually BE the package — a hosted `zuraffa_core` has a parent
  // too (the pub cache directory), which exists but is no package at all, and
  // a `path:` dependency on it fails `dart pub get` with a confusing
  // "No pubspec.yaml found for package zuraffa".
  final coreRoot = asDirectory(rootUriFor('zuraffa_core'));
  if (coreRoot != null && _isZuraffaPackage(coreRoot.parent)) {
    return coreRoot.parent;
  }
  return null;
}

/// Whether [dir] is the `zuraffa` package itself — a `pubspec.yaml` declaring
/// `name: zuraffa`. Existence of the directory is not enough.
bool _isZuraffaPackage(Directory dir) {
  final pubspec = File('${dir.path}/pubspec.yaml');
  if (!pubspec.existsSync()) return false;
  return pubspec.readAsStringSync().contains(
    RegExp(r'^name:\s*zuraffa\s*$', multiLine: true),
  );
}
