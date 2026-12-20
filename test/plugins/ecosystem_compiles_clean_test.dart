import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skeleton/skeleton_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/composite_scaffolder.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/vocabulary_schema_exporter.dart';

import '../support/emitted_facade_gate.dart';
import '../support/zuraffa_core_gate.dart';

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
/// `compiles_clean_test.dart`). Its own gate,
/// `test/plugins/tui/tui_compiles_clean_test.dart`, resolves `zuraffa_tui` as
/// a hosted fixture dependency instead (issue #1252). The five emitters
/// covered here are pure Dart:
/// `PackagePlugin` now emits a self-contained library too (its v7 marker
/// interfaces retired, issue #272); the whole set is analyzed against the
/// facade this generator emits over the resolved kernel.
void main() {
  test('module, package, skeleton, composite and vocabulary emit compilable '
      'Dart', () {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json '
        '— the compiles-clean gate needs the resolved kernel dependency',
      );
      return;
    }

    final temp = Directory.systemTemp.createTempSync('zcg_ecosystem_clean_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final emitted = emitFacade(workspace: temp, coreRoot: coreRoot);
    // The consumer is its own package, a SIBLING of the facade: analyzing the
    // shared parent would also analyze the facade's own tests.
    final app = Directory('${temp.path}/app')..createSync();
    final lib = Directory('${app.path}/lib')..createSync(recursive: true);
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      facadeConsumerPubspec(
        name: 'zcg_ecosystem_clean',
        emitted: emitted,
        coreRoot: coreRoot,
      ),
    );

    final emitters = <String, String>{
      'module.dart': ModulePlugin(
        module: const ModuleSpec(name: 'Catalog', features: ['product']),
      ).emit(),
      'module_lifecycle.dart': ModulePlugin(
        module: const ModuleSpec(
          name: 'Catalog',
          features: ['product'],
          dependsOn: ['session'],
          lifecycle: true,
        ),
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
      'vocabulary.dart': VocabularySchemaExporter(registry: UiNodeRegistry())
          .emit(),
    };
    for (final entry in emitters.entries) {
      File('${lib.path}/${entry.key}').writeAsStringSync(entry.value);
    }

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted output does not compile:\n${analyze.stdout}',
    );
  });
}
