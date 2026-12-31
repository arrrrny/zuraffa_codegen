/// The `skin` plugin: emits the design system's typed asset constants (ZCG-010
/// / issue #69).
///
/// One colocated file is planned for an app's asset surface:
///
///  * `app_assets.dart` — an `abstract final class AppAssets` whose
///    `static const String` members are the assets the `pubspec.yaml` declares
///    (one per asset, one per file of a declared directory) plus one constant
///    per font family. A call site writes `AppAssets.imagesLogo` instead of a
///    string literal, so a renamed asset is a compile error rather than a
///    runtime "unable to load asset".
///
/// [verify] closes the other half of "validated against pubspec": it re-scans
/// the declaration and FAILS the run when a declared asset, a declared asset
/// directory or a font file is not in the tree — the miss a generator catches
/// before the app ships a broken image.
///
/// Emission is 100% `package:code_builder` and deterministic (AGENTS.md rules
/// 2 and 3).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/skin_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/context/file_system.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/plugin_system/plugin_lifecycle.dart';
import '../../core/transaction/file_operation.dart';
import 'pubspec_asset_scanner.dart';

/// Emits `AppAssets` and verifies the tree against the pubspec's declaration.
class SkinPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin over [scanner] (the pubspec asset scanner by default).
  SkinPlugin({PubspecAssetScanner? scanner})
    : scanner = scanner ?? const PubspecAssetScanner();

  /// The scanner that turns `pubspec.yaml` into a [SkinSpec].
  final PubspecAssetScanner scanner;

  /// The colocated file the plan writes.
  static const String appAssetsPath = 'lib/src/skin/app_assets.dart';

  @override
  String get id => 'skin';

  @override
  String get name =>
      'Skin plugin (typed AppAssets constants validated against pubspec.yaml)';

  @override
  Set<Capability> get provides => const {Capability.assets};

  @override
  Set<Capability> get dependsOn => const {};

  /// Scans [fileSystem] for the asset surface this plugin emits.
  Future<SkinSpec> scan(FileSystem fileSystem) => scanner.scan(fileSystem);

  /// The `abstract final class AppAssets` of typed constants.
  ///
  /// `abstract` because it is a namespace, never an instance; `final` because a
  /// consumer must not extend a generated constant holder.
  Class appAssetsClass(SkinSpec spec) =>
      CodeBuilderFactory.buildClass(
        name: 'AppAssets',
        abstract: true,
        modifier: ClassModifier.final$,
        fields: [
          for (final asset in spec.assets)
            CodeBuilderFactory.buildConstField(
              name: asset.name,
              type: refer('String'),
              assignment: SpecLibrary.dartStringLiteral(asset.path).code,
            ),
          for (final font in spec.fonts)
            CodeBuilderFactory.buildConstField(
              name: font.name,
              type: refer('String'),
              assignment: SpecLibrary.dartStringLiteral(font.family).code,
            ),
        ],
      ).rebuild(
        (b) => b.docs.add(
          '/// Typed asset constants scanned from pubspec.yaml — generated, '
          'do not edit.',
        ),
      );

  /// Emits [spec] as the standalone `AppAssets` compilation unit.
  String emitAppAssets(SkinSpec spec) => CodeBuilderFactory.emit(
    Library((b) => b..body.add(appAssetsClass(spec))),
  );

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final spec = await scan(context.fileSystem);
    return GenerationPlan(
      operations: [
        FileOperation.create(path: appAssetsPath, content: emitAppAssets(spec)),
      ],
    );
  }

  @override
  Future<ValidationResult> verify(GenerationContext context) async {
    final SkinSpec spec;
    try {
      spec = await scan(context.fileSystem);
    } on SkinScanException catch (error) {
      return ValidationResult.failure([error.message]);
    }

    final missing = <String>[];
    for (final declaration in spec.declared) {
      final present = declaration.isDirectory
          ? (await context.fileSystem.list(
              declaration.path,
              recursive: true,
            )).isNotEmpty
          : await context.fileSystem.exists(declaration.path);
      if (present) continue;
      missing.add(
        declaration.isDirectory
            ? 'missing asset directory: ${declaration.path}'
            : 'missing asset: ${declaration.path}',
      );
    }
    if (missing.isEmpty) return ValidationResult.success();
    return ValidationResult.failure(missing);
  }
}
