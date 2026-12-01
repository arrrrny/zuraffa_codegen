import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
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
      expect(plugin.name, isNotEmpty);
    });
  });
}
