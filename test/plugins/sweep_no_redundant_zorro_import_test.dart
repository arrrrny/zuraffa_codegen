import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/theme_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/theme/theme_plugin.dart';

/// A `pubspec.lock` pinning [coreVersion] as the consumer's `zuraffa_core`, so
/// `GenerationContext.lockedCoreVersion` reports it.
String _lockFor(String coreVersion) => '''
name: repro
version: 0.0.0
environment:
  sdk: '>=3.0.0 <4.0.0'
packages:
  zuraffa_core:
    dependency: "direct main"
    description:
      name: zuraffa_core
      source: hosted
    source: hosted
    version: "$coreVersion"
  zorphy_annotation:
    dependency: "direct main"
    description:
      name: zorphy_annotation
      source: hosted
    source: hosted
    version: "3.11.7"
''';

const _directZorro =
    "import 'package:zorphy_annotation/zorphy_annotation.dart';";
const _coreBarrel = 'package:zuraffa_core/zuraffa_core.dart';

EntityDescriptor _product() => EntityDescriptor(
      name: 'Product',
      principalKey: 'id',
      fields: const [
        ResolvedField(name: 'id', valueType: 'String', pointer: '/id'),
        ResolvedField(name: 'name', valueType: 'String', pointer: '/name'),
      ],
    );

ThemeSpec _themeSpec() => ThemeSpec(
      tokens: const [
        PatternField(name: 'primary', type: 'int'),
        PatternField(name: 'fontFamily', type: 'String'),
      ],
    );

/// Plans [plan] against a consumer pinned to [coreVersion] and returns every
/// emitted file's contents keyed by path.
Future<Map<String, String>> _emit(
  Future<GenerationPlan> Function(GenerationContext) plan,
  String coreVersion,
) async {
  final fileSystem = InMemoryFileSystem()
    ..seed('pubspec.lock', _lockFor(coreVersion))
    ..seed('pubspec.yaml', 'name: repro\nenvironment:\n  sdk: ">=3.0.0 <4.0.0"\n');
  final context = GenerationContext.create(fileSystem: fileSystem);
  final planResult = await plan(context);
  return {for (final op in planResult.operations) op.path: op.content ?? ''};
}

void main() {
  group(
    'sibling emitters drop the redundant zorphy_annotation import for dev.68+ '
    'kernels (#2008 sweep)',
    () {
      test('dev.69 sync adapter routes ZorphyPatch through the core barrel',
          () async {
        final files = await _emit(
          (context) =>
              SyncPlugin(entities: [_product()]).plan(context),
          '8.0.0-dev.69',
        );
        final adapter = files['lib/src/sync/product_sync_adapter.dart'];
        expect(adapter, isNotNull);
        expect(
          adapter!,
          isNot(contains(_directZorro)),
          reason:
              'the dev.69 sync adapter still imports the redundant '
              'package:zorphy_annotation directly',
        );
        expect(adapter!, contains(_coreBarrel));
      });

      test('dev.69 sync strategy routes ZorphyPatch through the core barrel',
          () async {
        final files = await _emit(
          (context) =>
              StrategyPlugin(entities: [_product()]).plan(context),
          '8.0.0-dev.69',
        );
        final strategy = files['lib/src/strategy/product_sync_strategy.dart'];
        expect(strategy, isNotNull);
        expect(
          strategy!,
          isNot(contains(_directZorro)),
          reason:
              'the dev.69 sync strategy still imports the redundant '
              'package:zorphy_annotation directly',
        );
        expect(strategy!, contains(_coreBarrel));
      });

      test('dev.69 theme spec routes @ZorphyValue through the core barrel',
          () async {
        final files = await _emit(
          (context) => ThemePlugin(spec: _themeSpec()).plan(context),
          '8.0.0-dev.69',
        );
        final spec = files['lib/src/theme/zfa_theme_spec.dart'];
        expect(spec, isNotNull);
        expect(
          spec!,
          isNot(contains(_directZorro)),
          reason:
              'the dev.69 theme spec still imports the redundant '
              'package:zorphy_annotation directly',
        );
        expect(spec, contains(_coreBarrel));
      });

      test('dev.67 sync adapter keeps the direct zorro import', () async {
        // Guard: below dev.68 the umbrella barrel does NOT re-export the zorro
        // surface, so the direct import is required, not redundant — the gate
        // must leave the historical emission alone.
        final files = await _emit(
          (context) =>
              SyncPlugin(entities: [_product()]).plan(context),
          '8.0.0-dev.67',
        );
        final adapter = files['lib/src/sync/product_sync_adapter.dart'];
        expect(adapter, isNotNull);
        expect(
          adapter!,
          contains(_directZorro),
          reason: 'a dev.67 kernel needs the direct zorro import; the gate '
              'must not strip it',
        );
      });

      test('dev.67 sync strategy keeps the direct zorro import', () async {
        final files = await _emit(
          (context) =>
              StrategyPlugin(entities: [_product()]).plan(context),
          '8.0.0-dev.67',
        );
        final strategy = files['lib/src/strategy/product_sync_strategy.dart'];
        expect(strategy, isNotNull);
        expect(
          strategy!,
          contains(_directZorro),
          reason: 'a dev.67 kernel needs the direct zorro import; the gate '
              'must not strip it',
        );
      });

      test('dev.67 theme spec keeps the direct zorro import', () async {
        final files = await _emit(
          (context) => ThemePlugin(spec: _themeSpec()).plan(context),
          '8.0.0-dev.67',
        );
        final spec = files['lib/src/theme/zfa_theme_spec.dart'];
        expect(spec, isNotNull);
        expect(
          spec!,
          contains(_directZorro),
          reason: 'a dev.67 kernel needs the direct zorro import; the gate '
              'must not strip it',
        );
      });
    },
  );
}
