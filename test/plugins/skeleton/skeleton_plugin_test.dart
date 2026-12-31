import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/skeleton/skeleton_plugin.dart';

/// Mirror test for `skeleton_plugin.dart` (TDD pairing, ZCG-010 / issue #44).
void main() {
  group('SkeletonPlugin', () {
    test('emits a deterministic tar.gz bone manifest', () {
      final source = SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 'feature', bones: ['lib', 'test']),
      ).emit();
      expect(source, contains('class FeatureSkeleton'));
      expect(source, contains("'lib'"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('declares a stable id', () {
      final plugin = SkeletonPlugin(skeleton: const SkeletonSpec(name: 's'));
      expect(plugin.id, 'skeleton');
      expect(plugin.name, 'Skeleton plugin (tar.gz bone manifest)');
    });

    test('plans one create op under lib/src/skeleton', () async {
      final plan = await SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 'feature', bones: ['lib']),
      ).plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));

      expect(plan.operations, hasLength(1));
      expect(
        plan.operations.single.path,
        'lib/src/skeleton/feature_skeleton.dart',
      );
      expect(plan.operations.single.content, isNotEmpty);
    });

    test('snake-cases the name into the part path, edges included', () async {
      Future<String> plannedPath(String name) async {
        final plan = await SkeletonPlugin(skeleton: SkeletonSpec(name: name))
            .plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));
        return plan.operations.single.path;
      }

      // The separators, not just the stem: a corrupted `/` writes the manifest
      // outside `lib/`, where nothing generates it.
      expect(
        await plannedPath('ProductDetail'),
        'lib/src/skeleton/product_detail_skeleton.dart',
      );
      expect(
        await plannedPath('ProductARef'),
        'lib/src/skeleton/product_a_ref_skeleton.dart',
      );
      expect(
        await plannedPath('ProductZebra'),
        'lib/src/skeleton/product_zebra_skeleton.dart',
      );
      // A kebab stem normalizes its separators before snake-casing, and a
      // pure acronym collapses to one stem: `api-feature` is
      // `api_feature_skeleton.dart`, not `api-feature_skeleton.dart`.
      expect(
        await plannedPath('api-feature'),
        'lib/src/skeleton/api_feature_skeleton.dart',
      );
      expect(
        await plannedPath('APIKey'),
        'lib/src/skeleton/api_key_skeleton.dart',
      );
    });

    test('pascal-cases a snake or kebab stem into the class name', () {
      String classNameOf(String name) =>
          SkeletonPlugin(skeleton: SkeletonSpec(name: name))
              .skeletonClass()
              .name;

      // Both stems are accepted and both split on runs of separators, so
      // `api-feature` and `api_feature` name the same class.
      expect(classNameOf('api_feature'), 'ApiFeatureSkeleton');
      expect(classNameOf('api-feature'), 'ApiFeatureSkeleton');
      expect(classNameOf('feature'), 'FeatureSkeleton');
    });

    test(
      'escapes a dollar sign and a backslash in a bone entry (issue #2149)',
      () {
        // literalString(raw: false) left `$` and `\` unescaped in the bones
        // list, so a bone path carrying either interpolated or mis-escaped.
        const tricky =
            'b'
            r'$one\two'; // b$one\two
        final source = SkeletonPlugin(
          skeleton: const SkeletonSpec(name: 'feature', bones: [tricky]),
        ).emit();
        expect(source, contains(r"'b\$one\\two'"));
        expect(parseString(content: source).errors, isEmpty);
      },
    );
  });
}
