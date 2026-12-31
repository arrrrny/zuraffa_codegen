import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../../support/compiles_clean_gate.dart';
import '../../support/zuraffa_core_gate.dart';

const _productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

const _productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

/// The `pubspec.lock` a consumer pins when its `zuraffa_core` re-exports the
/// zorphy annotation surface (dev.68+). `GenerationContext.lockedCoreVersion`
/// reads `packages.zuraffa_core.version` from it, and that version decides
/// whether the direct annotation import is redundant.
String _lockWithCore(String coreVersion) =>
    '''
packages:
  zuraffa_core:
    dependency: "direct main"
    description:
      name: zuraffa_core
      source: hosted
    source: hosted
    version: "$coreVersion"
''';

/// The emitted layout's stub entity: the adapter only names the type, but
/// `ZfaSyncOutbox<Product, String>` bounds it to `ZorphyEntityBase<String>`,
/// so the stub implements the base the way a generated entity does — the wire
/// encoder being the one member the base requires (mirrors
/// test/plugins/compiles_clean_test.dart's `_entitySource`).
const _productStub = '''
import 'package:zuraffa_core/zuraffa_core.dart';

class Product implements ZorphyEntityBase<String> {
  const Product();

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      const <String, Object?>{};
}
''';

void main() {
  group('SyncPlugin — redundant zorphy_annotation import (#2477)', () {
    test(
      'drops the direct zorphy_annotation import when the kernel re-exports it',
      () async {
        final fs = InMemoryFileSystem();
        // A consumer lock pinning a re-exporting kernel (>= dev.68), so the
        // umbrella barrel carries the annotation surface and the direct import
        // is redundant.
        await fs.write('pubspec.lock', _lockWithCore('8.0.0-dev.72'));
        final generation = GenerationContext.create(fileSystem: fs);

        final plan = await SyncPlugin(entities: [_product()]).plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
            .content!;

        expect(
          content,
          isNot(
            contains(
              "import 'package:zorphy_annotation/zorphy_annotation.dart';",
            ),
          ),
          reason:
              'the umbrella barrel re-exports the annotation surface from '
              'dev.68, so the direct import is redundant (#2477)',
        );
        // The annotation reference still resolves — rerouted to the umbrella,
        // not dropped with the import.
        expect(content, contains('ZorphyPatch<Product>'));
        expect(
          content,
          contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
        );
        // The relative entity import is untouched by the remap.
        expect(
          content,
          contains("import '../domain/entities/product/product.dart';"),
        );
      },
    );

    test('the sync adapter compiles clean against a re-exporting kernel under '
        '--fatal-infos', () async {
      final coreRoot = zuraffaCorePackageRoot();
      final coreVersion = zuraffaCoreVersion();
      if (coreRoot == null || coreVersion == null) {
        markTestSkipped(
          'zuraffa_core not resolvable from package_config.json — the gate '
          'needs the resolved kernel dependency',
        );
        return;
      }
      final annotationRoot = resolvedPackageRoot('zorphy_annotation');
      if (annotationRoot == null) {
        markTestSkipped('zorphy_annotation not resolvable');
        return;
      }

      // Generate through the real plugin with a lock pinning the re-exporting
      // kernel, the way a consumer session would.
      final fs = InMemoryFileSystem();
      await fs.write('pubspec.lock', _lockWithCore(coreVersion));
      final generation = GenerationContext.create(fileSystem: fs);
      final plan = await SyncPlugin(entities: [_product()]).plan(generation);
      final adapter = plan.operations
          .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
          .content!;

      final gate = PooledCompilesCleanGate(
        processes: const LocalZfaProcessManager(),
        workspace: Directory.systemTemp.createTempSync('zcg_sync_clean_'),
      );
      final report = await gate.run([
        CompilesCleanFixture(
          name: 'sync-adapter',
          files: {
            'pubspec.yaml':
                'name: sync_clean_fixture\n'
                'publish_to: none\n'
                'environment:\n'
                '  sdk: $emittedSdkConstraint\n'
                'dependencies:\n'
                '  zuraffa_core: ^$coreVersion\n'
                '  zorphy_annotation: ^3.11.8\n'
                'dependency_overrides:\n'
                '  zuraffa_core:\n'
                '    path: ${coreRoot.path}\n'
                '  zorphy_annotation:\n'
                '    path: ${annotationRoot.path}\n',
            'lib/src/domain/entities/product/product.dart': _productStub,
            'lib/src/sync/product_sync_adapter.dart': adapter,
          },
        ),
      ]);

      expect(report.failures, isEmpty, reason: report.describe());
      expect(
        report.outcomes.single.analyze?.exitCode,
        0,
        reason:
            'the emitted adapter must analyze clean under '
            '--fatal-infos; the pre-fix redundant zorphy_annotation import '
            'is the unnecessary_import the issue reports',
      );
    });
  });
}
