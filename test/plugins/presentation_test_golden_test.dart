import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the presentation-test plugin (issue #2099).
///
/// The presentation-test plugin emits the screen test/codec per spec through
/// its real `plan` path. Two cases: the default spec (happy) and a named
/// workspace with explicit paths (edge).
void main() {
  const spec = PresentationTestSpec(
    groupName: 'AgentWorkspaceUi',
    screenPath: 'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
    registryPath: 'lib/src/presentation/dynamic_ui/agent_workspace_ui_codec_registry.dart',
    registryClass: 'AgentWorkspaceUiCodecRegistry',
  );

  GenerationContext context() => GenerationContext.create(root: '/tmp/unused');

  test('happy path — the default spec emits the presentation test', () async {
    await recordGoldenPlan(
      plugin: 'presentation_test',
      caseName: 'happy',
      emit: () async =>
          (await PresentationTestPlugin().plan(context())).operations,
    );
  });

  test('edge — a named workspace emits its presentation test', () async {
    await recordGoldenPlan(
      plugin: 'presentation_test',
      caseName: 'edge',
      emit: () async =>
          (await PresentationTestPlugin(spec: spec).plan(context())).operations,
    );
  });
}
