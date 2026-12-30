import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';

/// A `pubspec.lock` pinning [coreVersion] as the consumer's `zuraffa_core`, so
/// `GenerationContext.lockedCoreVersion` reports it.
String _lockFor(String coreVersion) =>
    '''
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

/// Plans a store+sync repository for `User` against a consumer pinned to
/// [coreVersion] and returns every emitted file's contents keyed by path.
Future<Map<String, String>> _plan({
  required String coreVersion,
  required bool sync,
}) async {
  final fileSystem = InMemoryFileSystem()
    ..seed('pubspec.lock', _lockFor(coreVersion))
    ..seed(
      'pubspec.yaml',
      'name: repro\nenvironment:\n  sdk: ">=3.0.0 <4.0.0"\n',
    );
  final context = GenerationContext.create(fileSystem: fileSystem);
  final plugin = RepositoryPlugin(entities: ['User'], store: true, sync: sync);
  final plan = await plugin.plan(context);
  return {for (final op in plan.operations) op.path: op.content ?? ''};
}

const _directZorro =
    "import 'package:zorphy_annotation/zorphy_annotation.dart';";
const _coreBarrel = 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  group('no redundant zorphy_annotation import for dev.68+ kernels (#2004)', () {
    test(
      'dev.69 store+sync repository drops the direct zorro import',
      () async {
        final files = await _plan(coreVersion: '8.0.0-dev.69', sync: true);
        expect(files, isNotEmpty);
        for (final entry in files.entries) {
          expect(
            entry.value.contains(_directZorro),
            isFalse,
            reason:
                '${entry.key} still imports the redundant '
                'package:zorphy_annotation on a dev.69 kernel',
          );
        }
        // The files that name zorro symbols must resolve them through the
        // umbrella barrel, which re-exports the surface from dev.68.
        expect(
          files['lib/src/sync/user_outbox_codec.dart'],
          contains(_coreBarrel),
        );
        expect(
          files['lib/src/domain/repositories/user_repository.dart'],
          contains(_coreBarrel),
        );
        expect(
          files['lib/src/data/datasources/store_user_data_source.dart'],
          contains(_coreBarrel),
        );
      },
    );

    test(
      'dev.69 store-only repository drops the direct zorro import',
      () async {
        final files = await _plan(coreVersion: '8.0.0-dev.69', sync: false);
        for (final entry in files.entries) {
          expect(
            entry.value.contains(_directZorro),
            isFalse,
            reason:
                '${entry.key} still imports the redundant '
                'package:zorphy_annotation on a dev.69 kernel',
          );
        }
      },
    );

    test(
      'pre-reexport kernel (dev.67) keeps the direct zorro import',
      () async {
        // Guard: below dev.68 the umbrella barrel does NOT re-export the zorro
        // surface, so the direct import is required, not redundant — the gate
        // must leave it alone.
        final files = await _plan(coreVersion: '8.0.0-dev.67', sync: true);
        expect(
          files['lib/src/sync/user_outbox_codec.dart'],
          contains(_directZorro),
          reason:
              'a dev.67 kernel needs the direct zorro import; the gate '
              'must not strip it',
        );
      },
    );
  });
}
