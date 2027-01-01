import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/skeleton/skeleton_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the skeleton plugin (issue #2099).
///
/// The skeleton plugin emits a skeleton tree through its real `emit` path.
/// Two cases: bones for lib and test (happy) and a lib-only skeleton (edge —
/// the reduced bone list).
void main() {
  test('happy path — a feature skeleton with lib and test bones', () {
    recordGoldenSource(
      plugin: 'skeleton',
      caseName: 'happy',
      emit: () => SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 'feature', bones: ['lib', 'test']),
      ).emit(),
    );
  });

  test('edge — a lib-only skeleton', () {
    recordGoldenSource(
      plugin: 'skeleton',
      caseName: 'edge',
      emit: () => SkeletonPlugin(
        skeleton: const SkeletonSpec(name: 'feature', bones: ['lib']),
      ).emit(),
    );
  });
}
