import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_spec.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the dynamic-UI plugin (issue #2099).
///
/// The dynamic-ui plugin emits a codec registry per `DynamicUiSpec` through
/// its real `plan` path. Two cases: the default spec (happy) and a named
/// screen with a nested column tree (edge).
void main() {
  const spec = DynamicUiSpec(
    screenId: 'agent.workspace',
    title: 'Agent Workspace',
    directory: 'lib/src/presentation/dynamic_ui',
    root: {
      'nodeType': 'zfa_column_node',
      'key': 'workspace',
      'children': [
        {'nodeType': 'zfa_text_node', 'key': 'prompt', 'text': 'Ask'},
      ],
    },
  );

  GenerationContext context() => GenerationContext.create(root: '/tmp/unused');

  test('happy path — the default spec emits the codec registry', () async {
    await recordGoldenPlan(
      plugin: 'dynamic_ui',
      caseName: 'happy',
      emit: () async => (await DynamicUiPlugin().plan(context())).operations,
    );
  });

  test(
    'edge — a named screen with a nested tree emits the codec registry',
    () async {
      await recordGoldenPlan(
        plugin: 'dynamic_ui',
        caseName: 'edge',
        emit: () async =>
            (await DynamicUiPlugin(spec: spec).plan(context())).operations,
      );
    },
  );
}
