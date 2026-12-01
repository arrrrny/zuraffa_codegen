import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/module/module_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/skeleton/skeleton_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/tui/tui_plugin.dart';

/// The ecosystem generators (ZCG-010 / issue #44).
///
/// The contract under test, shared by all four:
///
///  * emission is 100% `package:code_builder` (no `StringBuffer`), deterministic
///    and parses as a valid Dart compilation unit;
///  * no generator imports Flutter or `nocterm` — `TuiPlugin` targets
///    `package:zuraffa_tui` screens by reference only;
///  * each plugin declares a stable id and the capability it provides.
void main() {
  group('TuiPlugin — zuraffa_tui screens, no nochterm', () {
    test('emits a screen class referencing package:zuraffa_tui', () {
      final source = TuiPlugin(
        screen: const TuiScreen(name: 'Dashboard', widgets: ['label', 'list']),
      ).emit();

      expect(source, contains('class DashboardScreen'));
      expect(source, contains("'label'"));
      expect(source, contains("'list'"));
      expect(
        source,
        contains("import 'package:zuraffa_tui/zuraffa_tui.dart';"),
      );
      expect(source, isNot(contains('nocterm')));
      expect(source, isNot(contains('package:flutter')));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('is deterministic', () {
      final a = TuiPlugin(
        screen: const TuiScreen(name: 'S', widgets: ['x']),
      ).emit();
      final b = TuiPlugin(
        screen: const TuiScreen(name: 'S', widgets: ['x']),
      ).emit();
      expect(a, equals(b));
    });

    test('provides the ui capability', () {
      final plugin = TuiPlugin(screen: const TuiScreen(name: 'S'));
      expect(plugin.id, 'tui');
      expect(plugin.provides, contains(Capability.ui));
    });
  });

  group('ModulePlugin — micro-frontend module', () {
    test('emits a module facade composing feature contracts', () {
      final source = ModulePlugin(
        module: const ModuleSpec(
          name: 'Catalog',
          features: ['product', 'cart'],
        ),
      ).emit();

      expect(source, contains('class CatalogModule'));
      expect(source, contains("'product'"));
      expect(source, contains("'cart'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('is deterministic', () {
      final a = ModulePlugin(
        module: const ModuleSpec(name: 'M', features: ['a']),
      ).emit();
      final b = ModulePlugin(
        module: const ModuleSpec(name: 'M', features: ['a']),
      ).emit();
      expect(a, equals(b));
    });

    test('declares a stable id', () {
      final plugin = ModulePlugin(module: const ModuleSpec(name: 'M'));
      expect(plugin.id, 'module');
      expect(plugin.name, isNotEmpty);
    });
  });

  group('PackagePlugin — zfa package create SDK scaffold', () {
    test('emits a v8 package scaffold with compatibility + usecase tool', () {
      final source = PackagePlugin(
        package: const PackageSpec(name: 'ledger', mode: 'zfa.package_mode'),
      ).emit();

      expect(source, contains('class LedgerPackage'));
      expect(source, contains('PackageCompatibility'));
      expect(source, contains('PackageAgentTools'));
      expect(
        source,
        contains("import 'package:zuraffa/zuraffa.dart';"),
      );
      expect(source, contains("'zfa.package_mode'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('is deterministic', () {
      final a = PackagePlugin(
        package: const PackageSpec(name: 'p', mode: 'zfa.package_mode'),
      ).emit();
      final b = PackagePlugin(
        package: const PackageSpec(name: 'p', mode: 'zfa.package_mode'),
      ).emit();
      expect(a, equals(b));
    });

    test('declares a stable id', () {
      final plugin = PackagePlugin(
        package: const PackageSpec(name: 'p', mode: 'zfa.package_mode'),
      );
      expect(plugin.id, 'package');
      expect(plugin.name, isNotEmpty);
    });
  });

  group('SkeletonPlugin — tar.gz bone export', () {
    test('emits a skeleton manifest of bone entries', () {
      final source = SkeletonPlugin(
        skeleton: const SkeletonSpec(
          name: 'feature',
          bones: ['lib', 'test', 'pubspec.yaml'],
        ),
      ).emit();

      expect(source, contains('class FeatureSkeleton'));
      expect(source, contains("'lib'"));
      expect(source, contains("'test'"));
      expect(source, contains("'pubspec.yaml'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('is deterministic', () {
      final a = SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 's', bones: ['a']),
      ).emit();
      final b = SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 's', bones: ['a']),
      ).emit();
      expect(a, equals(b));
    });

    test('plans the skeleton file under lib/src/skeleton', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 'feature', bones: ['lib']),
      ).plan(generation);

      expect(plan.operations.map((o) => o.path), [
        'lib/src/skeleton/feature_skeleton.dart',
      ]);
    });

    test('declares a stable id', () {
      final plugin = SkeletonPlugin(skeleton: const SkeletonSpec(name: 's'));
      expect(plugin.id, 'skeleton');
      expect(plugin.name, isNotEmpty);
    });
  });
}
