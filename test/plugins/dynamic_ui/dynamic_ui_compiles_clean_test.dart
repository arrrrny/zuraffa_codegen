import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/dynamic_ui/dynamic_ui_spec.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/presentation_test/presentation_test_spec.dart';

/// The compiles-clean gate for the dynamic-UI pair (AGENTS.md rule 15).
///
/// The unit suites parse the output (syntax); this one writes the real
/// registry and the real generated test into a throwaway package directory and
/// runs the analyzer over them, so a semantic mismatch between the two
/// artifacts fails here instead of in a consumer.
void main() {
  final fixture = Directory('test/generated_tmp_637');

  setUp(() {
    if (fixture.existsSync()) fixture.deleteSync(recursive: true);
    fixture.createSync(recursive: true);
    // Stop the analyzer from applying this package's lint set to emitted
    // consumer code: the gate is about whether it compiles, not about the
    // generator's own style rules.
    File('${fixture.path}/analysis_options.yaml').writeAsStringSync('');
  });

  tearDown(() {
    if (fixture.existsSync()) fixture.deleteSync(recursive: true);
  });

  test(
    'the emitted registry and test compile through the real analyzer',
    () async {
      const spec = DynamicUiSpec(
        screenId: 'agent.workspace',
        title: 'Agent Workspace',
        directory: 'test/generated_tmp_637',
        root: {
          'nodeType': 'zfa_column_node',
          'key': 'workspace',
          'children': [
            {'nodeType': 'zfa_text_node', 'key': 'prompt', 'text': 'Ask'},
          ],
        },
      );
      File(spec.registryPath)
        ..createSync(recursive: true)
        ..writeAsStringSync(
          DynamicUiPlugin(spec: spec).emitCodecRegistry(spec),
        );

      final testSpec = PresentationTestSpec(
        groupName: 'AgentWorkspaceUi',
        screenPath:
            'lib/src/presentation/dynamic_ui/agent_workspace_screen.json',
        registryPath: spec.registryPath,
        registryClass: spec.registryClass,
        outputPath: 'test/generated_tmp_637/agent_workspace_ui_test.dart',
      );
      File(testSpec.resolvedOutputPath).writeAsStringSync(
        PresentationTestPlugin(spec: testSpec).emitTest(testSpec),
      );

      final result = await Process.run(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
        fixture.path,
      ]);
      expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
