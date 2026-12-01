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
/// `package_config.json` (the parent of the `zuraffa_core` git checkout), or
/// `null` when it cannot be found.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  String? coreRoot;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      coreRoot = entry['rootUri'] as String?;
      break;
    }
  }
  if (coreRoot == null) return null;
  var uri = coreRoot;
  if (uri.startsWith('file://')) {
    uri = uri.substring('file://'.length);
  }
  // zuraffa_core lives at <zuraffa-root>/zuraffa_core.
  final root = Directory(uri).parent;
  return root.existsSync() ? root : null;
}
