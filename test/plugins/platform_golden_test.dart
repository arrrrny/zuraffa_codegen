import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/platform/platform_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the platform plugin (issue #2099).
///
/// The platform plugin emits a platform interface/implementation per
/// `PlatformSpec` through its real `plan` path. Two cases: the Share plugin
/// (happy) and a differently-named platform (edge).
void main() {
  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — the Share platform emits its plugin', () async {
    await recordGoldenPlan(
      plugin: 'platform',
      caseName: 'happy',
      emit: () async => (await PlatformPlugin(
        platform: const PlatformSpec(name: 'Share', channel: 'share_plugin'),
      ).plan(context())).operations,
    );
  });

  test('edge — a differently-named platform', () async {
    await recordGoldenPlan(
      plugin: 'platform',
      caseName: 'edge',
      emit: () async => (await PlatformPlugin(
        platform: const PlatformSpec(name: 'SharePlugin'),
      ).plan(context())).operations,
    );
  });
}
